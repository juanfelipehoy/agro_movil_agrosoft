// ===== Humedad de suelo: YL-69 + modulo LM393 =====

#define PIN_SUELO A0      // Pin analogico donde va la salida AO del modulo

// Valores de calibracion: cambialos con TUS lecturas
const int SECO = 3500;    // Valor crudo con la sonda al aire (seco)
const int MOJADO = 1500;  // Valor crudo con la sonda en agua (mojado)

void setup() {
  Serial.begin(115200);   // Puerto serie a 115200 baudios
  delay(2000);            // Tiempo para abrir el Monitor Serie
  analogReadResolution(12); // Lecturas de 12 bits: valores de 0 a 4095
  Serial.println("Sensor de humedad de suelo listo");
}

void loop() {
  int crudo = analogRead(PIN_SUELO); // Lee el valor crudo (0 a 4095)

  int pct = map(crudo, SECO, MOJADO, 0, 100);
  pct = constrain(pct, 0, 100);      // Limita el resultado entre 0 y 100

  Serial.println("==============================");
  Serial.print("Suelo (crudo): ");
  Serial.println(crudo);
  Serial.print("Humedad suelo: ");
  Serial.print(pct);
  Serial.println(" %");
  Serial.println("==============================");

  delay(1000);
}