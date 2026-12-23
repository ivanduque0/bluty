#include <stdio.h>
#include <string.h>

#include "bluty_protocol.h"
#include "psa/crypto.h"
#include "unity.h"

// The app's reference vectors (mobile/test/features/opening/ble_protocol_test.dart): key = bytes 0..31,
// nonce = bytes 100..115, this exact body and its command MAC, and the Result tags for that command.
static const char BODY[] = "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"9774d56d682e549c\","
                           "\"direction\":\"entry\",\"occurredAt\":1792473066221,\"eventId\":\"e1\"}";
static const char COMMAND_MAC[] = "187ec27341c0ae25e88b95031bca4d344bef9538654af2e8298d2ba194163d07";
static const char OK_TAG[] = "1a6d6452504af817d79e19337d37526c";
static const char BAD_HMAC_TAG[] = "d6279e885220d7781be00d6473e207af";
static const char NONCE_EXPIRED_TAG[] = "cefa8b8520aabbe3ce6baef3056ea226";
static const char ZERO_NONCE_EXPIRED_TAG[] = "c38a95a59cf2b1b4baa0ed4803787d81";

static const char *const GATES[] = {"g7", "g1"};
static const uint8_t ZERO_NONCE[BLUTY_NONCE_SIZE] = {0};

static uint8_t key[BLUTY_KEY_SIZE];
static uint8_t nonce_bytes[BLUTY_NONCE_SIZE];
static bluty_controller_t controller;
static bluty_nonce_t nonce;
static bluty_command_t fields;
static bluty_exchange_t exchange;
static uint8_t result[BLUTY_RESULT_SIZE];

static void set_up(void)
{
    for (int i = 0; i < BLUTY_KEY_SIZE; i++) {
        key[i] = i;
    }
    for (int i = 0; i < BLUTY_NONCE_SIZE; i++) {
        nonce_bytes[i] = 100 + i;
    }
    controller = (bluty_controller_t){.key = key, .gate_ids = GATES, .gate_count = 2};
    bluty_nonce_clear(&nonce);
    memset(&fields, 0, sizeof(fields));
    memset(result, 0xee, sizeof(result));
}

static void from_hex(const char *hex, uint8_t *out)
{
    for (size_t i = 0; i < strlen(hex) / 2; i++) {
        sscanf(hex + 2 * i, "%2hhx", &out[i]);
    }
}

// The test's own HMAC-SHA256, straight from PSA: the expected values don't come from the code under test.
static void hmac(const uint8_t *k, const uint8_t *message, size_t length, uint8_t out[32])
{
    TEST_ASSERT_EQUAL(PSA_SUCCESS, psa_crypto_init());
    psa_key_attributes_t attributes = PSA_KEY_ATTRIBUTES_INIT;
    psa_set_key_type(&attributes, PSA_KEY_TYPE_HMAC);
    psa_set_key_algorithm(&attributes, PSA_ALG_HMAC(PSA_ALG_SHA_256));
    psa_set_key_usage_flags(&attributes, PSA_KEY_USAGE_SIGN_MESSAGE);
    psa_key_id_t id;
    TEST_ASSERT_EQUAL(PSA_SUCCESS, psa_import_key(&attributes, k, BLUTY_KEY_SIZE, &id));
    size_t mac_length;
    TEST_ASSERT_EQUAL(PSA_SUCCESS,
                      psa_mac_compute(id, PSA_ALG_HMAC(PSA_ALG_SHA_256), message, length, out, 32, &mac_length));
    psa_destroy_key(id);
}

// version ‖ body ‖ HMAC(key, nonce ‖ version ‖ body), as the app builds it.
static size_t signed_command(uint8_t version, const char *body, const uint8_t n[BLUTY_NONCE_SIZE], uint8_t *out)
{
    uint8_t message[600];
    size_t body_length = strlen(body);
    memcpy(message, n, BLUTY_NONCE_SIZE);
    message[BLUTY_NONCE_SIZE] = version;
    memcpy(message + BLUTY_NONCE_SIZE + 1, body, body_length);
    out[0] = version;
    memcpy(out + 1, body, body_length);
    hmac(key, message, BLUTY_NONCE_SIZE + 1 + body_length, out + 1 + body_length);
    return 1 + body_length + BLUTY_MAC_SIZE;
}

