// The internet side of an online controller (ADR-0002, ADR-0015, docs/architecture.md §6): waits for the time
// from SNTP, then connects to the broker with mutual TLS and the Last Will, and only then is it online: a heartbeat
// on every connection and every 60 s, cmd/open handed to the actuator link (dropped when expired), its answer
// published, and the BLE backup reports kept in a ring of 32 while there's no connection. Everything that touches
// the client runs on one task, so the ring needs no lock.
#pragma once

#include "bluty_config.h"
#include "bluty_messages.h"
#include "esp_err.h"

// Starts the task. Only for an online controller, after actuator_link_start (it needs the network up). Until it
// runs, the reports below are dropped.
esp_err_t mqtt_link_start(const bluty_config_t *config);

// What happened at the gate after a BLE open: kept until the broker has it. Never blocks.
void mqtt_link_report_ble(const bluty_command_t *command, bluty_outcome_t outcome);

// What happened at the gate after a cmd/open: published if connected, otherwise dropped (the backend has
// answered controller_timeout by then). Never blocks.
void mqtt_link_report_remote(const bluty_open_command_t *command, bluty_outcome_t outcome);
