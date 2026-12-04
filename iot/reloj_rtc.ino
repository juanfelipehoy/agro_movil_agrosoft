// ===== Reloj DS3231 (comunicacion I2C) =====

#include <Wire.h>         // Biblioteca I2C (SDA y SCL)
#include "RTClib.h"       // Biblioteca del reloj (de Adafruit)

RTC_DS3231 rtc;           // Crea el objeto "rtc" para manejar el reloj

void setup() {
  Serial.begin(115200);
  delay(2000);

  Wire.begin();           // Inicia I2C: SDA = A4, SCL = A5

  if (!rtc.begin()) {
    Serial.println("No se encontro el DS3231, revisa SDA y SCL");
    while (true) delay(1000);
  }

  if (rtc.lostPower()) {
    rtc.adjust(DateTime(F(__DATE__), F(__TIME__)));
  }
}

void loop() {
  DateTime ahora = rtc.now();

  Serial.println("==============================");
  Serial.printf("Fecha: %02d/%02d/%04d\n", ahora.day(), ahora.month(), ahora.year());
  Serial.printf("Hora:  %02d:%02d:%02d\n", ahora.hour(), ahora.minute(), ahora.second());
  Serial.println("==============================");

  delay(1000);
}