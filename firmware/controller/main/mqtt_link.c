#include "mqtt_link.h"

#include <string.h>
#include <sys/time.h>
#include <time.h>

#include "actuator_link.h"
#include "bluty_backlog.h"
#include "bluty_seen.h"
#include "esp_app_desc.h"
#include "esp_check.h"
#include "esp_log.h"
#include "esp_netif_sntp.h"
#include "esp_system.h"
#include "esp_wifi.h"
#include "freertos/FreeRTOS.h"
#include "freertos/queue.h"
#include "freertos/task.h"
#include "mqtt_client.h"

#define HEARTBEAT_INTERVAL_MS 60000
// The broker publishes the Last Will 1.5 keepalives after the controller goes silent.
#define KEEPALIVE_S 60
// lwIP moves to the next one when a server doesn't answer (CONFIG_LWIP_SNTP_MAX_SERVERS in sdkconfig.defaults).
#define SNTP_SERVER_COUNT 3
#define SNTP_SERVERS ESP_SNTP_SERVER_LIST("pool.ntp.org", "time.google.com", "time.cloudflare.com")
// How often the clock is checked until SNTP has set it.
#define TIME_CHECK_INTERVAL_MS 1000
// How often SNTP is started again when it didn't start (no memory, the network stack down).
#define SNTP_RETRY_INTERVAL_MS 10000
// After this, a clock is set: before SNTP it counts from 1970.
#define VALID_TIME_S 1767225600 // 2026-01-01
#define WAIT_LOG_INTERVAL_MS 60000
// Reports and client events waiting for the task; each is handled in milliseconds.
#define QUEUE_LENGTH 12
// The JSON of each message is built on it.
#define TASK_STACK_SIZE 6144

static const char *TAG = "bluty_mqtt";

// Everything the task handles, from the actuator link and from the MQTT client's events.
typedef enum {
    EVENT_BLE_REPORT,
    EVENT_REMOTE_REPORT,
    EVENT_CONNECTED,
    EVENT_DISCONNECTED,
    EVENT_PUBLISHED,
    // A valid cmd/open, read on the client's task.
    EVENT_OPEN_COMMAND,
} event_kind_t;

typedef struct {
    event_kind_t kind;
    bluty_outcome_t outcome;
    int msg_id;
    union {
        bluty_command_t ble;
        bluty_open_command_t remote;
    } command;
} event_t;

static const bluty_config_t *config;
static QueueHandle_t events;
static esp_mqtt_client_handle_t client;
static char status_topic[BLUTY_TOPIC_SIZE];
static char open_topic[BLUTY_TOPIC_SIZE];
static char access_topic[BLUTY_TOPIC_SIZE];

// Only the task touches these.
static bool client_started;
static bool connected;
static bluty_backlog_t backlog;
static bluty_seen_t seen;
// The backlog's report that waits for its PUBACK: its MQTT message id, and its id in the backlog.
static int backlog_msg_id = -1;
static uint32_t backlog_id;

static int64_t epoch_ms(void)
{
    struct timeval now;
    gettimeofday(&now, NULL);
    return (int64_t)now.tv_sec * 1000 + now.tv_usec / 1000;
}

static void post(const event_t *event)
{
    if (events == NULL) {
        return;
    }
    if (xQueueSend(events, event, 0) != pdTRUE) {
        ESP_LOGW(TAG, "Busy: an event was dropped (kind %d)", event->kind);
    }
}

static void publish_heartbeat(void)
{
    wifi_ap_record_t access_point;
    // Out of -127..0, bluty_heartbeat leaves it out.
    int rssi = esp_wifi_sta_get_ap_info(&access_point) == ESP_OK ? access_point.rssi : 1;
    char message[BLUTY_MESSAGE_SIZE];
    if (bluty_heartbeat(esp_app_get_description()->version, rssi, message)) {
        esp_mqtt_client_publish(client, status_topic, message, 0, 1, 0);
    }
}

