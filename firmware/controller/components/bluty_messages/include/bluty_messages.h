// The controller's MQTT messages (docs/architecture.md §6), in plain C: no MQTT and no clock here, so the
// host tests can check them against the simulated controller's (backend/src/devices/simulator).
#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "bluty_protocol.h"

#ifdef __cplusplus
extern "C" {
#endif

// "bluty/<36-character id>/events/access" and its NUL.
#define BLUTY_TOPIC_SIZE 64
// Room for the longest message: a BLE report with a 63-character device identifier, every character escaped.
#define BLUTY_MESSAGE_SIZE 512
// A UUID and its NUL.
#define BLUTY_UUID_SIZE 37

// What the broker publishes on the status topic when the controller drops without a DISCONNECT.
#define BLUTY_LAST_WILL "{\"online\":false}"

typedef enum {
    BLUTY_TOPIC_STATUS,
    BLUTY_TOPIC_OPEN_COMMAND,
    BLUTY_TOPIC_ACCESS_EVENTS,
} bluty_topic_t;

// What happened at the gate: the actuator opened it, couldn't be reached, or refused the command (ADR-0014).
typedef enum {
    BLUTY_OUTCOME_GRANTED,
    BLUTY_OUTCOME_ACTUATOR_UNREACHABLE,
    BLUTY_OUTCOME_ACTUATOR_REJECTED,
} bluty_outcome_t;

// A remote opening the backend sent on cmd/open (ADR-0015).
typedef struct {
    char event_id[BLUTY_UUID_SIZE];
    char gate_id[BLUTY_UUID_SIZE];
    bluty_direction_t direction;
    int64_t expires_at_ms;
} bluty_open_command_t;

typedef enum {
    BLUTY_OPEN_COMMAND,
    // Valid, but its expiresAt has passed: nobody waits for it any more, so it is never acted on.
    BLUTY_OPEN_EXPIRED,
    // Not a command: dropped.
    BLUTY_OPEN_INVALID,
} bluty_open_read_t;

// The topic `topic` of controller `controller_id`. False when it doesn't fit.
bool bluty_topic(const char *controller_id, bluty_topic_t topic, char out[BLUTY_TOPIC_SIZE]);

// The heartbeat. A field outside what the backend accepts is left out (both are optional): a firmware that
// is empty, over 32 characters or not printable ASCII, an rssi outside -127..0.
bool bluty_heartbeat(const char *firmware, int rssi, char out[BLUTY_MESSAGE_SIZE]);

// A cmd/open payload as received (`length` bytes, no NUL needed), checked as the simulator does: one JSON
// object with UUIDs for eventId and gateId, entry or exit, and an integer expiresAt in epoch milliseconds,
// expired when `now_ms` has reached it. `command` is filled unless the payload is invalid.
bluty_open_read_t bluty_open_read(const char *payload, size_t length, int64_t now_ms, bluty_open_command_t *command);

// The answer to a cmd/open, on the access events topic.
bool bluty_remote_report(const bluty_open_command_t *command, bluty_outcome_t outcome, char out[BLUTY_MESSAGE_SIZE]);

// The backup report of a BLE opening, on the access events topic: the app's signed fields and the outcome.
// False, with nothing to send, when the backend would refuse it: an id that isn't a UUID, or a device
// identifier that is empty or not printable ASCII.
bool bluty_ble_report(const bluty_command_t *command, bluty_outcome_t outcome, char out[BLUTY_MESSAGE_SIZE]);

#ifdef __cplusplus
}
#endif
