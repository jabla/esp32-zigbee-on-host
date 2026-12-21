# Only an ESP_SYSTEM_INIT_FN entry, nothing references it: link the whole archive
idf_component_register(SRCS "xiao_c6_rf.c"
                       PRIV_REQUIRES esp_driver_gpio esp_system
                       WHOLE_ARCHIVE)
