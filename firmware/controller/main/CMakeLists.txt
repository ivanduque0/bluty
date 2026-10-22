idf_component_register(SRCS "main.c" "gatt_server.c"
                       PRIV_REQUIRES bluty_config bluty_protocol nvs_flash bt esp_timer esp_hw_support)
