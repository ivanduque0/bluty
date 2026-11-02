#include "bluty_seen.h"

#include <string.h>
#include <strings.h>

void bluty_seen_init(bluty_seen_t *seen)
{
    memset(seen, 0, sizeof(*seen));
}

static bool live(const bluty_seen_entry_t *entry, int64_t now_ms)
{
    return entry->used && now_ms < entry->expires_at_ms;
}

// A free or expired entry; the oldest live one when there is none.
static bluty_seen_entry_t *room(bluty_seen_t *seen, int64_t now_ms)
{
    bluty_seen_entry_t *oldest = &seen->entries[0];
    for (size_t i = 0; i < BLUTY_SEEN_CAPACITY; i++) {
        bluty_seen_entry_t *entry = &seen->entries[i];
        if (!live(entry, now_ms)) {
            return entry;
        }
        if (entry->order < oldest->order) {
            oldest = entry;
        }
    }
    return oldest;
}

bluty_seen_result_t bluty_seen_check(bluty_seen_t *seen, const bluty_open_command_t *command, int64_t now_ms,
                                     bluty_outcome_t *outcome)
{
    for (size_t i = 0; i < BLUTY_SEEN_CAPACITY; i++) {
        const bluty_seen_entry_t *entry = &seen->entries[i];
        if (live(entry, now_ms) && strcasecmp(entry->event_id, command->event_id) == 0) {
            if (!entry->done) {
                return BLUTY_SEEN_PENDING;
            }
            *outcome = (bluty_outcome_t)entry->outcome;
            return BLUTY_SEEN_DONE;
        }
    }
    bluty_seen_entry_t *entry = room(seen, now_ms);
    *entry = (bluty_seen_entry_t){
        .expires_at_ms = command->expires_at_ms,
        .used = true,
        .order = seen->next_order++,
    };
    strcpy(entry->event_id, command->event_id);
    return BLUTY_SEEN_NEW;
}

void bluty_seen_done(bluty_seen_t *seen, const char *event_id, bluty_outcome_t outcome)
{
    for (size_t i = 0; i < BLUTY_SEEN_CAPACITY; i++) {
        bluty_seen_entry_t *entry = &seen->entries[i];
        if (entry->used && strcasecmp(entry->event_id, event_id) == 0) {
            entry->done = true;
            entry->outcome = (uint8_t)outcome;
            return;
        }
    }
}
