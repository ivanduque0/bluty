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

static void fill_key(uint8_t key[BLUTY_KEY_SIZE], int first)
{
    for (int i = 0; i < BLUTY_KEY_SIZE; i++) {
        key[i] = first + i;
    }
}

// A valid provisioning with two gates (the fixture's values), written key by key.
static void start_provisioned(void)
{
    uint8_t key[BLUTY_KEY_SIZE];
    start_empty();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "controller_id", CONTROLLER_ID));
    fill_key(key, 0);
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "secret", key, sizeof(key)));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "wifi_ssid", "bluty-test"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "wifi_pass", "test-password"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "ip", "192.168.10.10"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "netmask", "255.255.255.0"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "gateway", "192.168.10.1"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "gate_count", 2));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "gate0", GATE_0));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "gate0_ip", "192.168.10.20"));
    fill_key(key, 32);
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "gate0_key", key, sizeof(key)));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "gate1", GATE_1));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "gate1_ip", "192.168.10.21"));
    fill_key(key, 64);
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "gate1_key", key, sizeof(key)));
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
    fill_key(key, 0);
    TEST_ASSERT_EQUAL_STRING(CONTROLLER_ID, config.controller_id);
    TEST_ASSERT_EQUAL_STRING("BLUTY-3F2A9C1D4E5B", config.ble_name);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(key, config.key, BLUTY_KEY_SIZE);
    TEST_ASSERT_EQUAL_STRING("bluty-test", config.wifi_ssid);
    TEST_ASSERT_EQUAL_STRING("test-password", config.wifi_pass);
    TEST_ASSERT_EQUAL_HEX32(0xC0A80A0A, config.ip);
    TEST_ASSERT_EQUAL_HEX32(0xFFFFFF00, config.netmask);
    TEST_ASSERT_EQUAL_HEX32(0xC0A80A01, config.gateway);
    TEST_ASSERT_EQUAL(2, config.gate_count);
    TEST_ASSERT_EQUAL_STRING(GATE_0, config.gate_ids[0]);
    TEST_ASSERT_EQUAL_HEX32(0xC0A80A14, config.actuator_ips[0]);
    fill_key(key, 32);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(key, config.actuator_keys[0], BLUTY_KEY_SIZE);
    TEST_ASSERT_EQUAL_STRING(GATE_1, config.gate_ids[1]);
    TEST_ASSERT_EQUAL_HEX32(0xC0A80A15, config.actuator_ips[1]);
    fill_key(key, 64);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(key, config.actuator_keys[1], BLUTY_KEY_SIZE);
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
    const char *keys[] = {"controller_id", "secret", "wifi_ssid", "wifi_pass", "ip",    "netmask",  "gateway",
                          "gate_count",    "gate0",  "gate0_ip",  "gate0_key", "gate1", "gate1_ip", "gate1_key"};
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
    char name[NVS_KEY_NAME_MAX_SIZE];
    char id[BLUTY_ID_SIZE];
    char ip[16];
    uint8_t key[BLUTY_KEY_SIZE];
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_u8(handle, "gate_count", 8));
    for (int i = 0; i < 8; i++) {
        snprintf(name, sizeof(name), "gate%d", i);
        snprintf(id, sizeof(id), "6f1c0000-0000-4000-8000-00000000000%d", i);
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, name, id));
        snprintf(name, sizeof(name), "gate%d_ip", i);
        snprintf(ip, sizeof(ip), "192.168.10.%d", 20 + i);
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, name, ip));
        snprintf(name, sizeof(name), "gate%d_key", i);
        fill_key(key, i);
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, name, key, sizeof(key)));
    }
    TEST_ASSERT_EQUAL(ESP_OK, load());
    TEST_ASSERT_EQUAL(8, config.gate_count);
    TEST_ASSERT_EQUAL_STRING("6f1c0000-0000-4000-8000-000000000007", config.gate_ids[7]);
    TEST_ASSERT_EQUAL_HEX32(0xC0A80A1B, config.actuator_ips[7]);
    fill_key(key, 7);
    TEST_ASSERT_EQUAL_HEX8_ARRAY(key, config.actuator_keys[7], BLUTY_KEY_SIZE);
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
    const char *keys[] = {"ip", "gateway", "gate1_ip"};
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

