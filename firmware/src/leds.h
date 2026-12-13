#pragma once
#include <Arduino.h>

namespace Leds {
enum class Mode : uint8_t {
  Boot,      // start: LEDs light up one after the other
  Setup,     // WiFi not set up yet: all LEDs breathe white
  Normal,    // show status
};
void begin();
void setMode(Mode m);
// call regularly from loop()
void update();
}  // namespace Leds
