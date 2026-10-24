#include "actuator_api.h"

#include <string.h>

#include "cJSON.h"

static const char HEX_DIGITS[] = "0123456789abcdef";

void actuator_api_init(actuator_api_t *api, const actuator_ports_t *ports, uint32_t pulse_ms)
{
    memset(api, 0, sizeof(*api));
    api->ports = *ports;
    api->pulse_ms = pulse_ms;
}

bool actuator_api_add_controller(actuator_api_t *api, uint32_t ip, const uint8_t key[ACTUATOR_KEY_SIZE])
{
    if (api->controller_count == ACTUATOR_MAX_CONTROLLERS) {
        return false;
    }
    actuator_controller_t *controller = &api->controllers[api->controller_count++];
    memset(controller, 0, sizeof(*controller));
    controller->ip = ip;
    memcpy(controller->key, key, ACTUATOR_KEY_SIZE);
    return true;
}

static actuator_controller_t *find_controller(actuator_api_t *api, uint32_t ip)
{
    for (size_t i = 0; i < api->controller_count; i++) {
        if (api->controllers[i].ip == ip) {
            return &api->controllers[i];
        }
    }
    return NULL;
}

bool actuator_api_is_controller(const actuator_api_t *api, uint32_t ip)
{
    for (size_t i = 0; i < api->controller_count; i++) {
        if (api->controllers[i].ip == ip) {
            return true;
        }
    }
    return false;
}

actuator_status_t actuator_api_nonce(actuator_api_t *api, uint32_t source_ip, int64_t now_ms,
                                     char out[ACTUATOR_NONCE_TEXT_SIZE])
{
    actuator_controller_t *controller = find_controller(api, source_ip);
    if (controller == NULL) {
        return ACTUATOR_FORBIDDEN;
    }
    api->ports.random(controller->nonce, ACTUATOR_NONCE_SIZE);
    controller->has_nonce = true;
    controller->nonce_at_ms = now_ms;
    for (size_t i = 0; i < ACTUATOR_NONCE_SIZE; i++) {
        out[2 * i] = HEX_DIGITS[controller->nonce[i] >> 4];
        out[2 * i + 1] = HEX_DIGITS[controller->nonce[i] & 0x0f];
    }
    out[2 * ACTUATOR_NONCE_SIZE] = '\0';
    return ACTUATOR_NONCE_ISSUED;
}

static int hex_value(char c, bool upper_too)
{
    if (c >= '0' && c <= '9') {
        return c - '0';
    }
    if (c >= 'a' && c <= 'f') {
        return c - 'a' + 10;
    }
    if (upper_too && c >= 'A' && c <= 'F') {
        return c - 'A' + 10;
    }
    return -1;
}

// The client-made event id (ADR-0003): a UUID, in either case; the MAC covers its exact characters.
static bool is_uuid(const char *text)
{
    if (strlen(text) != ACTUATOR_EVENT_ID_LENGTH) {
        return false;
    }
    for (int i = 0; i < ACTUATOR_EVENT_ID_LENGTH; i++) {
        bool dash = i == 8 || i == 13 || i == 18 || i == 23;
        if (dash ? text[i] != '-' : hex_value(text[i], true) < 0) {
            return false;
        }
    }
    return true;
}

// 64 lowercase hex characters into the 32 MAC bytes.
static bool decode_mac(const char *text, uint8_t mac[ACTUATOR_MAC_SIZE])
{
    if (strlen(text) != ACTUATOR_MAC_SIZE * 2) {
        return false;
    }
    for (size_t i = 0; i < ACTUATOR_MAC_SIZE; i++) {
        int high = hex_value(text[2 * i], false);
        int low = hex_value(text[2 * i + 1], false);
        if (high < 0 || low < 0) {
            return false;
        }
        mac[i] = (uint8_t)(high << 4 | low);
    }
    return true;
}

// {"eventId": "<UUID>", "mac": "<64 lowercase hex>"}; other fields are ignored.
static bool parse_body(const char *body, char event_id[ACTUATOR_EVENT_ID_LENGTH + 1], uint8_t mac[ACTUATOR_MAC_SIZE])
{
    if (body == NULL) {
        return false;
    }
    // Nothing may follow the object: cJSON_Parse would ignore it.
    cJSON *root = cJSON_ParseWithOpts(body, NULL, true);
    if (root == NULL) {
        return false;
    }
    const cJSON *event = cJSON_GetObjectItemCaseSensitive(root, "eventId");
    const cJSON *mac_text = cJSON_GetObjectItemCaseSensitive(root, "mac");
    bool valid = cJSON_IsObject(root) && cJSON_IsString(event) && is_uuid(event->valuestring) &&
                 cJSON_IsString(mac_text) && decode_mac(mac_text->valuestring, mac);
    if (valid) {
        memcpy(event_id, event->valuestring, ACTUATOR_EVENT_ID_LENGTH + 1);
    }
    cJSON_Delete(root);
    return valid;
}

static bool equal_in_constant_time(const uint8_t *a, const uint8_t *b, size_t length)
{
    uint8_t difference = 0;
    for (size_t i = 0; i < length; i++) {
        difference |= a[i] ^ b[i];
    }
    return difference == 0;
}

actuator_status_t actuator_api_open(actuator_api_t *api, uint32_t source_ip, const char *body, int64_t now_ms)
{
    actuator_controller_t *controller = find_controller(api, source_ip);
    if (controller == NULL) {
        return ACTUATOR_FORBIDDEN;
    }

    // Single use: forgotten now, whatever the answer.
    bool had_nonce = controller->has_nonce;
    controller->has_nonce = false;

    char event_id[ACTUATOR_EVENT_ID_LENGTH + 1];
    uint8_t mac[ACTUATOR_MAC_SIZE];
    if (!parse_body(body, event_id, mac)) {
        return ACTUATOR_BAD_REQUEST;
    }

    int64_t age_ms = now_ms - controller->nonce_at_ms;
    if (!had_nonce || age_ms < 0 || age_ms >= ACTUATOR_NONCE_TTL_MS) {
        return ACTUATOR_NO_NONCE;
    }

    // HMAC(localKey, nonce ‖ eventId).
    uint8_t message[ACTUATOR_NONCE_SIZE + ACTUATOR_EVENT_ID_LENGTH];
    memcpy(message, controller->nonce, ACTUATOR_NONCE_SIZE);
    memcpy(message + ACTUATOR_NONCE_SIZE, event_id, ACTUATOR_EVENT_ID_LENGTH);
    uint8_t expected[ACTUATOR_MAC_SIZE];
    if (!api->ports.hmac_sha256(controller->key, message, sizeof(message), expected)) {
        return ACTUATOR_FAILED;
    }
    bool matches = equal_in_constant_time(expected, mac, ACTUATOR_MAC_SIZE);
    memset(expected, 0, sizeof(expected));
    if (!matches) {
        return ACTUATOR_BAD_MAC;
    }

    if (api->pulsed && now_ms < api->pulse_ends_ms) {
        return ACTUATOR_BUSY;
    }
    api->pulsed = true;
    api->pulse_ends_ms = now_ms + api->pulse_ms;
    return ACTUATOR_OPENED;
}
