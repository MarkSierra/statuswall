#pragma once
#include <Arduino.h>

namespace Leds {
enum class Mode : uint8_t {
  Boot,      // Start: LEDs laufen nacheinander an
  Setup,     // WLAN noch nicht eingerichtet: alle LEDs atmen weiß
  Normal,    // Status anzeigen
};
void begin();
void setMode(Mode m);
// regelmäßig aus loop() aufrufen
void update();
}  // namespace Leds