// The oldest BLE report, if none is waiting for its PUBACK.
static void send_backlog(void)
{
    char message[BLUTY_MESSAGE_SIZE];
    uint32_t id;
    if (!connected || !bluty_backlog_take(&backlog, message, &id)) {
        return;
    }
    int msg_id = esp_mqtt_client_publish(client, access_topic, message, 0, 1, 0);
    if (msg_id < 0) {
        bluty_backlog_retry(&backlog);
        return;
    }
    backlog_msg_id = msg_id;
    backlog_id = id;
}

static void publish_remote_report(const bluty_open_command_t *command, bluty_outcome_t outcome)
{
    char message[BLUTY_MESSAGE_SIZE];
    if (!connected) {
        ESP_LOGW(TAG, "Answer to cmd/open %s lost: not connected", command->event_id);
    } else if (bluty_remote_report(command, outcome, message)) {
        esp_mqtt_client_publish(client, access_topic, message, 0, 1, 0);
    }
}

// A cmd/open the broker may deliver more than once (QoS 1): the gate opens for its first delivery only, and a
// later one gets that open's answer again.
static void open_once(const bluty_open_command_t *command)
{
    bluty_outcome_t outcome;
    switch (bluty_seen_check(&seen, command, epoch_ms(), &outcome)) {
    case BLUTY_SEEN_NEW:
        break;
    case BLUTY_SEEN_PENDING:
        ESP_LOGW(TAG, "cmd/open %s ignored: already opening", command->event_id);
        return;
    case BLUTY_SEEN_DONE:
        ESP_LOGW(TAG, "cmd/open %s already handled: answered again, not opened", command->event_id);
        publish_remote_report(command, outcome);
        return;
    }
    for (size_t i = 0; i < config->gate_count; i++) {
        if (strcasecmp(command->gate_id, config->gate_ids[i]) == 0) {
            ESP_LOGI(TAG, "cmd/open %s: gate %s (%s)", command->event_id, config->gate_ids[i],
                     command->direction == BLUTY_DIRECTION_ENTRY ? "entry" : "exit");
            actuator_link_open_remote(i, command);
            return;
        }
    }
    ESP_LOGW(TAG, "cmd/open %s ignored: gate %s isn't one of this controller's", command->event_id, command->gate_id);
}

static void handle(const event_t *event)
{
    switch (event->kind) {
    case EVENT_BLE_REPORT:
        if (!bluty_backlog_push(&backlog, &event->command.ble, event->outcome)) {
            ESP_LOGW(TAG, "BLE report of %s not kept: the backend would refuse it", event->command.ble.event_id);
        }
        send_backlog();
        break;
    case EVENT_REMOTE_REPORT:
        bluty_seen_done(&seen, event->command.remote.event_id, event->outcome);
        publish_remote_report(&event->command.remote, event->outcome);
        break;
    case EVENT_OPEN_COMMAND:
        open_once(&event->command.remote);
        break;
    case EVENT_CONNECTED:
        // TLS, Wi-Fi and BLE share the heap (no PSRAM): logged to size it on the board.
        ESP_LOGI(TAG, "Connected to %s: online (heap free %u bytes, lowest %u)", config->mqtt_url,
                 (unsigned)esp_get_free_heap_size(), (unsigned)esp_get_minimum_free_heap_size());
        connected = true;
        esp_mqtt_client_subscribe(client, open_topic, 1);
        // After a reconnect the broker may deliver the old connection's Last Will first (docs/architecture.md §4.8).
        publish_heartbeat();
        send_backlog();
        break;
    case EVENT_DISCONNECTED:
        if (connected) {
            ESP_LOGW(TAG, "Disconnected from the broker; %u BLE report(s) kept",
                     (unsigned)bluty_backlog_count(&backlog));
        }
        connected = false;
        // The client's outbox may resend the one waiting under its old message id, whose PUBACK no longer matches:
        // it goes again on the next connection too (the backend ignores the duplicate by eventId).
        bluty_backlog_retry(&backlog);
        backlog_msg_id = -1;
        break;
    case EVENT_PUBLISHED:
        if (event->msg_id == backlog_msg_id) {
            bluty_backlog_acked(&backlog, backlog_id);
            backlog_msg_id = -1;
            send_backlog();
        }
        break;
    }
}