static void expected_result(uint8_t status, const uint8_t n[BLUTY_NONCE_SIZE], const uint8_t command_mac[32],
                            uint8_t out[BLUTY_RESULT_SIZE])
{
    uint8_t message[BLUTY_NONCE_SIZE + 2 + BLUTY_MAC_SIZE];
    uint8_t mac[32];
    memcpy(message, n, BLUTY_NONCE_SIZE);
    message[BLUTY_NONCE_SIZE] = 0x00;
    message[BLUTY_NONCE_SIZE + 1] = status;
    memcpy(message + BLUTY_NONCE_SIZE + 2, command_mac, BLUTY_MAC_SIZE);
    hmac(key, message, sizeof(message), mac);
    out[0] = status;
    memcpy(out + 1, mac, BLUTY_RESULT_SIZE - 1);
}

static void assert_result(uint8_t status, const char *tag_hex)
{
    uint8_t expected[BLUTY_RESULT_SIZE] = {status};
    from_hex(tag_hex, expected + 1);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(expected, result, BLUTY_RESULT_SIZE);
}

static void handle(const uint8_t *command, size_t length, int64_t now_ms)
{
    TEST_ASSERT_TRUE(bluty_handle_command(&controller, &nonce, command, length, now_ms, &fields, &exchange, result));
}

// A body signed with the read nonce: the answer is `status`, signed with that nonce and the command's MAC.
static void assert_body_answer(const char *body, uint8_t status)
{
    uint8_t command[600];
    uint8_t expected[BLUTY_RESULT_SIZE];
    bluty_nonce_issue(&nonce, nonce_bytes, 0);
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, body, nonce_bytes, command);
    handle(command, length, 1000);
    expected_result(status, nonce_bytes, command + length - BLUTY_MAC_SIZE, expected);
    TEST_ASSERT_EQUAL_HEX8_ARRAY_MESSAGE(expected, result, BLUTY_RESULT_SIZE, body);
}

TEST_CASE("an accepted command is answered later with what the actuator did, signed for that exchange", "[protocol]")
{
    set_up();
    uint8_t command[300];
    uint8_t expected[BLUTY_RESULT_SIZE];
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);
    bluty_nonce_issue(&nonce, nonce_bytes, 0);
    handle(command, length, 0);
    TEST_ASSERT_EQUAL_HEX8(BLUTY_STATUS_OK, result[0]);

    // A new nonce in between must not change it.
    const uint8_t other[BLUTY_NONCE_SIZE] = {9};
    bluty_nonce_issue(&nonce, other, 1);
    const uint8_t statuses[] = {0x00, 0x05, 0x06};
    const bluty_status_t names[] = {BLUTY_STATUS_OK, BLUTY_STATUS_ACTUATOR_UNREACHABLE, BLUTY_STATUS_ACTUATOR_REJECTED};
    for (size_t i = 0; i < 3; i++) {
        TEST_ASSERT_TRUE(bluty_answer(&controller, &exchange, names[i], result));
        expected_result(statuses[i], nonce_bytes, command + length - BLUTY_MAC_SIZE, expected);
        TEST_ASSERT_EQUAL_HEX8_ARRAY(expected, result, BLUTY_RESULT_SIZE);
    }
}

TEST_CASE("the app's command, with a fresh nonce and one of its gates: ok, with the app's tag", "[protocol]")
{
    set_up();
    uint8_t command[300];
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);
    uint8_t mac[32];
    from_hex(COMMAND_MAC, mac);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(mac, command + length - 32, 32);

    bluty_nonce_issue(&nonce, nonce_bytes, 5000);
    handle(command, length, 5000);

    assert_result(BLUTY_STATUS_OK, OK_TAG);
    TEST_ASSERT_EQUAL_STRING("g1", fields.gate_id);
    TEST_ASSERT_EQUAL_STRING("m1", fields.membership_id);
    TEST_ASSERT_EQUAL_STRING("9774d56d682e549c", fields.device_identifier);
    TEST_ASSERT_EQUAL(BLUTY_DIRECTION_ENTRY, fields.direction);
    TEST_ASSERT_TRUE(fields.occurred_at_ms == 1792473066221LL);
    TEST_ASSERT_EQUAL_STRING("e1", fields.event_id);
}

