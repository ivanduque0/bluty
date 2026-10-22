# Unit tests that run on the computer (ESP-IDF's linux target), no board needed.
cmake_minimum_required(VERSION 3.22)

include($ENV{IDF_PATH}/tools/cmake/project.cmake)
set(COMPONENTS main)
# Apple clang doesn't know some of mbedTLS's warning flags, and the build uses -Werror.
idf_build_set_property(COMPILE_OPTIONS "-Wno-unknown-warning-option" APPEND)
project(bluty-controller-host-tests)
