// The BLE opening service (docs/adr/0011-ble-opening-protocol.md) on NimBLE: advertising, one connection
// at a time, the Nonce, Command and Result characteristics. The protocol itself is bluty_protocol.
#pragma once

#include "bluty_config.h"
#include "esp_err.h"

// Starts the NimBLE host and advertises as config->ble_name. `config` must outlive the server.
esp_err_t gatt_server_start(const bluty_config_t *config);
