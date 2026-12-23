#include "gatt_server.h"

#include <string.h>

#include "actuator_link.h"
#include "bluty_protocol.h"
#include "esp_log.h"
#include "esp_random.h"
#include "esp_timer.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "host/ble_hs.h"
#include "host/util/util.h"
#include "nimble/nimble_port.h"
#include "nimble/nimble_port_freertos.h"
#include "services/gap/ble_svc_gap.h"
#include "services/gatt/ble_svc_gatt.h"

#define COMMAND_MAX_SIZE 512
// After answering, the app disconnects; this drops the link if it doesn't.
#define ANSWERED_DROP_MS 1000
// An accepted command is answered once its actuator has: the link stays up this long for it. The app waits 10 s.
#define OPENING_DROP_MS 12000

static const char *TAG = "bluty_ble";

// The ADR-0011 UUIDs, as BLE_UUID128_INIT wants them: the string form's bytes, reversed.
// 80860153-6110-432a-bf15-4e2019cf2445
static const ble_uuid128_t SERVICE_UUID =
    BLE_UUID128_INIT(0x45, 0x24, 0xcf, 0x19, 0x20, 0x4e, 0x15, 0xbf, 0x2a, 0x43, 0x10, 0x61, 0x53, 0x01, 0x86, 0x80);
// 95e69254-139f-4cc4-aaf4-e79fedd0c7cb
static const ble_uuid128_t NONCE_UUID =
    BLE_UUID128_INIT(0xcb, 0xc7, 0xd0, 0xed, 0x9f, 0xe7, 0xf4, 0xaa, 0xc4, 0x4c, 0x9f, 0x13, 0x54, 0x92, 0xe6, 0x95);
// 20895bf8-42be-424b-8380-abd9c5a354f8
static const ble_uuid128_t COMMAND_UUID =
    BLE_UUID128_INIT(0xf8, 0x54, 0xa3, 0xc5, 0xd9, 0xab, 0x80, 0x83, 0x4b, 0x42, 0xbe, 0x42, 0xf8, 0x5b, 0x89, 0x20);
// 8fb77f56-6ed4-48e6-be55-70015d1abab0
static const ble_uuid128_t RESULT_UUID =
    BLE_UUID128_INIT(0xb0, 0xba, 0x1a, 0x5d, 0x01, 0x70, 0x55, 0xbe, 0xe6, 0x48, 0xd4, 0x6e, 0x56, 0x7f, 0xb7, 0x8f);

// Everything below runs on the NimBLE host task (GATT callbacks, GAP events and callouts), so no locks, except
// gatt_server_opened.
static const bluty_config_t *config;
static const char *gate_ids[BLUTY_MAX_GATES];
static bluty_controller_t controller;
static uint8_t own_addr_type;
static uint16_t result_handle;

// The connection (one at a time).
static uint16_t conn_handle = BLE_HS_CONN_HANDLE_NONE;
static bool subscribed;
// The first answer arms the drop; later ones must not push it back, or a peer writing anything every
// second would keep the only connection forever.
static bool answered;
static bluty_nonce_t nonce;
static uint8_t command[COMMAND_MAX_SIZE];
static uint8_t result[BLUTY_RESULT_SIZE];
static struct ble_npl_callout drop_timer;
static struct ble_npl_callout answer_timer;

// The accepted command that waits for its actuator, one at a time. The link to the actuators sets the outcome from
// its own task, hence the lock; `id` tells it apart from the command of a phone that already left.
static bluty_exchange_t exchange;
static struct ble_npl_event opened_event;
static portMUX_TYPE waiting_lock = portMUX_INITIALIZER_UNLOCKED;
static struct {
    uint32_t id; // 0: none
    bool ready;
    bluty_outcome_t outcome;
} waiting;

static void advertise(void);

static int64_t now_ms(void)
{
    return esp_timer_get_time() / 1000; // monotonic, from boot
}

