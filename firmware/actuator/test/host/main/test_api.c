#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "actuator_api.h"
#include "psa_ports.h"
#include "unity.h"

// Reference vector, computed with Python's hmac (and checked again in T5f from the controller's side):
// key = bytes 0..31, nonce = bytes 100..115, this event id.
static const char EVENT_ID[] = "0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0";
static const char NONCE_HEX[] = "6465666768696a6b6c6d6e6f70717273";
static const char MAC_HEX[] = "5a29fe1cb1d897015805e81b790b383c3edc269bbc27415ce484c5980dc96482";

// Two controllers: 192.168.10.10 with key 0..31, 192.168.10.11 with key 32..63.
static const uint32_t CONTROLLER_A = 0xC0A80A0A;
static const uint32_t CONTROLLER_B = 0xC0A80A0B;
static const uint32_t STRANGER = 0xC0A80A63;
static const uint32_t PULSE_MS = 1000;

static actuator_api_t api;
static uint8_t key_a[ACTUATOR_KEY_SIZE];
static uint8_t key_b[ACTUATOR_KEY_SIZE];
static uint8_t next_random;
static bool hmac_fails;

// Counts up from 100, so the first nonce is bytes 100..115 and the next ones differ.
static void counting_random(uint8_t *out, size_t length)
{
    for (size_t i = 0; i < length; i++) {
        out[i] = next_random++;
    }
}

static bool test_hmac(const uint8_t key[ACTUATOR_KEY_SIZE], const uint8_t *message, size_t length,
                      uint8_t mac[ACTUATOR_MAC_SIZE])
{
    return !hmac_fails && psa_hmac_sha256(key, message, length, mac);
}

static void start(void)
{
    static const actuator_ports_t ports = {.random = counting_random, .hmac_sha256 = test_hmac};
    for (int i = 0; i < ACTUATOR_KEY_SIZE; i++) {
        key_a[i] = i;
        key_b[i] = 32 + i;
    }
    next_random = 100;
    hmac_fails = false;
    actuator_api_init(&api, &ports, PULSE_MS);
    TEST_ASSERT_TRUE(actuator_api_add_controller(&api, CONTROLLER_A, key_a));
    TEST_ASSERT_TRUE(actuator_api_add_controller(&api, CONTROLLER_B, key_b));
}

static void hex(const uint8_t *bytes, size_t length, char *out)
{
    for (size_t i = 0; i < length; i++) {
        sprintf(out + 2 * i, "%02x", bytes[i]);
    }
}

static void unhex(const char *text, uint8_t *out)
{
    for (size_t i = 0; text[2 * i] != '\0'; i++) {
        unsigned value;
        sscanf(text + 2 * i, "%2x", &value);
        out[i] = (uint8_t)value;
    }
}

// The body a controller with `key` sends for `event_id` after getting `nonce_hex`.
static char *body_for(const char *nonce_hex, const uint8_t *key, const char *event_id)
{
    static char body[160];
    uint8_t message[ACTUATOR_NONCE_SIZE + ACTUATOR_EVENT_ID_LENGTH];
    unhex(nonce_hex, message);
    memcpy(message + ACTUATOR_NONCE_SIZE, event_id, ACTUATOR_EVENT_ID_LENGTH);
    uint8_t mac[ACTUATOR_MAC_SIZE];
    TEST_ASSERT_TRUE(psa_hmac_sha256(key, message, sizeof(message), mac));
    char mac_hex[ACTUATOR_MAC_SIZE * 2 + 1];
    hex(mac, sizeof(mac), mac_hex);
    snprintf(body, sizeof(body), "{\"eventId\":\"%s\",\"mac\":\"%s\"}", event_id, mac_hex);
    return body;
}

// Asks for a nonce as `ip` and builds the body a controller with `key` sends for `event_id`.
static char *signed_body(uint32_t ip, const uint8_t *key, const char *event_id, int64_t now_ms)
{
    char nonce_hex[ACTUATOR_NONCE_TEXT_SIZE];
    TEST_ASSERT_EQUAL(ACTUATOR_NONCE_ISSUED, actuator_api_nonce(&api, ip, now_ms, nonce_hex));
    return body_for(nonce_hex, key, event_id);
}

static actuator_status_t open_as(uint32_t ip, const char *body, int64_t now_ms)
{
    return actuator_api_open(&api, ip, body, now_ms);
}

