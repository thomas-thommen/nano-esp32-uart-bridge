// First test firmware for the M5Stack Unit CamS3.
// Blinks the LED on G14 and prints to Serial (UART0, G43/G44, USB CDC On Boot disabled).

const int LED_PIN = 14;
unsigned long counter = 0;

void setup() {
  Serial.begin(115200);
  pinMode(LED_PIN, OUTPUT);
  delay(200);
  Serial.println();
  Serial.println("CamS3 hello");
  Serial.printf("Chip: %s rev %d, cores %d\n", ESP.getChipModel(), ESP.getChipRevision(), ESP.getChipCores());
  Serial.printf("Flash: %u bytes\n", ESP.getFlashChipSize());
  Serial.printf("PSRAM: %u bytes\n", ESP.getPsramSize());
  Serial.printf("MAC: %012llX\n", ESP.getEfuseMac());
}

void loop() {
  digitalWrite(LED_PIN, HIGH);
  Serial.printf("blink %lu LED HIGH\n", counter);
  delay(500);
  digitalWrite(LED_PIN, LOW);
  Serial.printf("blink %lu LED LOW\n", counter);
  delay(500);
  counter++;
}
