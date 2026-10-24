// The ESP-01 actuator (ADR-0006, ADR-0014): joins its device network with a static IP and serves
// GET /nonce and POST /open on port 80 to its controllers; an accepted open pulses the relay on GPIO0.
#include <stdio.h>
#include <string.h>

#include "actuator_api.h"
#include "actuator_config.h"
#include "driver/gpio.h"
#include "esp_event.h"
#include "esp_http_server.h"
#include "esp_log.h"
#include "esp_timer.h"
#include "esp_wifi.h"
#include "lwip/sockets.h"
#include "nvs_flash.h"
#include "ports.h"
#include "tcpip_adapter.h"

#define RELAY_GPIO GPIO_NUM_0
// A body is about 120 bytes; anything longer isn't one.
#define MAX_BODY_SIZE 256

static const char *TAG = "bluty";

static actuator_config_t config;
// Only touched by the HTTP server's task, which handles one request at a time.
static actuator_api_t api;
static esp_timer_handle_t relay_timer;

static void set_relay(bool closed)
{
    gpio_set_level(RELAY_GPIO, closed != config.relay_active_low);
}

static void release_relay(void *argument)
{
    set_relay(false);
}

// The relay rests open from the start: GPIO0 is also a boot strapping pin (ADR-0014).
static void start_relay(void)
{
    set_relay(false);
    gpio_config_t output = {.pin_bit_mask = BIT(RELAY_GPIO), .mode = GPIO_MODE_OUTPUT};
    ESP_ERROR_CHECK(gpio_config(&output));
    set_relay(false);
    esp_timer_create_args_t timer = {.callback = release_relay, .name = "relay"};
    ESP_ERROR_CHECK(esp_timer_create(&timer, &relay_timer));
}

// Arms the release first: a relay closed without its timer would hold the gate until a reboot.
static bool pulse_relay(void)
{
    esp_timer_stop(relay_timer);
    esp_err_t armed = esp_timer_start_once(relay_timer, (uint64_t)config.pulse_ms * 1000);
    if (armed != ESP_OK) {
        ESP_LOGE(TAG, "Relay timer failed (%s); not opening", esp_err_to_name(armed));
        return false;
    }
    set_relay(true);
    return true;
}

static int64_t now_ms(void)
{
    return esp_timer_get_time() / 1000;
}

// The request's IPv4 source address as a number; 0 (never a controller) if it can't be read.
static uint32_t source_ip(httpd_req_t *req)
{
    struct sockaddr_in peer;
    socklen_t length = sizeof(peer);
    if (getpeername(httpd_req_to_sockfd(req), (struct sockaddr *)&peer, &length) != 0 || peer.sin_family != AF_INET) {
        return 0;
    }
    return ntohl(peer.sin_addr.s_addr);
}

static const char *status_line(actuator_status_t status)
{
    switch (status) {
    case ACTUATOR_NONCE_ISSUED:
        return "200 OK";
    case ACTUATOR_OPENED:
        return "204 No Content";
    case ACTUATOR_BAD_REQUEST:
        return "400 Bad Request";
    case ACTUATOR_BAD_MAC:
        return "401 Unauthorized";
    case ACTUATOR_FORBIDDEN:
        return "403 Forbidden";
    case ACTUATOR_NO_NONCE:
        return "409 Conflict";
    case ACTUATOR_BUSY:
        return "423 Locked";
    default:
        return "500 Internal Server Error";
    }
}

static void log_request(const char *what, uint32_t ip, actuator_status_t status)
{
    ESP_LOGI(TAG, "%s from %u.%u.%u.%u: %d", what, (unsigned)(ip >> 24), (unsigned)(ip >> 16 & 0xff),
             (unsigned)(ip >> 8 & 0xff), (unsigned)(ip & 0xff), status);
}

static esp_err_t answer(httpd_req_t *req, actuator_status_t status, const char *text)
{
    httpd_resp_set_status(req, status_line(status));
    httpd_resp_set_type(req, "text/plain");
    return httpd_resp_send(req, text, text == NULL ? 0 : strlen(text));
}

