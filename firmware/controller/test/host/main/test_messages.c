#include <stdio.h>
#include <string.h>

#include "bluty_messages.h"
#include "unity.h"

// The payloads the simulated controller sends (backend/src/devices/simulator/simulated-controller.ts), which
// the backend already accepts: JSON.stringify's output, so the same keys in the same order.
static const char CONTROLLER_ID[] = "6f1c2d3e-4a5b-4c6d-8e7f-9a0b1c2d3e4f";
static const char EVENT_ID[] = "0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0";
static const char GATE_ID[] = "a1b2c3d4-e5f6-4789-8abc-def012345678";
static const char MEMBERSHIP_ID[] = "11111111-2222-4333-8444-555555555555";

static char out[BLUTY_MESSAGE_SIZE];

static bluty_command_t ble_command(void)
{
    bluty_command_t command = {.direction = BLUTY_DIRECTION_ENTRY, .occurred_at_ms = 1793500000000};
    strcpy(command.event_id, EVENT_ID);
    strcpy(command.gate_id, GATE_ID);
    strcpy(command.membership_id, MEMBERSHIP_ID);
    strcpy(command.device_identifier, "a1b2c3d4e5f60718");
    return command;
}

static bluty_open_read_t read_open(const char *payload, int64_t now_ms, bluty_open_command_t *command)
{
    return bluty_open_read(payload, strlen(payload), now_ms, command);
}

TEST_CASE("the topics are under bluty/{controllerId}, as the backend subscribes", "[messages]")
{
    char topic[BLUTY_TOPIC_SIZE];
    TEST_ASSERT_TRUE(bluty_topic(CONTROLLER_ID, BLUTY_TOPIC_STATUS, topic));
    TEST_ASSERT_EQUAL_STRING("bluty/6f1c2d3e-4a5b-4c6d-8e7f-9a0b1c2d3e4f/status", topic);
    TEST_ASSERT_TRUE(bluty_topic(CONTROLLER_ID, BLUTY_TOPIC_OPEN_COMMAND, topic));
    TEST_ASSERT_EQUAL_STRING("bluty/6f1c2d3e-4a5b-4c6d-8e7f-9a0b1c2d3e4f/cmd/open", topic);
    TEST_ASSERT_TRUE(bluty_topic(CONTROLLER_ID, BLUTY_TOPIC_ACCESS_EVENTS, topic));
    TEST_ASSERT_EQUAL_STRING("bluty/6f1c2d3e-4a5b-4c6d-8e7f-9a0b1c2d3e4f/events/access", topic);
}

TEST_CASE("a controller id that doesn't fit the topic: no topic", "[messages]")
{
    char topic[BLUTY_TOPIC_SIZE];
    char long_id[BLUTY_TOPIC_SIZE];
    memset(long_id, 'a', sizeof(long_id) - 1);
    long_id[sizeof(long_id) - 1] = '\0';
    TEST_ASSERT_FALSE(bluty_topic(long_id, BLUTY_TOPIC_ACCESS_EVENTS, topic));
}

TEST_CASE("the heartbeat: online, the firmware version and the Wi-Fi signal", "[messages]")
{
    TEST_ASSERT_TRUE(bluty_heartbeat("simulator-1.0.0", -60, out));
    TEST_ASSERT_EQUAL_STRING("{\"online\":true,\"firmware\":\"simulator-1.0.0\",\"rssi\":-60}", out);
}

TEST_CASE("the heartbeat leaves out an rssi outside -127..0, which the backend would refuse", "[messages]")
{
    TEST_ASSERT_TRUE(bluty_heartbeat("1.0.0", 1, out));
    TEST_ASSERT_EQUAL_STRING("{\"online\":true,\"firmware\":\"1.0.0\"}", out);
    TEST_ASSERT_TRUE(bluty_heartbeat("1.0.0", -128, out));
    TEST_ASSERT_EQUAL_STRING("{\"online\":true,\"firmware\":\"1.0.0\"}", out);
    TEST_ASSERT_TRUE(bluty_heartbeat("1.0.0", -127, out));
    TEST_ASSERT_EQUAL_STRING("{\"online\":true,\"firmware\":\"1.0.0\",\"rssi\":-127}", out);
    TEST_ASSERT_TRUE(bluty_heartbeat("1.0.0", 0, out));
    TEST_ASSERT_EQUAL_STRING("{\"online\":true,\"firmware\":\"1.0.0\",\"rssi\":0}", out);
}

