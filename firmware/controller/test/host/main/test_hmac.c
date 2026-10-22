#include <stdio.h>
#include <string.h>

#include "psa/crypto.h"
#include "unity.h"

// The app's reference vector (mobile/test/features/opening/ble_protocol_test.dart):
// key = bytes 0..31, nonce = bytes 100..115, version 0x01 and this exact body.
static const char BODY[] = "{\"gateId\":\"g1\",\"membershipId\":\"m1\",\"deviceIdentifier\":\"9774d56d682e549c\","
                           "\"direction\":\"entry\",\"occurredAt\":1792473066221,\"eventId\":\"e1\"}";

TEST_CASE("HMAC-SHA256 through PSA gives the app's command MAC", "[hmac]")
{
    uint8_t key[32];
    uint8_t message[16 + 1 + sizeof(BODY)];
    size_t length = 0;
    for (int i = 0; i < 32; i++) {
        key[i] = i;
    }
    for (int i = 0; i < 16; i++) {
        message[length++] = 100 + i;
    }
    message[length++] = 0x01;
    memcpy(message + length, BODY, strlen(BODY));
    length += strlen(BODY);

    TEST_ASSERT_EQUAL(PSA_SUCCESS, psa_crypto_init());
    psa_key_attributes_t attributes = PSA_KEY_ATTRIBUTES_INIT;
    psa_set_key_type(&attributes, PSA_KEY_TYPE_HMAC);
    psa_set_key_algorithm(&attributes, PSA_ALG_HMAC(PSA_ALG_SHA_256));
    psa_set_key_usage_flags(&attributes, PSA_KEY_USAGE_SIGN_MESSAGE);
    psa_key_id_t key_id;
    TEST_ASSERT_EQUAL(PSA_SUCCESS, psa_import_key(&attributes, key, sizeof(key), &key_id));

    uint8_t mac[32];
    size_t mac_length = 0;
    TEST_ASSERT_EQUAL(PSA_SUCCESS, psa_mac_compute(key_id, PSA_ALG_HMAC(PSA_ALG_SHA_256), message, length, mac,
                                                   sizeof(mac), &mac_length));
    psa_destroy_key(key_id);

    char hex[65];
    for (int i = 0; i < 32; i++) {
        sprintf(hex + 2 * i, "%02x", mac[i]);
    }
    TEST_ASSERT_EQUAL(32, mac_length);
    TEST_ASSERT_EQUAL_STRING("187ec27341c0ae25e88b95031bca4d344bef9538654af2e8298d2ba194163d07", hex);
}