// cmd/open, on the client's task: checked, then handed to the task, which keeps the ones already acted on.
static void on_open_command(const char *payload, size_t length)
{
    event_t event = {.kind = EVENT_OPEN_COMMAND};
    switch (bluty_open_read(payload, length, epoch_ms(), &event.command.remote)) {
    case BLUTY_OPEN_INVALID:
        ESP_LOGW(TAG, "cmd/open ignored: not a valid command");
        return;
    case BLUTY_OPEN_EXPIRED:
        ESP_LOGW(TAG, "cmd/open %s ignored: expired", event.command.remote.event_id);
        return;
    case BLUTY_OPEN_COMMAND:
        post(&event);
        return;
    }
}

static void on_mqtt_event(void *argument, esp_event_base_t base, int32_t id, void *data)
{
    const esp_mqtt_event_t *mqtt = data;
    event_t event = {0};
    switch ((esp_mqtt_event_id_t)id) {
    case MQTT_EVENT_CONNECTED:
        event.kind = EVENT_CONNECTED;
        post(&event);
        break;
    case MQTT_EVENT_DISCONNECTED:
        event.kind = EVENT_DISCONNECTED;
        post(&event);
        break;
    case MQTT_EVENT_PUBLISHED:
        event.kind = EVENT_PUBLISHED;
        event.msg_id = mqtt->msg_id;
        post(&event);
        break;
    case MQTT_EVENT_DATA:
        // A command is a few hundred bytes: one that came in pieces isn't one.
        if (mqtt->current_data_offset == 0 && mqtt->data_len == mqtt->total_data_len &&
            (size_t)mqtt->topic_len == strlen(open_topic) && strncmp(mqtt->topic, open_topic, mqtt->topic_len) == 0) {
            on_open_command(mqtt->data, (size_t)mqtt->data_len);
        }
        break;
    case MQTT_EVENT_ERROR:
        if (mqtt->error_handle->error_type == MQTT_ERROR_TYPE_TCP_TRANSPORT) {
            ESP_LOGW(TAG, "Broker unreachable (TLS 0x%x, socket errno %d)", mqtt->error_handle->esp_tls_stack_err,
                     mqtt->error_handle->esp_transport_sock_errno);
        } else if (mqtt->error_handle->error_type == MQTT_ERROR_TYPE_CONNECTION_REFUSED) {
            ESP_LOGW(TAG, "The broker refused the connection (%d)", mqtt->error_handle->connect_return_code);
        }
        break;
    default:
        break;
    }
}

static bool start_sntp(void)
{
    esp_sntp_config_t sntp = ESP_NETIF_SNTP_DEFAULT_CONFIG_MULTIPLE(SNTP_SERVER_COUNT, SNTP_SERVERS);
    esp_err_t started = esp_netif_sntp_init(&sntp);
    if (started != ESP_OK) {
        ESP_LOGE(TAG, "SNTP didn't start (%s); trying again", esp_err_to_name(started));
    }
    return started == ESP_OK;
}

// The clock, set by SNTP: expiresAt needs it, so the controller isn't online without it. Never blocks.
static bool has_time(void)
{
    return esp_netif_sntp_sync_wait(0) == ESP_OK && time(NULL) >= VALID_TIME_S;
}

static esp_err_t start_client(void)
{
    esp_mqtt_client_config_t settings = {
        .broker.address.uri = config->mqtt_url,
        .broker.verification.certificate = config->mqtt_ca,
        .broker.verification.common_name = bluty_broker_name(config->mqtt_url),
        // The CN the broker's ACLs match on, also the client id (docs/architecture.md §6).
        .credentials.client_id = config->controller_id,
        .credentials.authentication.certificate = config->mqtt_cert,
        .credentials.authentication.key = config->mqtt_key,
        .session.keepalive = KEEPALIVE_S,
        .session.last_will = {.topic = status_topic, .msg = BLUTY_LAST_WILL, .qos = 1, .retain = 0},
    };
    client = esp_mqtt_client_init(&settings);
    ESP_RETURN_ON_FALSE(client != NULL, ESP_ERR_NO_MEM, TAG, "client");
    ESP_RETURN_ON_ERROR(esp_mqtt_client_register_event(client, MQTT_EVENT_ANY, on_mqtt_event, NULL), TAG, "events");
    // It reconnects on its own from now on.
    return esp_mqtt_client_start(client);
}