static esp_err_t handle_nonce(httpd_req_t *req)
{
    uint32_t ip = source_ip(req);
    char nonce[ACTUATOR_NONCE_TEXT_SIZE];
    actuator_status_t status = actuator_api_nonce(&api, ip, now_ms(), nonce);
    if (status != ACTUATOR_NONCE_ISSUED) {
        log_request("GET /nonce", ip, status);
    }
    return answer(req, status, status == ACTUATOR_NONCE_ISSUED ? nonce : NULL);
}

// The whole body, NUL-terminated; false if it's too long or can't be read. A timeout gives up at once:
// retrying would let a client that never sends its body hold the server's only task, and every open with it.
static bool read_body(httpd_req_t *req, char body[MAX_BODY_SIZE + 1])
{
    if (req->content_len > MAX_BODY_SIZE) {
        return false;
    }
    size_t received = 0;
    while (received < req->content_len) {
        int read = httpd_req_recv(req, body + received, req->content_len - received);
        if (read <= 0) {
            return false;
        }
        received += read;
    }
    body[received] = '\0';
    return true;
}

static esp_err_t handle_open(httpd_req_t *req)
{
    uint32_t ip = source_ip(req);
    actuator_status_t status;
    if (!actuator_api_is_controller(&api, ip)) {
        // Refused before reading its body; what it still sends is discarded within the connection's lifetime.
        status = ACTUATOR_FORBIDDEN;
    } else {
        char body[MAX_BODY_SIZE + 1];
        bool readable = read_body(req, body);
        status = actuator_api_open(&api, ip, readable ? body : NULL, now_ms());
        if (status == ACTUATOR_OPENED && !pulse_relay()) {
            status = ACTUATOR_FAILED;
        }
    }
    log_request("POST /open", ip, status);
    return answer(req, status, NULL);
}

// Each connection lives at most as long as a nonce (ADR-0014). Past that its reads fail and the server drops it, so no
// client, however slowly it sends its headers or body (which the server reads to the end even after answering),
// holds the server's only task for longer.
#define MAX_SESSIONS 7
#define SESSION_LIFETIME_MS ACTUATOR_NONCE_TTL_MS

static struct {
    int fd;
    int64_t deadline_ms;
} sessions[MAX_SESSIONS];

// ESP8266_RTOS_SDK v3.4's own socket read (esp_httpd_priv.h), which maps the socket's errors to HTTPD_SOCK_ERR_*.
int httpd_default_recv(httpd_handle_t hd, int sockfd, char *buf, size_t buf_len, int flags);

static int bounded_recv(httpd_handle_t hd, int sockfd, char *buf, size_t buf_len, int flags)
{
    for (int i = 0; i < MAX_SESSIONS; i++) {
        if (sessions[i].fd == sockfd) {
            return now_ms() < sessions[i].deadline_ms ? httpd_default_recv(hd, sockfd, buf, buf_len, flags)
                                                      : HTTPD_SOCK_ERR_FAIL;
        }
    }
    return HTTPD_SOCK_ERR_FAIL;
}

static esp_err_t on_session_open(httpd_handle_t hd, int sockfd)
{
    for (int i = 0; i < MAX_SESSIONS; i++) {
        if (sessions[i].fd == -1) {
            sessions[i].fd = sockfd;
            sessions[i].deadline_ms = now_ms() + SESSION_LIFETIME_MS;
            return httpd_sess_set_recv_override(hd, sockfd, bounded_recv);
        }
    }
    return ESP_FAIL;
}

static void on_session_close(httpd_handle_t hd, int sockfd)
{
    for (int i = 0; i < MAX_SESSIONS; i++) {
        if (sessions[i].fd == sockfd) {
            sessions[i].fd = -1;
        }
    }
}

static void start_server(void)
{
    for (int i = 0; i < MAX_SESSIONS; i++) {
        sessions[i].fd = -1;
    }
    httpd_config_t server = HTTPD_DEFAULT_CONFIG();
    server.max_open_sockets = MAX_SESSIONS;
    server.open_fn = on_session_open;
    server.close_fn = on_session_close;
    // When every connection is taken, a new one replaces the oldest instead of being refused.
    server.lru_purge_enable = true;
    // The controller waits 2 s per request (ADR-0014): no single read waits longer.
    server.recv_wait_timeout = 2;
    server.send_wait_timeout = 2;
    httpd_handle_t handle = NULL;
    ESP_ERROR_CHECK(httpd_start(&handle, &server));
    httpd_uri_t nonce = {.uri = "/nonce", .method = HTTP_GET, .handler = handle_nonce};
    httpd_uri_t open = {.uri = "/open", .method = HTTP_POST, .handler = handle_open};
    ESP_ERROR_CHECK(httpd_register_uri_handler(handle, &nonce));
    ESP_ERROR_CHECK(httpd_register_uri_handler(handle, &open));
}

