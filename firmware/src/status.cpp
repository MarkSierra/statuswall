#include "status.h"

#include <freertos/FreeRTOS.h>
#include <freertos/semphr.h>

namespace {
SemaphoreHandle_t mutex = nullptr;
std::map<String, ModuleStatus> statuses;
String identId;
uint32_t identUntil = 0;
volatile bool checkRequested = false;
}  // namespace

const char *healthName(Health h) {
  switch (h) {
    case Health::Ok: return "ok";
    case Health::Warn: return "warn";
    case Health::Fail: return "fail";
    case Health::Dependent: return "dependent";
    default: return "unknown";
  }
}

namespace Status {
void begin() {
  if (!mutex) mutex = xSemaphoreCreateRecursiveMutex();
}
void lock() { xSemaphoreTakeRecursive(mutex, portMAX_DELAY); }
void unlock() { xSemaphoreGiveRecursive(mutex); }
std::map<String, ModuleStatus> &all() { return statuses; }

void identify(const String &id, uint32_t durationMs) {
  lock();
  identId = id;
  identUntil = millis() + durationMs;
  unlock();
}

String identifyId() {
  lock();
  if (!identId.isEmpty() && (int32_t)(millis() - identUntil) > 0) identId = "";
  String id = identId;
  unlock();
  return id;
}

void requestCheck() { checkRequested = true; }
bool takeCheckRequest() {
  bool r = checkRequested;
  checkRequested = false;
  return r;
}
}  // namespace Status