static void drop_in(uint32_t ms)
{
    ble_npl_callout_reset(&drop_timer, ble_npl_time_ms_to_ticks32(ms));
}

static void drop(struct ble_npl_event *event)
{
    if (conn_handle != BLE_HS_CONN_HANDLE_NONE) {
        ble_gap_terminate(conn_handle, BLE_ERR_REM_USER_CONN_TERM);
    }
}

// Runs after the Command write's response went out, or when the actuator answered: notifies the Result, then drops the
// link.
static void answer(struct ble_npl_event *event)
{
    if (conn_handle == BLE_HS_CONN_HANDLE_NONE) {
        return;
    }
    if (subscribed) {
        struct os_mbuf *om = ble_hs_mbuf_from_flat(result, sizeof(result));
        int rc = om == NULL ? BLE_HS_ENOMEM : ble_gatts_notify_custom(conn_handle, result_handle, om);
        if (rc != 0) {
            ESP_LOGW(TAG, "Result not sent (%d)", rc);
        }
    } else {
        ESP_LOGW(TAG, "Result not sent: the phone didn't subscribe to it");
    }
    ESP_LOGI(TAG, "Host task stack left: %u bytes", (unsigned)uxTaskGetStackHighWaterMark(NULL));
    if (!answered) {
        answered = true;
        drop_in(ANSWERED_DROP_MS);
    }
}

static void set_waiting(uint32_t id)
{
    taskENTER_CRITICAL(&waiting_lock);
    waiting.id = id;
    waiting.ready = false;
    taskEXIT_CRITICAL(&waiting_lock);
}

void gatt_server_opened(uint32_t exchange_id, bluty_outcome_t outcome)
{
    taskENTER_CRITICAL(&waiting_lock);
    bool current = exchange_id != 0 && waiting.id == exchange_id;
    if (current) {
        waiting.ready = true;
        waiting.outcome = outcome;
    }
    taskEXIT_CRITICAL(&waiting_lock);
    if (current) {
        ble_npl_eventq_put(nimble_port_get_dflt_eventq(), &opened_event);
    }
}

// The actuator answered, or couldn't be asked: only now does the phone get its Result.
static void on_opened(struct ble_npl_event *event)
{
    taskENTER_CRITICAL(&waiting_lock);
    bool ready = waiting.id != 0 && waiting.ready;
    bluty_outcome_t outcome = waiting.outcome;
    if (ready) {
        waiting.id = 0;
        waiting.ready = false;
    }
    taskEXIT_CRITICAL(&waiting_lock);
    if (!ready) {
        return; // the phone left meanwhile
    }
    bluty_status_t status = outcome == BLUTY_OUTCOME_GRANTED             ? BLUTY_STATUS_OK
                            : outcome == BLUTY_OUTCOME_ACTUATOR_REJECTED ? BLUTY_STATUS_ACTUATOR_REJECTED
                                                                         : BLUTY_STATUS_ACTUATOR_UNREACHABLE;
    if (!bluty_answer(&controller, &exchange, status, result)) {
        ESP_LOGE(TAG, "Crypto failed: no Result to send, dropping the link");
        drop_in(0);
        return;
    }
    answer(NULL);
}

static int nonce_access(uint16_t conn, uint16_t attr, struct ble_gatt_access_ctxt *ctxt, void *arg)
{
    if (ctxt->op != BLE_GATT_ACCESS_OP_READ_CHR) {
        return BLE_ATT_ERR_UNLIKELY;
    }
    uint8_t random[BLUTY_NONCE_SIZE];
    uint8_t value[BLUTY_NONCE_SIZE];
    if (ctxt->offset == 0) {
        esp_fill_random(random, sizeof(random));
    }
    // The whole value: NimBLE sends it from the requested offset.
    bluty_nonce_read(&nonce, ctxt->offset, random, now_ms(), value);
    return os_mbuf_append(ctxt->om, value, sizeof(value)) == 0 ? 0 : BLE_ATT_ERR_INSUFFICIENT_RES;
}