TEST_CASE("the heartbeat leaves out a firmware that is empty, over 32 characters or not printable", "[messages]")
{
    const char *bad[] = {"", "123456789012345678901234567890123", "1.0\n"};
    for (size_t i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
        TEST_ASSERT_TRUE(bluty_heartbeat(bad[i], -61, out));
        TEST_ASSERT_EQUAL_STRING_MESSAGE("{\"online\":true,\"rssi\":-61}", out, bad[i]);
    }
    TEST_ASSERT_TRUE(bluty_heartbeat("12345678901234567890123456789012", -61, out));
    TEST_ASSERT_EQUAL_STRING("{\"online\":true,\"firmware\":\"12345678901234567890123456789012\",\"rssi\":-61}", out);
}

TEST_CASE("the heartbeat escapes a quote or a backslash in the firmware", "[messages]")
{
    TEST_ASSERT_TRUE(bluty_heartbeat("1.0\"x\\", -61, out));
    TEST_ASSERT_EQUAL_STRING("{\"online\":true,\"firmware\":\"1.0\\\"x\\\\\",\"rssi\":-61}", out);
}

TEST_CASE("the Last Will is the simulator's", "[messages]")
{
    TEST_ASSERT_EQUAL_STRING("{\"online\":false}", BLUTY_LAST_WILL);
}

TEST_CASE("cmd/open before its expiresAt: the command", "[messages]")
{
    bluty_open_command_t command;
    char payload[256];
    snprintf(payload, sizeof(payload),
             "{\"eventId\":\"%s\",\"gateId\":\"%s\",\"direction\":\"exit\",\"expiresAt\":1793500015000}", EVENT_ID,
             GATE_ID);
    TEST_ASSERT_EQUAL(BLUTY_OPEN_COMMAND, read_open(payload, 1793500014999, &command));
    TEST_ASSERT_EQUAL_STRING(EVENT_ID, command.event_id);
    TEST_ASSERT_EQUAL_STRING(GATE_ID, command.gate_id);
    TEST_ASSERT_EQUAL(BLUTY_DIRECTION_EXIT, command.direction);
    TEST_ASSERT_TRUE(command.expires_at_ms == 1793500015000);
}

TEST_CASE("cmd/open at or after its expiresAt: expired, never acted on (ADR-0015)", "[messages]")
{
    bluty_open_command_t command;
    char payload[256];
    snprintf(payload, sizeof(payload),
             "{\"eventId\":\"%s\",\"gateId\":\"%s\",\"direction\":\"entry\",\"expiresAt\":1793500015000}", EVENT_ID,
             GATE_ID);
    TEST_ASSERT_EQUAL(BLUTY_OPEN_EXPIRED, read_open(payload, 1793500015000, &command));
    TEST_ASSERT_EQUAL(BLUTY_OPEN_EXPIRED, read_open(payload, 1793500099000, &command));
    TEST_ASSERT_EQUAL_STRING(EVENT_ID, command.event_id);
}

TEST_CASE("cmd/open with ids in upper case, extra fields and whitespace around it: the command", "[messages]")
{
    bluty_open_command_t command;
    const char payload[] = " {\"eventId\":\"0B3C4D5E-6F70-4182-9394-A5B6C7D8E9F0\",\"extra\":[1],"
                           "\"gateId\":\"A1B2C3D4-E5F6-4789-8ABC-DEF012345678\",\"direction\":\"entry\","
                           "\"expiresAt\":1793500015000}\n";
    TEST_ASSERT_EQUAL(BLUTY_OPEN_COMMAND, read_open(payload, 0, &command));
    TEST_ASSERT_EQUAL_STRING("0B3C4D5E-6F70-4182-9394-A5B6C7D8E9F0", command.event_id);
}

