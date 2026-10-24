#include <stdio.h>
#include <string.h>

#include "actuator_config.h"
#include "esp_partition.h"
#include "nvs.h"
#include "nvs_flash.h"
#include "unity.h"

// fixtures/nvs_fixture.bin is tools/provision.py's output for fixtures/nvs_fixture.json, which holds these values
// (tools/test_provision.py checks it's current), with the script's default relay options.
static const char ACTUATOR_ID[] = "9d1e2f30-4a5b-4c6d-8e7f-a1b2c3d4e5f6";

static actuator_config_t config;
static const char *problem;
static nvs_handle_t handle;

static const esp_partition_t *nvs_partition(void)
{
    const esp_partition_t *partition =
        esp_partition_find_first(ESP_PARTITION_TYPE_DATA, ESP_PARTITION_SUBTYPE_DATA_NVS, "nvs");
    TEST_ASSERT_NOT_NULL(partition);
    return partition;
}

// An empty nvs partition, open for writing in the namespace.
static void start_empty(void)
{
    nvs_flash_deinit();
    TEST_ASSERT_EQUAL(ESP_OK, esp_partition_erase_range(nvs_partition(), 0, nvs_partition()->size));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_flash_init());
    TEST_ASSERT_EQUAL(ESP_OK, nvs_open(ACTUATOR_CONFIG_NAMESPACE, NVS_READWRITE, &handle));
    memset(&config, 0xee, sizeof(config));
    problem = NULL;
}

static void fill_key(uint8_t key[ACTUATOR_KEY_SIZE], int first)
{
    for (int i = 0; i < ACTUATOR_KEY_SIZE; i++) {
        key[i] = first + i;
    }
}

// The fixture's values, written key by key.
static void start_provisioned(void)
{
    uint8_t key[ACTUATOR_KEY_SIZE];
    start_empty();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "actuator_id", ACTUATOR_ID));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "wifi_ssid", "bluty-test"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "wifi_pass", "test-password"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "ip", "192.168.10.20"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "netmask", "255.255.255.0"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "gateway", "192.168.10.1"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "ctrl_count", 2));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "ctrl0_ip", "192.168.10.10"));
    fill_key(key, 0);
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "ctrl0_key", key, sizeof(key)));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "ctrl1_ip", "192.168.10.11"));
    fill_key(key, 32);
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "ctrl1_key", key, sizeof(key)));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u16(handle, "pulse_ms", 1000));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "relay_act_low", 1));
}

static esp_err_t load(void)
{
    TEST_ASSERT_EQUAL(ESP_OK, nvs_commit(handle));
    esp_err_t loaded = actuator_config_load(&config, &problem);
    nvs_close(handle);
    return loaded;
}

static void assert_unprovisioned(esp_err_t expected, const char *problem_part)
{
    TEST_ASSERT_EQUAL(expected, load());
    TEST_ASSERT_NOT_NULL(problem);
    TEST_ASSERT_NOT_NULL_MESSAGE(strstr(problem, problem_part), problem);
}

static void assert_loaded(void)
{
    uint8_t key[ACTUATOR_KEY_SIZE];
    TEST_ASSERT_NULL(problem);
    TEST_ASSERT_EQUAL_STRING(ACTUATOR_ID, config.actuator_id);
    TEST_ASSERT_EQUAL_STRING("bluty-test", config.wifi_ssid);
    TEST_ASSERT_EQUAL_STRING("test-password", config.wifi_pass);
    TEST_ASSERT_EQUAL_HEX32(0xC0A80A14, config.ip);
    TEST_ASSERT_EQUAL_HEX32(0xFFFFFF00, config.netmask);
    TEST_ASSERT_EQUAL_HEX32(0xC0A80A01, config.gateway);
    TEST_ASSERT_EQUAL(2, config.controller_count);
    TEST_ASSERT_EQUAL_HEX32(0xC0A80A0A, config.controllers[0].ip);
    fill_key(key, 0);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(key, config.controllers[0].key, ACTUATOR_KEY_SIZE);
    TEST_ASSERT_EQUAL_HEX32(0xC0A80A0B, config.controllers[1].ip);
    fill_key(key, 32);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(key, config.controllers[1].key, ACTUATOR_KEY_SIZE);
    TEST_ASSERT_EQUAL(1000, config.pulse_ms);
    TEST_ASSERT_TRUE(config.relay_active_low);
}