TEST_CASE("a pair key that isn't 32 bytes: unprovisioned", "[config]")
{
    uint8_t key[BLUTY_KEY_SIZE + 1] = {0};
    const size_t sizes[] = {BLUTY_KEY_SIZE - 1, BLUTY_KEY_SIZE + 1};
    for (size_t i = 0; i < 2; i++) {
        start_provisioned();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "gate1_key", key, sizes[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "gate1_key");
    }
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

static void read_file(const char *path, char *out, size_t size)
{
    FILE *file = fopen(path, "rb");
    TEST_ASSERT_NOT_NULL_MESSAGE(file, path);
    size_t length = fread(out, 1, size - 1, file);
    fclose(file);
    out[length] = '\0';
}

static void flash_image(const char *path)
{
    FILE *file = fopen(path, "rb");
    TEST_ASSERT_NOT_NULL_MESSAGE(file, path);
    static uint8_t image[0x6000];
    size_t size = fread(image, 1, sizeof(image), file);
    fclose(file);
    TEST_ASSERT_EQUAL(nvs_partition()->size, size);

    nvs_flash_deinit();
    TEST_ASSERT_EQUAL(ESP_OK, esp_partition_erase_range(nvs_partition(), 0, nvs_partition()->size));
    TEST_ASSERT_EQUAL(ESP_OK, esp_partition_write(nvs_partition(), 0, image, size));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_flash_init());
}

static const char CA_PEM[] = "-----BEGIN CERTIFICATE-----\nMIIBca\n-----END CERTIFICATE-----\n";
static const char CERT_PEM[] = "-----BEGIN CERTIFICATE-----\nMIIBcert\n-----END CERTIFICATE-----\n";
static const char KEY_PEM[] = "-----BEGIN PRIVATE KEY-----\nMIGHkey\n-----END PRIVATE KEY-----\n";

// The provisioning of an online controller: also the broker and the TLS files, as provision.py writes them.
static void start_online(void)
{
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "mqtt_url", "mqtts://192.168.10.2:8883"));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "mqtt_ca", CA_PEM, strlen(CA_PEM)));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "mqtt_cert", CERT_PEM, strlen(CERT_PEM)));
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "mqtt_key", KEY_PEM, strlen(KEY_PEM)));
}

TEST_CASE("the image of a ble_only controller has no MQTT", "[config]")
{
    flash_image(NVS_FIXTURE);
    TEST_ASSERT_EQUAL(ESP_OK, bluty_config_load(&config, &problem));
    TEST_ASSERT_FALSE(config.online);
    TEST_ASSERT_NULL(config.mqtt_ca);
    TEST_ASSERT_NULL(config.mqtt_cert);
    TEST_ASSERT_NULL(config.mqtt_key);
}

TEST_CASE("the image of an online controller loads the broker and the TLS files as PEM strings", "[config]")
{
    static char expected[2049];
    flash_image(NVS_ONLINE_FIXTURE);
    TEST_ASSERT_EQUAL(ESP_OK, bluty_config_load(&config, &problem));
    assert_loaded();
    TEST_ASSERT_TRUE(config.online);
    TEST_ASSERT_EQUAL_STRING("mqtts://192.168.10.2:8883", config.mqtt_url);
    read_file(TLS_FIXTURES "/ca.crt", expected, sizeof(expected));
    TEST_ASSERT_EQUAL_STRING(expected, config.mqtt_ca);
    read_file(TLS_FIXTURES "/controller.crt", expected, sizeof(expected));
    TEST_ASSERT_EQUAL_STRING(expected, config.mqtt_cert);
    read_file(TLS_FIXTURES "/controller.key", expected, sizeof(expected));
    TEST_ASSERT_EQUAL_STRING(expected, config.mqtt_key);
    bluty_config_clear(&config);
}

