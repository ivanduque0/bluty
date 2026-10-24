// The link to the gates' actuators (ADR-0014): joins the device network with the controller's static IP and,
// for each command the BLE service accepts, calls that gate's actuator: GET /nonce, then POST /open with the
// signed body (bluty_actuator), 2 s per request and no retry. The outcome is only logged: the app already got
// `granted` (ADR-0011).
#pragma once

#include <stddef.h>

#include "bluty_config.h"
#include "esp_err.h"

// Starts Wi-Fi and the task that calls the actuators. `config` must outlive the link.
esp_err_t actuator_link_start(const bluty_config_t *config);

// Queues the open of gate `gate_index` for `event_id`. Never blocks: it's called from the NimBLE host task.
void actuator_link_open(size_t gate_index, const char *event_id);
