#include "actuator_link.h"

#include <stdio.h>
#include <string.h>

#include "bluty_actuator.h"
#include "esp_check.h"
#include "esp_event.h"
#include "esp_http_client.h"
#include "esp_log.h"
#include "esp_netif.h"
#include "esp_timer.h"
#include "esp_wifi.h"
#include "freertos/FreeRTOS.h"
#include "freertos/queue.h"
#include "freertos/task.h"
#include "gatt_server.h"
#include "mqtt_link.h"

// ADR-0014: the local network answers in milliseconds; a retry would need a new nonce, so there is none.
#define REQUEST_TIMEOUT_MS 3000
// Opens waiting for the task; one takes milliseconds, so more than this means the network is down.
#define QUEUE_LENGTH 4
// The HTTP client and PSA's HMAC run on it.
#define TASK_STACK_SIZE 6144
#define DISCONNECT_LOG_INTERVAL_MS 60000
// The GET /nonce answer: 32 hex characters; one more byte read tells a longer answer apart.
#define NONCE_TEXT_SIZE (BLUTY_NONCE_SIZE * 2 + 1)

static const char *TAG = "bluty_link";

// An open and who asked for it, so its outcome goes back there.
typedef struct {
    size_t gate;
    bool remote;
    uint32_t exchange_id; // BLE: which command of the GATT server
    union {
        bluty_command_t ble;
        bluty_open_command_t remote;
    } command;
} open_request_t;

static const bluty_config_t *config;
static QueueHandle_t requests;

static int64_t now_ms(void)
{
    return esp_timer_get_time() / 1000;
}

static void format_ip(uint32_t ip, char out[16])
{
    snprintf(out, 16, "%u.%u.%u.%u", (unsigned)(ip >> 24), (unsigned)(ip >> 16 & 0xff), (unsigned)(ip >> 8 & 0xff),
             (unsigned)(ip & 0xff));
}

// GET /nonce, then POST /open on one client, closed afterwards: nothing is kept for the next open (the actuator
// drops a connection 5 s after it opens). Unreachable when no answer came; rejected when the actuator answered
// anything but its nonce and then 204.
static bluty_outcome_t open_gate(size_t gate, const char *event_id)
{
    const char *gate_id = config->gate_ids[gate];
    char ip[16];
    char url[32];
    format_ip(config->actuator_ips[gate], ip);
    snprintf(url, sizeof(url), "http://%s/nonce", ip);

    esp_http_client_config_t settings = {
        .url = url,
        .timeout_ms = REQUEST_TIMEOUT_MS,
        .disable_auto_redirect = true,
    };
    esp_http_client_handle_t client = esp_http_client_init(&settings);
    if (client == NULL) {
        ESP_LOGE(TAG, "Gate %s: no memory for the HTTP client", gate_id);
        return BLUTY_OUTCOME_ACTUATOR_UNREACHABLE;
    }

    char nonce[NONCE_TEXT_SIZE];
    int nonce_length = 0;
    esp_err_t sent = esp_http_client_open(client, 0);
    if (sent == ESP_OK && esp_http_client_fetch_headers(client) < 0) {
        sent = ESP_FAIL;
    }
    if (sent == ESP_OK) {
        int status = esp_http_client_get_status_code(client);
        nonce_length = esp_http_client_read_response(client, nonce, sizeof(nonce));
        if (status != 200) {
            ESP_LOGW(TAG, "Gate %s: actuator %s answered %d to GET /nonce", gate_id, ip, status);
            esp_http_client_cleanup(client);
            return BLUTY_OUTCOME_ACTUATOR_REJECTED;
        }
    }
    esp_http_client_close(client);
    if (sent != ESP_OK) {
        ESP_LOGW(TAG, "Gate %s: actuator %s unreachable (%s)", gate_id, ip, esp_err_to_name(sent));
        esp_http_client_cleanup(client);
        return BLUTY_OUTCOME_ACTUATOR_UNREACHABLE;
    }

    char body[BLUTY_ACTUATOR_BODY_SIZE];
    if (nonce_length < 0 ||
        !bluty_actuator_body(config->actuator_keys[gate], nonce, (size_t)nonce_length, event_id, body)) {
        ESP_LOGW(TAG, "Gate %s: actuator %s sent a nonce that isn't 32 hex characters (or the event id isn't a UUID)",
                 gate_id, ip);
        esp_http_client_cleanup(client);
        return BLUTY_OUTCOME_ACTUATOR_REJECTED;
    }

    snprintf(url, sizeof(url), "http://%s/open", ip);
    esp_http_client_set_url(client, url);
    esp_http_client_set_method(client, HTTP_METHOD_POST);
    esp_http_client_set_header(client, "Content-Type", "application/json");
    esp_http_client_set_post_field(client, body, (int)strlen(body));
    sent = esp_http_client_perform(client);
    bluty_outcome_t outcome = BLUTY_OUTCOME_ACTUATOR_UNREACHABLE;
    if (sent != ESP_OK) {
        ESP_LOGW(TAG, "Gate %s: actuator %s unreachable on POST /open (%s)", gate_id, ip, esp_err_to_name(sent));
    } else {
        // 204 opened; the other codes are ADR-0014's (403, 400, 409, 401, 423).
        int status = esp_http_client_get_status_code(client);
        if (status == 204) {
            ESP_LOGI(TAG, "Gate %s: actuator %s opened", gate_id, ip);
            outcome = BLUTY_OUTCOME_GRANTED;
        } else {
            ESP_LOGW(TAG, "Gate %s: actuator %s answered %d to POST /open", gate_id, ip, status);
            outcome = BLUTY_OUTCOME_ACTUATOR_REJECTED;
        }
    }
    esp_http_client_cleanup(client);
    memset(body, 0, sizeof(body));
    return outcome;
}

