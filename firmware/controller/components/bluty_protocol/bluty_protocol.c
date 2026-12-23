#include "bluty_protocol.h"

#include <ctype.h>
#include <string.h>

#include "cJSON.h"
#include "psa/crypto.h"

// 1 version byte, the smallest JSON body ({}), the MAC.
#define MIN_COMMAND_LENGTH (1 + 2 + BLUTY_MAC_SIZE)
// 2^53: occurredAt (about 1.8e12) must be an integer a double holds exactly.
#define MAX_EXACT_INTEGER 9007199254740992.0

typedef enum {
    MAC_MATCH,
    MAC_MISMATCH,
    MAC_FAILED,
} mac_check_t;

void bluty_nonce_clear(bluty_nonce_t *nonce)
{
    memset(nonce, 0, sizeof(*nonce));
}

void bluty_nonce_issue(bluty_nonce_t *nonce, const uint8_t random[BLUTY_NONCE_SIZE], int64_t now_ms)
{
    memcpy(nonce->value, random, BLUTY_NONCE_SIZE);
    nonce->issued_at_ms = now_ms;
    nonce->present = true;
}

void bluty_nonce_read(bluty_nonce_t *nonce, uint16_t offset, const uint8_t *random, int64_t now_ms,
                      uint8_t out[BLUTY_NONCE_SIZE])
{
    if (offset == 0) {
        bluty_nonce_issue(nonce, random, now_ms);
    }
    if (nonce->present) {
        memcpy(out, nonce->value, BLUTY_NONCE_SIZE);
    } else {
        memset(out, 0, BLUTY_NONCE_SIZE);
    }
}

static bool import_key(const uint8_t *key, psa_key_usage_t usage, psa_key_id_t *id)
{
    if (psa_crypto_init() != PSA_SUCCESS) {
        return false;
    }
    psa_key_attributes_t attributes = PSA_KEY_ATTRIBUTES_INIT;
    psa_set_key_type(&attributes, PSA_KEY_TYPE_HMAC);
    psa_set_key_algorithm(&attributes, PSA_ALG_HMAC(PSA_ALG_SHA_256));
    psa_set_key_usage_flags(&attributes, usage);
    return psa_import_key(&attributes, key, BLUTY_KEY_SIZE, id) == PSA_SUCCESS;
}

// HMAC(key, nonce ‖ version ‖ body) against the command's MAC, in constant time (psa_mac_verify).
static mac_check_t verify_command(const uint8_t *key, const uint8_t nonce[BLUTY_NONCE_SIZE], const uint8_t *command,
                                  size_t length)
{
    psa_key_id_t id;
    if (!import_key(key, PSA_KEY_USAGE_VERIFY_MESSAGE, &id)) {
        return MAC_FAILED;
    }
    psa_mac_operation_t operation = PSA_MAC_OPERATION_INIT;
    size_t signed_length = length - BLUTY_MAC_SIZE;
    psa_status_t status = psa_mac_verify_setup(&operation, id, PSA_ALG_HMAC(PSA_ALG_SHA_256));
    if (status == PSA_SUCCESS) {
        status = psa_mac_update(&operation, nonce, BLUTY_NONCE_SIZE);
    }
    if (status == PSA_SUCCESS) {
        status = psa_mac_update(&operation, command, signed_length);
    }
    if (status == PSA_SUCCESS) {
        status = psa_mac_verify_finish(&operation, command + signed_length, BLUTY_MAC_SIZE);
    } else {
        psa_mac_abort(&operation);
    }
    psa_destroy_key(id);
    if (status == PSA_SUCCESS) {
        return MAC_MATCH;
    }
    return status == PSA_ERROR_INVALID_SIGNATURE ? MAC_MISMATCH : MAC_FAILED;
}

// status, then HMAC(key, nonce ‖ 0x00 ‖ status ‖ commandMac)[:16].
static bool sign_result(const uint8_t *key, const uint8_t nonce[BLUTY_NONCE_SIZE], bluty_status_t status,
                        const uint8_t command_mac[BLUTY_MAC_SIZE], uint8_t result[BLUTY_RESULT_SIZE])
{
    uint8_t message[BLUTY_NONCE_SIZE + 2 + BLUTY_MAC_SIZE];
    uint8_t mac[BLUTY_MAC_SIZE];
    size_t mac_length;
    memcpy(message, nonce, BLUTY_NONCE_SIZE);
    message[BLUTY_NONCE_SIZE] = 0x00;
    message[BLUTY_NONCE_SIZE + 1] = status;
    memcpy(message + BLUTY_NONCE_SIZE + 2, command_mac, BLUTY_MAC_SIZE);

    psa_key_id_t id;
    if (!import_key(key, PSA_KEY_USAGE_SIGN_MESSAGE, &id)) {
        return false;
    }
    psa_status_t computed =
        psa_mac_compute(id, PSA_ALG_HMAC(PSA_ALG_SHA_256), message, sizeof(message), mac, sizeof(mac), &mac_length);
    psa_destroy_key(id);
    if (computed != PSA_SUCCESS) {
        return false;
    }
    result[0] = status;
    memcpy(result + 1, mac, BLUTY_RESULT_SIZE - 1);
    return true;
}