TEST_CASE("a body changed after signing: bad_hmac, with the app's tag", "[protocol]")
{
    set_up();
    uint8_t command[300];
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);
    command[13] = '7'; // "g1" -> "g7": another of its gates, but not what was signed
    bluty_nonce_issue(&nonce, nonce_bytes, 0);

    handle(command, length, 1000);

    assert_result(BLUTY_STATUS_BAD_HMAC, BAD_HMAC_TAG);
}

TEST_CASE("a command signed with another key: bad_hmac", "[protocol]")
{
    set_up();
    uint8_t command[300];
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);
    uint8_t other_key[BLUTY_KEY_SIZE] = {0};
    controller.key = other_key;
    bluty_nonce_issue(&nonce, nonce_bytes, 0);

    handle(command, length, 1000);

    TEST_ASSERT_EQUAL_HEX8(BLUTY_STATUS_BAD_HMAC, result[0]);
}

TEST_CASE("no nonce read on this connection: nonce_expired, signed with a zero nonce (the app's tag)", "[protocol]")
{
    set_up();
    uint8_t command[300];
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);

    handle(command, length, 1000);

    assert_result(BLUTY_STATUS_NONCE_EXPIRED, ZERO_NONCE_EXPIRED_TAG);
}

TEST_CASE("a nonce is valid for less than 10 s: at 9999 ms ok, at 10000 ms nonce_expired (the app's tag)", "[protocol]")
{
    set_up();
    uint8_t command[300];
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);

    bluty_nonce_issue(&nonce, nonce_bytes, 2000);
    handle(command, length, 2000 + 9999);
    assert_result(BLUTY_STATUS_OK, OK_TAG);

    bluty_nonce_issue(&nonce, nonce_bytes, 2000);
    handle(command, length, 2000 + 10000);
    assert_result(BLUTY_STATUS_NONCE_EXPIRED, NONCE_EXPIRED_TAG);
}

TEST_CASE("a nonce is used once: the same command again gets nonce_expired, signed with a zero nonce", "[protocol]")
{
    set_up();
    uint8_t command[300];
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);
    bluty_nonce_issue(&nonce, nonce_bytes, 0);
    handle(command, length, 1000);
    assert_result(BLUTY_STATUS_OK, OK_TAG);

    handle(command, length, 1001);

    assert_result(BLUTY_STATUS_NONCE_EXPIRED, ZERO_NONCE_EXPIRED_TAG);
}

TEST_CASE("the nonce is forgotten whatever the answer: a good command after a rejected one gets nonce_expired",
          "[protocol]")
{
    set_up();
    uint8_t command[300];
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);
    bluty_nonce_issue(&nonce, nonce_bytes, 0);
    command[length - 1] ^= 1;
    handle(command, length, 1000);
    TEST_ASSERT_EQUAL_HEX8(BLUTY_STATUS_BAD_HMAC, result[0]);

    command[length - 1] ^= 1;
    handle(command, length, 1001);

    assert_result(BLUTY_STATUS_NONCE_EXPIRED, ZERO_NONCE_EXPIRED_TAG);
}

TEST_CASE("a new read replaces the nonce: a command signed with the previous one gets bad_hmac, signed with the "
          "new one",
          "[protocol]")
{
    set_up();
    uint8_t command[300];
    uint8_t newer[BLUTY_NONCE_SIZE];
    uint8_t expected[BLUTY_RESULT_SIZE];
    memset(newer, 0x42, sizeof(newer));
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);
    bluty_nonce_issue(&nonce, nonce_bytes, 0);
    bluty_nonce_issue(&nonce, newer, 100);

    handle(command, length, 1000);

    expected_result(BLUTY_STATUS_BAD_HMAC, newer, command + length - 32, expected);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(expected, result, BLUTY_RESULT_SIZE);
}

