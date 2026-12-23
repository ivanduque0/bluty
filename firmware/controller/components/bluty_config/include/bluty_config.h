// The controller's provisioning (ADR-0012, ADR-0014): its id, secret, Wi-Fi settings and gates, each with its
// actuator's IP and pair key, read from the NVS image that tools/provision.py builds; for an online controller,
// also its broker and TLS files (mqtt_url, mqtt_ca, mqtt_cert, mqtt_key; without mqtt_url it is ble_only). A
// controller missing any of it, or with something invalid, is unprovisioned: it doesn't advertise.
#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "bluty_protocol.h"
#include "esp_err.h"

#ifdef __cplusplus
extern "C" {
#endif

#define BLUTY_CONFIG_NAMESPACE "bluty"
#define BLUTY_MAX_GATES 8
// A UUID as text (36 characters) and its NUL.
#define BLUTY_ID_SIZE 37
// "BLUTY-" and 12 hex characters, and its NUL.
#define BLUTY_BLE_NAME_SIZE 19
// Wi-Fi's limits (32-byte SSID, 8 to 63 character passphrase) and their NUL.
#define BLUTY_SSID_SIZE 33
#define BLUTY_PASSWORD_SIZE 64
// "mqtts://", a 253-character host name, ":65535" and the NUL.
#define BLUTY_MQTT_URL_SIZE 268
// Each of the CA, the certificate and the key, as provision.py limits them (the NUL not counted).
#define BLUTY_MAX_TLS_FILE_SIZE 2048
// In the broker's certificate, whatever its IP (docker/mosquitto/certs.sh).
#define BLUTY_BROKER_NAME "bluty-broker"

typedef struct {
    char controller_id[BLUTY_ID_SIZE];
    char ble_name[BLUTY_BLE_NAME_SIZE];
    uint8_t key[BLUTY_KEY_SIZE];
    char wifi_ssid[BLUTY_SSID_SIZE];
    char wifi_pass[BLUTY_PASSWORD_SIZE];
    // IPv4 addresses as numbers: 192.168.10.10 is 0xC0A80A0A.
    uint32_t ip;
    uint32_t netmask;
    uint32_t gateway;
    size_t gate_count;
    char gate_ids[BLUTY_MAX_GATES][BLUTY_ID_SIZE];
    // Per gate, its actuator's IP and that controller–actuator pair's key.
    uint32_t actuator_ips[BLUTY_MAX_GATES];
    uint8_t actuator_keys[BLUTY_MAX_GATES][BLUTY_KEY_SIZE];
    // MQTT (ADR-0002), only when online. The TLS files are NUL-terminated PEM, allocated at their size: the
    // controller has no PSRAM, and the TLS stack reads them again on every connection.
    bool online;
    char mqtt_url[BLUTY_MQTT_URL_SIZE];
    char *mqtt_ca;
    char *mqtt_cert;
    char *mqtt_key;
} bluty_config_t;

// The advertised name, as the backend's bleNameFor makes it: "BLUTY-" and the id's first 12 hex
// characters, dashes removed, in upper case.
void bluty_ble_name(const char *controller_id, char out[BLUTY_BLE_NAME_SIZE]);

// The name the broker's certificate must have, for the TLS check: BLUTY_BROKER_NAME when the URL has an IPv4
// address, which changes with the network it's on, so its certificate can't depend on it; NULL for a domain,
// which is checked as usual (AWS IoT Core). Either way the certificate must be signed by the
// controller's CA. `mqtt_url` is one bluty_config_load accepted.
const char *bluty_broker_name(const char *mqtt_url);

// Reads the provisioning from the default NVS partition (nvs_flash_init must have succeeded).
// ESP_OK when it's all there and valid; ESP_ERR_NOT_FOUND when something is missing and
// ESP_ERR_INVALID_STATE when something is invalid, with `problem` saying what (never the secret).
esp_err_t bluty_config_load(bluty_config_t *config, const char **problem);

// Frees the TLS files, wiping the key, and zeroes the whole configuration.
void bluty_config_clear(bluty_config_t *config);

#ifdef __cplusplus
}
#endif
