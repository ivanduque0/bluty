#include "bluty_messages.h"

#include <ctype.h>
#include <inttypes.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>

#include "cJSON.h"

#define UUID_LENGTH 36
#define MAX_FIRMWARE_LENGTH 32
#define MIN_RSSI -127
// 2^53 - 1: the largest integer a JSON number keeps exactly (JavaScript's Number.MAX_SAFE_INTEGER).
#define MAX_EXACT_INTEGER 9007199254740991.0

// A message built in a fixed buffer: `full` once something didn't fit.
typedef struct {
    char *out;
    size_t length;
    bool full;
} writer_t;

static void put(writer_t *writer, const char *format, ...)
{
    if (writer->full) {
        return;
    }
    va_list args;
    va_start(args, format);
    int written = vsnprintf(writer->out + writer->length, BLUTY_MESSAGE_SIZE - writer->length, format, args);
    va_end(args);
    if (written < 0 || (size_t)written >= BLUTY_MESSAGE_SIZE - writer->length) {
        writer->full = true;
        return;
    }
    writer->length += written;
}

// A JSON string of printable ASCII, which only needs its quotes and backslashes escaped.
static void put_string(writer_t *writer, const char *text)
{
    put(writer, "\"");
    for (const char *c = text; *c != '\0'; c++) {
        put(writer, *c == '"' || *c == '\\' ? "\\%c" : "%c", *c);
    }
    put(writer, "\"");
}

static bool is_printable(const char *text, size_t max_length)
{
    size_t length = strlen(text);
    if (length == 0 || length > max_length) {
        return false;
    }
    for (size_t i = 0; i < length; i++) {
        if (text[i] < 0x20 || text[i] > 0x7e) {
            return false;
        }
    }
    return true;
}

// In either case, as the backend's checks accept it.
static bool is_uuid(const char *text)
{
    if (strlen(text) != UUID_LENGTH) {
        return false;
    }
    for (int i = 0; i < UUID_LENGTH; i++) {
        bool dash = i == 8 || i == 13 || i == 18 || i == 23;
        if (dash ? text[i] != '-' : !isxdigit((unsigned char)text[i])) {
            return false;
        }
    }
    return true;
}

static const char *direction_name(bluty_direction_t direction)
{
    return direction == BLUTY_DIRECTION_EXIT ? "exit" : "entry";
}

// "result" and "reason", the end of both reports.
static void put_outcome(writer_t *writer, bluty_outcome_t outcome)
{
    switch (outcome) {
    case BLUTY_OUTCOME_GRANTED:
        put(writer, "\"result\":\"granted\",\"reason\":null}");
        break;
    case BLUTY_OUTCOME_ACTUATOR_UNREACHABLE:
        put(writer, "\"result\":\"failed\",\"reason\":\"actuator_unreachable\"}");
        break;
    case BLUTY_OUTCOME_ACTUATOR_REJECTED:
        put(writer, "\"result\":\"failed\",\"reason\":\"actuator_rejected\"}");
        break;
    }
}

bool bluty_topic(const char *controller_id, bluty_topic_t topic, char out[BLUTY_TOPIC_SIZE])
{
    const char *suffix = topic == BLUTY_TOPIC_STATUS         ? "status"
                         : topic == BLUTY_TOPIC_OPEN_COMMAND ? "cmd/open"
                                                             : "events/access";
    int written = snprintf(out, BLUTY_TOPIC_SIZE, "bluty/%s/%s", controller_id, suffix);
    return written > 0 && written < BLUTY_TOPIC_SIZE;
}

bool bluty_heartbeat(const char *firmware, int rssi, char out[BLUTY_MESSAGE_SIZE])
{
    writer_t writer = {.out = out};
    put(&writer, "{\"online\":true");
    if (is_printable(firmware, MAX_FIRMWARE_LENGTH)) {
        put(&writer, ",\"firmware\":");
        put_string(&writer, firmware);
    }
    if (rssi >= MIN_RSSI && rssi <= 0) {
        put(&writer, ",\"rssi\":%d", rssi);
    }
    put(&writer, "}");
    return !writer.full;
}