TEST_CASE("the reference vector opens: the nonce is the random bytes in hex and the MAC covers it and the event id",
          "[api]")
{
    start();
    char nonce[ACTUATOR_NONCE_TEXT_SIZE];
    TEST_ASSERT_EQUAL(ACTUATOR_NONCE_ISSUED, actuator_api_nonce(&api, CONTROLLER_A, 1000, nonce));
    TEST_ASSERT_EQUAL_STRING(NONCE_HEX, nonce);

    char body[160];
    snprintf(body, sizeof(body), "{\"eventId\":\"%s\",\"mac\":\"%s\"}", EVENT_ID, MAC_HEX);
    TEST_ASSERT_EQUAL(ACTUATOR_OPENED, open_as(CONTROLLER_A, body, 1500));
}

TEST_CASE("an IP that isn't one of its controllers gets 403 and never a nonce", "[api]")
{
    start();
    char nonce[ACTUATOR_NONCE_TEXT_SIZE] = "";
    TEST_ASSERT_EQUAL(ACTUATOR_FORBIDDEN, actuator_api_nonce(&api, STRANGER, 0, nonce));
    TEST_ASSERT_EQUAL_STRING("", nonce);
    TEST_ASSERT_EQUAL(100, next_random);

    TEST_ASSERT_EQUAL(ACTUATOR_FORBIDDEN, open_as(STRANGER, "{}", 0));
}

TEST_CASE("each controller signs with its own key", "[api]")
{
    start();
    TEST_ASSERT_EQUAL(ACTUATOR_OPENED, open_as(CONTROLLER_B, signed_body(CONTROLLER_B, key_b, EVENT_ID, 0), 0));
}

TEST_CASE("a body that isn't JSON with both fields well formed gets 400", "[api]")
{
    static const char *const bad[] = {
        "",
        "not json",
        "[]",
        "{\"mac\":\"5a29fe1cb1d897015805e81b790b383c3edc269bbc27415ce484c5980dc96482\"}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\"}",
        "{\"eventId\":7,\"mac\":\"5a29fe1cb1d897015805e81b790b383c3edc269bbc27415ce484c5980dc96482\"}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f\",\"mac\":"
        "\"5a29fe1cb1d897015805e81b790b383c3edc269bbc27415ce484c5980dc96482\"}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f00\",\"mac\":"
        "\"5a29fe1cb1d897015805e81b790b383c3edc269bbc27415ce484c5980dc96482\"}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394xa5b6c7d8e9f0\",\"mac\":"
        "\"5a29fe1cb1d897015805e81b790b383c3edc269bbc27415ce484c5980dc96482\"}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9g0\",\"mac\":"
        "\"5a29fe1cb1d897015805e81b790b383c3edc269bbc27415ce484c5980dc96482\"}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\",\"mac\":"
        "\"5a29fe1cb1d897015805e81b790b383c3edc269bbc27415ce484c5980dc9648\"}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\",\"mac\":"
        "\"5A29FE1CB1D897015805E81B790B383C3EDC269BBC27415CE484C5980DC96482\"}",
        "{\"eventId\":\"0b3c4d5e-6f70-4182-9394-a5b6c7d8e9f0\",\"mac\":"
        "\"5a29fe1cb1d897015805e81b790b383c3edc269bbc27415ce484c5980dc9648z\"}",
        NULL, // unreadable, e.g. too long
    };
    for (size_t i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
        start();
        char nonce[ACTUATOR_NONCE_TEXT_SIZE];
        TEST_ASSERT_EQUAL(ACTUATOR_NONCE_ISSUED, actuator_api_nonce(&api, CONTROLLER_A, 0, nonce));
        TEST_ASSERT_EQUAL_MESSAGE(ACTUATOR_BAD_REQUEST, open_as(CONTROLLER_A, bad[i], 0), bad[i]);
    }
}

TEST_CASE("anything after the JSON object, even after a correctly signed one, gets 400", "[api]")
{
    start();
    char body[200];
    snprintf(body, sizeof(body), "%sjunk", signed_body(CONTROLLER_A, key_a, EVENT_ID, 0));
    TEST_ASSERT_EQUAL(ACTUATOR_BAD_REQUEST, open_as(CONTROLLER_A, body, 0));
}

TEST_CASE("an event id in upper case is a UUID too: the MAC covers its exact characters", "[api]")
{
    start();
    const char *body = signed_body(CONTROLLER_A, key_a, "0B3C4D5E-6F70-4182-9394-A5B6C7D8E9F0", 0);
    TEST_ASSERT_EQUAL(ACTUATOR_OPENED, open_as(CONTROLLER_A, body, 0));
}

