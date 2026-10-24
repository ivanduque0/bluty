#include "ports.h"

#include "esp_system.h"
#include "mbedtls/md.h"

// True random only while the radio is on, which it is: nonces are only asked for over Wi-Fi.
static void hardware_random(uint8_t *out, size_t length)
{
    esp_fill_random(out, length);
}

static bool mbedtls_hmac_sha256(const uint8_t key[ACTUATOR_KEY_SIZE], const uint8_t *message, size_t length,
                                uint8_t mac[ACTUATOR_MAC_SIZE])
{
    const mbedtls_md_info_t *sha256 = mbedtls_md_info_from_type(MBEDTLS_MD_SHA256);
    return sha256 != NULL && mbedtls_md_hmac(sha256, key, ACTUATOR_KEY_SIZE, message, length, mac) == 0;
}

const actuator_ports_t esp8266_ports = {.random = hardware_random, .hmac_sha256 = mbedtls_hmac_sha256};
