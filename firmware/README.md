# Firmware

ESP-IDF's `examples/openthread/ot_rcp`, unchanged: an OpenThread RCP that talks Spinel over
the board's USB port. The [web flasher](https://jabla.github.io/esp32-zigbee-on-host/) installs it.

## Images

| Board | For |
| --- | --- |
| `esp32c6` | ESP32-C6 boards whose antenna needs no switch, such as the ESP32-C6-DevKitC-1 |
| `xiao-esp32c6` | Seeed Studio XIAO ESP32-C6, onboard antenna |
| `xiao-esp32c6-ext` | Seeed Studio XIAO ESP32-C6, external antenna on the U.FL connector |
| `esp32h2` | ESP32-H2 boards |

A release `firmware-v*` carries one `ot-rcp-<board>.factory.bin` per board. The images need 4 MB
of flash.

The XIAO images power the board's RF switch (GPIO3 low) and select the antenna (GPIO14 low for
onboard, high for U.FL) before the radio starts. Without the switch the onboard antenna loses
much of its signal.

## Flash with esptool

Connect the board by its USB port (on a board with two: the one marked USB, not UART), then:

```
esptool write-flash 0x0 ot-rcp-<board>.factory.bin
```

An ESP32-H2 can start with a deaf radio after a reset over USB
([espressif/esp-idf#19347](https://github.com/espressif/esp-idf/issues/19347)). Unplug it and
plug it in again after flashing.

## Build

```
firmware/build.sh get-idf ~/esp-idf    # the pinned ESP-IDF and its tools, once
. ~/esp-idf/export.sh
firmware/build.sh                       # all boards. One board: firmware/build.sh esp32h2
```

The images land in `firmware/dist` with `SHA256SUMS` and `build-info.txt`. The same sources
give the same bytes, so a rebuild checks a release.

ESP-IDF is `release/v6.1` at `f055aa2808c74600d73215977dc53365f2b4010d`. It has the two fixes
the RCP needs:

- [esp-idf#18490](https://github.com/espressif/esp-idf/issues/18490): sending over
  USB-Serial-JTAG could stall after a false disconnect. Not in v6.1.1.
- [esp-idf#18699](https://github.com/espressif/esp-idf/issues/18699): the radio ignored the
  host turning source matching off.

Added to the stock example: the board component `components/xiao_c6_rf` and the settings in
`sdkconfig.defaults.rcp`.
