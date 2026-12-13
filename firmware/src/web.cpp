#include "web.h"

#include <ArduinoJson.h>
#include <Update.h>
#include <WebServer.h>
#include <WiFi.h>
#include <time.h>

#include "checks.h"
#include "config.h"
#include "net.h"
#include "status.h"
#include "version.h"
#include "web_assets.h"

namespace {
WebServer server(80);
uint32_t restartAt = 0;
bool updateOk = false;
String updateError;

bool fromSetupNetwork() {
  return Net::setupActive() && server.client().localIP() == WiFi.softAPIP();
}

// password protection (user "admin"), not needed in the setup hotspot
bool authorized() {
  if (fromSetupNetwork()) return true;
  Config::lock();
  String pw = Config::get().password;
  Config::unlock();
  if (pw.isEmpty()) return true;
  if (server.authenticate("admin", pw.c_str())) return true;
  server.requestAuthentication(BASIC_AUTH, "StatusWall");
  return false;
}

void sendJson(int code, const JsonDocument &doc) {
  String out;
  serializeJson(doc, out);
  server.sendHeader("Cache-Control", "no-store");
  server.send(code, "application/json", out);
}

void sendError(int code, const String &msg) {
  JsonDocument doc;
  doc["error"] = msg;
  sendJson(code, doc);
}

bool parseBody(JsonDocument &doc) {
  if (!server.hasArg("plain")) {
    sendError(400, "Empty request");
    return false;
  }
  DeserializationError err = deserializeJson(doc, server.arg("plain"));
  if (err) {
    sendError(400, String("Invalid JSON: ") + err.c_str());
    return false;
  }
  return true;
}

void sendAsset(const uint8_t *data, size_t len) {
  server.sendHeader("Content-Encoding", "gzip");
  server.sendHeader("Cache-Control", "no-cache");
  server.send_P(200, "text/html; charset=utf-8", reinterpret_cast<const char *>(data), len);
}

// ---------- pages ----------

void handleRoot() {
  if (fromSetupNetwork() || !Net::hasCredentials()) {
    sendAsset(SETUP_HTML, SETUP_HTML_LEN);
    return;
  }
  if (!authorized()) return;
  sendAsset(INDEX_HTML, INDEX_HTML_LEN);
}

void handleLabels() { sendAsset(LABELS_HTML, LABELS_HTML_LEN); }

void handleNotFound() {
  if (Net::setupActive() && fromSetupNetwork()) {
    // captive portal: phones open the setup page automatically
    server.sendHeader("Location", String("http://") + WiFi.softAPIP().toString() + "/", true);
    server.send(302, "text/plain", "");
    return;
  }
  server.send(404, "text/plain", "Not found");
}

// ---------- API ----------

void handleStatus() {
  if (!authorized()) return;
  JsonDocument doc;
  Config::lock();
  AppConfig cfg = Config::get();
  Config::unlock();
  doc["name"] = cfg.name;
  doc["version"] = SW_VERSION_STRING;
  doc["hostname"] = Config::hostname();
  doc["uptime"] = millis() / 1000;
  JsonObject wifi = doc["wifi"].to<JsonObject>();
  wifi["ssid"] = Net::ssid();
  wifi["connected"] = WiFi.status() == WL_CONNECTED;
  wifi["ip"] = WiFi.localIP().toString();
  wifi["rssi"] = WiFi.RSSI();
  doc["haConfigured"] = !cfg.haUrl.isEmpty() && !cfg.haToken.isEmpty();
  doc["language"] = cfg.language;
  time_t now = time(nullptr);
  if (now > 1700000000) {
    struct tm t;
    localtime_r(&now, &t);
    char buf[6];
    strftime(buf, sizeof(buf), "%H:%M", &t);
    doc["time"] = buf;
  }
  JsonArray mods = doc["modules"].to<JsonArray>();
  Status::lock();
  auto &all = Status::all();
  for (const auto &m : cfg.modules) {
    JsonObject o = mods.add<JsonObject>();
    o["id"] = m.id;
    auto it = all.find(m.id);
    if (it != all.end()) {
      o["health"] = healthName(it->second.shown);
      o["detail"] = it->second.detail;
      o["age"] = it->second.lastCheck ? (millis() - it->second.lastCheck) / 1000 : -1;
    } else {
      o["health"] = "unknown";
    }
  }
  Status::unlock();
  doc["identify"] = Status::identifyId();
  sendJson(200, doc);
}

void handleGetConfig() {
  if (!authorized()) return;
  JsonDocument doc;
  Config::lock();
  Config::toJson(Config::get(), doc, false);
  Config::unlock();
  sendJson(200, doc);
}

void handlePostConfig() {
  if (!authorized()) return;
  JsonDocument body;
  if (!parseBody(body)) return;
  String error;
  Config::lock();
  String oldName = Config::get().name;
  bool ok = Config::fromJson(Config::get(), body.as<JsonVariantConst>(), error);
  String newName = Config::get().name;
  Config::unlock();
  if (!ok) {
    sendError(400, error);
    return;
  }
  if (!Config::save()) {
    sendError(500, "Saving failed");
    return;
  }
  Status::requestCheck();
  JsonDocument doc;
  doc["ok"] = true;
  doc["restartNeeded"] = oldName != newName;  // the new hostname applies after a restart
  sendJson(200, doc);
}

void handleDefaultDependency() {
  if (!authorized()) return;
  Config::lock();
  String dep = Config::defaultDependency(Config::get(), checkTypeFromName(server.arg("type")), server.arg("self"));
  Config::unlock();
  JsonDocument doc;
  doc["dependsOn"] = dep;
  sendJson(200, doc);
}

void handleIdentify() {
  if (!authorized()) return;
  JsonDocument body;
  if (!parseBody(body)) return;
  String id = body["id"] | "";
  uint32_t ms = body["ms"] | 10000;
  Status::identify(id, min<uint32_t>(ms, 60000));
  JsonDocument doc;
  doc["ok"] = true;
  sendJson(200, doc);
}

void handleCheckNow() {
  if (!authorized()) return;
  Status::requestCheck();
  JsonDocument doc;
  doc["ok"] = true;
  sendJson(200, doc);
}

// checks a (possibly unsaved) module right away, for the "test" button
void handleTest() {
  if (!authorized()) return;
  JsonDocument body;
  if (!parseBody(body)) return;
  ModuleConfig m;
  m.name = body["name"] | "Test";
  m.type = checkTypeFromName(body["type"] | "ping");
  m.target = body["target"] | "";
  m.target.trim();
  m.warnMs = body["warnMs"] | 0;
  m.okStates = body["okStates"] | "";
  m.warnStates = body["warnStates"] | "";
  Config::lock();
  AppConfig cfg = Config::get();
  Config::unlock();
  CheckResult r = Checks::run(m, cfg);
  JsonDocument doc;
  doc["health"] = healthName(r.health);
  doc["detail"] = r.detail;
  sendJson(200, doc);
}

void handleRestart() {
  if (!authorized()) return;
  JsonDocument doc;
  doc["ok"] = true;
  sendJson(200, doc);
  restartAt = millis() + 800;
}

void handleWifiReset() {
  if (!authorized()) return;
  Net::clearCredentials();
  JsonDocument doc;
  doc["ok"] = true;
  sendJson(200, doc);
  restartAt = millis() + 800;
}

// ---------- WiFi setup ----------

void handleScan() {
  if (!authorized()) return;
  int n = WiFi.scanNetworks();
  JsonDocument doc;
  JsonArray arr = doc["networks"].to<JsonArray>();
  for (int i = 0; i < n; i++) {
    String s = WiFi.SSID(i);
    if (s.isEmpty()) continue;
    bool dup = false;
    for (JsonVariant v : arr) dup |= (v["ssid"].as<String>() == s);
    if (dup) continue;
    JsonObject o = arr.add<JsonObject>();
    o["ssid"] = s;
    o["rssi"] = WiFi.RSSI(i);
    o["open"] = WiFi.encryptionType(i) == WIFI_AUTH_OPEN;
  }
  WiFi.scanDelete();
  sendJson(200, doc);
}

void handleWifiSave() {
  if (!authorized()) return;
  JsonDocument body;
  if (!parseBody(body)) return;
  String ssid = body["ssid"] | "";
  String pass = body["password"] | "";
  ssid.trim();
  if (ssid.isEmpty()) {
    sendError(400, "Please choose a WiFi network");
    return;
  }
  Net::saveCredentials(ssid, pass);
  {
    String error;
    JsonDocument c;
    if (body["name"].is<const char *>()) c["name"] = body["name"];
    if (body["language"].is<const char *>()) c["language"] = body["language"];
    Config::lock();
    AppConfig &cfg = Config::get();
    Config::fromJson(cfg, c.as<JsonVariantConst>(), error);
    // default module name in the chosen language
    for (auto &m : cfg.modules) {
      if (m.type == CheckType::Wlan && cfg.language == "de" && m.name == "WiFi") m.name = "WLAN";
      if (m.type == CheckType::Wlan && cfg.language == "en" && m.name == "WLAN") m.name = "WiFi";
    }
    Config::unlock();
    Config::save();
  }
  JsonDocument doc;
  doc["ok"] = true;
  doc["hostname"] = Config::hostname();
  sendJson(200, doc);
  restartAt = millis() + 1500;
}

// ---------- firmware update via the web interface ----------

void handleUpdateDone() {
  if (!authorized()) return;
  JsonDocument doc;
  doc["ok"] = updateOk;
  if (!updateOk) doc["error"] = updateError.isEmpty() ? String("Update failed") : updateError;
  sendJson(updateOk ? 200 : 500, doc);
  if (updateOk) restartAt = millis() + 1000;
}

void handleUpdateUpload() {
  HTTPUpload &up = server.upload();
  if (up.status == UPLOAD_FILE_START) {
    updateOk = false;
    updateError = "";
    // check the password at the start; nothing is written without it
    Config::lock();
    String pw = Config::get().password;
    Config::unlock();
    if (!pw.isEmpty() && !server.authenticate("admin", pw.c_str())) {
      updateError = "Not logged in";
      return;
    }
    if (!Update.begin(UPDATE_SIZE_UNKNOWN)) updateError = Update.errorString();
  } else if (up.status == UPLOAD_FILE_WRITE) {
    if (updateError.isEmpty() && Update.write(up.buf, up.currentSize) != up.currentSize) updateError = Update.errorString();
  } else if (up.status == UPLOAD_FILE_END) {
    if (updateError.isEmpty()) {
      if (Update.end(true)) updateOk = true;
      else updateError = Update.errorString();
    }
  } else if (up.status == UPLOAD_FILE_ABORTED) {
    Update.abort();
    updateError = "Aborted";
  }
}
}  // namespace

namespace Web {

void begin() {
  server.on("/", HTTP_GET, handleRoot);
  server.on("/labels.html", HTTP_GET, handleLabels);
  server.on("/api/status", HTTP_GET, handleStatus);
  server.on("/api/config", HTTP_GET, handleGetConfig);
  server.on("/api/config", HTTP_POST, handlePostConfig);
  server.on("/api/default-dependency", HTTP_GET, handleDefaultDependency);
  server.on("/api/identify", HTTP_POST, handleIdentify);
  server.on("/api/check", HTTP_POST, handleCheckNow);
  server.on("/api/test", HTTP_POST, handleTest);
  server.on("/api/restart", HTTP_POST, handleRestart);
  server.on("/api/wifi/reset", HTTP_POST, handleWifiReset);
  server.on("/api/scan", HTTP_GET, handleScan);
  server.on("/api/wifi", HTTP_POST, handleWifiSave);
  server.on("/api/update", HTTP_POST, handleUpdateDone, handleUpdateUpload);
  server.onNotFound(handleNotFound);
  server.begin();
}

void loop() {
  server.handleClient();
  if (restartAt && (int32_t)(millis() - restartAt) > 0) {
    delay(100);
    ESP.restart();
  }
}

}  // namespace Web
