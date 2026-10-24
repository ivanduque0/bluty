// The actuator's provisioning (ADR-0014): its id, Wi-Fi settings, controllers and relay settings, read from
// the NVS image that tools/provision.py builds. An actuator missing any of it, or with something invalid, is
// unprovisioned: it doesn't connect and never drives the relay.
#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "actuator_api.h"
#include "esp_err.h"

#ifdef __cplusplus
extern "C" {
#endif

#define ACTUATOR_CONFIG_NAMESPACE "bluty"
// A UUID as text (36 characters) and its NUL.
#define ACTUATOR_ID_SIZE 37
// Wi-Fi's limits (32-byte SSID, 8 to 63 character passphrase) and their NUL.
#define ACTUATOR_SSID_SIZE 33
#define ACTUATOR_PASSWORD_SIZE 64

typedef struct {
    uint32_t ip;
    uint8_t key[ACTUATOR_KEY_SIZE];
} actuator_config_controller_t;

typedef struct {
    char actuator_id[ACTUATOR_ID_SIZE];
    char wifi_ssid[ACTUATOR_SSID_SIZE];
    char wifi_pass[ACTUATOR_PASSWORD_SIZE];
    // IPv4 addresses as numbers: 192.168.10.20 is 0xC0A80A14.
    uint32_t ip;
    uint32_t netmask;
    uint32_t gateway;
    size_t controller_count;
    actuator_config_controller_t controllers[ACTUATOR_MAX_CONTROLLERS];
    uint16_t pulse_ms;
    bool relay_active_low;
} actuator_config_t;

// Reads the provisioning from the default NVS partition (nvs_flash_init must have succeeded).
// ESP_OK when it's all there and valid; ESP_ERR_NOT_FOUND when something is missing and
// ESP_ERR_INVALID_STATE when something is invalid, with `problem` saying what (never a key or the password).
esp_err_t actuator_config_load(actuator_config_t *config, const char **problem);

#ifdef __cplusplus
}
#endif
