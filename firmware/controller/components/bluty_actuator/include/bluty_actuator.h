// The controller's side of the actuator's opening API (ADR-0014), without HTTP: the body of POST /open,
// signed over the nonce the actuator gave with GET /nonce.
#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#include "bluty_protocol.h"

#ifdef __cplusplus
extern "C" {
#endif

// {"eventId":"<36>","mac":"<64>"} and its NUL.
#define BLUTY_ACTUATOR_BODY_SIZE 128

// The body of POST /open: the event id and HMAC-SHA256(key, nonce ‖ eventId) in hex, over the 16 bytes the
// actuator's nonce encodes. `nonce_text` is the GET /nonce answer as received (`nonce_length` bytes, no NUL
// needed). False, with nothing to send, when the nonce isn't 32 lowercase hex characters or the event id
// isn't a UUID.
bool bluty_actuator_body(const uint8_t key[BLUTY_KEY_SIZE], const char *nonce_text, size_t nonce_length,
                         const char *event_id, char out[BLUTY_ACTUATOR_BODY_SIZE]);

#ifdef __cplusplus
}
#endif
