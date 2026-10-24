#include "actuator_config.h"

#include <ctype.h>
#include <stdio.h>
#include <string.h>

#include "nvs.h"

// Says which key is missing or invalid; boot is single-threaded, so one buffer is enough.
static char problem_text[64];

static esp_err_t fail(esp_err_t error, const char *key, const char *what)
{
    snprintf(problem_text, sizeof(problem_text), "%s %s", key, what);
    return error;
}

// The id as the backend makes it: a lower-case UUID.
static bool is_uuid(const char *text)
{
    if (strlen(text) != ACTUATOR_ID_SIZE - 1) {
        return false;
    }
    for (int i = 0; i < ACTUATOR_ID_SIZE - 1; i++) {
        bool dash = i == 8 || i == 13 || i == 18 || i == 23;
        if (dash ? text[i] != '-' : !(isdigit((unsigned char)text[i]) || (text[i] >= 'a' && text[i] <= 'f'))) {
            return false;
        }
    }
    return true;
}

// Dotted decimal, four parts of 0 to 255 without leading zeros.
static bool parse_ipv4(const char *text, uint32_t *out)
{
    uint32_t address = 0;
    for (int part = 0; part < 4; part++) {
        if (!isdigit((unsigned char)*text) || (text[0] == '0' && isdigit((unsigned char)text[1]))) {
            return false;
        }
        unsigned value = 0;
        int digits = 0;
        while (isdigit((unsigned char)*text) && digits < 4) {
            value = value * 10 + (unsigned)(*text++ - '0');
            digits++;
        }
        if (value > 255 || *text != (part < 3 ? '.' : '\0')) {
            return false;
        }
        if (part < 3) {
            text++;
        }
        address = address << 8 | value;
    }
    *out = address;
    return true;
}

// A string of at most `size - 1` bytes: missing → ESP_ERR_NOT_FOUND; too long → ESP_ERR_INVALID_STATE.
static esp_err_t read_str(nvs_handle_t handle, const char *key, char *out, size_t size, const char *what)
{
    esp_err_t read = nvs_get_str(handle, key, out, &size);
    if (read == ESP_ERR_NVS_NOT_FOUND) {
        return fail(ESP_ERR_NOT_FOUND, key, "is missing");
    }
    if (read != ESP_OK) {
        return fail(ESP_ERR_INVALID_STATE, key, what);
    }
    return ESP_OK;
}

static esp_err_t read_ip(nvs_handle_t handle, const char *key, uint32_t *out)
{
    char text[16];
    esp_err_t read = read_str(handle, key, text, sizeof(text), "is not an IPv4 address");
    if (read == ESP_OK && !parse_ipv4(text, out)) {
        return fail(ESP_ERR_INVALID_STATE, key, "is not an IPv4 address");
    }
    return read;
}

static esp_err_t read_key(nvs_handle_t handle, const char *key, uint8_t out[ACTUATOR_KEY_SIZE])
{
    size_t size = ACTUATOR_KEY_SIZE;
    esp_err_t read = nvs_get_blob(handle, key, out, &size);
    if (read == ESP_ERR_NVS_NOT_FOUND) {
        return fail(ESP_ERR_NOT_FOUND, key, "is missing");
    }
    if (read != ESP_OK || size != ACTUATOR_KEY_SIZE) {
        return fail(ESP_ERR_INVALID_STATE, key, "is not 32 bytes");
    }
    return ESP_OK;
}

static esp_err_t read_network(nvs_handle_t handle, actuator_config_t *config)
{
    esp_err_t read = read_str(handle, "wifi_ssid", config->wifi_ssid, ACTUATOR_SSID_SIZE, "is longer than 32 bytes");
    if (read == ESP_OK && config->wifi_ssid[0] == '\0') {
        read = fail(ESP_ERR_INVALID_STATE, "wifi_ssid", "is empty");
    }
    if (read != ESP_OK) {
        return read;
    }

    // WPA2's passphrase: 8 to 63 printable ASCII characters.
    read = read_str(handle, "wifi_pass", config->wifi_pass, ACTUATOR_PASSWORD_SIZE, "is longer than 63 characters");
    if (read != ESP_OK) {
        return read;
    }
    size_t length = strlen(config->wifi_pass);
    bool printable = length >= 8;
    for (size_t i = 0; i < length; i++) {
        printable = printable && config->wifi_pass[i] >= 0x20 && config->wifi_pass[i] <= 0x7e;
    }
    if (!printable) {
        return fail(ESP_ERR_INVALID_STATE, "wifi_pass", "is not 8 to 63 printable characters");
    }

    if ((read = read_ip(handle, "ip", &config->ip)) != ESP_OK ||
        (read = read_ip(handle, "netmask", &config->netmask)) != ESP_OK) {
        return read;
    }
    // Contiguous ones from the top: inverted, plus one, it's a power of two.
    uint32_t hosts = ~config->netmask;
    if (config->netmask == 0 || (hosts & (hosts + 1)) != 0) {
        return fail(ESP_ERR_INVALID_STATE, "netmask", "is not a netmask");
    }
    return read_ip(handle, "gateway", &config->gateway);
}

