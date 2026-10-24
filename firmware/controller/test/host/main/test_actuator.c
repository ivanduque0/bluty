#include <stdio.h>
#include <string.h>

#include "bluty_actuator.h"
#include "unity.h"

// The actuator's reference vector (firmware/actuator/test/host/main/test_api.c, computed with Python's hmac):
// key = bytes 0..31, nonce = bytes 100..115, this event id.
static const char EVENT_ID[] = "0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0";
static const char NONCE_HEX[] = "6465666768696a6b6c6d6e6f70717273";
static const char BODY[] = "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\","
                           "\"mac\":\"5a29fe1cb1d897015805e81b790b383c3edc269bbc27415ce484c5980dc96482\"}";

static uint8_t key[BLUTY_KEY_SIZE];
static char body[BLUTY_ACTUATOR_BODY_SIZE];

static void start(void)
{
    for (int i = 0; i < BLUTY_KEY_SIZE; i++) {
        key[i] = i;
    }
    memset(body, 'x', sizeof(body));
}

TEST_CASE("the open request signs the actuator's nonce and the event id: the actuator's reference vector", "[actuator]")
{
    start();
    TEST_ASSERT_TRUE(bluty_actuator_body(key, NONCE_HEX, strlen(NONCE_HEX), EVENT_ID, body));
    TEST_ASSERT_EQUAL_STRING(BODY, body);
}

TEST_CASE("the nonce is read as sent, not NUL-terminated: only its first 32 characters count when the length says so",
          "[actuator]")
{
    start();
    char answer[64];
    snprintf(answer, sizeof(answer), "%sGARBAGE", NONCE_HEX);
    TEST_ASSERT_TRUE(bluty_actuator_body(key, answer, 32, EVENT_ID, body));
    TEST_ASSERT_EQUAL_STRING(BODY, body);
}

TEST_CASE("a nonce that isn't 32 lowercase hex characters: no request", "[actuator]")
{
    const char *bad[] = {"6465666768696a6b6c6d6e6f7071727", "6465666768696a6b6c6d6e6f707172733",
                         "6465666768696A6B6C6D6E6F70717273", "6465666768696a6b6c6d6e6f7071727g", ""};
    for (size_t i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
        start();
        TEST_ASSERT_FALSE_MESSAGE(bluty_actuator_body(key, bad[i], strlen(bad[i]), EVENT_ID, body), bad[i]);
    }
}

TEST_CASE("an event id that isn't a UUID: no request (the actuator would answer 400)", "[actuator]")
{
    const char *bad[] = {"e1", "0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f", "0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f00",
                         "0b3c4d5e-6f70-4182-9394xa5b6c7d8e9f0", "0b3c4d5e-6f70-4182-9394-a5b6c7d8e9g0"};
    for (size_t i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
        start();
        TEST_ASSERT_FALSE_MESSAGE(bluty_actuator_body(key, NONCE_HEX, strlen(NONCE_HEX), bad[i], body), bad[i]);
    }
}

TEST_CASE("an event id in upper case is a UUID too, signed as it is", "[actuator]")
{
    start();
    TEST_ASSERT_TRUE(
        bluty_actuator_body(key, NONCE_HEX, strlen(NONCE_HEX), "0B3C4D5E-6F70-4182-9394-A5B6C7D8E9F0", body));
    TEST_ASSERT_NOT_NULL(strstr(body, "\"eventId\":\"0B3C4D5E-6F70-4182-9394-A5B6C7D8E9F0\""));
    TEST_ASSERT_NULL(strstr(body, "5a29fe1c"));
}