static bool copy_uuid(const cJSON *body, const char *name, char out[BLUTY_UUID_SIZE])
{
    const cJSON *item = cJSON_GetObjectItemCaseSensitive(body, name);
    if (!cJSON_IsString(item) || !is_uuid(item->valuestring)) {
        return false;
    }
    strcpy(out, item->valuestring);
    return true;
}

static bool read_fields(const cJSON *body, bluty_open_command_t *command)
{
    if (!cJSON_IsObject(body) || !copy_uuid(body, "eventId", command->event_id) ||
        !copy_uuid(body, "gateId", command->gate_id)) {
        return false;
    }
    const cJSON *direction = cJSON_GetObjectItemCaseSensitive(body, "direction");
    if (!cJSON_IsString(direction)) {
        return false;
    }
    if (strcmp(direction->valuestring, "entry") == 0) {
        command->direction = BLUTY_DIRECTION_ENTRY;
    } else if (strcmp(direction->valuestring, "exit") == 0) {
        command->direction = BLUTY_DIRECTION_EXIT;
    } else {
        return false;
    }
    // Number.isSafeInteger, as the simulator checks it.
    const cJSON *expires_at = cJSON_GetObjectItemCaseSensitive(body, "expiresAt");
    if (!cJSON_IsNumber(expires_at)) {
        return false;
    }
    double value = expires_at->valuedouble;
    if (value < -MAX_EXACT_INTEGER || value > MAX_EXACT_INTEGER || value != (double)(int64_t)value) {
        return false;
    }
    command->expires_at_ms = (int64_t)value;
    return true;
}

bluty_open_read_t bluty_open_read(const char *payload, size_t length, int64_t now_ms, bluty_open_command_t *command)
{
    const char *end = NULL;
    cJSON *body = cJSON_ParseWithLengthOpts(payload, length, &end, false);
    if (body == NULL) {
        return BLUTY_OPEN_INVALID;
    }
    while (end < payload + length && isspace((unsigned char)*end)) {
        end++;
    }
    bool valid = end == payload + length && read_fields(body, command);
    cJSON_Delete(body);
    if (!valid) {
        return BLUTY_OPEN_INVALID;
    }
    return now_ms >= command->expires_at_ms ? BLUTY_OPEN_EXPIRED : BLUTY_OPEN_COMMAND;
}

bool bluty_remote_report(const bluty_open_command_t *command, bluty_outcome_t outcome, char out[BLUTY_MESSAGE_SIZE])
{
    writer_t writer = {.out = out};
    put(&writer, "{\"eventId\":");
    put_string(&writer, command->event_id);
    put(&writer, ",\"channel\":\"remote\",\"gateId\":");
    put_string(&writer, command->gate_id);
    put(&writer, ",");
    put_outcome(&writer, outcome);
    return !writer.full;
}

bool bluty_ble_report(const bluty_command_t *command, bluty_outcome_t outcome, char out[BLUTY_MESSAGE_SIZE])
{
    if (!is_uuid(command->event_id) || !is_uuid(command->gate_id) || !is_uuid(command->membership_id) ||
        !is_printable(command->device_identifier, BLUTY_FIELD_SIZE - 1)) {
        return false;
    }
    writer_t writer = {.out = out};
    put(&writer, "{\"eventId\":");
    put_string(&writer, command->event_id);
    put(&writer, ",\"gateId\":");
    put_string(&writer, command->gate_id);
    put(&writer, ",\"membershipId\":");
    put_string(&writer, command->membership_id);
    put(&writer, ",\"deviceIdentifier\":");
    put_string(&writer, command->device_identifier);
    put(&writer, ",\"direction\":\"%s\",\"occurredAt\":%" PRId64 ",", direction_name(command->direction),
        command->occurred_at_ms);
    put_outcome(&writer, outcome);
    return !writer.full;
}
