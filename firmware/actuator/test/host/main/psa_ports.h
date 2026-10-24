// The HMAC port through PSA (ESP-IDF v6.1's mbedTLS), for the tests on the computer; the ESP-01 uses mbedTLS 2.
#pragma once

#include "actuator_api.h"

bool psa_hmac_sha256(const uint8_t key[ACTUATOR_KEY_SIZE], const uint8_t *message, size_t length,
                     uint8_t mac[ACTUATOR_MAC_SIZE]);