static esp_err_t read_controllers(nvs_handle_t handle, actuator_config_t *config)
{
    uint8_t count;
    esp_err_t read = nvs_get_u8(handle, "ctrl_count", &count);
    if (read == ESP_ERR_NVS_NOT_FOUND) {
        return fail(ESP_ERR_NOT_FOUND, "ctrl_count", "is missing");
    }
    if (read != ESP_OK || count < 1 || count > ACTUATOR_MAX_CONTROLLERS) {
        return fail(ESP_ERR_INVALID_STATE, "ctrl_count", "must be 1 to 8");
    }
    config->controller_count = count;

    for (size_t i = 0; i < config->controller_count; i++) {
        char key[NVS_KEY_NAME_MAX_SIZE];
        snprintf(key, sizeof(key), "ctrl%u_ip", (unsigned)i);
        if ((read = read_ip(handle, key, &config->controllers[i].ip)) != ESP_OK) {
            return read;
        }
        // The actuator keeps each controller's nonce by its IP.
        for (size_t j = 0; j < i; j++) {
            if (config->controllers[i].ip == config->controllers[j].ip) {
                return fail(ESP_ERR_INVALID_STATE, key, "is repeated");
            }
        }
        snprintf(key, sizeof(key), "ctrl%u_key", (unsigned)i);
        if ((read = read_key(handle, key, config->controllers[i].key)) != ESP_OK) {
            return read;
        }
    }
    return ESP_OK;
}

static esp_err_t read_relay(nvs_handle_t handle, actuator_config_t *config)
{
    esp_err_t read = nvs_get_u16(handle, "pulse_ms", &config->pulse_ms);
    if (read == ESP_ERR_NVS_NOT_FOUND) {
        return fail(ESP_ERR_NOT_FOUND, "pulse_ms", "is missing");
    }
    if (read != ESP_OK || config->pulse_ms < 100 || config->pulse_ms > 10000) {
        return fail(ESP_ERR_INVALID_STATE, "pulse_ms", "must be 100 to 10000");
    }

    // relay_active_low in ADR-0014: NVS keys are at most 15 characters.
    uint8_t active_low;
    read = nvs_get_u8(handle, "relay_act_low", &active_low);
    if (read == ESP_ERR_NVS_NOT_FOUND) {
        return fail(ESP_ERR_NOT_FOUND, "relay_act_low", "is missing");
    }
    if (read != ESP_OK || active_low > 1) {
        return fail(ESP_ERR_INVALID_STATE, "relay_act_low", "must be 0 or 1");
    }
    config->relay_active_low = active_low == 1;
    return ESP_OK;
}

static esp_err_t read_all(nvs_handle_t handle, actuator_config_t *config)
{
    esp_err_t read = read_str(handle, "actuator_id", config->actuator_id, ACTUATOR_ID_SIZE, "is not a lower-case UUID");
    if (read == ESP_OK && !is_uuid(config->actuator_id)) {
        read = fail(ESP_ERR_INVALID_STATE, "actuator_id", "is not a lower-case UUID");
    }
    if (read == ESP_OK) {
        read = read_network(handle, config);
    }
    if (read == ESP_OK) {
        read = read_controllers(handle, config);
    }
    if (read == ESP_OK) {
        read = read_relay(handle, config);
    }
    return read;
}

esp_err_t actuator_config_load(actuator_config_t *config, const char **problem)
{
    nvs_handle_t handle;
    esp_err_t loaded = nvs_open(ACTUATOR_CONFIG_NAMESPACE, NVS_READONLY, &handle);
    if (loaded == ESP_OK) {
        loaded = read_all(handle, config);
        nvs_close(handle);
    } else {
        // No namespace: nothing was ever flashed (or the partition can't be read).
        snprintf(problem_text, sizeof(problem_text), "not provisioned (no %s namespace)", ACTUATOR_CONFIG_NAMESPACE);
        loaded = ESP_ERR_NOT_FOUND;
    }

    if (loaded != ESP_OK) {
        // Nothing half-loaded is left behind, keys and password least of all.
        memset(config, 0, sizeof(*config));
        *problem = problem_text;
    } else {
        *problem = NULL;
    }
    return loaded;
}
