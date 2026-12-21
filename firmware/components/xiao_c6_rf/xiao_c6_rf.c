// Seeed XIAO ESP32-C6 RF switch, set before app_main starts the radio.
// GPIO3 gates the switch supply (10K pull-up): low powers it.
// GPIO14 selects the antenna (5.1K pull-down): low is onboard, high is the U.FL connector.
#include "driver/gpio.h"
#include "esp_private/startup_internal.h"
#include "sdkconfig.h"

#if CONFIG_XIAO_C6_RF_ANTENNA_EXTERNAL
#define ANTENNA_LEVEL 1
#else
#define ANTENNA_LEVEL 0
#endif

ESP_SYSTEM_INIT_FN(xiao_c6_rf_switch, SECONDARY, BIT(0), 300)
{
    // Latch the levels before enabling the outputs: no glitch
    gpio_set_level(GPIO_NUM_3, 0);
    gpio_set_level(GPIO_NUM_14, ANTENNA_LEVEL);
    gpio_config_t io = {
        .pin_bit_mask = (1ULL << GPIO_NUM_3) | (1ULL << GPIO_NUM_14),
        .mode = GPIO_MODE_OUTPUT,
    };
    return gpio_config(&io);
}