TEST_CASE("the image provision.py builds, flashed to the nvs partition, loads", "[config]")
{
    FILE *file = fopen(NVS_FIXTURE, "rb");
    TEST_ASSERT_NOT_NULL_MESSAGE(file, NVS_FIXTURE);
    static uint8_t image[0x6000];
    size_t size = fread(image, 1, sizeof(image), file);
    fclose(file);
    TEST_ASSERT_EQUAL(nvs_partition()->size, size);

    nvs_flash_deinit();
    TEST_ASSERT_EQUAL(ESP_OK, esp_partition_erase_range(nvs_partition(), 0, nvs_partition()->size));
    TEST_ASSERT_EQUAL(ESP_OK, esp_partition_write(nvs_partition(), 0, image, size));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_flash_init());

    problem = "not cleared";
    TEST_ASSERT_EQUAL(ESP_OK, actuator_config_load(&config, &problem));
    assert_loaded();
}

TEST_CASE("written key by key, it loads too", "[config]")
{
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, load());
    assert_loaded();
}

TEST_CASE("an erased nvs partition: unprovisioned, not provisioned", "[config]")
{
    nvs_flash_deinit();
    TEST_ASSERT_EQUAL(ESP_OK, esp_partition_erase_range(nvs_partition(), 0, nvs_partition()->size));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_flash_init());

    TEST_ASSERT_EQUAL(ESP_ERR_NOT_FOUND, actuator_config_load(&config, &problem));
    TEST_ASSERT_EQUAL_STRING("not provisioned (no bluty namespace)", problem);
}

TEST_CASE("each key is required: without one, unprovisioned, naming it", "[config]")
{
    const char *keys[] = {"actuator_id", "wifi_ssid",  "wifi_pass",    "ip",        "netmask",
                          "gateway",     "ctrl_count", "ctrl0_ip",     "ctrl0_key", "ctrl1_ip",
                          "ctrl1_key",   "pulse_ms",   "relay_act_low"};
    for (size_t i = 0; i < sizeof(keys) / sizeof(keys[0]); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_erase_key(handle, keys[i]));
        assert_unprovisioned(ESP_ERR_NOT_FOUND, keys[i]);
    }
}

TEST_CASE("an unprovisioned load leaves nothing half-loaded, keys and password least of all", "[config]")
{
    static const actuator_config_t zero;
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_erase_key(handle, "relay_act_low"));
    assert_unprovisioned(ESP_ERR_NOT_FOUND, "relay_act_low");
    TEST_ASSERT_EQUAL_MEMORY(&zero, &config, sizeof(config));
}

TEST_CASE("an actuator id that isn't a lower-case UUID: unprovisioned", "[config]")
{
    const char *ids[] = {"9d1e2f30", "9D1E2F30-4A5B-4C6D-8E7F-A1B2C3D4E5F6", "9d1e2f304a5b4c6d8e7fa1b2c3d4e5f6",
                         "9d1e2f30-4a5b-4c6d-8e7f-a1b2c3d4e5f6x"};
    for (size_t i = 0; i < sizeof(ids) / sizeof(ids[0]); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "actuator_id", ids[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "actuator_id");
    }
}

TEST_CASE("an SSID of 1 to 32 bytes loads; empty or longer is unprovisioned", "[config]")
{
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "wifi_ssid", "abcdefghijklmnopqrstuvwxyz012345"));
    TEST_ASSERT_EQUAL(ESP_OK, load());

    const char *bad[] = {"", "abcdefghijklmnopqrstuvwxyz0123456"};
    for (size_t i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "wifi_ssid", bad[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "wifi_ssid");
    }
}

TEST_CASE("a Wi-Fi password of 8 to 63 printable characters loads; anything else is unprovisioned", "[config]")
{
    const char *good[] = {"12345678", "abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ0"};
    for (size_t i = 0; i < sizeof(good) / sizeof(good[0]); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "wifi_pass", good[i]));
        TEST_ASSERT_EQUAL(ESP_OK, load());
        TEST_ASSERT_EQUAL_STRING(good[i], config.wifi_pass);
    }

    const char *bad[] = {"1234567", "abcdefghijklmnopqrstuvwxyz0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ01", "tab\tinside"};
    for (size_t i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "wifi_pass", bad[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "wifi_pass");
        TEST_ASSERT_NULL(strstr(problem, bad[i]));
    }
}

