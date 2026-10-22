#include "bluty_config.h"

#include <ctype.h>
#include <stdbool.h>
#include <stdio.h>
#include <string.h>

#include "nvs.h"

// Says which key is missing or invalid; boot is single-threaded, so one buffer is enough.
static char problem_text[64];

void bluty_ble_name(const char *controller_id, char out[BLUTY_BLE_NAME_SIZE])
{
    size_t length = strlen("BLUTY-");
    memcpy(out, "BLUTY-", length);
    for (const char *c = controller_id; *c != '\0' && length < BLUTY_BLE_NAME_SIZE - 1; c++) {
        if (*c != '-') {
            out[length++] = (char)toupper((unsigned char)*c);
        }
    }
    out[length] = '\0';
}

// The ids are stored as the backend makes them: lower-case UUIDs, compared byte for byte with the app's.
static bool is_uuid(const char *text)
{
    if (strlen(text) != BLUTY_ID_SIZE - 1) {
        return false;
    }
    for (int i = 0; i < BLUTY_ID_SIZE - 1; i++) {
        bool dash = i == 8 || i == 13 || i == 18 || i == 23;
        if (dash ? text[i] != '-' : !(isdigit((unsigned char)text[i]) || (text[i] >= 'a' && text[i] <= 'f'))) {
            return false;
        }
    }
    return true;
}

static esp_err_t fail(esp_err_t error, const char *key, const char *what)
{
    snprintf(problem_text, sizeof(problem_text), "%s %s", key, what);
    return error;
}

// A string that is a UUID: missing → ESP_ERR_NOT_FOUND; too long or not a UUID → ESP_ERR_INVALID_STATE.
static esp_err_t read_uuid(nvs_handle_t handle, const char *key, char out[BLUTY_ID_SIZE])
{
    size_t size = BLUTY_ID_SIZE;
    esp_err_t read = nvs_get_str(handle, key, out, &size);
    if (read == ESP_ERR_NVS_NOT_FOUND) {
        return fail(ESP_ERR_NOT_FOUND, key, "is missing");
    }
    if (read != ESP_OK || !is_uuid(out)) {
        return fail(ESP_ERR_INVALID_STATE, key, "is not a lower-case UUID");
    }
    return ESP_OK;
}

static esp_err_t read_all(nvs_handle_t handle, bluty_config_t *config)
{
    esp_err_t read = read_uuid(handle, "controller_id", config->controller_id);
    if (read != ESP_OK) {
        return read;
    }
    bluty_ble_name(config->controller_id, config->ble_name);

    size_t key_size = BLUTY_KEY_SIZE;
    read = nvs_get_blob(handle, "secret", config->key, &key_size);
    if (read == ESP_ERR_NVS_NOT_FOUND) {
        return fail(ESP_ERR_NOT_FOUND, "secret", "is missing");
    }
    if (read != ESP_OK || key_size != BLUTY_KEY_SIZE) {
        return fail(ESP_ERR_INVALID_STATE, "secret", "is not 32 bytes");
    }

    uint8_t gate_count;
    read = nvs_get_u8(handle, "gate_count", &gate_count);
    if (read == ESP_ERR_NVS_NOT_FOUND) {
        return fail(ESP_ERR_NOT_FOUND, "gate_count", "is missing");
    }
    if (read != ESP_OK || gate_count < 1 || gate_count > BLUTY_MAX_GATES) {
        return fail(ESP_ERR_INVALID_STATE, "gate_count", "must be 1 to 8");
    }
    config->gate_count = gate_count;

    for (size_t i = 0; i < config->gate_count; i++) {
        char key[NVS_KEY_NAME_MAX_SIZE];
        snprintf(key, sizeof(key), "gate%u", (unsigned)i);
        read = read_uuid(handle, key, config->gate_ids[i]);
        if (read != ESP_OK) {
            return read;
        }
        for (size_t j = 0; j < i; j++) {
            if (strcmp(config->gate_ids[i], config->gate_ids[j]) == 0) {
                return fail(ESP_ERR_INVALID_STATE, key, "is repeated");
            }
        }
    }
    return ESP_OK;
}

esp_err_t bluty_config_load(bluty_config_t *config, const char **problem)
{
    nvs_handle_t handle;
    esp_err_t loaded = nvs_open(BLUTY_CONFIG_NAMESPACE, NVS_READONLY, &handle);
    if (loaded == ESP_OK) {
        loaded = read_all(handle, config);
        nvs_close(handle);
    } else {
        // No namespace: nothing was ever flashed (or the partition can't be read).
        snprintf(problem_text, sizeof(problem_text), "not provisioned (no %s namespace)", BLUTY_CONFIG_NAMESPACE);
        loaded = ESP_ERR_NOT_FOUND;
    }

    if (loaded != ESP_OK) {
        // Nothing half-loaded is left behind, the key least of all.
        memset(config, 0, sizeof(*config));
        *problem = problem_text;
    } else {
        *problem = NULL;
    }
    return loaded;
}
