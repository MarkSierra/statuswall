#pragma once
#include <Arduino.h>
#include <map>

// result of a check = colour of the LED
enum class Health : uint8_t {
  Unknown,    // not checked yet
  Ok,         // green
  Warn,       // yellow: slow or partial
  Fail,       // red, blinking
  Dependent,  // grey: depends on a failed module
};

const char *healthName(Health h);

struct ModuleStatus {
  Health raw = Health::Unknown;    // result of its own check
  Health shown = Health::Unknown;  // shown (after dependencies)
  String detail;                   // language-neutral code for the web UI, e.g. "ms:12" or "count:3/4"
  uint32_t lastCheck = 0;          // millis() of the last check
  uint8_t fails = 0;               // failures in a row
};

namespace Status {
void begin();
void lock();
void unlock();
// access only between lock()/unlock()
std::map<String, ModuleStatus> &all();
// let a module blink (web UI: "blink LED on the wall")
void identify(const String &id, uint32_t durationMs);
String identifyId();
void requestCheck();
bool takeCheckRequest();
}  // namespace Status
