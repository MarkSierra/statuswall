#include "config.h"

#include <LittleFS.h>
#include <esp_random.h>
#include <freertos/FreeRTOS.h>
#include <freertos/semphr.h>

namespace {
AppConfig cfg;
SemaphoreHandle_t mutex = nullptr;
const char *PATH = "/config.json";

uint16_t parseTime(const String &s, uint16_t fallback) {
  int colon = s.indexOf(':');
  if (colon < 1) return fallback;
  int h = s.substring(0, colon).toInt();
  int m = s.substring(colon + 1).toInt();
  if (h < 0 || h > 23 || m < 0 || m > 59) return fallback;
  return h * 60 + m;
}

String formatTime(uint16_t minutes) {
  char buf[6];
  snprintf(buf, sizeof(buf), "%02u:%02u", minutes / 60, minutes % 60);
  return String(buf);
}

void loadDefaults(AppConfig &c) {
  c = AppConfig();
  ModuleConfig wlan;
  wlan.id = Config::newId();
  wlan.name = "WiFi";  // renamed to "WLAN" when the setup page is used in German
  wlan.type = CheckType::Wlan;
  c.modules.push_back(wlan);

  ModuleConfig inet;
  inet.id = Config::newId();
  inet.name = "Internet";
  inet.type = CheckType::Ping;
  inet.target = "1.1.1.1\n8.8.8.8";
  inet.dependsOn = wlan.id;
  c.modules.push_back(inet);
}
}  // namespace

const char *checkTypeName(CheckType t) {
  switch (t) {
    case CheckType::Wlan: return "wlan";
    case CheckType::Ping: return "ping";
    case CheckType::Http: return "http";
    case CheckType::Port: return "port";
    case CheckType::HomeAssistant: return "ha";
    case CheckType::Multi: return "multi";
    default: return "none";
  }
}

CheckType checkTypeFromName(const String &s) {
  if (s == "wlan") return CheckType::Wlan;
  if (s == "ping") return CheckType::Ping;
  if (s == "http") return CheckType::Http;
  if (s == "port") return CheckType::Port;
  if (s == "ha") return CheckType::HomeAssistant;
  if (s == "multi") return CheckType::Multi;
  return CheckType::None;
}

