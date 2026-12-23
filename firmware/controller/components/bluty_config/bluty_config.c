#include "bluty_config.h"

#include <ctype.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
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

// Wiped first: one of them is the controller's private key.
static void free_file(char *file)
{
    if (file != NULL) {
        memset(file, 0, strlen(file));
        free(file);
    }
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

const char *bluty_broker_name(const char *mqtt_url)
{
    const char *host = mqtt_url + strlen("mqtts://");
    size_t length = strcspn(host, ":/");
    char text[16];
    uint32_t address;
    if (length >= sizeof(text)) {
        return NULL;
    }
    memcpy(text, host, length);
    text[length] = '\0';
    return parse_ipv4(text, &address) ? BLUTY_BROKER_NAME : NULL;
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

static esp_err_t read_key(nvs_handle_t handle, const char *key, uint8_t out[BLUTY_KEY_SIZE])
{
    size_t size = BLUTY_KEY_SIZE;
    esp_err_t read = nvs_get_blob(handle, key, out, &size);
    if (read == ESP_ERR_NVS_NOT_FOUND) {
        return fail(ESP_ERR_NOT_FOUND, key, "is missing");
    }
    if (read != ESP_OK || size != BLUTY_KEY_SIZE) {
        return fail(ESP_ERR_INVALID_STATE, key, "is not 32 bytes");
    }
    return ESP_OK;
}

// The device network it joins to reach its actuators (ADR-0014).
static esp_err_t read_network(nvs_handle_t handle, bluty_config_t *config)
{
    esp_err_t read = read_str(handle, "wifi_ssid", config->wifi_ssid, BLUTY_SSID_SIZE, "is longer than 32 bytes");
    if (read == ESP_OK && config->wifi_ssid[0] == '\0') {
        read = fail(ESP_ERR_INVALID_STATE, "wifi_ssid", "is empty");
    }
    if (read != ESP_OK) {
        return read;
    }

    // WPA2's passphrase: 8 to 63 printable ASCII characters.
    read = read_str(handle, "wifi_pass", config->wifi_pass, BLUTY_PASSWORD_SIZE, "is longer than 63 characters");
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

// A TLS file: a PEM blob of 1 to 2048 bytes, without NULs, returned NUL-terminated at its size.
static esp_err_t read_tls_file(nvs_handle_t handle, const char *key, char **out)
{
    size_t size = 0;
    esp_err_t read = nvs_get_blob(handle, key, NULL, &size);
    if (read == ESP_ERR_NVS_NOT_FOUND) {
        return fail(ESP_ERR_NOT_FOUND, key, "is missing");
    }
    if (read != ESP_OK || size == 0 || size > BLUTY_MAX_TLS_FILE_SIZE) {
        return fail(ESP_ERR_INVALID_STATE, key, "is not 1 to 2048 bytes");
    }
    char *file = malloc(size + 1);
    if (file == NULL) {
        return fail(ESP_ERR_NO_MEM, key, "doesn't fit in memory");
    }
    read = nvs_get_blob(handle, key, file, &size);
    file[size] = '\0';
    // The PEM is read up to its NUL, so one inside would cut it short.
    if (read != ESP_OK || strlen(file) != size || strncmp(file, "-----BEGIN ", 11) != 0) {
        free_file(file);
        return fail(ESP_ERR_INVALID_STATE, key, "is not PEM");
    }
    *out = file;
    return ESP_OK;
}

// The broker and the TLS files of an online controller (ADR-0002). Without mqtt_url it is ble_only.
static esp_err_t read_mqtt(nvs_handle_t handle, bluty_config_t *config)
{
    esp_err_t read = read_str(handle, "mqtt_url", config->mqtt_url, BLUTY_MQTT_URL_SIZE, "is too long");
    if (read == ESP_ERR_NOT_FOUND) {
        config->online = false;
        return ESP_OK;
    }
    if (read != ESP_OK) {
        return read;
    }
    const char *host = config->mqtt_url + strlen("mqtts://");
    bool valid = strncmp(config->mqtt_url, "mqtts://", strlen("mqtts://")) == 0 && *host != '\0';
    for (const char *c = host; valid && *c != '\0'; c++) {
        valid = *c > 0x20 && *c <= 0x7e;
    }
    if (!valid) {
        return fail(ESP_ERR_INVALID_STATE, "mqtt_url", "is not an mqtts:// URL");
    }
    config->online = true;
    if ((read = read_tls_file(handle, "mqtt_ca", &config->mqtt_ca)) != ESP_OK ||
        (read = read_tls_file(handle, "mqtt_cert", &config->mqtt_cert)) != ESP_OK) {
        return read;
    }
    return read_tls_file(handle, "mqtt_key", &config->mqtt_key);
}

static esp_err_t read_all(nvs_handle_t handle, bluty_config_t *config)
{
    // Nothing allocated yet: a failure frees only what this load read.
    config->mqtt_ca = NULL;
    config->mqtt_cert = NULL;
    config->mqtt_key = NULL;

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

    if ((read = read_network(handle, config)) != ESP_OK) {
        return read;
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
        // The gate's actuator: where to send the open and the pair's key to sign it.
        // As a byte, so the compiler sees "gate255_key" fits the 16-byte key (i is below 8 anyway).
        snprintf(key, sizeof(key), "gate%u_ip", (unsigned)(uint8_t)i);
        if ((read = read_ip(handle, key, &config->actuator_ips[i])) != ESP_OK) {
            return read;
        }
        snprintf(key, sizeof(key), "gate%u_key", (unsigned)(uint8_t)i);
        if ((read = read_key(handle, key, config->actuator_keys[i])) != ESP_OK) {
            return read;
        }
    }
    return read_mqtt(handle, config);
}

void bluty_config_clear(bluty_config_t *config)
{
    free_file(config->mqtt_ca);
    free_file(config->mqtt_cert);
    free_file(config->mqtt_key);
    memset(config, 0, sizeof(*config));
}

esp_err_t bluty_config_load(bluty_config_t *config, const char **problem)
{
    nvs_handle_t handle;
    esp_err_t loaded = nvs_open(BLUTY_CONFIG_NAMESPACE, NVS_READONLY, &handle);
    if (loaded == ESP_OK) {
        loaded = read_all(handle, config);
        nvs_close(handle);
    } else {
        // Before the memset below: nothing to free.
        config->mqtt_ca = config->mqtt_cert = config->mqtt_key = NULL;
        // No namespace: nothing was ever flashed (or the partition can't be read).
        snprintf(problem_text, sizeof(problem_text), "not provisioned (no %s namespace)", BLUTY_CONFIG_NAMESPACE);
        loaded = ESP_ERR_NOT_FOUND;
    }

    if (loaded != ESP_OK) {
        // Nothing half-loaded is left behind, keys and password least of all.
        bluty_config_clear(config);
        *problem = problem_text;
    } else {
        *problem = NULL;
    }
    return loaded;
}
