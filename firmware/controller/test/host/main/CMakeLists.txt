idf_component_register(SRCS "test_main.c" "test_hmac.c" "test_protocol.c" "test_config.c" "test_actuator.c"
                            "test_messages.c" "test_backlog.c" "test_seen.c"
                       PRIV_REQUIRES unity mbedtls bluty_protocol bluty_config bluty_actuator bluty_messages nvs_flash
                                     esp_partition
                       WHOLE_ARCHIVE)

# The image tools/provision.py builds, read by the tests on the computer.
target_compile_definitions(${COMPONENT_LIB} PRIVATE NVS_FIXTURE="${CMAKE_CURRENT_SOURCE_DIR}/fixtures/nvs_fixture.bin"
                           NVS_ONLINE_FIXTURE="${CMAKE_CURRENT_SOURCE_DIR}/fixtures/nvs_online_fixture.bin"
                           TLS_FIXTURES="${CMAKE_CURRENT_SOURCE_DIR}/fixtures/mqtt")
