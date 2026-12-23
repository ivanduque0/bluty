// The link to the gates' actuators (ADR-0014): joins the device network with the controller's static IP and,
// for each open the BLE service or the broker asks for, calls that gate's actuator: GET /nonce, then POST /open
// with the signed body (bluty_actuator), 3 s per network operation and no retry. The outcome of a BLE open
// goes to gatt_server, which answers the phone, and to mqtt_link as the backup report (a ble_only controller only logs
// it); a cmd/open's, to mqtt_link as its answer.
#pragma once

#include <stddef.h>

#include "bluty_config.h"
#include "bluty_messages.h"
#include "esp_err.h"

// Starts Wi-Fi and the task that calls the actuators. `config` must outlive the link.
esp_err_t actuator_link_start(const bluty_config_t *config);

// Queues the open of gate `gate_index` for a BLE command; gatt_server_opened gets its outcome with `exchange_id`. Never
// blocks: it's called from the NimBLE host task.
void actuator_link_open_ble(size_t gate_index, const bluty_command_t *command, uint32_t exchange_id);

// Queues the open of gate `gate_index` for a cmd/open. Never blocks: it's called from the MQTT client's task.
void actuator_link_open_remote(size_t gate_index, const bluty_open_command_t *command);
