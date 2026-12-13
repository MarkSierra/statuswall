// StatusWall – status display for internet, WiFi, Home Assistant & co.
// Firmware for ESP32-C3 with WS2812B LEDs and a web interface.

#include <Arduino.h>

#include "checks.h"
#include "config.h"
#include "leds.h"
#include "net.h"
#include "status.h"
#include "version.h"
#include "web.h"

void setup() {
  Serial.begin(115200);
  delay(200);
  Serial.printf("\nStatusWall %s\n", SW_VERSION_STRING);

  Status::begin();
  Config::begin();
  Leds::begin();
  Leds::setMode(Leds::Mode::Boot);
  Net::begin();
  Web::begin();
  if (Net::hasCredentials()) Checks::begin();
}

void loop() {
  static bool bootDone = false;
  if (!bootDone && millis() > 2500) {
    bootDone = true;
    Leds::setMode(Net::hasCredentials() ? Leds::Mode::Normal : Leds::Mode::Setup);
  }
  Net::loop();
  Web::loop();
  Leds::update();
  delay(2);
}