TEST_CASE("an online controller needs the CA, the certificate and the key: without one, unprovisioned, naming it",
          "[config]")
{
    const char *keys[] = {"mqtt_ca", "mqtt_cert", "mqtt_key"};
    for (size_t i = 0; i < sizeof(keys) / sizeof(keys[0]); i++) {
        start_online();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_erase_key(handle, keys[i]));
        assert_unprovisioned(ESP_ERR_NOT_FOUND, keys[i]);
        TEST_ASSERT_NULL(config.mqtt_ca);
        TEST_ASSERT_NULL(config.mqtt_cert);
    }
}

TEST_CASE("a broker that isn't an mqtts URL, or too long: unprovisioned", "[config]")
{
    char long_url[300] = "mqtts://";
    memset(long_url + 8, 'a', sizeof(long_url) - 9);
    long_url[sizeof(long_url) - 1] = '\0';
    const char *bad[] = {"", "mqtt://192.168.10.2:1883", "192.168.10.2:8883", "mqtts://", "mqtts://a b", long_url};
    for (size_t i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
        start_online();
        TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "mqtt_url", bad[i]));
        assert_unprovisioned(ESP_ERR_INVALID_STATE, "mqtt_url");
    }
}

TEST_CASE("a TLS file that is empty, over 2048 bytes or not PEM: unprovisioned, naming it", "[config]")
{
    static char big[2049];
    memcpy(big, "-----BEGIN ", 11);
    memset(big + 11, 'A', sizeof(big) - 11);
    struct {
        const char *value;
        size_t size;
    } bad[] = {{"", 0}, {big, sizeof(big)}, {"MIIBca", 6}, {"-----BEGIN \0nul", 15}};
    const char *keys[] = {"mqtt_ca", "mqtt_cert", "mqtt_key"};
    for (size_t k = 0; k < sizeof(keys) / sizeof(keys[0]); k++) {
        for (size_t i = 0; i < sizeof(bad) / sizeof(bad[0]); i++) {
            start_online();
            TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, keys[k], bad[i].value, bad[i].size));
            assert_unprovisioned(ESP_ERR_INVALID_STATE, keys[k]);
        }
    }
    // 2048 bytes is the most.
    start_online();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "mqtt_ca", big, sizeof(big) - 1));
    TEST_ASSERT_EQUAL(ESP_OK, load());
    TEST_ASSERT_EQUAL(2048, strlen(config.mqtt_ca));
    bluty_config_clear(&config);
}

TEST_CASE("an online load that fails leaves nothing behind, the key least of all", "[config]")
{
    static const bluty_config_t zero;
    start_online();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_str(handle, "mqtt_url", "tcp://nope"));
    assert_unprovisioned(ESP_ERR_INVALID_STATE, "mqtt_url");
    TEST_ASSERT_EQUAL_MEMORY(&zero, &config, sizeof(config));

    // The key is read last: the CA and the certificate were already loaded.
    start_online();
    TEST_ASSERT_EQUAL(ESP_OK, nvs_set_blob(handle, "mqtt_key", "nope", 4));
    assert_unprovisioned(ESP_ERR_INVALID_STATE, "mqtt_key");
    TEST_ASSERT_EQUAL_MEMORY(&zero, &config, sizeof(config));
}

TEST_CASE("a broker reached by its IP is checked by its fixed name, a domain by itself", "[config]")
{
    const char *ips[] = {"mqtts://192.168.10.2:8883", "mqtts://192.168.10.2", "mqtts://10.0.0.1/path"};
    for (size_t i = 0; i < sizeof(ips) / sizeof(ips[0]); i++) {
        TEST_ASSERT_EQUAL_STRING("bluty-broker", bluty_broker_name(ips[i]));
    }
    const char *names[] = {"mqtts://broker.example.com:8883",
                           "mqtts://192.168.10.2.example.com",
                           "mqtts://192.168.10",
                           "mqtts://192.168.10.2@example.com",
                           "mqtts://999.1.1.1",
                           "mqtts://"};
    for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
        TEST_ASSERT_NULL(bluty_broker_name(names[i]));
    }
}

TEST_CASE("an unprovisioned load never says ok with half a configuration: the problem is set only on failure",
          "[config]")
{
    start_provisioned();
    TEST_ASSERT_EQUAL(ESP_OK, load());
    TEST_ASSERT_NULL(problem);
}
