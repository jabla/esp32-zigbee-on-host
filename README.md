# esp32-zigbee-on-host

Zigbee2MQTT with [zigbee-on-host](https://github.com/Nerivec/zigbee-on-host) on an ESP32-C6 or ESP32-H2.

**This project is experimental.** It is at an early stage and not suited for production use.

zigbee-on-host runs the Zigbee stack inside Zigbee2MQTT. The ESP32 only runs ESP-IDF's stock OpenThread RCP firmware as the radio. This repo bundles what makes that work today: a web flasher for the firmware, fixes for zigbee-on-host and a Home Assistant app.

Some of the fixes come from [tostmann](https://github.com/tostmann) and [AlexeyVdovin](https://github.com/AlexeyVdovin). [zoh/UPSTREAM](zoh/UPSTREAM) lists every fix with its upstream status.

## What you need

- ESP32-C6 or ESP32-H2 board
- Chrome or Firefox 151+ to flash it
- [Home Assistant OS](https://www.home-assistant.io/installation/)

## Setup

1. Flash the board with the [web flasher](https://jabla.github.io/esp32-zigbee-on-host/). Then plug it into your Home Assistant machine.
2. Open **Settings > Apps > Install app**, pick **Repositories** in the three-dot menu and add `https://github.com/jabla/esp32-zigbee-on-host`. Or use [this link](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fjabla%2Fesp32-zigbee-on-host).
3. Uninstall the official Zigbee2MQTT app first if you have it. Then install the app "Zigbee2MQTT with zigbee-on-host (ESP32)".
4. Continue with step 2 of the [app docs](ha-app/DOCS.md#setup). You also find them on the **Documentation** tab of the app.

## Known limits

- Home Assistant Container is not supported because it has no apps.
- Moving an existing network from another adapter is not covered yet.

## License

GPL-3.0-or-later, as zigbee-on-host. The firmware images contain ESP-IDF (Apache-2.0) and OpenThread (BSD-3-Clause). The web flasher is [ESP Web Tools](https://github.com/esphome/esp-web-tools) (Apache-2.0).
