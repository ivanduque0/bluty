#include "esp_log.h"

static const char *TAG = "bluty";

void app_main(void)
{
    // Provisioning (NVS) and the BLE opening service (ADR-0011) come next.
    ESP_LOGI(TAG, "Bluty controller starting");
}
