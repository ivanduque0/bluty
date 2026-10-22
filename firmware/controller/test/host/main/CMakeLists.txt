idf_component_register(SRCS "test_main.c" "test_hmac.c" "test_protocol.c"
                       PRIV_REQUIRES unity mbedtls bluty_protocol
                       WHOLE_ARCHIVE)
