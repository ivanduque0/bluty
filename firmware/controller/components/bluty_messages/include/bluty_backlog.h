// The BLE backup reports waiting for the broker: a ring of the newest 32, sent one at a time, oldest first,
// each dropped only on its PUBACK. Plain C with no locking: the caller serializes the calls.
#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "bluty_messages.h"

#ifdef __cplusplus
extern "C" {
#endif

#define BLUTY_BACKLOG_CAPACITY 32

// A report kept compact (the ids as 16 bytes): about 4 KB for the whole ring.
typedef struct {
    uint8_t event_id[16];
    uint8_t gate_id[16];
    uint8_t membership_id[16];
    char device_identifier[BLUTY_FIELD_SIZE];
    int64_t occurred_at_ms;
    uint32_t id;
    uint8_t direction;
    uint8_t outcome;
} bluty_backlog_entry_t;

typedef struct {
    bluty_backlog_entry_t entries[BLUTY_BACKLOG_CAPACITY];
    size_t first;
    size_t count;
    uint32_t next_id;
    // The oldest was handed out and waits for its PUBACK.
    bool sending;
} bluty_backlog_t;

void bluty_backlog_init(bluty_backlog_t *backlog);

// Keeps the report of a BLE opening, overwriting the oldest when full. False, keeping nothing, when the backend
// would refuse it (bluty_ble_report).
bool bluty_backlog_push(bluty_backlog_t *backlog, const bluty_command_t *command, bluty_outcome_t outcome);

// The oldest report and its id, unless one is already waiting for its PUBACK (or there is none).
bool bluty_backlog_take(bluty_backlog_t *backlog, char out[BLUTY_MESSAGE_SIZE], uint32_t *id);

// The PUBACK of report `id`: dropped, if it's still the oldest (a full ring may have overwritten it). The next
// can be taken either way.
void bluty_backlog_acked(bluty_backlog_t *backlog, uint32_t id);

// The connection was lost: the report waiting for its PUBACK is taken again next time.
void bluty_backlog_retry(bluty_backlog_t *backlog);

size_t bluty_backlog_count(const bluty_backlog_t *backlog);

#ifdef __cplusplus
}
#endif
