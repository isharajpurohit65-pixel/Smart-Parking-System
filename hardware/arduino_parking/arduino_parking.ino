#include <Servo.h>
#include <LiquidCrystal_I2C.h>

LiquidCrystal_I2C lcd(0x27, 16, 2);
Servo myservo;

int ir1 = 2;     // Slot 1
int ir2 = 4;     // Slot 2
int irGate = 7;  // Gate

int lastS1 = -1;
int lastS2 = -1;
int lastGate = -1;
unsigned long lastSend = 0;

void setup() {
  Serial.begin(9600);
  lcd.init();
  lcd.backlight();
  pinMode(ir1, INPUT);
  pinMode(ir2, INPUT);
  pinMode(irGate, INPUT);
  myservo.attach(3);
  myservo.write(90); // Gate Close

  lcd.setCursor(0, 0);
  lcd.print(" Smart Parking ");
  delay(2000);
  lcd.clear();
}

void loop() {
  int slot1 = !digitalRead(ir1); // 1 = Car present
  int slot2 = !digitalRead(ir2);
  int gate = !digitalRead(irGate);

  int freeSlots = 2 - (slot1 + slot2);

  // --- Serial Telemetry for App / Backend ---
  // Sirf tab bhejega jab kuch change hoga, ya har 1 sec me
  if (slot1 != lastS1 || slot2 != lastS2 || gate != lastGate || millis() - lastSend > 1000) {
    Serial.print("S1:");
    Serial.print(slot1);
    Serial.print(",S2:");
    Serial.print(slot2);
    Serial.print(",GATE:");
    Serial.print(gate);
    Serial.print(",FREE:");
    Serial.println(freeSlots);

    lastS1 = slot1;
    lastS2 = slot2;
    lastGate = gate;
    lastSend = millis();
  }

  // Normal Display - Tera wala hi
  lcd.setCursor(0, 0);
  lcd.print("Free Slots: ");
  lcd.print(freeSlots);
  lcd.print(" ");

  lcd.setCursor(0, 1);
  if (slot1 == 1) lcd.print("S1:Full ");
  else lcd.print("S1:Empty ");

  if (slot2 == 1) lcd.print("S2:Full");
  else lcd.print("S2:Empty");

  // Gate Logic - Tera wala hi, Auto
  if (gate == 1) {
    if (freeSlots == 0) {
      lcd.clear();
      lcd.setCursor(0, 0);
      lcd.print(" PARKING FULL ");
      lcd.setCursor(0, 1);
      lcd.print(" No Entry! ");
      delay(2000);
      lcd.clear();
    } else {
      lcd.clear();
      lcd.setCursor(0, 0);
      lcd.print(" Gate Opening...");
      myservo.write(0);   // Open
      delay(3000);        // Keep open for 3 seconds
      myservo.write(90);  // Close
      lcd.clear();
    }
    delay(300);
  }
}