#pragma once
#include <Arduino.h>

namespace Net {
// connects to the stored WiFi; without credentials the setup hotspot starts
void begin();
void loop();
bool hasCredentials();
bool setupActive();  // hotspot "StatusWall-Setup" is running
String setupSsid();
void saveCredentials(const String &ssid, const String &password);
void clearCredentials();
String ssid();
}  // namespace Net
