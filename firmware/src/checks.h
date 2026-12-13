#pragma once
#include "config.h"
#include "status.h"

struct CheckResult {
  Health health = Health::Unknown;
  String detail;
};

namespace Checks {
// Startet die Hintergrund-Aufgabe, die alle Module regelmäßig prüft.
void begin();
// Eine einzelne Prüfung ausführen (blockiert, nur aus der Prüf-Aufgabe oder für "Testen" verwenden).
CheckResult run(const ModuleConfig &m, const AppConfig &cfg);
}  // namespace Checks
