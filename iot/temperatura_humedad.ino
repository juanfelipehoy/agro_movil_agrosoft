// ===== DHT22: temperatura y humedad del aire =====

#include "DHT.h"          // Biblioteca del sensor DHT (de Adafruit)

#define DHTPIN D2         // Pin del Nano donde va el cable DATA del sensor
#define DHTTYPE DHT22     // Tipo de sensor: DHT22 (no es el DHT11)

DHT dht(DHTPIN, DHTTYPE); // Crea el objeto "dht" para leer el sensor

void setup() {
  Serial.begin(115200);   // Abre el puerto serie a 115200 baudios
  delay(2000);            // Espera 2 s para que abras el Monitor Serie
  dht.begin();            // Inicia el sensor DHT22
}

void loop() {
  delay(2000);            // El DHT22 solo puede leerse cada ~2 segundos

  float hum = dht.readHumidity();     // Lee la humedad del aire (%)
  float temp = dht.readTemperature(); // Lee la temperatura (grados C)

  if (isnan(hum) || isnan(temp)) {
    Serial.println("Error leyendo el DHT22");
    return;
  }

  Serial.println("==============================");
  Serial.print("Temperatura:  ");
  Serial.print(temp, 1);
  Serial.println(" C");
  Serial.print("Humedad aire: ");
  Serial.print(hum, 1);
  Serial.println(" %");
  Serial.println("==============================");
}