static void report(const open_request_t *request, bluty_outcome_t outcome)
{
    if (request->remote) {
        mqtt_link_report_remote(&request->command.remote, outcome);
    } else {
        // The phone first: someone is waiting in front of the gate.
        gatt_server_opened(request->exchange_id, outcome);
        mqtt_link_report_ble(&request->command.ble, outcome);
    }
}

static void link_task(void *argument)
{
    QueueHandle_t queue = argument;
    open_request_t request;
    for (;;) {
        if (xQueueReceive(queue, &request, portMAX_DELAY) == pdTRUE) {
            const char *event_id = request.remote ? request.command.remote.event_id : request.command.ble.event_id;
            report(&request, open_gate(request.gate, event_id));
        }
    }
}

static void queue_open(const open_request_t *request)
{
    if (requests == NULL || xQueueSend(requests, request, 0) != pdTRUE) {
        ESP_LOGW(TAG, "Gate %s: not opened, the link to the actuators is busy or down",
                 config->gate_ids[request->gate]);
        // The gate didn't open, and whoever asked hears so.
        report(request, BLUTY_OUTCOME_ACTUATOR_UNREACHABLE);
    }
}

void actuator_link_open_ble(size_t gate_index, const bluty_command_t *command, uint32_t exchange_id)
{
    open_request_t request = {.gate = gate_index, .remote = false, .exchange_id = exchange_id, .command.ble = *command};
    queue_open(&request);
}

void actuator_link_open_remote(size_t gate_index, const bluty_open_command_t *command)
{
    open_request_t request = {.gate = gate_index, .remote = true, .command.remote = *command};
    queue_open(&request);
}

