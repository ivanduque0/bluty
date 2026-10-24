idf_component_register(SRCS "test_main.c" "psa_ports.c" "test_api.c" "test_config.c"
                       PRIV_REQUIRES unity mbedtls actuator_api actuator_config nvs_flash esp_partition
                       WHOLE_ARCHIVE)

# The image tools/provision.py builds, read by the tests on the computer.
target_compile_definitions(${COMPONENT_LIB} PRIVATE NVS_FIXTURE="${CMAKE_CURRENT_SOURCE_DIR}/fixtures/nvs_fixture.bin")
