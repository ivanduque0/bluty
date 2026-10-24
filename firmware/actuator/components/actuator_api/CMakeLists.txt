# Only for the tests on the computer (test/host, ESP-IDF v6.1); the firmware builds it with component.mk.
idf_component_register(SRCS "actuator_api.c"
                       INCLUDE_DIRS "include"
                       PRIV_REQUIRES espressif__cjson)