#define DISCONNECT_LOG_INTERVAL_MS 60000

static void on_wifi_event(void *argument, esp_event_base_t base, int32_t id, void *data)
{
    // The last disconnection logged, so a failure that repeats (a wrong password) is logged once a minute, not
    // on every retry.
    static uint8_t logged_reason;
    static int64_t logged_at_ms;

    if (id == WIFI_EVENT_STA_START) {
        esp_wifi_connect();
    } else if (id == WIFI_EVENT_STA_CONNECTED) {
        ESP_LOGI(TAG, "Joined %s", config.wifi_ssid);
        logged_reason = 0;
    } else if (id == WIFI_EVENT_STA_DISCONNECTED) {
        const wifi_event_sta_disconnected_t *event = data;
        if (event->reason != logged_reason || now_ms() - logged_at_ms >= DISCONNECT_LOG_INTERVAL_MS) {
            ESP_LOGW(TAG, "Not connected to %s (reason %u); retrying", config.wifi_ssid, (unsigned)event->reason);
            logged_reason = event->reason;
            logged_at_ms = now_ms();
        }
        // The network comes back sooner or later: keep trying.
        esp_wifi_connect();
    }
}

static void start_wifi(void)
{
    tcpip_adapter_init();
    ESP_ERROR_CHECK(esp_event_loop_create_default());
    wifi_init_config_t init = WIFI_INIT_CONFIG_DEFAULT();
    ESP_ERROR_CHECK(esp_wifi_init(&init));
    ESP_ERROR_CHECK(esp_event_handler_register(WIFI_EVENT, ESP_EVENT_ANY_ID, on_wifi_event, NULL));

    // The static IP ADR-0006 asks for; the controllers reach this actuator by it.
    tcpip_adapter_dhcpc_stop(TCPIP_ADAPTER_IF_STA);
    tcpip_adapter_ip_info_t address = {
        .ip.addr = htonl(config.ip),
        .netmask.addr = htonl(config.netmask),
        .gw.addr = htonl(config.gateway),
    };
    ESP_ERROR_CHECK(tcpip_adapter_set_ip_info(TCPIP_ADAPTER_IF_STA, &address));

    wifi_config_t station = {0};
    memcpy(station.sta.ssid, config.wifi_ssid, strlen(config.wifi_ssid));
    memcpy(station.sta.password, config.wifi_pass, strlen(config.wifi_pass));
    ESP_ERROR_CHECK(esp_wifi_set_mode(WIFI_MODE_STA));
    ESP_ERROR_CHECK(esp_wifi_set_config(ESP_IF_WIFI_STA, &station));
    ESP_ERROR_CHECK(esp_wifi_start());
}

void app_main(void)
{
    ESP_LOGI(TAG, "Bluty actuator starting");

    // Never erased here: that would wipe the provisioning.
    esp_err_t initialized = nvs_flash_init();
    if (initialized != ESP_OK) {
        ESP_LOGE(TAG, "Unprovisioned: can't read the nvs partition (%s); relay untouched",
                 esp_err_to_name(initialized));
        return;
    }
    const char *problem;
    if (actuator_config_load(&config, &problem) != ESP_OK) {
        ESP_LOGE(TAG, "Unprovisioned: %s; relay untouched", problem);
        return;
    }

    start_relay();
    actuator_api_init(&api, &esp8266_ports, config.pulse_ms);
    for (size_t i = 0; i < config.controller_count; i++) {
        actuator_api_add_controller(&api, config.controllers[i].ip, config.controllers[i].key);
    }
    start_wifi();
    start_server();
    ESP_LOGI(TAG, "Actuator %s: %u controller(s), %u ms pulse", config.actuator_id, (unsigned)config.controller_count,
             (unsigned)config.pulse_ms);
}