// Until the time is set it only keeps the BLE reports, reading its queue all along so none is dropped, and
// checks the clock every second; then it starts the client once. SNTP that didn't start is tried again every 10 s.
static void waiting_for_time(bool *sntp_started, TickType_t *last_log)
{
    static bool tried;
    static TickType_t tried_at;
    if (!*sntp_started && (!tried || xTaskGetTickCount() - tried_at >= pdMS_TO_TICKS(SNTP_RETRY_INTERVAL_MS))) {
        *sntp_started = start_sntp();
        tried = true;
        tried_at = xTaskGetTickCount();
    }
    if (*sntp_started && has_time()) {
        ESP_LOGI(TAG, "Time set by SNTP");
        esp_err_t started = start_client();
        if (started != ESP_OK) {
            ESP_LOGE(TAG, "The MQTT client didn't start (%s): BLE only", esp_err_to_name(started));
        }
        client_started = true;
    } else if (xTaskGetTickCount() - *last_log >= pdMS_TO_TICKS(WAIT_LOG_INTERVAL_MS)) {
        ESP_LOGW(TAG, "No time from SNTP yet: not connecting to the broker");
        *last_log = xTaskGetTickCount();
    }
}

static void mqtt_task(void *argument)
{
    bool sntp_started = false;
    TickType_t last_log = xTaskGetTickCount();
    TickType_t last_heartbeat = xTaskGetTickCount();
    const TickType_t interval = pdMS_TO_TICKS(HEARTBEAT_INTERVAL_MS);
    event_t event;
    for (;;) {
        TickType_t wait = pdMS_TO_TICKS(TIME_CHECK_INTERVAL_MS);
        if (client_started) {
            TickType_t elapsed = xTaskGetTickCount() - last_heartbeat;
            wait = elapsed < interval ? interval - elapsed : 0;
        }
        if (xQueueReceive(events, &event, wait) == pdTRUE) {
            handle(&event);
        }
        if (!client_started) {
            waiting_for_time(&sntp_started, &last_log);
        } else if (xTaskGetTickCount() - last_heartbeat >= interval) {
            if (connected) {
                publish_heartbeat();
            }
            last_heartbeat = xTaskGetTickCount();
        }
    }
}

esp_err_t mqtt_link_start(const bluty_config_t *link_config)
{
    config = link_config;
    ESP_RETURN_ON_FALSE(bluty_topic(config->controller_id, BLUTY_TOPIC_STATUS, status_topic) &&
                            bluty_topic(config->controller_id, BLUTY_TOPIC_OPEN_COMMAND, open_topic) &&
                            bluty_topic(config->controller_id, BLUTY_TOPIC_ACCESS_EVENTS, access_topic),
                        ESP_ERR_INVALID_ARG, TAG, "topics");
    bluty_backlog_init(&backlog);
    bluty_seen_init(&seen);
    QueueHandle_t queue = xQueueCreate(QUEUE_LENGTH, sizeof(event_t));
    ESP_RETURN_ON_FALSE(queue != NULL, ESP_ERR_NO_MEM, TAG, "queue");
    // Reports are kept from now on, even while it waits for the time: the task reads the queue from the start.
    events = queue;
    ESP_RETURN_ON_FALSE(xTaskCreate(mqtt_task, "bluty_mqtt", TASK_STACK_SIZE, NULL, 5, NULL) == pdPASS, ESP_ERR_NO_MEM,
                        TAG, "task");
    return ESP_OK;
}

void mqtt_link_report_ble(const bluty_command_t *command, bluty_outcome_t outcome)
{
    event_t event = {.kind = EVENT_BLE_REPORT, .outcome = outcome, .command.ble = *command};
    post(&event);
}

void mqtt_link_report_remote(const bluty_open_command_t *command, bluty_outcome_t outcome)
{
    event_t event = {.kind = EVENT_REMOTE_REPORT, .outcome = outcome, .command.remote = *command};
    post(&event);
}