TEST_CASE("without a nonce from that controller it's 409", "[api]")
{
    start();
    char body[160];
    snprintf(body, sizeof(body), "{\"eventId\":\"%s\",\"mac\":\"%s\"}", EVENT_ID, MAC_HEX);
    TEST_ASSERT_EQUAL(ACTUATOR_NO_NONCE, open_as(CONTROLLER_A, body, 0));

    // Another controller's nonce doesn't count.
    char nonce[ACTUATOR_NONCE_TEXT_SIZE];
    TEST_ASSERT_EQUAL(ACTUATOR_NONCE_ISSUED, actuator_api_nonce(&api, CONTROLLER_B, 0, nonce));
    TEST_ASSERT_EQUAL(ACTUATOR_NO_NONCE, open_as(CONTROLLER_A, body, 0));
}

TEST_CASE("a nonce lasts less than 5 seconds", "[api]")
{
    start();
    TEST_ASSERT_EQUAL(ACTUATOR_OPENED,
                      open_as(CONTROLLER_A, signed_body(CONTROLLER_A, key_a, EVENT_ID, 10000), 10000 + 4999));
    start();
    TEST_ASSERT_EQUAL(ACTUATOR_NO_NONCE,
                      open_as(CONTROLLER_A, signed_body(CONTROLLER_A, key_a, EVENT_ID, 10000), 10000 + 5000));
}

TEST_CASE("a nonce is single use, whatever the answer", "[api]")
{
    start();
    char *body = signed_body(CONTROLLER_A, key_a, EVENT_ID, 0);
    TEST_ASSERT_EQUAL(ACTUATOR_OPENED, open_as(CONTROLLER_A, body, 0));
    TEST_ASSERT_EQUAL(ACTUATOR_NO_NONCE, open_as(CONTROLLER_A, body, 2000));

    // Spent by a 400 ...
    start();
    body = signed_body(CONTROLLER_A, key_a, EVENT_ID, 0);
    TEST_ASSERT_EQUAL(ACTUATOR_BAD_REQUEST, open_as(CONTROLLER_A, "{}", 0));
    TEST_ASSERT_EQUAL(ACTUATOR_NO_NONCE, open_as(CONTROLLER_A, body, 0));

    // ... and by a 401.
    start();
    char nonce[ACTUATOR_NONCE_TEXT_SIZE];
    TEST_ASSERT_EQUAL(ACTUATOR_NONCE_ISSUED, actuator_api_nonce(&api, CONTROLLER_A, 0, nonce));
    TEST_ASSERT_EQUAL(ACTUATOR_BAD_MAC, open_as(CONTROLLER_A, body_for(nonce, key_b, EVENT_ID), 0));
    TEST_ASSERT_EQUAL(ACTUATOR_NO_NONCE, open_as(CONTROLLER_A, body_for(nonce, key_a, EVENT_ID), 0));
}

TEST_CASE("a MAC that doesn't match gets 401: another key, a flipped bit, a replaced nonce", "[api]")
{
    start();
    TEST_ASSERT_EQUAL(ACTUATOR_BAD_MAC, open_as(CONTROLLER_A, signed_body(CONTROLLER_A, key_b, EVENT_ID, 0), 0));

    start();
    char body[160];
    char nonce[ACTUATOR_NONCE_TEXT_SIZE];
    actuator_api_nonce(&api, CONTROLLER_A, 0, nonce);
    snprintf(body, sizeof(body), "{\"eventId\":\"%s\",\"mac\":\"%.63s3\"}", EVENT_ID, MAC_HEX);
    TEST_ASSERT_EQUAL(ACTUATOR_BAD_MAC, open_as(CONTROLLER_A, body, 0));

    // A new GET /nonce replaces that controller's previous one.
    start();
    actuator_api_nonce(&api, CONTROLLER_A, 0, nonce);
    actuator_api_nonce(&api, CONTROLLER_A, 0, nonce);
    snprintf(body, sizeof(body), "{\"eventId\":\"%s\",\"mac\":\"%s\"}", EVENT_ID, MAC_HEX);
    TEST_ASSERT_EQUAL(ACTUATOR_BAD_MAC, open_as(CONTROLLER_A, body, 0));
}

