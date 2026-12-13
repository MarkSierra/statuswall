#pragma once
#include <Arduino.h>
#include <ArduinoJson.h>
#include <vector>

// check types of a module
enum class CheckType : uint8_t { Wlan, Ping, Http, Port, HomeAssistant, Multi, None };

const char *checkTypeName(CheckType t);
CheckType checkTypeFromName(const String &s);

struct ModuleConfig {
  String id;          // fixed id, stays the same when modules are reordered
  String name;        // display name (as on the label)
  CheckType type = CheckType::Ping;
  String target;      // address, URL, host:port, entity or list (one per line)
  String dependsOn;   // id of the module this one depends on ("" = none)
  uint16_t warnMs = 0;     // yellow above this response time (0 = default of the check type)
  String okStates;    // Home Assistant only: states for green, comma separated
  String warnStates;  // Home Assistant only: states for yellow, comma separated
};

struct NightConfig {
  bool enabled = true;
  uint16_t fromMin = 22 * 60;  // minutes after midnight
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
  String password;  // password for the web interface ("" = none)
  String language = "auto";  // web interface: "auto", "de" or "en"
  std::vector<ModuleConfig> modules;
};

namespace Config {
// loads /config.json, creates defaults if needed
void begin();
// current configuration (use Config::lock() when accessing it from several tasks)
AppConfig &get();
void lock();
void unlock();
bool save();
// JSON <-> configuration. Secrets (token, password) are only written with includeSecrets.
void toJson(const AppConfig &c, JsonDocument &doc, bool includeSecrets);
// applies values from JSON. Empty secrets keep the old value.
bool fromJson(AppConfig &c, JsonVariantConst src, String &error);
String newId();
String defaultDependency(const AppConfig &c, CheckType type, const String &selfId);
// mDNS hostname derived from the name ("StatusWall Grandma" -> "statuswall-grandma")
String hostname();
}  // namespace Config