TEST_CASE("a cmd/open that isn't a valid command: invalid, dropped", "[messages]")
{
    const char *bad[] = {
        "",
        "not json",
        "[]",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\",\"gateId\":\"a1b2c3d4-e5f6-4789-8abc-def012345678\","
        "\"direction\":\"entry\",\"expiresAt\":1793500015000} x",
        // An event id or a gate id that isn't a UUID.
        "{\"eventId\":\"e1\",\"gateId\":\"a1b2c3d4-e5f6-4789-8abc-def012345678\",\"direction\":\"entry\","
        "\"expiresAt\":1793500015000}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\",\"gateId\":7,\"direction\":\"entry\","
        "\"expiresAt\":1793500015000}",
        // A direction other than entry or exit.
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\",\"gateId\":\"a1b2c3d4-e5f6-4789-8abc-def012345678\","
        "\"direction\":\"in\",\"expiresAt\":1793500015000}",
        // An expiresAt that is missing, not an integer, or beyond 2^53 - 1.
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\",\"gateId\":\"a1b2c3d4-e5f6-4789-8abc-def012345678\","
        "\"direction\":\"entry\"}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\",\"gateId\":\"a1b2c3d4-e5f6-4789-8abc-def012345678\","
        "\"direction\":\"entry\",\"expiresAt\":1793500015000.5}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\",\"gateId\":\"a1b2c3d4-e5f6-4789-8abc-def012345678\","
        "\"direction\":\"entry\",\"expiresAt\":\"1793500015000\"}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\",\"gateId\":\"a1b2c3d4-e5f6-4789-8abc-def012345678\","
        "\"direction\":\"entry\",\"expiresAt\":9007199254740992}",
    };
    for (size_t i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
        bluty_open_command_t command;
        TEST_ASSERT_EQUAL_MESSAGE(BLUTY_OPEN_INVALID, read_open(bad[i], 0, &command), bad[i]);
    }
}

TEST_CASE("cmd/open is read as received, not NUL-terminated: only `length` bytes count", "[messages]")
{
    bluty_open_command_t command;
    char payload[256];
    int length = snprintf(payload, sizeof(payload),
                          "{\"eventId\":\"%s\",\"gateId\":\"%s\",\"direction\":\"entry\",\"expiresAt\":1}GARBAGE",
                          EVENT_ID, GATE_ID);
    TEST_ASSERT_EQUAL(BLUTY_OPEN_COMMAND, bluty_open_read(payload, length - strlen("GARBAGE"), 0, &command));
}

TEST_CASE("the remote report: granted, with the command's event and gate", "[messages]")
{
    bluty_open_command_t command = {.direction = BLUTY_DIRECTION_ENTRY, .expires_at_ms = 1};
    strcpy(command.event_id, EVENT_ID);
    strcpy(command.gate_id, GATE_ID);
    TEST_ASSERT_TRUE(bluty_remote_report(&command, BLUTY_OUTCOME_GRANTED, out));
    TEST_ASSERT_EQUAL_STRING(
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\",\"channel\":\"remote\","
        "\"gateId\":\"a1b2c3d4-e5f6-4789-8abc-def012345678\",\"result\":\"granted\",\"reason\":null}",
        out);
}

TEST_CASE("the remote report: failed, with the actuator's reason", "[messages]")
{
    bluty_open_command_t command = {.direction = BLUTY_DIRECTION_ENTRY, .expires_at_ms = 1};
    strcpy(command.event_id, EVENT_ID);
    strcpy(command.gate_id, GATE_ID);
    TEST_ASSERT_TRUE(bluty_remote_report(&command, BLUTY_OUTCOME_ACTUATOR_UNREACHABLE, out));
    TEST_ASSERT_NOT_NULL(strstr(out, "\"result\":\"failed\",\"reason\":\"actuator_unreachable\"}"));
    TEST_ASSERT_TRUE(bluty_remote_report(&command, BLUTY_OUTCOME_ACTUATOR_REJECTED, out));
    TEST_ASSERT_NOT_NULL(strstr(out, "\"result\":\"failed\",\"reason\":\"actuator_rejected\"}"));
}

