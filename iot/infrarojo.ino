// ===== Infrarrojo QRE1113 =====

#define PIN_IR A1         // Pin analogico donde va la salida OUT del modulo

void setup() {
  Serial.begin(115200);   // Puerto serie a 115200 baudios
  delay(2000);            // Tiempo para abrir el Monitor Serie
  analogReadResolution(12); // Lecturas de 0 a 4095
  Serial.println("Sensor infrarrojo QRE1113 listo");
}

void loop() {
  int ir = analogRead(PIN_IR);

  Serial.println("==============================");
  Serial.print("Infrarrojo (crudo): ");
  Serial.println(ir);
  Serial.println("==============================");

  delay(500);
}