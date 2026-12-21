# Zigbee2MQTT with zigbee-on-host (ESP32)

This is Zigbee2MQTT with a patched [zigbee-on-host](https://github.com/Nerivec/zigbee-on-host). It uses an ESP32-C6 or ESP32-H2 as the Zigbee radio.

**This project is experimental.** It is at an early stage and not suited for production use.

## Setup

1. Flash the board with the [web flasher](https://jabla.github.io/esp32-zigbee-on-host/). Then plug it into your Home Assistant machine.
2. If you have no MQTT broker yet, install and start the [Mosquitto broker](https://my.home-assistant.io/redirect/supervisor_addon/?addon=core_mosquitto) app. Then add the discovered MQTT integration under **Settings > Devices & services**. No login needs to be set up.
3. On the **Configuration** tab, select the **port** under **serial** as described below and save. On the **Info** tab, turn on **Watchdog** and start the app.
4. On a new installation, select **Open Web UI** and submit the setup page. Zigbee2MQTT starts after that. Reload the page to see it.
5. [Pair your devices](https://www.zigbee2mqtt.io/guide/usage/pairing_devices.html) in the web UI.

## Options

### serial

Select the **port** that starts with `/dev/serial/by-id/usb-Espressif`. Keep **adapter** at `zoh`.

### Other options

They work as in the [official app](https://github.com/zigbee2mqtt/hassio-zigbee2mqtt/blob/master/zigbee2mqtt/DOCS.md).

## Updating the firmware

The changelog of the app announces new firmware. To install it, stop the app and flash the board with the [web flasher](https://jabla.github.io/esp32-zigbee-on-host/). Then plug it back in and start the app. The network is kept.

## Coming from the official app

Uninstall the official Zigbee2MQTT app first. This app starts a new network. Moving an existing one is not covered yet.

## Known limits

An ESP32-H2 can start with a deaf radio after a reset over USB ([espressif/esp-idf#19347](https://github.com/espressif/esp-idf/issues/19347)). Unplug it and plug it in again.

## More

The [repository](https://github.com/jabla/esp32-zigbee-on-host) has the sources and the [list of patches](https://github.com/jabla/esp32-zigbee-on-host/blob/main/zoh/UPSTREAM).
