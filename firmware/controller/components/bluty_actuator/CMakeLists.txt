idf_component_register(SRCS "bluty_actuator.c"
                       INCLUDE_DIRS "include"
                       REQUIRES bluty_protocol
                       PRIV_REQUIRES mbedtls)