TEST_CASE("a gate this controller doesn't drive: unknown_gate", "[protocol]")
{
    set_up();
    assert_body_answer("{\"gateId\":\"g2\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\","
                       "\"occurredAt\":1792473066221,\"eventId\":\"e1\"}",
                       BLUTY_STATUS_UNKNOWN_GATE);
}

TEST_CASE("a gate id that only starts like one of its gates: unknown_gate", "[protocol]")
{
    set_up();
    assert_body_answer("{\"gateId\":\"g10\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\","
                       "\"occurredAt\":1792473066221,\"eventId\":\"e1\"}",
                       BLUTY_STATUS_UNKNOWN_GATE);
}

TEST_CASE("an unknown version, properly signed: bad_request", "[protocol]")
{
    set_up();
    uint8_t versions[] = {0x00, 0x02, 0xff};
    for (size_t i = 0; i < sizeof(versions); i++) {
        uint8_t command[300];
        uint8_t expected[BLUTY_RESULT_SIZE];
        bluty_nonce_issue(&nonce, nonce_bytes, 0);
        size_t length = signed_command(versions[i], BODY, nonce_bytes, command);
        handle(command, length, 1000);
        expected_result(BLUTY_STATUS_BAD_REQUEST, nonce_bytes, command + length - 32, expected);
        TEST_ASSERT_EQUAL_HEX8_ARRAY(expected, result, BLUTY_RESULT_SIZE);
    }
}

TEST_CASE("shorter than 1 + 2 + 32 bytes: bad_request; the command MAC is its last 32 bytes, or zeros under 32",
          "[protocol]")
{
    set_up();
    uint8_t command[34];
    uint8_t expected[BLUTY_RESULT_SIZE];
    uint8_t zeros[32] = {0};
    command[0] = BLUTY_PROTOCOL_VERSION;
    command[1] = '{';
    memset(command + 2, 0xaa, 32);

    bluty_nonce_issue(&nonce, nonce_bytes, 0);
    handle(command, 34, 1000);
    expected_result(BLUTY_STATUS_BAD_REQUEST, nonce_bytes, command + 2, expected);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(expected, result, BLUTY_RESULT_SIZE);

    bluty_nonce_issue(&nonce, nonce_bytes, 0);
    handle(command, 31, 1000);
    expected_result(BLUTY_STATUS_BAD_REQUEST, nonce_bytes, zeros, expected);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(expected, result, BLUTY_RESULT_SIZE);

    bluty_nonce_issue(&nonce, nonce_bytes, 0);
    handle(command, 0, 1000);
    expected_result(BLUTY_STATUS_BAD_REQUEST, nonce_bytes, zeros, expected);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(expected, result, BLUTY_RESULT_SIZE);
}

TEST_CASE("the smallest command, {} properly signed, passes the length check and fails as a body", "[protocol]")
{
    set_up();
    assert_body_answer("{}", BLUTY_STATUS_BAD_REQUEST);
}

TEST_CASE("a body that isn't a JSON object, properly signed: bad_request", "[protocol]")
{
    set_up();
    const char *bodies[] = {"{\"gateId\":", "[]", "\"g1\"", "null", "{\"gateId\":\"g1\"} trailing", "not json"};
    for (size_t i = 0; i < sizeof(bodies) / sizeof(bodies[0]); i++) {
        assert_body_answer(bodies[i], BLUTY_STATUS_BAD_REQUEST);
    }
}

TEST_CASE("each field is required: a body without one gets bad_request", "[protocol]")
{
    set_up();
    const char *bodies[] = {
        "{\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\",\"occurredAt\":1,\"eventId\":\"e1\"}",
        "{\"gateId\":\"g1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\",\"occurredAt\":1,\"eventId\":\"e1\"}",
        "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"direction\":\"entry\",\"occurredAt\":1,\"eventId\":\"e1\"}",
        "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"occurredAt\":1,\"eventId\":\"e1\"}",
        "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\",\"eventId\":\"e1\"}",
        "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\",\"occurredAt\":1}",
    };
    for (size_t i = 0; i < sizeof(bodies) / sizeof(bodies[0]); i++) {
        assert_body_answer(bodies[i], BLUTY_STATUS_BAD_REQUEST);
    }
}

