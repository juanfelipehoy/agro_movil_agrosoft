// ===== UV: UVM-30A =====

#define PIN_UV A2         // Pin analogico donde va el pin Out del modulo

int indiceUV(int mV) {
  if (mV < 50)   return 0;   // Sin radiacion UV
  if (mV < 227)  return 1;
  if (mV < 318)  return 2;
  if (mV < 408)  return 3;
  if (mV < 503)  return 4;
  if (mV < 606)  return 5;
  if (mV < 696)  return 6;
  if (mV < 795)  return 7;
  if (mV < 881)  return 8;
  if (mV < 976)  return 9;
  if (mV < 1079) return 10;
  return 11;                 // Indice 11 o mas: radiacion extrema
}

void setup() {
  Serial.begin(115200);
  delay(2000);
  analogReadResolution(12);
  Serial.println("Sensor UV UVM-30A listo");
}

void loop() {
  int uvmV = analogReadMilliVolts(PIN_UV);

  Serial.println("==============================");
  Serial.print("UV (mV):   ");
  Serial.println(uvmV);
  Serial.print("Indice UV: ");
  Serial.println(indiceUV(uvmV));
  Serial.println("==============================");

  delay(1000);
}






