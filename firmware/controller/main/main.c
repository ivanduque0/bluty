#include "actuator_link.h"
#include "bluty_config.h"
#include "esp_log.h"
#include "gatt_server.h"
#include "nvs_flash.h"

static const char *TAG = "bluty";

static bluty_config_t config;

void app_main(void)
{
    ESP_LOGI(TAG, "Bluty controller starting");

    // Never erase the partition on an error, as the IDF examples do: it holds the provisioning.
    esp_err_t initialized = nvs_flash_init();
    if (initialized != ESP_OK) {
        ESP_LOGE(TAG, "Unprovisioned: can't read the nvs partition (%s); not advertising",
                 esp_err_to_name(initialized));
        return;
    }
    const char *problem;
    if (bluty_config_load(&config, &problem) != ESP_OK) {
        ESP_LOGE(TAG, "Unprovisioned: %s; not advertising. Flash an image from tools/provision.py", problem);
        return;
    }
    ESP_LOGI(TAG, "Controller %s (%s), %u gate(s)", config.controller_id, config.ble_name, (unsigned)config.gate_count);

    // Without it the BLE service still answers, but no gate opens: every accepted command logs it.
    esp_err_t linked = actuator_link_start(&config);
    if (linked != ESP_OK) {
        ESP_LOGE(TAG, "The link to the actuators didn't start (%s)", esp_err_to_name(linked));
    }

    esp_err_t started = gatt_server_start(&config);
    if (started != ESP_OK) {
        ESP_LOGE(TAG, "BLE didn't start (%s)", esp_err_to_name(started));
    }
}
