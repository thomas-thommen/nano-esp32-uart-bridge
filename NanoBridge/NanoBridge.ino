// Arduino Nano ESP32 used as a USB-UART bridge to the M5Stack Unit CamS3.
// USB (Serial) <-> UART0 on D0/D1 (Serial0).
// Nano D1/TX -> CamS3 G44 (RX), Nano D0/RX -> CamS3 G43 (TX), GND -> GND.
//
// Note: Serial.write() on the Nano's USB CDC drops data unless the PC asserts DTR.
// esptool on Windows opens the port with DTR off, so data toward the PC is written
// straight to the TinyUSB CDC FIFO, which does not depend on DTR.

#include "esp32-hal-tinyusb.h"

static void usbWrite(const uint8_t *b, size_t n) {
  uint32_t start = millis();
  while (n) {
    // With DTR off the TinyUSB TX FIFO is in overwrite mode: never write more than the free space,
    // otherwise unsent bytes get overwritten.
    uint32_t room = tud_cdc_n_write_available(0);
    uint32_t w = 0;
    if (room) {
      w = tud_cdc_n_write(0, b, n < room ? n : room);
      b += w;
      n -= w;
    }
    tud_cdc_n_write_flush(0);
    if (!w) {
      if (millis() - start > 200) return;  // USB not draining, give up on this chunk
      delay(1);
    }
  }
}

void setup() {
  Serial.enableReboot(false);      // ignore esptool DTR/RTS and 1200 baud reboot requests
  Serial.setRxBufferSize(4096);
  Serial.begin(115200);            // USB to PC
  Serial0.setRxBufferSize(4096);
  Serial0.begin(115200);           // D0 = RX (GPIO44), D1 = TX (GPIO43), to CamS3
}

void loop() {
  uint8_t buf[256];
  size_t n = Serial.available();
  if (n) {
    n = Serial.read(buf, n < sizeof(buf) ? n : sizeof(buf));
    Serial0.write(buf, n);
  }
  n = Serial0.available();
  if (n) {
    n = Serial0.read(buf, n < sizeof(buf) ? n : sizeof(buf));
    usbWrite(buf, n);
  }
}
