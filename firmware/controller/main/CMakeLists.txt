idf_component_register(SRCS "main.c" "gatt_server.c" "actuator_link.c" "mqtt_link.c"
                       PRIV_REQUIRES bluty_config bluty_protocol bluty_actuator bluty_messages nvs_flash bt esp_timer
                                     esp_hw_support esp_wifi esp_netif esp_event esp_http_client esp_app_format
                                     espressif__mqtt)
