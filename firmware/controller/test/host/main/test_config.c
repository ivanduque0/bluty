#include <stdio.h>
#include <string.h>

#include "bluty_config.h"
#include "esp_partition.h"
#include "nvs.h"
#include "nvs_flash.h"
#include "unity.h"

// fixtures/nvs_fixture.bin is tools/provision.py's output for fixtures/nvs_fixture.json, which holds these values
// (tools/test_provision.py checks it's current).
static const char CONTROLLER_ID[] = "3f2a9c1d-4e5b-4c6d-8e7f-0123456789ab";
static const char GATE_0[] = "6f1c0000-0000-4000-8000-000000000001";
static const char GATE_1[] = "6f1c0000-0000-4000-8000-000000000002";

static bluty_config_t config;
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
    TEST_ASSERT_EQUAL(ESP_OK, nvs_open(BLUTY_CONFIG_NAMESPACE, NVS_READWRITE, &handle));
    memset(&config, 0xee, sizeof(config));
    problem = NULL;
}

// A valid provisioning with two gates, written key by key.
static void start_provisioned(void)
{
    uint8_t key[BLUTY_KEY_SIZE];
    for (int i = 0; i < BLUTY_KEY_SIZE; i++) {
        key[i] = i;
    }
    start_empty();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "controller_id", CONTROLLER_ID));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "secret", key, sizeof(key)));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "gate_count", 2));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "gate0", GATE_0));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "gate1", GATE_1));
}

static esp_err_t load(void)
{
    TEST_ASSERT_EQUAL(ESP_OK, nvs_commit(handle));
    esp_err_t loaded = bluty_config_load(&config, &problem);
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
    uint8_t key[BLUTY_KEY_SIZE];
    for (int i = 0; i < BLUTY_KEY_SIZE; i++) {
        key[i] = i;
    }
    TEST_ASSERT_EQUAL_STRING(CONTROLLER_ID, config.controller_id);
    TEST_ASSERT_EQUAL_STRING("BLUTY-3F2A9C1D4E5B", config.ble_name);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(key, config.key, BLUTY_KEY_SIZE);
    TEST_ASSERT_EQUAL(2, config.gate_count);
    TEST_ASSERT_EQUAL_STRING(GATE_0, config.gate_ids[0]);
    TEST_ASSERT_EQUAL_STRING(GATE_1, config.gate_ids[1]);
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

    TEST_ASSERT_EQUAL(ESP_OK, bluty_config_load(&config, &problem));
    assert_loaded();
}

TEST_CASE("written key by key, it loads too", "[config]")
{
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, load());
    assert_loaded();
}

TEST_CASE("the BLE name is the backend's bleNameFor", "[config]")
{
    char name[BLUTY_BLE_NAME_SIZE];
    bluty_ble_name("3f2a9c1d-4e5b-4c6d-8e7f-0123456789ab", name);
    TEST_ASSERT_EQUAL_STRING("BLUTY-3F2A9C1D4E5B", name);
    bluty_ble_name("0000abcd-ef01-4000-8000-000000000000", name);
    TEST_ASSERT_EQUAL_STRING("BLUTY-0000ABCDEF01", name);
}

TEST_CASE("an erased nvs partition: unprovisioned, not provisioned", "[config]")
{
    nvs_flash_deinit();
    TEST_ASSERT_EQUAL(ESP_OK, esp_partition_erase_range(nvs_partition(), 0, nvs_partition()->size));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_flash_init());

    TEST_ASSERT_EQUAL(ESP_ERR_NOT_FOUND, bluty_config_load(&config, &problem));
    TEST_ASSERT_EQUAL_STRING("not provisioned (no bluty namespace)", problem);
}

TEST_CASE("an empty namespace: unprovisioned, the first key missing", "[config]")
{
    start_empty();
    assert_unprovisioned(ESP_ERR_NOT_FOUND, "controller_id is missing");
}

TEST_CASE("an unprovisioned load leaves nothing half-loaded, the key least of all", "[config]")
{
    static const bluty_config_t zero;
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_erase_key(handle, "gate1"));
    assert_unprovisioned(ESP_ERR_NOT_FOUND, "gate1");
    TEST_ASSERT_EQUAL_MEMORY(&zero, &config, sizeof(config));
}

TEST_CASE("each key is required: without one, unprovisioned, naming it", "[config]")
{
    const char *keys[] = {"controller_id", "secret", "gate_count", "gate0", "gate1"};
    for (size_t i = 0; i < sizeof(keys) / sizeof(keys[0]); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_erase_key(handle, keys[i]));
        assert_unprovisioned(ESP_ERR_NOT_FOUND, keys[i]);
    }
}

TEST_CASE("a controller id that isn't a lower-case UUID: unprovisioned", "[config]")
{
    const char *ids[] = {"3f2a9c1d", "3F2A9C1D-4E5B-4C6D-8E7F-0123456789AB", "3f2a9c1d4e5b4c6d8e7f0123456789ab",
                         "3f2a9c1d-4e5b-4c6d-8e7f-0123456789ag", "3f2a9c1d-4e5b-4c6d-8e7f-0123456789abc"};
    for (size_t i = 0; i < sizeof(ids) / sizeof(ids[0]); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "controller_id", ids[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "controller_id");
    }
}

TEST_CASE("a controller id too long for its buffer: unprovisioned", "[config]")
{
    start_provisioned();
    TEST_ASSERT_EQUAL(
        ESP_OK, nvs_set_str(handle, "controller_id", "3f2a9c1d-4e5b-4c6d-8e7f-0123456789ab-3f2a9c1d-4e5b-4c6d-8e7f"));
    assert_unprovisioned(ESP_ERR_INVALID_STATE, "controller_id");
}

TEST_CASE("a secret that isn't 32 bytes, or not a blob: unprovisioned", "[config]")
{
    uint8_t bytes[33] = {0};
    size_t sizes[] = {0, 31, 33};
    for (size_t i = 0; i < sizeof(sizes) / sizeof(sizes[0]); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "secret", bytes, sizes[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "secret");
    }
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_erase_key(handle, "secret"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "secret", "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8"));
    assert_unprovisioned(ESP_ERR_NOT_FOUND, "secret");
}

TEST_CASE("one to eight gates: zero or more than eight is unprovisioned", "[config]")
{
    uint8_t counts[] = {0, 9, 255};
    for (size_t i = 0; i < sizeof(counts); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "gate_count", counts[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "gate_count");
    }
}

TEST_CASE("eight gates load", "[config]")
{
    char key[8];
    char id[BLUTY_ID_SIZE];
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "gate_count", 8));
    for (int i = 0; i < 8; i++) {
        snprintf(key, sizeof(key), "gate%d", i);
        snprintf(id, sizeof(id), "6f1c0000-0000-4000-8000-00000000000%d", i);
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, key, id));
    }
    TEST_ASSERT_EQUAL(ESP_OK, load());
    TEST_ASSERT_EQUAL(8, config.gate_count);
    TEST_ASSERT_EQUAL_STRING("6f1c0000-0000-4000-8000-000000000007", config.gate_ids[7]);
}

TEST_CASE("a gate id that isn't a lower-case UUID, or a repeated one: unprovisioned", "[config]")
{
    const char *ids[] = {"g1", "6F1C0000-0000-4000-8000-000000000002", GATE_0};
    for (size_t i = 0; i < sizeof(ids) / sizeof(ids[0]); i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "gate1", ids[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "gate1");
    }
}

TEST_CASE("an unprovisioned load never says ok with half a configuration: the problem is set only on failure",
          "[config]")
{
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, load());
    TEST_ASSERT_NULL(problem);
}
