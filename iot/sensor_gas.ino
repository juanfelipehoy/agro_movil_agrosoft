// ===== Gas: MQ-2 (con divisor de voltaje) =====

#define MQ_PIN A3         // Pin analogico donde llega la senal ya reducida

void setup() {
  Serial.begin(115200);
  delay(2000);
  analogReadResolution(12);
  Serial.println("Calentando sensor de gas MQ-2 (espera unos minutos)...");
}

void loop() {
  int valorGas = analogRead(MQ_PIN);

  Serial.print("Nivel de gas (0-4095): ");
  Serial.println(valorGas);

  if (valorGas > 2000) {
    Serial.println("Alerta: concentracion alta de gas detectada");
  }

  delay(1000);
}