TEST_CASE("two controllers keep their own nonces", "[api]")
{
    start();
    char *body_a = strdup(signed_body(CONTROLLER_A, key_a, EVENT_ID, 0));
    char *body_b = strdup(signed_body(CONTROLLER_B, key_b, EVENT_ID, 0));
    TEST_ASSERT_EQUAL(ACTUATOR_OPENED, open_as(CONTROLLER_A, body_a, 0));
    TEST_ASSERT_EQUAL(ACTUATOR_OPENED, open_as(CONTROLLER_B, body_b, PULSE_MS));
    free(body_a);
    free(body_b);
}

TEST_CASE("while the relay pulses another open gets 423 and its nonce is spent", "[api]")
{
    start();
    TEST_ASSERT_EQUAL(ACTUATOR_OPENED, open_as(CONTROLLER_A, signed_body(CONTROLLER_A, key_a, EVENT_ID, 0), 0));
    char *body = signed_body(CONTROLLER_B, key_b, EVENT_ID, 100);
    TEST_ASSERT_EQUAL(ACTUATOR_BUSY, open_as(CONTROLLER_B, body, PULSE_MS - 1));
    TEST_ASSERT_EQUAL(ACTUATOR_NO_NONCE, open_as(CONTROLLER_B, body, PULSE_MS));

    TEST_ASSERT_EQUAL(ACTUATOR_OPENED,
                      open_as(CONTROLLER_B, signed_body(CONTROLLER_B, key_b, EVENT_ID, PULSE_MS), PULSE_MS));
}

TEST_CASE("the checks go in the ADR's order: IP, body, nonce, MAC, relay", "[api]")
{
    // A stranger with a bad body: 403.
    start();
    TEST_ASSERT_EQUAL(ACTUATOR_FORBIDDEN, open_as(STRANGER, "not json", 0));

    // A bad body without a nonce: 400.
    start();
    TEST_ASSERT_EQUAL(ACTUATOR_BAD_REQUEST, open_as(CONTROLLER_A, "not json", 0));

    // A wrong MAC without a nonce: 409.
    start();
    char body[160];
    snprintf(body, sizeof(body), "{\"eventId\":\"%s\",\"mac\":\"%064d\"}", EVENT_ID, 0);
    TEST_ASSERT_EQUAL(ACTUATOR_NO_NONCE, open_as(CONTROLLER_A, body, 0));

    // A wrong MAC while the relay pulses: 401.
    start();
    TEST_ASSERT_EQUAL(ACTUATOR_OPENED, open_as(CONTROLLER_A, signed_body(CONTROLLER_A, key_a, EVENT_ID, 0), 0));
    TEST_ASSERT_EQUAL(ACTUATOR_BAD_MAC, open_as(CONTROLLER_B, signed_body(CONTROLLER_B, key_a, EVENT_ID, 0), 1));
}

TEST_CASE("when the MAC can't be computed it's 500 and the relay stays still", "[api]")
{
    start();
    char *body = signed_body(CONTROLLER_A, key_a, EVENT_ID, 0);
    hmac_fails = true;
    TEST_ASSERT_EQUAL(ACTUATOR_FAILED, open_as(CONTROLLER_A, body, 0));
    hmac_fails = false;
    TEST_ASSERT_EQUAL(ACTUATOR_OPENED, open_as(CONTROLLER_B, signed_body(CONTROLLER_B, key_b, EVENT_ID, 0), 0));
}

TEST_CASE("it tells its controllers' IPs from any other, without touching their nonces", "[api]")
{
    start();
    char *body = signed_body(CONTROLLER_A, key_a, EVENT_ID, 0);
    TEST_ASSERT_TRUE(actuator_api_is_controller(&api, CONTROLLER_A));
    TEST_ASSERT_TRUE(actuator_api_is_controller(&api, CONTROLLER_B));
    TEST_ASSERT_FALSE(actuator_api_is_controller(&api, STRANGER));
    TEST_ASSERT_FALSE(actuator_api_is_controller(&api, 0));
    TEST_ASSERT_EQUAL(ACTUATOR_OPENED, open_as(CONTROLLER_A, body, 0));
}

TEST_CASE("it takes at most 8 controllers", "[api]")
{
    start();
    for (uint32_t i = 2; i < ACTUATOR_MAX_CONTROLLERS; i++) {
        TEST_ASSERT_TRUE(actuator_api_add_controller(&api, CONTROLLER_A + i, key_a));
    }
    TEST_ASSERT_FALSE(actuator_api_add_controller(&api, CONTROLLER_A + 8, key_a));
}