static bool copy_string(const cJSON *body, const char *name, char out[BLUTY_FIELD_SIZE])
{
    const cJSON *item = cJSON_GetObjectItemCaseSensitive(body, name);
    if (!cJSON_IsString(item) || strlen(item->valuestring) >= BLUTY_FIELD_SIZE) {
        return false;
    }
    strcpy(out, item->valuestring);
    return true;
}

// The body as received: one JSON object with every field, nothing after it but whitespace.
static bool parse_body(const char *text, size_t length, bluty_command_t *fields)
{
    const char *end = NULL;
    cJSON *body = cJSON_ParseWithLengthOpts(text, length, &end, false);
    if (body == NULL) {
        return false;
    }
    while (end < text + length && isspace((unsigned char)*end)) {
        end++;
    }
    bool valid = end == text + length && cJSON_IsObject(body);

    const cJSON *direction = cJSON_GetObjectItemCaseSensitive(body, "direction");
    const cJSON *occurred_at = cJSON_GetObjectItemCaseSensitive(body, "occurredAt");
    valid = valid && copy_string(body, "gateId", fields->gate_id) &&
            copy_string(body, "membershipId", fields->membership_id) &&
            copy_string(body, "deviceIdentifier", fields->device_identifier) &&
            copy_string(body, "eventId", fields->event_id) && cJSON_IsString(direction) && cJSON_IsNumber(occurred_at);
    if (valid) {
        if (strcmp(direction->valuestring, "entry") == 0) {
            fields->direction = BLUTY_DIRECTION_ENTRY;
        } else if (strcmp(direction->valuestring, "exit") == 0) {
            fields->direction = BLUTY_DIRECTION_EXIT;
        } else {
            valid = false;
        }
        double value = occurred_at->valuedouble;
        valid = valid && value >= 0 && value <= MAX_EXACT_INTEGER && value == (double)(int64_t)value;
        if (valid) {
            fields->occurred_at_ms = (int64_t)value;
        }
    }
    cJSON_Delete(body);
    return valid;
}

static bool drives_gate(const bluty_controller_t *controller, const char *gate_id)
{
    for (size_t i = 0; i < controller->gate_count; i++) {
        if (strcmp(controller->gate_ids[i], gate_id) == 0) {
            return true;
        }
    }
    return false;
}

static bool check(const bluty_controller_t *controller, const bluty_nonce_t *nonce, const uint8_t *command,
                  size_t length, int64_t now_ms, bluty_command_t *fields, bluty_status_t *status)
{
    // 1. Length and version.
    if (length < MIN_COMMAND_LENGTH || command[0] != BLUTY_PROTOCOL_VERSION) {
        *status = BLUTY_STATUS_BAD_REQUEST;
        return true;
    }
    // 2. A nonce for this connection, unused and less than 10 s old (a used one was cleared).
    if (!nonce->present || now_ms - nonce->issued_at_ms >= BLUTY_NONCE_LIFETIME_MS) {
        *status = BLUTY_STATUS_NONCE_EXPIRED;
        return true;
    }
    // 3. The HMAC, before anything reads the body.
    mac_check_t mac = verify_command(controller->key, nonce->value, command, length);
    if (mac == MAC_FAILED) {
        return false;
    }
    if (mac == MAC_MISMATCH) {
        *status = BLUTY_STATUS_BAD_HMAC;
        return true;
    }
    // 4. The body, and its gate.
    if (!parse_body((const char *)command + 1, length - 1 - BLUTY_MAC_SIZE, fields)) {
        *status = BLUTY_STATUS_BAD_REQUEST;
    } else if (!drives_gate(controller, fields->gate_id)) {
        *status = BLUTY_STATUS_UNKNOWN_GATE;
    } else {
        *status = BLUTY_STATUS_OK;
    }
    return true;
}

bool bluty_handle_command(const bluty_controller_t *controller, bluty_nonce_t *nonce, const uint8_t *command,
                          size_t length, int64_t now_ms, bluty_command_t *fields, bluty_exchange_t *exchange,
                          uint8_t result[BLUTY_RESULT_SIZE])
{
    static const uint8_t zeros[BLUTY_MAC_SIZE] = {0};
    bluty_command_t parsed;
    bluty_status_t status;

    bool checked = check(controller, nonce, command, length, now_ms, &parsed, &status);
    // Signed with this connection's nonce, or a zero one when none was read; then the nonce is forgotten.
    const uint8_t *signing_nonce = nonce->present ? nonce->value : zeros;
    const uint8_t *command_mac = length >= BLUTY_MAC_SIZE ? command + length - BLUTY_MAC_SIZE : zeros;
    bool signed_ok = checked && sign_result(controller->key, signing_nonce, status, command_mac, result);
    if (signed_ok && status == BLUTY_STATUS_OK) {
        if (fields != NULL) {
            *fields = parsed;
        }
        if (exchange != NULL) {
            memcpy(exchange->nonce, signing_nonce, BLUTY_NONCE_SIZE);
            memcpy(exchange->command_mac, command_mac, BLUTY_MAC_SIZE);
        }
    }
    bluty_nonce_clear(nonce);
    return signed_ok;
}

bool bluty_answer(const bluty_controller_t *controller, const bluty_exchange_t *exchange, bluty_status_t status,
                  uint8_t result[BLUTY_RESULT_SIZE])
{
    return sign_result(controller->key, exchange->nonce, status, exchange->command_mac, result);
}