namespace Config {

AppConfig &get() { return cfg; }
void lock() { xSemaphoreTakeRecursive(mutex, portMAX_DELAY); }
void unlock() { xSemaphoreGiveRecursive(mutex); }

String newId() {
  static const char chars[] = "abcdefghijkmnpqrstuvwxyz23456789";
  String id;
  for (int i = 0; i < 6; i++) id += chars[esp_random() % (sizeof(chars) - 1)];
  return id;
}

String defaultDependency(const AppConfig &c, CheckType type, const String &selfId) {
  String wlanId, haId;
  for (const auto &m : c.modules) {
    if (m.id == selfId) continue;
    if (m.type == CheckType::Wlan && wlanId.isEmpty()) wlanId = m.id;
    String lower = m.name;
    lower.toLowerCase();
    if (haId.isEmpty() && m.type != CheckType::HomeAssistant &&
        (lower.indexOf("home assistant") >= 0 || m.target.indexOf(":8123") >= 0)) {
      haId = m.id;
    }
  }
  if (type == CheckType::Wlan) return "";
  if (type == CheckType::HomeAssistant && !haId.isEmpty()) return haId;
  return wlanId;
}

String hostname() {
  String src = cfg.name;
  src.toLowerCase();
  String out;
  for (size_t i = 0; i < src.length() && out.length() < 30; i++) {
    char ch = src[i];
    if ((ch >= 'a' && ch <= 'z') || (ch >= '0' && ch <= '9')) {
      out += ch;
    } else if (!out.isEmpty() && out[out.length() - 1] != '-') {
      out += '-';
    }
  }
  while (out.endsWith("-")) out.remove(out.length() - 1);
  return out.isEmpty() ? String("statuswall") : out;
}

void toJson(const AppConfig &c, JsonDocument &doc, bool includeSecrets) {
  doc["name"] = c.name;
  doc["interval"] = c.intervalSec;
  doc["failsBeforeRed"] = c.failsBeforeRed;
  doc["brightness"] = c.brightness;
  doc["ledPin"] = c.ledPin;
  JsonObject night = doc["night"].to<JsonObject>();
  night["enabled"] = c.night.enabled;
  night["from"] = formatTime(c.night.fromMin);
  night["to"] = formatTime(c.night.toMin);
  night["brightness"] = c.night.brightness;
  doc["timezone"] = c.timezone;
  doc["language"] = c.language;
  JsonObject ha = doc["ha"].to<JsonObject>();
  ha["url"] = c.haUrl;
  if (includeSecrets) {
    ha["token"] = c.haToken;
    doc["password"] = c.password;
  } else {
    ha["tokenSet"] = !c.haToken.isEmpty();
    doc["passwordSet"] = !c.password.isEmpty();
  }
  JsonArray mods = doc["modules"].to<JsonArray>();
  for (const auto &m : c.modules) {
    JsonObject o = mods.add<JsonObject>();
    o["id"] = m.id;
    o["name"] = m.name;
    o["type"] = checkTypeName(m.type);
    o["target"] = m.target;
    o["dependsOn"] = m.dependsOn;
    o["warnMs"] = m.warnMs;
    o["okStates"] = m.okStates;
    o["warnStates"] = m.warnStates;
  }
}

bool fromJson(AppConfig &c, JsonVariantConst src, String &error) {
  AppConfig n = c;  // validate first, then apply
  if (src["name"].is<const char *>()) {
    n.name = src["name"].as<String>();
    n.name.trim();
    if (n.name.isEmpty()) n.name = "StatusWall";
  }
  if (src["interval"].is<int>()) n.intervalSec = constrain(src["interval"].as<int>(), 10, 3600);
  if (src["failsBeforeRed"].is<int>()) n.failsBeforeRed = constrain(src["failsBeforeRed"].as<int>(), 1, 10);
  if (src["brightness"].is<int>()) n.brightness = constrain(src["brightness"].as<int>(), 1, 255);
  if (src["ledPin"].is<int>()) n.ledPin = constrain(src["ledPin"].as<int>(), 0, 21);
  JsonVariantConst night = src["night"];
  if (!night.isNull()) {
    if (night["enabled"].is<bool>()) n.night.enabled = night["enabled"].as<bool>();
    if (night["from"].is<const char *>()) n.night.fromMin = parseTime(night["from"].as<String>(), n.night.fromMin);
    if (night["to"].is<const char *>()) n.night.toMin = parseTime(night["to"].as<String>(), n.night.toMin);
    if (night["brightness"].is<int>()) n.night.brightness = constrain(night["brightness"].as<int>(), 0, 255);
  }
  if (src["timezone"].is<const char *>()) n.timezone = src["timezone"].as<String>();
  if (src["language"].is<const char *>()) {
    String l = src["language"].as<String>();
    if (l == "auto" || l == "de" || l == "en") n.language = l;
  }
  JsonVariantConst ha = src["ha"];
  if (!ha.isNull()) {
    if (ha["url"].is<const char *>()) {
      n.haUrl = ha["url"].as<String>();
      n.haUrl.trim();
      while (n.haUrl.endsWith("/")) n.haUrl.remove(n.haUrl.length() - 1);
    }
    if (ha["token"].is<const char *>() && strlen(ha["token"].as<const char *>()) > 0) n.haToken = ha["token"].as<String>();
    if (ha["clearToken"].is<bool>() && ha["clearToken"].as<bool>()) n.haToken = "";
  }
  if (src["password"].is<const char *>() && strlen(src["password"].as<const char *>()) > 0) n.password = src["password"].as<String>();
  if (src["clearPassword"].is<bool>() && src["clearPassword"].as<bool>()) n.password = "";

  JsonArrayConst mods = src["modules"].as<JsonArrayConst>();
  if (!mods.isNull()) {
    if (mods.size() > 60) {
      error = "Too many modules (max. 60)";
      return false;
    }
    std::vector<ModuleConfig> list;
    for (JsonObjectConst o : mods) {
      ModuleConfig m;
      m.id = o["id"] | "";
      if (m.id.isEmpty()) m.id = newId();
      m.name = o["name"] | "Modul";
      m.type = checkTypeFromName(o["type"] | "ping");
      m.target = o["target"] | "";
      m.target.trim();
      m.dependsOn = o["dependsOn"] | "";
      m.warnMs = o["warnMs"] | 0;
      m.okStates = o["okStates"] | "";
      m.warnStates = o["warnStates"] | "";
      list.push_back(m);
    }
    // dependencies must point to existing modules, never to the module itself
    for (auto &m : list) {
      bool found = false;
      for (const auto &o : list) found |= (o.id == m.dependsOn && o.id != m.id);
      if (!found) m.dependsOn = "";
    }
    n.modules = list;
  }
  c = n;
  return true;
}

bool save() {
  JsonDocument doc;
  lock();
  toJson(cfg, doc, true);
  unlock();
  File f = LittleFS.open(PATH, "w");
  if (!f) return false;
  size_t written = serializeJson(doc, f);
  f.close();
  return written > 0;
}

void begin() {
  if (!mutex) mutex = xSemaphoreCreateRecursiveMutex();
  if (!LittleFS.begin(true)) {
    Serial.println("[config] could not mount LittleFS");
  }
  bool ok = false;
  if (LittleFS.exists(PATH)) {
    File f = LittleFS.open(PATH, "r");
    JsonDocument doc;
    DeserializationError err = deserializeJson(doc, f);
    f.close();
    if (!err) {
      String error;
      cfg = AppConfig();
      cfg.modules.clear();
      ok = fromJson(cfg, doc.as<JsonVariantConst>(), error);
    } else {
      Serial.printf("[config] error in config.json: %s\n", err.c_str());
    }
  }
  if (!ok) {
    loadDefaults(cfg);
    save();
  }
}

}  // namespace Config