TEST_CASE("a field of the wrong type or value: bad_request", "[protocol]")
{
    set_up();
    const char *bodies[] = {
        // gateId a number
        "{\"gateId\":1,\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\",\"occurredAt\":1,"
        "\"eventId\":\"e1\"}",
        // direction neither entry nor exit
        "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"in\",\"occurredAt\":1,"
        "\"eventId\":\"e1\"}",
        // occurredAt a string
        "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\","
        "\"occurredAt\":\"1792473066221\",\"eventId\":\"e1\"}",
        // occurredAt not an integer
        "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\","
        "\"occurredAt\":1.5,\"eventId\":\"e1\"}",
        // occurredAt negative
        "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\","
        "\"occurredAt\":-1,\"eventId\":\"e1\"}",
        // occurredAt beyond what a double holds exactly
        "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\","
        "\"occurredAt\":1e300,\"eventId\":\"e1\"}",
        // eventId longer than BLUTY_FIELD_SIZE - 1
        "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\",\"occurredAt\":1,"
        "\"eventId\":\"0123456789012345678901234567890123456789012345678901234567890123\"}",
    };
    for (size_t i = 0; i < sizeof(bodies) / sizeof(bodies[0]); i++) {
        assert_body_answer(bodies[i], BLUTY_STATUS_BAD_REQUEST);
    }
}

TEST_CASE("any key order and spacing, unknown fields ignored, \"exit\", a 36-character id: ok", "[protocol]")
{
    set_up();
    assert_body_answer("{ \"eventId\" : \"3d2f0000-0000-4000-8000-000000000000\", \"future\": {\"x\": [1, 2]},\n"
                       "  \"occurredAt\": 1792473066221, \"direction\": \"exit\", \"gateId\": \"g7\",\n"
                       "  \"deviceIdentifier\": \"d\", \"membershipId\": \"m1\" }",
                       BLUTY_STATUS_OK);
    TEST_ASSERT_EQUAL_STRING("g7", fields.gate_id);
    TEST_ASSERT_EQUAL(BLUTY_DIRECTION_EXIT, fields.direction);
    TEST_ASSERT_EQUAL_STRING("3d2f0000-0000-4000-8000-000000000000", fields.event_id);
}

TEST_CASE("a 512-byte command is accepted", "[protocol]")
{
    set_up();
    char body[512 - 1 - 32 + 1];
    const char *start = "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\",\"direction\":\"entry\","
                        "\"occurredAt\":1,\"eventId\":\"e1\",\"pad\":\"";
    size_t length = sizeof(body) - 1;
    memset(body, 'x', length);
    memcpy(body, start, strlen(start));
    body[length - 2] = '"';
    body[length - 1] = '}';
    body[length] = '\0';

    assert_body_answer(body, BLUTY_STATUS_OK);
}

TEST_CASE("the checks go in the ADR's order: length and version, nonce, HMAC, body and gate", "[protocol]")
{
    set_up();
    uint8_t command[300];
    uint8_t expected[BLUTY_RESULT_SIZE];

    // an unknown version and no nonce: bad_request (signed with a zero nonce)
    size_t length = signed_command(0x02, BODY, nonce_bytes, command);
    handle(command, length, 1000);
    expected_result(BLUTY_STATUS_BAD_REQUEST, ZERO_NONCE, command + length - 32, expected);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(expected, result, BLUTY_RESULT_SIZE);

    // no nonce and a bad HMAC: nonce_expired
    length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);
    command[length - 1] ^= 1;
    handle(command, length, 1000);
    TEST_ASSERT_EQUAL_HEX8(BLUTY_STATUS_NONCE_EXPIRED, result[0]);

    // a bad HMAC and a malformed body or an unknown gate: bad_hmac, the body isn't parsed
    const char *bodies[] = {"not json", "{\"gateId\":\"g2\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\","
                                        "\"direction\":\"entry\",\"occurredAt\":1,\"eventId\":\"e1\"}"};
    for (size_t i = 0; i < 2; i++) {
        bluty_nonce_issue(&nonce, nonce_bytes, 0);
        length = signed_command(BLUTY_PROTOCOL_VERSION, bodies[i], nonce_bytes, command);
        command[length - 1] ^= 1;
        handle(command, length, 1000);
        TEST_ASSERT_EQUAL_HEX8(BLUTY_STATUS_BAD_HMAC, result[0]);
    }

    // a malformed body and an unknown gate can't both happen; a body with an unknown gate and a missing field:
    // bad_request, the body is checked whole before the gate
    assert_body_answer("{\"gateId\":\"g2\"}", BLUTY_STATUS_BAD_REQUEST);
}

