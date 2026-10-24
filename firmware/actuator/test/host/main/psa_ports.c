#include "psa_ports.h"

#include "psa/crypto.h"

bool psa_hmac_sha256(const uint8_t key[ACTUATOR_KEY_SIZE], const uint8_t *message, size_t length,
                     uint8_t mac[ACTUATOR_MAC_SIZE])
{
    if (psa_crypto_init() != PSA_SUCCESS) {
        return false;
    }
    psa_key_attributes_t attributes = PSA_KEY_ATTRIBUTES_INIT;
    psa_set_key_type(&attributes, PSA_KEY_TYPE_HMAC);
    psa_set_key_algorithm(&attributes, PSA_ALG_HMAC(PSA_ALG_SHA_256));
    psa_set_key_usage_flags(&attributes, PSA_KEY_USAGE_SIGN_MESSAGE);
    psa_key_id_t id;
    if (psa_import_key(&attributes, key, ACTUATOR_KEY_SIZE, &id) != PSA_SUCCESS) {
        return false;
    }
    size_t mac_length = 0;
    psa_status_t computed =
        psa_mac_compute(id, PSA_ALG_HMAC(PSA_ALG_SHA_256), message, length, mac, ACTUATOR_MAC_SIZE, &mac_length);
    psa_destroy_key(id);
    return computed == PSA_SUCCESS && mac_length == ACTUATOR_MAC_SIZE;
}
