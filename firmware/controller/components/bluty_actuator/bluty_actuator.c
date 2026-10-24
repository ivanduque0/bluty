#include "bluty_actuator.h"

#include <stdio.h>
#include <string.h>

#include "psa/crypto.h"

// The UUID's 36 ASCII characters, as the MAC covers them.
#define EVENT_ID_LENGTH 36
#define MAC_SIZE 32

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

// The client-made event id (ADR-0003), in either case, as the actuator accepts it.
static bool is_uuid(const char *text)
{
    if (strlen(text) != EVENT_ID_LENGTH) {
        return false;
    }
    for (int i = 0; i < EVENT_ID_LENGTH; i++) {
        bool dash = i == 8 || i == 13 || i == 18 || i == 23;
        if (dash ? text[i] != '-' : hex_value(text[i], true) < 0) {
            return false;
        }
    }
    return true;
}

static bool decode_nonce(const char *text, size_t length, uint8_t nonce[BLUTY_NONCE_SIZE])
{
    if (length != BLUTY_NONCE_SIZE * 2) {
        return false;
    }
    for (size_t i = 0; i < BLUTY_NONCE_SIZE; i++) {
        int high = hex_value(text[2 * i], false);
        int low = hex_value(text[2 * i + 1], false);
        if (high < 0 || low < 0) {
            return false;
        }
        nonce[i] = (uint8_t)(high << 4 | low);
    }
    return true;
}

static bool hmac_sha256(const uint8_t key[BLUTY_KEY_SIZE], const uint8_t *message, size_t length, uint8_t mac[MAC_SIZE])
{
    if (psa_crypto_init() != PSA_SUCCESS) {
        return false;
    }
    psa_key_attributes_t attributes = PSA_KEY_ATTRIBUTES_INIT;
    psa_set_key_type(&attributes, PSA_KEY_TYPE_HMAC);
    psa_set_key_algorithm(&attributes, PSA_ALG_HMAC(PSA_ALG_SHA_256));
    psa_set_key_usage_flags(&attributes, PSA_KEY_USAGE_SIGN_MESSAGE);
    psa_key_id_t id;
    if (psa_import_key(&attributes, key, BLUTY_KEY_SIZE, &id) != PSA_SUCCESS) {
        return false;
    }
    size_t mac_length = 0;
    psa_status_t computed =
        psa_mac_compute(id, PSA_ALG_HMAC(PSA_ALG_SHA_256), message, length, mac, MAC_SIZE, &mac_length);
    psa_destroy_key(id);
    return computed == PSA_SUCCESS && mac_length == MAC_SIZE;
}

bool bluty_actuator_body(const uint8_t key[BLUTY_KEY_SIZE], const char *nonce_text, size_t nonce_length,
                         const char *event_id, char out[BLUTY_ACTUATOR_BODY_SIZE])
{
    // HMAC(localKey, nonce ‖ eventId), over the nonce's 16 raw bytes and the event id's 36 characters.
    uint8_t message[BLUTY_NONCE_SIZE + EVENT_ID_LENGTH];
    if (!decode_nonce(nonce_text, nonce_length, message) || !is_uuid(event_id)) {
        return false;
    }
    memcpy(message + BLUTY_NONCE_SIZE, event_id, EVENT_ID_LENGTH);
    uint8_t mac[MAC_SIZE];
    if (!hmac_sha256(key, message, sizeof(message), mac)) {
        return false;
    }

    int length = snprintf(out, BLUTY_ACTUATOR_BODY_SIZE, "{\"eventId\":\"%s\",\"mac\":\"", event_id);
    for (size_t i = 0; i < MAC_SIZE; i++) {
        length += snprintf(out + length, BLUTY_ACTUATOR_BODY_SIZE - length, "%02x", mac[i]);
    }
    snprintf(out + length, BLUTY_ACTUATOR_BODY_SIZE - length, "\"}");
    memset(mac, 0, sizeof(mac));
    return true;
}
