#pragma once
#include <Arduino.h>

namespace Net {
// Verbindet mit dem gespeicherten WLAN; ohne Zugangsdaten startet der Einrichtungs-Hotspot.
void begin();
void loop();
bool hasCredentials();
bool setupActive();  // Hotspot "StatusWall-Setup" läuft
String setupSsid();
void saveCredentials(const String &ssid, const String &password);
void clearCredentials();
String ssid();
}  // namespace Net
