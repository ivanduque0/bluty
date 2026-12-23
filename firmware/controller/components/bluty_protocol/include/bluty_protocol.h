// The controller side of the BLE opening protocol (docs/adr/0011-ble-opening-protocol.md), in plain C:
// no BLE and no clock here, so the host tests can drive it. The GATT server feeds it the bytes it receives.
#pragma once

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define BLUTY_KEY_SIZE 32
#define BLUTY_NONCE_SIZE 16
#define BLUTY_MAC_SIZE 32
#define BLUTY_RESULT_SIZE 17
#define BLUTY_PROTOCOL_VERSION 0x01
#define BLUTY_NONCE_LIFETIME_MS 10000
// A connection without a valid exchange is dropped after this long.
#define BLUTY_IDLE_TIMEOUT_MS 15000
// Room for the body's strings, NUL included. They are UUIDs or a 16-character ANDROID_ID (36 at most);
// a longer one makes the command a bad request.
#define BLUTY_FIELD_SIZE 64

typedef enum {
    BLUTY_STATUS_OK = 0x00,
    BLUTY_STATUS_BAD_HMAC = 0x01,
    BLUTY_STATUS_NONCE_EXPIRED = 0x02,
    BLUTY_STATUS_UNKNOWN_GATE = 0x03,
    BLUTY_STATUS_BAD_REQUEST = 0x04,
    // An accepted command whose gate didn't open: its actuator couldn't be reached, or refused.
    BLUTY_STATUS_ACTUATOR_UNREACHABLE = 0x05,
    BLUTY_STATUS_ACTUATOR_REJECTED = 0x06,
} bluty_status_t;

typedef enum {
    BLUTY_DIRECTION_ENTRY,
    BLUTY_DIRECTION_EXIT,
} bluty_direction_t;

// What the controller knows: its secret, decoded (32 bytes), and the gates its actuators drive.
typedef struct {
    const uint8_t *key;
    const char *const *gate_ids;
    size_t gate_count;
} bluty_controller_t;

// The nonce of one connection.
typedef struct {
    uint8_t value[BLUTY_NONCE_SIZE];
    int64_t issued_at_ms;
    bool present;
} bluty_nonce_t;

// What a Result is bound to, kept while the actuator is asked: the command's nonce and its MAC.
typedef struct {
    uint8_t nonce[BLUTY_NONCE_SIZE];
    uint8_t command_mac[BLUTY_MAC_SIZE];
} bluty_exchange_t;

// The body's fields, kept for the controller's own event report.
typedef struct {
    char gate_id[BLUTY_FIELD_SIZE];
    char membership_id[BLUTY_FIELD_SIZE];
    char device_identifier[BLUTY_FIELD_SIZE];
    bluty_direction_t direction;
    int64_t occurred_at_ms;
    char event_id[BLUTY_FIELD_SIZE];
} bluty_command_t;

// No nonce: a new connection, or after a command was answered.
void bluty_nonce_clear(bluty_nonce_t *nonce);

// A read of Nonce at offset 0: `random` (from the hardware RNG) replaces the previous nonce, valid for
// BLUTY_NONCE_LIFETIME_MS from `now_ms`, for one command.
void bluty_nonce_issue(bluty_nonce_t *nonce, const uint8_t random[BLUTY_NONCE_SIZE], int64_t now_ms);

// A read of Nonce: at offset 0 it issues `random` as a new nonce; at other offsets (a long read) it keeps
// the current one, without renewing it (16 zero bytes when there is none). `out` gets the whole value: the
// GATT stack sends it from the offset. `random` is only read at offset 0 and may be NULL otherwise.
void bluty_nonce_read(bluty_nonce_t *nonce, uint16_t offset, const uint8_t *random, int64_t now_ms,
                      uint8_t out[BLUTY_NONCE_SIZE]);

// Checks a whole command in the ADR's order and writes the signed Result to notify: the status, then
// HMAC(key, nonce ‖ 0x00 ‖ status ‖ commandMac)[:16]. Then forgets the nonce, whatever the answer.
// `fields` and `exchange` (each may be NULL) are filled when the status is ok: that Result says the command is good,
// not that the gate opened, so the caller answers with bluty_answer once the actuator has. Returns false only when the
// crypto library fails; there is no Result to send then.
bool bluty_handle_command(const bluty_controller_t *controller, bluty_nonce_t *nonce, const uint8_t *command,
                          size_t length, int64_t now_ms, bluty_command_t *fields, bluty_exchange_t *exchange,
                          uint8_t result[BLUTY_RESULT_SIZE]);

// The signed Result for an accepted command, with what its actuator did. False when the crypto library fails.
bool bluty_answer(const bluty_controller_t *controller, const bluty_exchange_t *exchange, bluty_status_t status,
                  uint8_t result[BLUTY_RESULT_SIZE]);

#ifdef __cplusplus
}
#endif
