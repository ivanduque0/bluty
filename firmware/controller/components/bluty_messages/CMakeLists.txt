idf_component_register(SRCS "bluty_messages.c" "bluty_backlog.c" "bluty_seen.c"
                       INCLUDE_DIRS "include"
                       REQUIRES bluty_protocol
                       PRIV_REQUIRES espressif__cjson)