static void on_wifi_event(void *argument, esp_event_base_t base, int32_t id, void *data)
{
    // The last disconnection logged, so a failure that repeats (a wrong password) is logged once a minute, not
    // on every retry.
    static uint8_t logged_reason;
    static int64_t logged_at_ms;

    if (id == WIFI_EVENT_STA_START) {
        esp_wifi_connect();
    } else if (id == WIFI_EVENT_STA_CONNECTED) {
        ESP_LOGI(TAG, "Joined %s", config->wifi_ssid);
        logged_reason = 0;
    } else if (id == WIFI_EVENT_STA_DISCONNECTED) {
        const wifi_event_sta_disconnected_t *event = data;
        if (event->reason != logged_reason || now_ms() - logged_at_ms >= DISCONNECT_LOG_INTERVAL_MS) {
            ESP_LOGW(TAG, "Not connected to %s (reason %u); retrying", config->wifi_ssid, (unsigned)event->reason);
            logged_reason = event->reason;
            logged_at_ms = now_ms();
        }
        // The network comes back sooner or later: keep trying.
        esp_wifi_connect();
    }
}

static esp_err_t start_wifi(void)
{
    ESP_RETURN_ON_ERROR(esp_netif_init(), TAG, "netif");
    ESP_RETURN_ON_ERROR(esp_event_loop_create_default(), TAG, "event loop");
    esp_netif_t *station = esp_netif_create_default_wifi_sta();
    ESP_RETURN_ON_FALSE(station != NULL, ESP_FAIL, TAG, "station interface");

    // The static IP ADR-0006 asks for; the actuators only answer their controllers' IPs.
    esp_err_t stopped = esp_netif_dhcpc_stop(station);
    ESP_RETURN_ON_FALSE(stopped == ESP_OK || stopped == ESP_ERR_ESP_NETIF_DHCP_ALREADY_STOPPED, stopped, TAG,
                        "DHCP client");
    esp_netif_ip_info_t address = {
        .ip.addr = esp_netif_htonl(config->ip),
        .netmask.addr = esp_netif_htonl(config->netmask),
        .gw.addr = esp_netif_htonl(config->gateway),
    };
    ESP_RETURN_ON_ERROR(esp_netif_set_ip_info(station, &address), TAG, "static IP");
    // Without DHCP there is no DNS server either, and SNTP looks up pool.ntp.org: the gateway, as a home router
    // answers DNS.
    esp_netif_dns_info_t dns = {.ip.u_addr.ip4.addr = esp_netif_htonl(config->gateway), .ip.type = ESP_IPADDR_TYPE_V4};
    ESP_RETURN_ON_ERROR(esp_netif_set_dns_info(station, ESP_NETIF_DNS_MAIN, &dns), TAG, "DNS server");

    wifi_init_config_t init = WIFI_INIT_CONFIG_DEFAULT();
    ESP_RETURN_ON_ERROR(esp_wifi_init(&init), TAG, "Wi-Fi");
    ESP_RETURN_ON_ERROR(esp_event_handler_register(WIFI_EVENT, ESP_EVENT_ANY_ID, on_wifi_event, NULL), TAG, "events");
    wifi_config_t settings = {0};
    memcpy(settings.sta.ssid, config->wifi_ssid, strlen(config->wifi_ssid));
    memcpy(settings.sta.password, config->wifi_pass, strlen(config->wifi_pass));
    ESP_RETURN_ON_ERROR(esp_wifi_set_mode(WIFI_MODE_STA), TAG, "station mode");
    ESP_RETURN_ON_ERROR(esp_wifi_set_config(WIFI_IF_STA, &settings), TAG, "Wi-Fi settings");
    return esp_wifi_start();
}

esp_err_t actuator_link_start(const bluty_config_t *link_config)
{
    config = link_config;
    ESP_RETURN_ON_ERROR(start_wifi(), TAG, "Wi-Fi didn't start");
    QueueHandle_t queue = xQueueCreate(QUEUE_LENGTH, sizeof(open_request_t));
    ESP_RETURN_ON_FALSE(queue != NULL, ESP_ERR_NO_MEM, TAG, "queue");
    ESP_RETURN_ON_FALSE(xTaskCreate(link_task, "bluty_link", TASK_STACK_SIZE, queue, 5, NULL) == pdPASS, ESP_ERR_NO_MEM,
                        TAG, "task");
    // Only now do accepted commands get queued.
    requests = queue;
    return ESP_OK;
}
