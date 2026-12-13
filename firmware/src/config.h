#pragma once
#include <Arduino.h>
#include <ArduinoJson.h>
#include <vector>

// Prüfarten eines Moduls
enum class CheckType : uint8_t { Wlan, Ping, Http, Port, HomeAssistant, Multi, None };

const char *checkTypeName(CheckType t);
CheckType checkTypeFromName(const String &s);

struct ModuleConfig {
  String id;          // feste Kennung, bleibt beim Umsortieren gleich
  String name;        // Anzeigename (wie auf dem Label)
  CheckType type = CheckType::Ping;
  String target;      // Adresse, URL, host:port, Entität oder Liste (eine pro Zeile)
  String dependsOn;   // id des Moduls, von dem dieses abhängt ("" = keins)
  uint16_t warnMs = 0;     // ab dieser Antwortzeit gelb (0 = Standard der Prüfart)
  String okStates;    // nur Home Assistant: Zustände für grün, kommagetrennt
  String warnStates;  // nur Home Assistant: Zustände für gelb, kommagetrennt
};

struct NightConfig {
  bool enabled = true;
  uint16_t fromMin = 22 * 60;  // Minuten nach Mitternacht
  uint16_t toMin = 7 * 60;
  uint8_t brightness = 6;
};

struct AppConfig {
  String name = "StatusWall";
  uint16_t intervalSec = 30;
  uint8_t failsBeforeRed = 2;
  uint8_t brightness = 40;
  uint8_t ledPin = 4;
  NightConfig night;
  String timezone = "CET-1CEST,M3.5.0,M10.5.0/3";
  String haUrl;
  String haToken;
  String password;  // Passwort für die Weboberfläche ("" = keins)
  std::vector<ModuleConfig> modules;
};

namespace Config {
// Lädt /config.json, legt bei Bedarf Standardwerte an.
void begin();
// Aktuelle Konfiguration (vor Zugriff aus mehreren Tasks Config::lock() verwenden).
AppConfig &get();
void lock();
void unlock();
bool save();
// JSON <-> Konfiguration. Geheimnisse (Token, Passwort) werden nur geschrieben, wenn includeSecrets.
void toJson(const AppConfig &c, JsonDocument &doc, bool includeSecrets);
// Übernimmt Werte aus JSON. Leere Geheimnisse lassen den alten Wert stehen.
bool fromJson(AppConfig &c, JsonVariantConst src, String &error);
String newId();
String defaultDependency(const AppConfig &c, CheckType type, const String &selfId);
// Hostname für mDNS aus dem Namen ableiten ("StatusWall Oma" -> "statuswall-oma")
String hostname();
}  // namespace Config
