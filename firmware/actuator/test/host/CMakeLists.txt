# Unit tests that run on the computer (ESP-IDF v6.1's linux target), no board needed. The actuator itself builds
# with ESP8266_RTOS_SDK; its components are plain C over APIs both SDKs share (NVS, cJSON), and crypto goes through
# a port, so they're tested here.
cmake_minimum_required(VERSION 3.22)

include($ENV{IDF_PATH}/tools/cmake/project.cmake)
set(COMPONENTS main)
set(EXTRA_COMPONENT_DIRS ../../components)
# Apple clang doesn't know some of mbedTLS's warning flags, and the build uses -Werror.
idf_build_set_property(COMPILE_OPTIONS "-Wno-unknown-warning-option" APPEND)
project(bluty-actuator-host-tests)

# GNU ld (Linux, CI) reads static libraries in order: mbedTLS 4's PSA core needs ESP-IDF's mbedtls port
# (esp_mbedtls_mem_calloc/free, mbedtls_ms_time), which the link line otherwise puts before it.
# macOS's linker looks back and doesn't need this.
idf_component_get_property(mbedtls_lib mbedtls COMPONENT_LIB)
target_link_libraries(tfpsacrypto PRIVATE ${mbedtls_lib})
