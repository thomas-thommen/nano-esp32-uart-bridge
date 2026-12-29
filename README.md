# Nano ESP32 UART Bridge

Use an **Arduino Nano ESP32** as a USB to serial adapter to program and talk to another ESP32 board that has no USB port.

It started because I wanted to program an [M5Stack Unit CamS3](https://docs.m5stack.com/en/unit/Unit-CamS3) through a Nano ESP32 instead of a dedicated USB adapter. A simple "copy bytes from one side to the other" sketch did not work with `esptool` on Windows. This one does.

## Why a simple bridge fails

On the Nano ESP32, `Serial` is the native USB port. Its `Serial.write()` silently drops data when the PC does not raise the DTR line, and `esptool` on Windows opens the port with DTR low. The result is confusing: the target answers, but the answer never reaches `esptool`.

This sketch writes straight to the TinyUSB buffer, which does not depend on DTR, and never writes more than the free space, because with DTR low that buffer overwrites old data instead of waiting.

## Wiring

| Nano ESP32 | Unit CamS3 |
|---|---|
| D1 / TX | G44 (RX) |
| D0 / RX | G43 (TX) |
| VBUS | 5V |
| GND | GND |

Both boards use 3.3 V logic, so no level shifter is needed. For another ESP32, use its UART0 RX and TX pins.

## Usage

**1. Load the bridge on the Nano.** Open `NanoBridge/NanoBridge.ino` in the Arduino IDE, select *Arduino Nano ESP32* and upload. From then on the Nano ignores reset requests from the PC, on purpose. To load another sketch on it later, press its reset button twice first.

**2. Put the target in download mode.** The bridge does not do this for you: connect G0 to GND, then briefly touch EN to GND. To check that it worked (Windows):

```powershell
.\tools\wait-download.ps1 -Port COM7
```

**3. Write the firmware** with `esptool` 5. Replace `COM7` with your port:

```
esptool --chip esp32s3 --port COM7 --baud 115200 --before no-reset --after no-reset --no-stub write-flash -z 0x0 bootloader.bin 0x8000 partitions.bin 0xe000 boot_app0.bin 0x10000 app.bin
```

**4. Start it.** Disconnect G0 from GND and touch EN to GND again.

Things that matter:

- `--no-stub` is needed: the faster esptool stub did not work through this bridge.
- `--before no-reset` is needed: the reset lines are not connected.
- Use the separate files, not the `merged.bin` made by the Arduino IDE. That one is padded to the full 16 MB, too much for this speed.

A 300 KB app takes about 45 seconds.

## What is in here

| Path | What it does |
|---|---|
| `NanoBridge/` | The bridge |
| `NanoDiag/` | Tells you whether the target is driving its TX line. Useful when nothing answers and you suspect the wiring |
| `examples/CamS3Blink/` | Small test firmware for the CamS3: blinks the LED and prints chip information |
| `tools/listen.ps1` | Prints what arrives on the serial port |
| `tools/sync-probe.ps1` | Sends the ESP bootloader SYNC command and shows the raw answer |
| `tools/wait-download.ps1` | Waits until the target is in download mode |

The PowerShell tools need Windows. The bridge itself is not tied to an operating system, but I have only used it on Windows.

## Limits

- The speed is fixed at 115200 baud. Changing it on the PC side has no effect.
- No automatic reset: download mode is manual.
- Tested with one target, the Unit CamS3 (ESP32-S3).
- The CamS3 already comes with a Grove2USB-C adapter. If you have it, use that.
- If you prefer ESP-IDF, or need automatic reset or JTAG, look at Espressif's [esp-usb-bridge](https://github.com/espressif/esp-usb-bridge).

## Versions used

Nano: Arduino ESP32 Boards core 2.0.18-arduino.5. CamS3: Espressif esp32 core 3.3.12, esptool 5.3.1. Board settings for the CamS3 example:

```
esp32:esp32:esp32s3:FlashSize=16M,PSRAM=opi,CDCOnBoot=default,PartitionScheme=app3M_fat9M_16MB
```

## About the code

Built together with Claude, Anthropic's AI assistant, which wrote most of the code. The wiring and the hardware tests were done on my own boards.

## License

[MIT](LICENSE)