static int command_access(uint16_t conn, uint16_t attr, struct ble_gatt_access_ctxt *ctxt, void *arg)
{
    if (ctxt->op != BLE_GATT_ACCESS_OP_WRITE_CHR) {
        return BLE_ATT_ERR_UNLIKELY;
    }
    if (waiting.id != 0) {
        // The app sends one command per connection. Its Result is still to come.
        ESP_LOGW(TAG, "Command ignored: the previous one still waits for its actuator");
        return 0;
    }
    // NimBLE reassembles a long write and rejects one over 512 bytes before calling this.
    uint16_t length;
    if (ble_hs_mbuf_to_flat(ctxt->om, command, sizeof(command), &length) != 0) {
        return BLE_ATT_ERR_INVALID_ATTR_VALUE_LEN;
    }

    bluty_command_t fields;
    if (!bluty_handle_command(&controller, &nonce, command, length, now_ms(), &fields, &exchange, result)) {
        ESP_LOGE(TAG, "Crypto failed: no Result to send, dropping the link");
        drop_in(0);
        return 0;
    }
    if (result[0] == BLUTY_STATUS_OK) {
        ESP_LOGI(TAG, "Open gate %s (%s, event %s)", fields.gate_id,
                 fields.direction == BLUTY_DIRECTION_ENTRY ? "entry" : "exit", fields.event_id);
        static uint32_t last_id;
        last_id = last_id == UINT32_MAX ? 1 : last_id + 1;
        set_waiting(last_id);
        if (!answered) {
            drop_in(OPENING_DROP_MS);
        }
        // `ok` means one of its gates, so the index is always found. The actuator is called off this task, and
        // gatt_server_opened brings the outcome.
        for (size_t i = 0; i < config->gate_count; i++) {
            if (strcmp(fields.gate_id, config->gate_ids[i]) == 0) {
                actuator_link_open_ble(i, &fields, last_id);
                return 0;
            }
        }
    }
    ESP_LOGW(TAG, "Command rejected, status 0x%02x", result[0]);
    // Every verdict comes on Result, never as a write error (ADR-0011): the write always succeeds.
    ble_npl_callout_reset(&answer_timer, 0);
    return 0;
}

static int result_access(uint16_t conn, uint16_t attr, struct ble_gatt_access_ctxt *ctxt, void *arg)
{
    return BLE_ATT_ERR_READ_NOT_PERMITTED; // notify only
}

static const struct ble_gatt_svc_def SERVICES[] = {
    {
        .type = BLE_GATT_SVC_TYPE_PRIMARY,
        .uuid = &SERVICE_UUID.u,
        .characteristics =
            (struct ble_gatt_chr_def[]){
                {.uuid = &NONCE_UUID.u, .access_cb = nonce_access, .flags = BLE_GATT_CHR_F_READ},
                {.uuid = &COMMAND_UUID.u, .access_cb = command_access, .flags = BLE_GATT_CHR_F_WRITE},
                {.uuid = &RESULT_UUID.u,
                 .access_cb = result_access,
                 .flags = BLE_GATT_CHR_F_NOTIFY,
                 .val_handle = &result_handle},
                {0},
            },
    },
    {0},
};