TEST_CASE("addresses must be dotted IPv4: unprovisioned otherwise, naming the key", "[config]")
{
    const char *keys[] = {"ip", "gateway", "ctrl1_ip"};
    const char *bad[] = {"192.168.10",   "192.168.10.256", "192.168.10.1.5", "192.168.010.1",
                         "192.168.10.a", "192.168..1",     " 192.168.10.1",  ""};
    for (size_t k = 0; k < sizeof(keys) / sizeof(keys[0]); k++) {
        for (size_t i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
            start_provisioned();
            TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, keys[k], bad[i]));
            assert_unprovisioned(ESP_ERR_INVALID_STATE, keys[k]);
        }
    }
}

TEST_CASE("the netmask must be contiguous ones: unprovisioned otherwise", "[config]")
{
    const char *bad[] = {"255.0.255.0", "0.0.0.0", "255.255.255.1"};
    for (size_t i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "netmask", bad[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "netmask");
    }
}

TEST_CASE("one to eight controllers: zero or more than eight is unprovisioned", "[config]")
{
    const uint8_t bad[] = {0, 9};
    for (size_t i = 0; i < sizeof(bad); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "ctrl_count", bad[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "ctrl_count");
    }
}

TEST_CASE("eight controllers load", "[config]")
{
    uint8_t key[ACTUATOR_KEY_SIZE];
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "ctrl_count", 8));
    for (int i = 2; i < 8; i++) {
        char name[NVS_KEY_NAME_MAX_SIZE];
        char ip[16];
        snprintf(name, sizeof(name), "ctrl%d_ip", i);
        snprintf(ip, sizeof(ip), "192.168.10.%d", 10 + i);
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, name, ip));
        snprintf(name, sizeof(name), "ctrl%d_key", i);
        fill_key(key, i);
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, name, key, sizeof(key)));
    }
    TEST_ASSERT_EQUAL(ESP_OK, load());
    TEST_ASSERT_EQUAL(8, config.controller_count);
    TEST_ASSERT_EQUAL_HEX32(0xC0A80A11, config.controllers[7].ip);
    fill_key(key, 7);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(key, config.controllers[7].key, ACTUATOR_KEY_SIZE);
}

TEST_CASE("two controllers with the same IP: unprovisioned (nonces are kept by IP)", "[config]")
{
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "ctrl1_ip", "192.168.10.10"));
    assert_unprovisioned(ESP_ERR_INVALID_STATE, "ctrl1_ip is repeated");
}

TEST_CASE("a pair key that isn't 32 bytes: unprovisioned", "[config]")
{
    uint8_t key[ACTUATOR_KEY_SIZE + 1] = {0};
    const size_t sizes[] = {ACTUATOR_KEY_SIZE - 1, ACTUATOR_KEY_SIZE + 1};
    for (size_t i = 0; i < 2; i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "ctrl0_key", key, sizes[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "ctrl0_key");
    }
}

TEST_CASE("the pulse is 100 to 10000 ms and the relay level 0 or 1", "[config]")
{
    const uint16_t good[] = {100, 10000};
    for (size_t i = 0; i < 2; i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u16(handle, "pulse_ms", good[i]));
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "relay_act_low", 0));
        TEST_ASSERT_EQUAL(ESP_OK, load());
        TEST_ASSERT_EQUAL(good[i], config.pulse_ms);
        TEST_ASSERT_FALSE(config.relay_active_low);
    }

    const uint16_t bad[] = {99, 10001};
    for (size_t i = 0; i < 2; i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u16(handle, "pulse_ms", bad[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "pulse_ms");
    }

    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "relay_act_low", 2));
    assert_unprovisioned(ESP_ERR_INVALID_STATE, "relay_act_low");
}

TEST_CASE("a key of the wrong type: unprovisioned", "[config]")
{
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_erase_key(handle, "pulse_ms"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "pulse_ms", 200));
    assert_unprovisioned(ESP_ERR_NOT_FOUND, "pulse_ms");
}
