// The actuator's HTTP opening API (ADR-0014), without HTTP: the nonce per controller, the checks of
// POST /open in the ADR's order and the relay's busy time. The firmware hands it each request's source IP,
// body and the time, and drives the relay when it answers ACTUATOR_OPENED. Crypto and randomness come
// through ports, so the same code runs on the ESP-01 (mbedTLS 2) and in the tests on the computer.
#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define ACTUATOR_KEY_SIZE 32
#define ACTUATOR_NONCE_SIZE 16
#define ACTUATOR_MAC_SIZE 32
#define ACTUATOR_MAX_CONTROLLERS 8
#define ACTUATOR_NONCE_TTL_MS 5000
// 32 lowercase hex characters and the NUL.
#define ACTUATOR_NONCE_TEXT_SIZE (ACTUATOR_NONCE_SIZE * 2 + 1)
// The UUID's 36 ASCII characters, as the MAC covers them.
#define ACTUATOR_EVENT_ID_LENGTH 36

// The HTTP status each request gets.
typedef enum {
    ACTUATOR_NONCE_ISSUED = 200,
    ACTUATOR_OPENED = 204,
    ACTUATOR_BAD_REQUEST = 400,
    ACTUATOR_BAD_MAC = 401,
    ACTUATOR_FORBIDDEN = 403,
    ACTUATOR_NO_NONCE = 409,
    ACTUATOR_BUSY = 423,
    ACTUATOR_FAILED = 500,
} actuator_status_t;

typedef struct {
    // Fills `out` with random bytes (the hardware RNG on the ESP-01).
    void (*random)(uint8_t *out, size_t length);
    // HMAC-SHA256(key, message) into `mac`; false if it couldn't be computed.
    bool (*hmac_sha256)(const uint8_t key[ACTUATOR_KEY_SIZE], const uint8_t *message, size_t length,
                        uint8_t mac[ACTUATOR_MAC_SIZE]);
} actuator_ports_t;

typedef struct {
    // IPv4 address as a number: 192.168.10.10 is 0xC0A80A0A.
    uint32_t ip;
    uint8_t key[ACTUATOR_KEY_SIZE];
    bool has_nonce;
    uint8_t nonce[ACTUATOR_NONCE_SIZE];
    int64_t nonce_at_ms;
} actuator_controller_t;

typedef struct {
    actuator_ports_t ports;
    uint32_t pulse_ms;
    size_t controller_count;
    actuator_controller_t controllers[ACTUATOR_MAX_CONTROLLERS];
    bool pulsed;
    int64_t pulse_ends_ms;
} actuator_api_t;

void actuator_api_init(actuator_api_t *api, const actuator_ports_t *ports, uint32_t pulse_ms);

// Adds one of its controllers; false when there are already ACTUATOR_MAX_CONTROLLERS.
bool actuator_api_add_controller(actuator_api_t *api, uint32_t ip, const uint8_t key[ACTUATOR_KEY_SIZE]);

// Whether `ip` is one of its controllers, so a request from anyone else can be refused before its body is read.
bool actuator_api_is_controller(const actuator_api_t *api, uint32_t ip);

// GET /nonce: ACTUATOR_NONCE_ISSUED with the nonce as hex in `out`, replacing that controller's previous one;
// ACTUATOR_FORBIDDEN for an IP that isn't one of its controllers.
actuator_status_t actuator_api_nonce(actuator_api_t *api, uint32_t source_ip, int64_t now_ms,
                                     char out[ACTUATOR_NONCE_TEXT_SIZE]);

// POST /open with its NUL-terminated body (NULL when it couldn't be read, e.g. too long). Spends that
// controller's nonce whatever the answer. ACTUATOR_OPENED means: close the relay for `pulse_ms` now.
actuator_status_t actuator_api_open(actuator_api_t *api, uint32_t source_ip, const char *body, int64_t now_ms);

#ifdef __cplusplus
}
#endif
