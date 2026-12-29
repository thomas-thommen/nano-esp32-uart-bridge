// Diagnostic for the Nano ESP32: reads the level on D0 (GPIO44), wired to CamS3 G43 (its TX).
// A powered ESP32-S3 holds its UART TX idle HIGH. Pulldown on D0 means: 0 = nothing driving the line.
volatile uint32_t edges = 0;
void IRAM_ATTR onEdge() { edges++; }

void setup() {
  Serial.begin(115200);
  pinMode(D0, INPUT_PULLDOWN);
  attachInterrupt(digitalPinToInterrupt(D0), onEdge, CHANGE);
}

void loop() {
  Serial.printf("D0 (CamS3 TX) level = %d   edges so far = %lu\n", digitalRead(D0), (unsigned long)edges);
  delay(500);
}
