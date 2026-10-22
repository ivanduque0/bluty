idf_component_register(SRCS "test_main.c" "test_hmac.c"
                       PRIV_REQUIRES unity mbedtls
                       WHOLE_ARCHIVE)