TEST_CASE("the BLE report: the signed command's fields and what happened at the gate", "[messages]")
{
    bluty_command_t command = ble_command();
    TEST_ASSERT_TRUE(bluty_ble_report(&command, BLUTY_OUTCOME_GRANTED, out));
    TEST_ASSERT_EQUAL_STRING("{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\","
                             "\"gateId\":\"a1b2c3d4-e5f6-4789-8abc-def012345678\","
                             "\"membershipId\":\"11111111-2222-4333-8444-555555555555\","
                             "\"deviceIdentifier\":\"a1b2c3d4e5f60718\",\"direction\":\"entry\","
                             "\"occurredAt\":1793500000000,\"result\":\"granted\",\"reason\":null}",
                             out);

    command.direction = BLUTY_DIRECTION_EXIT;
    TEST_ASSERT_TRUE(bluty_ble_report(&command, BLUTY_OUTCOME_ACTUATOR_REJECTED, out));
    TEST_ASSERT_NOT_NULL(strstr(out, "\"direction\":\"exit\","));
    TEST_ASSERT_NOT_NULL(strstr(out, "\"result\":\"failed\",\"reason\":\"actuator_rejected\"}"));
}

TEST_CASE("the BLE report escapes a quote or a backslash in the device identifier", "[messages]")
{
    bluty_command_t command = ble_command();
    strcpy(command.device_identifier, "a\"b\\c");
    TEST_ASSERT_TRUE(bluty_ble_report(&command, BLUTY_OUTCOME_GRANTED, out));
    TEST_ASSERT_NOT_NULL(strstr(out, "\"deviceIdentifier\":\"a\\\"b\\\\c\","));
}

TEST_CASE("the longest BLE report the backend accepts fits", "[messages]")
{
    bluty_command_t command = ble_command();
    // 63 characters, all of them escaped: the most the identifier can take.
    memset(command.device_identifier, '"', BLUTY_FIELD_SIZE - 1);
    command.device_identifier[BLUTY_FIELD_SIZE - 1] = '\0';
    command.occurred_at_ms = 9007199254740991;
    TEST_ASSERT_TRUE(bluty_ble_report(&command, BLUTY_OUTCOME_ACTUATOR_UNREACHABLE, out));
    TEST_ASSERT_NOT_NULL(strstr(out, "\"occurredAt\":9007199254740991,"));
}

TEST_CASE("a BLE command the backend would refuse: no report", "[messages]")
{
    bluty_command_t command = ble_command();
    strcpy(command.membership_id, "not-a-uuid");
    TEST_ASSERT_FALSE(bluty_ble_report(&command, BLUTY_OUTCOME_GRANTED, out));

    command = ble_command();
    strcpy(command.event_id, "0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f");
    TEST_ASSERT_FALSE(bluty_ble_report(&command, BLUTY_OUTCOME_GRANTED, out));

    command = ble_command();
    strcpy(command.gate_id, "x");
    TEST_ASSERT_FALSE(bluty_ble_report(&command, BLUTY_OUTCOME_GRANTED, out));

    const char *bad_identifiers[] = {"", "tab\there", "\xc3\xb1"};
    for (size_t i = 0; i < sizeof(bad_identifiers) / sizeof(bad_identifiers[0]); i++) {
        command = ble_command();
        strcpy(command.device_identifier, bad_identifiers[i]);
        TEST_ASSERT_FALSE_MESSAGE(bluty_ble_report(&command, BLUTY_OUTCOME_GRANTED, out), bad_identifiers[i]);
    }
}
