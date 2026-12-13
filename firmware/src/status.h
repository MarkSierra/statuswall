#pragma once
#include <Arduino.h>
#include <map>

// Ergebnis einer Prüfung = Farbe der LED
enum class Health : uint8_t {
  Unknown,    // noch nicht geprüft
  Ok,         // grün
  Warn,       // gelb: langsam oder teilweise
  Fail,       // rot, blinkend
  Dependent,  // grau: hängt von einem ausgefallenen Modul ab
};

const char *healthName(Health h);

struct ModuleStatus {
  Health raw = Health::Unknown;    // Ergebnis der eigenen Prüfung
  Health shown = Health::Unknown;  // angezeigt (nach Abhängigkeiten)
  String detail;                   // Kurztext für die Weboberfläche, z. B. "12 ms" oder "3 von 4"
  uint32_t lastCheck = 0;          // millis() der letzten Prüfung
  uint8_t fails = 0;               // Fehlschläge in Folge
};

namespace Status {
void begin();
void lock();
void unlock();
// Zugriff nur zwischen lock()/unlock()
std::map<String, ModuleStatus> &all();
// Modul blinken lassen (Weboberfläche: "LED an der Wand blinken lassen")
void identify(const String &id, uint32_t durationMs);
String identifyId();
void requestCheck();
bool takeCheckRequest();
}  // namespace Status
