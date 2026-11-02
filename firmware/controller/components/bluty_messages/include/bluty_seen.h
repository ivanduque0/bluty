// The cmd/open commands the controller has acted on recently, so a redelivery of the same eventId (MQTT QoS 1
// delivers at least once) doesn't open the gate twice. A command matters only until its expiresAt: after that it
// would be dropped as expired anyway. Plain C with no locking: the caller serializes the calls.
#pragma once

#include <stdbool.h>
#include <stdint.h>

#include "bluty_messages.h"

#ifdef __cplusplus
extern "C" {
#endif

// More than the opens a controller gets within one 15 s window. Full of live ones, the oldest is forgotten.
#define BLUTY_SEEN_CAPACITY 8

typedef struct {
    char event_id[BLUTY_UUID_SIZE];
    int64_t expires_at_ms;
    bool used;
    bool done;
    uint8_t outcome;
    // Order of arrival, to forget the oldest.
    uint32_t order;
} bluty_seen_entry_t;

typedef struct {
    bluty_seen_entry_t entries[BLUTY_SEEN_CAPACITY];
    uint32_t next_order;
} bluty_seen_t;

typedef enum {
    // Not seen in its window: remembered now; open the gate.
    BLUTY_SEEN_NEW,
    // Seen, still opening: ignore it.
    BLUTY_SEEN_PENDING,
    // Seen and answered: answer again with `outcome`, without opening.
    BLUTY_SEEN_DONE,
} bluty_seen_result_t;

void bluty_seen_init(bluty_seen_t *seen);

// Whether `command` was seen while still in its window (`now_ms` before its expiresAt). A new one is remembered,
// making room by dropping an expired entry first, the oldest otherwise.
bluty_seen_result_t bluty_seen_check(bluty_seen_t *seen, const bluty_open_command_t *command, int64_t now_ms,
                                     bluty_outcome_t *outcome);

// The outcome of the open for `event_id`, to answer a redelivery with it. Nothing if it isn't remembered.
void bluty_seen_done(bluty_seen_t *seen, const char *event_id, bluty_outcome_t outcome);

#ifdef __cplusplus
}
#endif
