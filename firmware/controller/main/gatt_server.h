// The BLE opening service (docs/adr/0011-ble-opening-protocol.md) on NimBLE: advertising, one connection
// at a time, the Nonce, Command and Result characteristics. The protocol itself is bluty_protocol.
#pragma once

#include <stdint.h>

#include "bluty_config.h"
#include "bluty_messages.h"
#include "esp_err.h"

// Starts the NimBLE host and advertises as config->ble_name. `config` must outlive the server.
esp_err_t gatt_server_start(const bluty_config_t *config);

// What happened at the gate of the accepted command `exchange_id` (actuator_link_open_ble's): the phone gets its Result
// now, if it's still connected. Never blocks; can be called from any task.
void gatt_server_opened(uint32_t exchange_id, bluty_outcome_t outcome);