static int gap_event(struct ble_gap_event *event, void *arg)
{
    switch (event->type) {
    case BLE_GAP_EVENT_CONNECT:
        if (event->connect.status != 0) {
            advertise();
            break;
        }
        // Advertising stopped by itself: one phone at a time.
        conn_handle = event->connect.conn_handle;
        subscribed = false;
        answered = false;
        set_waiting(0);
        bluty_nonce_clear(&nonce);
        drop_in(BLUTY_IDLE_TIMEOUT_MS);
        ESP_LOGI(TAG, "Phone connected");
        break;
    case BLE_GAP_EVENT_DISCONNECT:
        ESP_LOGI(TAG, "Phone disconnected (reason 0x%x)", event->disconnect.reason);
        conn_handle = BLE_HS_CONN_HANDLE_NONE;
        subscribed = false;
        set_waiting(0);
        bluty_nonce_clear(&nonce);
        ble_npl_callout_stop(&drop_timer);
        ble_npl_callout_stop(&answer_timer);
        advertise();
        break;
    case BLE_GAP_EVENT_SUBSCRIBE:
        if (event->subscribe.attr_handle == result_handle) {
            subscribed = event->subscribe.cur_notify;
        }
        break;
    case BLE_GAP_EVENT_ADV_COMPLETE:
        advertise();
        break;
    case BLE_GAP_EVENT_MTU:
        ESP_LOGI(TAG, "MTU %u", event->mtu.value);
        break;
    default:
        break;
    }
    return 0;
}

// Advertising data: flags and the service UUID; scan response: the complete bleName (ADR-0011).
static void advertise(void)
{
    struct ble_hs_adv_fields fields = {0};
    fields.flags = BLE_HS_ADV_F_DISC_GEN | BLE_HS_ADV_F_BREDR_UNSUP;
    fields.uuids128 = &SERVICE_UUID;
    fields.num_uuids128 = 1;
    fields.uuids128_is_complete = 1;

    struct ble_hs_adv_fields response = {0};
    response.name = (const uint8_t *)config->ble_name;
    response.name_len = strlen(config->ble_name);
    response.name_is_complete = 1;

    struct ble_gap_adv_params params = {0};
    params.conn_mode = BLE_GAP_CONN_MODE_UND;
    params.disc_mode = BLE_GAP_DISC_MODE_GEN;

    int rc = ble_gap_adv_set_fields(&fields);
    if (rc == 0) {
        rc = ble_gap_adv_rsp_set_fields(&response);
    }
    if (rc == 0) {
        rc = ble_gap_adv_start(own_addr_type, NULL, BLE_HS_FOREVER, &params, gap_event, NULL);
    }
    if (rc != 0) {
        ESP_LOGE(TAG, "Can't advertise (%d)", rc);
        return;
    }
    ESP_LOGI(TAG, "Advertising as %s", config->ble_name);
}

static void on_sync(void)
{
    if (ble_hs_util_ensure_addr(0) != 0 || ble_hs_id_infer_auto(0, &own_addr_type) != 0) {
        ESP_LOGE(TAG, "No BLE address: not advertising");
        return;
    }
    advertise();
}

static void on_reset(int reason)
{
    ESP_LOGW(TAG, "NimBLE host reset (%d)", reason);
}

static void host_task(void *param)
{
    nimble_port_run();
    nimble_port_freertos_deinit();
}

esp_err_t gatt_server_start(const bluty_config_t *server_config)
{
    config = server_config;
    for (size_t i = 0; i < config->gate_count; i++) {
        gate_ids[i] = config->gate_ids[i];
    }
    controller = (bluty_controller_t){.key = config->key, .gate_ids = gate_ids, .gate_count = config->gate_count};
    bluty_nonce_clear(&nonce);

    esp_err_t initialized = nimble_port_init();
    if (initialized != ESP_OK) {
        return initialized;
    }
    ble_hs_cfg.sync_cb = on_sync;
    ble_hs_cfg.reset_cb = on_reset;
    ble_svc_gap_init();
    ble_svc_gatt_init();
    if (ble_gatts_count_cfg(SERVICES) != 0 || ble_gatts_add_svcs(SERVICES) != 0 ||
        ble_svc_gap_device_name_set(config->ble_name) != 0) {
        return ESP_FAIL;
    }
    ble_npl_callout_init(&drop_timer, nimble_port_get_dflt_eventq(), drop, NULL);
    ble_npl_callout_init(&answer_timer, nimble_port_get_dflt_eventq(), answer, NULL);
    ble_npl_event_init(&opened_event, on_opened, NULL);
    nimble_port_freertos_init(host_task);
    return ESP_OK;
}
