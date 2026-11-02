#include <stdio.h>
#include <string.h>

#include "bluty_backlog.h"
#include "unity.h"

static bluty_backlog_t backlog;
static char out[BLUTY_MESSAGE_SIZE];

// The command of BLE opening `n`: its event id ends in n, so the reports can be told apart.
static bluty_command_t opening(int n)
{
    bluty_command_t command = {.direction = BLUTY_DIRECTION_EXIT, .occurred_at_ms = 1793500000000 + n};
    snprintf(command.event_id, sizeof(command.event_id), "0b3c4d5e-6f70-4182-9394-%012d", n);
    strcpy(command.gate_id, "A1B2C3D4-E5F6-4789-8ABC-DEF012345678");
    strcpy(command.membership_id, "11111111-2222-4333-8444-555555555555");
    strcpy(command.device_identifier, "a1b2c3d4e5f60718");
    return command;
}

static void push(int n)
{
    bluty_command_t command = opening(n);
    TEST_ASSERT_TRUE(bluty_backlog_push(&backlog, &command, BLUTY_OUTCOME_GRANTED));
}

// The report bluty_ble_report makes for opening `n`.
static const char *report_of(int n, bluty_outcome_t outcome)
{
    static char expected[BLUTY_MESSAGE_SIZE];
    bluty_command_t command = opening(n);
    // Kept as 16 bytes per id, so they come back in lower case.
    strcpy(command.gate_id, "a1b2c3d4-e5f6-4789-8abc-def012345678");
    TEST_ASSERT_TRUE(bluty_ble_report(&command, outcome, expected));
    return expected;
}

static uint32_t take(int expected_n)
{
    uint32_t id;
    TEST_ASSERT_TRUE(bluty_backlog_take(&backlog, out, &id));
    TEST_ASSERT_EQUAL_STRING(report_of(expected_n, BLUTY_OUTCOME_GRANTED), out);
    return id;
}

static void start(void)
{
    memset(&backlog, 0xee, sizeof(backlog));
    bluty_backlog_init(&backlog);
}

TEST_CASE("empty: nothing to send", "[backlog]")
{
    start();
    uint32_t id;
    TEST_ASSERT_EQUAL(0, bluty_backlog_count(&backlog));
    TEST_ASSERT_FALSE(bluty_backlog_take(&backlog, out, &id));
}

TEST_CASE("a report kept is the one bluty_ble_report makes, outcome included", "[backlog]")
{
    start();
    bluty_command_t command = opening(1);
    TEST_ASSERT_TRUE(bluty_backlog_push(&backlog, &command, BLUTY_OUTCOME_ACTUATOR_REJECTED));
    uint32_t id;
    TEST_ASSERT_TRUE(bluty_backlog_take(&backlog, out, &id));
    TEST_ASSERT_EQUAL_STRING(report_of(1, BLUTY_OUTCOME_ACTUATOR_REJECTED), out);
}

TEST_CASE("one at a time, oldest first: the next only after the PUBACK of the one sent", "[backlog]")
{
    start();
    push(1);
    push(2);
    push(3);
    uint32_t id = take(1);
    uint32_t other;
    TEST_ASSERT_FALSE_MESSAGE(bluty_backlog_take(&backlog, out, &other), "one is already waiting for its PUBACK");
    TEST_ASSERT_EQUAL(3, bluty_backlog_count(&backlog));

    bluty_backlog_acked(&backlog, id);
    TEST_ASSERT_EQUAL(2, bluty_backlog_count(&backlog));
    bluty_backlog_acked(&backlog, take(2));
    bluty_backlog_acked(&backlog, take(3));
    TEST_ASSERT_EQUAL(0, bluty_backlog_count(&backlog));
    TEST_ASSERT_FALSE(bluty_backlog_take(&backlog, out, &other));
}

TEST_CASE("a lost connection: the one sent is sent again, nothing is dropped", "[backlog]")
{
    start();
    push(1);
    push(2);
    take(1);
    bluty_backlog_retry(&backlog);
    TEST_ASSERT_EQUAL(2, bluty_backlog_count(&backlog));
    take(1);
}

TEST_CASE("full: the newest overwrites the oldest, and the 32 newest are sent in order", "[backlog]")
{
    start();
    for (int n = 1; n <= BLUTY_BACKLOG_CAPACITY + 3; n++) {
        push(n);
    }
    TEST_ASSERT_EQUAL(BLUTY_BACKLOG_CAPACITY, bluty_backlog_count(&backlog));
    for (int n = 4; n <= BLUTY_BACKLOG_CAPACITY + 3; n++) {
        bluty_backlog_acked(&backlog, take(n));
    }
    TEST_ASSERT_EQUAL(0, bluty_backlog_count(&backlog));
}

TEST_CASE("the one waiting for its PUBACK overwritten: its PUBACK drops nothing else", "[backlog]")
{
    start();
    for (int n = 1; n <= BLUTY_BACKLOG_CAPACITY; n++) {
        push(n);
    }
    uint32_t id = take(1);
    push(BLUTY_BACKLOG_CAPACITY + 1);
    bluty_backlog_acked(&backlog, id);
    TEST_ASSERT_EQUAL(BLUTY_BACKLOG_CAPACITY, bluty_backlog_count(&backlog));
    take(2);
}

TEST_CASE("a PUBACK for another id drops nothing", "[backlog]")
{
    start();
    push(1);
    uint32_t id = take(1);
    bluty_backlog_acked(&backlog, id + 1);
    TEST_ASSERT_EQUAL(1, bluty_backlog_count(&backlog));
    bluty_backlog_acked(&backlog, id);
    TEST_ASSERT_EQUAL(0, bluty_backlog_count(&backlog));
}

TEST_CASE("a report the backend would refuse isn't kept", "[backlog]")
{
    start();
    bluty_command_t command = opening(1);
    strcpy(command.membership_id, "not-a-uuid");
    TEST_ASSERT_FALSE(bluty_backlog_push(&backlog, &command, BLUTY_OUTCOME_GRANTED));
    command = opening(1);
    strcpy(command.device_identifier, "tab\there");
    TEST_ASSERT_FALSE(bluty_backlog_push(&backlog, &command, BLUTY_OUTCOME_GRANTED));
    TEST_ASSERT_EQUAL(0, bluty_backlog_count(&backlog));
}

TEST_CASE("the longest device identifier is kept whole", "[backlog]")
{
    start();
    bluty_command_t command = opening(1);
    memset(command.device_identifier, 'x', BLUTY_FIELD_SIZE - 1);
    command.device_identifier[BLUTY_FIELD_SIZE - 1] = '\0';
    TEST_ASSERT_TRUE(bluty_backlog_push(&backlog, &command, BLUTY_OUTCOME_GRANTED));
    uint32_t id;
    TEST_ASSERT_TRUE(bluty_backlog_take(&backlog, out, &id));
    TEST_ASSERT_NOT_NULL(strstr(out, command.device_identifier));
}
