#include "bluty_backlog.h"

#include <stdio.h>
#include <string.h>

static int hex_value(char c)
{
    if (c >= '0' && c <= '9') {
        return c - '0';
    }
    if (c >= 'a' && c <= 'f') {
        return c - 'a' + 10;
    }
    return c >= 'A' && c <= 'F' ? c - 'A' + 10 : -1;
}

// A UUID already checked by bluty_ble_report: its 32 hex digits, dashes skipped.
static void pack_uuid(const char *text, uint8_t out[16])
{
    size_t digit = 0;
    for (const char *c = text; *c != '\0' && digit < 32; c++) {
        if (*c == '-') {
            continue;
        }
        int value = hex_value(*c);
        out[digit / 2] = digit % 2 == 0 ? (uint8_t)(value << 4) : (uint8_t)(out[digit / 2] | value);
        digit++;
    }
}

static void unpack_uuid(const uint8_t uuid[16], char out[BLUTY_FIELD_SIZE])
{
    snprintf(out, BLUTY_FIELD_SIZE, "%02x%02x%02x%02x-%02x%02x-%02x%02x-%02x%02x-%02x%02x%02x%02x%02x%02x", uuid[0],
             uuid[1], uuid[2], uuid[3], uuid[4], uuid[5], uuid[6], uuid[7], uuid[8], uuid[9], uuid[10], uuid[11],
             uuid[12], uuid[13], uuid[14], uuid[15]);
}

void bluty_backlog_init(bluty_backlog_t *backlog)
{
    memset(backlog, 0, sizeof(*backlog));
}

bool bluty_backlog_push(bluty_backlog_t *backlog, const bluty_command_t *command, bluty_outcome_t outcome)
{
    char report[BLUTY_MESSAGE_SIZE];
    if (!bluty_ble_report(command, outcome, report)) {
        return false;
    }
    if (backlog->count == BLUTY_BACKLOG_CAPACITY) {
        // The oldest goes. If it was waiting for its PUBACK, that PUBACK no longer matches the first.
        backlog->first = (backlog->first + 1) % BLUTY_BACKLOG_CAPACITY;
        backlog->count--;
    }
    bluty_backlog_entry_t *entry = &backlog->entries[(backlog->first + backlog->count) % BLUTY_BACKLOG_CAPACITY];
    pack_uuid(command->event_id, entry->event_id);
    pack_uuid(command->gate_id, entry->gate_id);
    pack_uuid(command->membership_id, entry->membership_id);
    strcpy(entry->device_identifier, command->device_identifier);
    entry->occurred_at_ms = command->occurred_at_ms;
    entry->direction = (uint8_t)command->direction;
    entry->outcome = (uint8_t)outcome;
    entry->id = backlog->next_id++;
    backlog->count++;
    return true;
}

bool bluty_backlog_take(bluty_backlog_t *backlog, char out[BLUTY_MESSAGE_SIZE], uint32_t *id)
{
    if (backlog->sending || backlog->count == 0) {
        return false;
    }
    const bluty_backlog_entry_t *entry = &backlog->entries[backlog->first];
    bluty_command_t command = {
        .direction = (bluty_direction_t)entry->direction,
        .occurred_at_ms = entry->occurred_at_ms,
    };
    unpack_uuid(entry->event_id, command.event_id);
    unpack_uuid(entry->gate_id, command.gate_id);
    unpack_uuid(entry->membership_id, command.membership_id);
    strcpy(command.device_identifier, entry->device_identifier);
    if (!bluty_ble_report(&command, (bluty_outcome_t)entry->outcome, out)) {
        return false;
    }
    *id = entry->id;
    backlog->sending = true;
    return true;
}

void bluty_backlog_acked(bluty_backlog_t *backlog, uint32_t id)
{
    if (backlog->count > 0 && backlog->entries[backlog->first].id == id) {
        backlog->first = (backlog->first + 1) % BLUTY_BACKLOG_CAPACITY;
        backlog->count--;
    }
    backlog->sending = false;
}

void bluty_backlog_retry(bluty_backlog_t *backlog)
{
    backlog->sending = false;
}

size_t bluty_backlog_count(const bluty_backlog_t *backlog)
{
    return backlog->count;
}
