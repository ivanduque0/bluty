#include <stdio.h>
#include <string.h>

#include "bluty_seen.h"
#include "unity.h"

static bluty_seen_t seen;

// cmd/open `n`, expiring at `expires_at_ms`.
static bluty_open_command_t command(int n, int64_t expires_at_ms)
{
    bluty_open_command_t open = {.direction = BLUTY_DIRECTION_ENTRY, .expires_at_ms = expires_at_ms};
    snprintf(open.event_id, sizeof(open.event_id), "0b3c4d5e-6f70-4182-9394-%012d", n);
    strcpy(open.gate_id, "a1b2c3d4-e5f6-4789-8abc-def012345678");
    return open;
}

static bluty_seen_result_t check(int n, int64_t expires_at_ms, int64_t now_ms, bluty_outcome_t *outcome)
{
    bluty_open_command_t open = command(n, expires_at_ms);
    return bluty_seen_check(&seen, &open, now_ms, outcome);
}

static void start(void)
{
    memset(&seen, 0xee, sizeof(seen));
    bluty_seen_init(&seen);
}

TEST_CASE("a command not seen before is new", "[seen]")
{
    start();
    bluty_outcome_t outcome;
    TEST_ASSERT_EQUAL(BLUTY_SEEN_NEW, check(1, 15000, 0, &outcome));
    TEST_ASSERT_EQUAL(BLUTY_SEEN_NEW, check(2, 15000, 0, &outcome));
}

TEST_CASE("the same event again before its outcome: pending, the gate isn't opened twice", "[seen]")
{
    start();
    bluty_outcome_t outcome;
    TEST_ASSERT_EQUAL(BLUTY_SEEN_NEW, check(1, 15000, 0, &outcome));
    TEST_ASSERT_EQUAL(BLUTY_SEEN_PENDING, check(1, 15000, 2000, &outcome));
}

TEST_CASE("the same event again after its outcome: done, with that outcome to answer again", "[seen]")
{
    start();
    bluty_outcome_t outcome;
    check(1, 15000, 0, &outcome);
    bluty_open_command_t open = command(1, 15000);
    bluty_seen_done(&seen, open.event_id, BLUTY_OUTCOME_ACTUATOR_REJECTED);

    TEST_ASSERT_EQUAL(BLUTY_SEEN_DONE, check(1, 15000, 3000, &outcome));
    TEST_ASSERT_EQUAL(BLUTY_OUTCOME_ACTUATOR_REJECTED, outcome);
}

TEST_CASE("the event id is compared in either case, as the backend sends a UUID", "[seen]")
{
    start();
    bluty_outcome_t outcome;
    check(1, 15000, 0, &outcome);
    bluty_open_command_t upper = command(1, 15000);
    for (char *c = upper.event_id; *c != '\0'; c++) {
        *c = (char)(*c >= 'a' && *c <= 'f' ? *c - 'a' + 'A' : *c);
    }
    TEST_ASSERT_EQUAL(BLUTY_SEEN_PENDING, bluty_seen_check(&seen, &upper, 1000, &outcome));
}

TEST_CASE("full of commands still in their window: the oldest is forgotten for the new one", "[seen]")
{
    start();
    bluty_outcome_t outcome;
    for (int n = 1; n <= BLUTY_SEEN_CAPACITY; n++) {
        TEST_ASSERT_EQUAL(BLUTY_SEEN_NEW, check(n, 15000, n, &outcome));
    }
    TEST_ASSERT_EQUAL(BLUTY_SEEN_NEW, check(BLUTY_SEEN_CAPACITY + 1, 15000, 100, &outcome));
    // The newest ones are still remembered; the oldest isn't.
    TEST_ASSERT_EQUAL(BLUTY_SEEN_PENDING, check(2, 15000, 200, &outcome));
    TEST_ASSERT_EQUAL(BLUTY_SEEN_PENDING, check(BLUTY_SEEN_CAPACITY + 1, 15000, 200, &outcome));
    TEST_ASSERT_EQUAL(BLUTY_SEEN_NEW, check(1, 15000, 300, &outcome));
}

TEST_CASE("full: an expired command makes room before any one still in its window", "[seen]")
{
    start();
    bluty_outcome_t outcome;
    // The 4th expires first; the others stay in their window.
    for (int n = 1; n <= BLUTY_SEEN_CAPACITY; n++) {
        check(n, n == 4 ? 1000 : 15000, 0, &outcome);
    }
    TEST_ASSERT_EQUAL(BLUTY_SEEN_NEW, check(BLUTY_SEEN_CAPACITY + 1, 20000, 2000, &outcome));
    TEST_ASSERT_EQUAL(BLUTY_SEEN_PENDING, check(1, 15000, 2000, &outcome));
}

TEST_CASE("an outcome for an event it doesn't remember changes nothing", "[seen]")
{
    start();
    bluty_outcome_t outcome;
    check(1, 15000, 0, &outcome);
    bluty_open_command_t other = command(2, 15000);
    bluty_seen_done(&seen, other.event_id, BLUTY_OUTCOME_GRANTED);
    TEST_ASSERT_EQUAL(BLUTY_SEEN_PENDING, check(1, 15000, 1000, &outcome));
    TEST_ASSERT_EQUAL(BLUTY_SEEN_NEW, check(2, 15000, 1000, &outcome));
}