TEST_CASE("a read at offset 0 issues a new nonce, valid for a command", "[protocol]")
{
    set_up();
    uint8_t read[BLUTY_NONCE_SIZE];
    uint8_t command[300];
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);

    bluty_nonce_read(&nonce, 0, nonce_bytes, 3000, read);

    TEST_ASSERT_EQUAL_HEX8_ARRAY(nonce_bytes, read, BLUTY_NONCE_SIZE);
    handle(command, length, 3000 + 9999);
    assert_result(BLUTY_STATUS_OK, OK_TAG);
}

TEST_CASE("a read at another offset (a long read) gives the same nonce and doesn't renew it", "[protocol]")
{
    set_up();
    uint8_t read[BLUTY_NONCE_SIZE];
    uint8_t other[BLUTY_NONCE_SIZE];
    uint8_t command[300];
    memset(other, 0x42, sizeof(other));
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);
    bluty_nonce_read(&nonce, 0, nonce_bytes, 0, read);

    bluty_nonce_read(&nonce, 5, other, 9000, read);

    TEST_ASSERT_EQUAL_HEX8_ARRAY(nonce_bytes, read, BLUTY_NONCE_SIZE);
    handle(command, length, 10000);
    assert_result(BLUTY_STATUS_NONCE_EXPIRED, NONCE_EXPIRED_TAG);
}

TEST_CASE("a read at another offset with no nonce gives zeros and issues none", "[protocol]")
{
    set_up();
    uint8_t read[BLUTY_NONCE_SIZE];
    uint8_t command[300];
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);

    bluty_nonce_read(&nonce, 1, NULL, 0, read);

    TEST_ASSERT_EACH_EQUAL_HEX8(0, read, BLUTY_NONCE_SIZE);
    handle(command, length, 1000);
    assert_result(BLUTY_STATUS_NONCE_EXPIRED, ZERO_NONCE_EXPIRED_TAG);
}

TEST_CASE("JSON nested deeper than 8 levels, properly signed: bad_request; 8 levels: ok", "[protocol]")
{
    set_up();
    // The body object is level 1; seven arrays inside an unknown field make 8.
    assert_body_answer("{\"x\":[[[[[[[]]]]]]],\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\","
                       "\"direction\":\"entry\",\"occurredAt\":1,\"eventId\":\"e1\"}",
                       BLUTY_STATUS_OK);
    assert_body_answer("{\"x\":[[[[[[[[]]]]]]]],\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"d\","
                       "\"direction\":\"entry\",\"occurredAt\":1,\"eventId\":\"e1\"}",
                       BLUTY_STATUS_BAD_REQUEST);
}

TEST_CASE("without a place for the fields, an ok command still gets its answer", "[protocol]")
{
    set_up();
    uint8_t command[300];
    size_t length = signed_command(BLUTY_PROTOCOL_VERSION, BODY, nonce_bytes, command);
    bluty_nonce_issue(&nonce, nonce_bytes, 0);

    TEST_ASSERT_TRUE(bluty_handle_command(&controller, &nonce, command, length, 1000, NULL, NULL, result));

    assert_result(BLUTY_STATUS_OK, OK_TAG);
}
