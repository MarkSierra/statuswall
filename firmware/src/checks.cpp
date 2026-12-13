#include "checks.h"

#include <ArduinoJson.h>
#include <HTTPClient.h>
#include <WiFi.h>
#include <WiFiClientSecure.h>
#include <freertos/FreeRTOS.h>
#include <freertos/semphr.h>
#include <freertos/task.h>

#include "ping/ping_sock.h"

namespace {

const uint16_t PING_WARN_MS = 150;
const uint16_t HTTP_WARN_MS = 2000;
const uint16_t TIMEOUT_MS = 3000;

// ---------- Hilfsfunktionen ----------

std::vector<String> splitList(const String &s) {
  std::vector<String> out;
  String cur;
  for (size_t i = 0; i <= s.length(); i++) {
    char ch = i < s.length() ? s[i] : '\n';
    if (ch == '\n' || ch == ',' || ch == ';' || ch == '\r') {
      cur.trim();
      if (!cur.isEmpty()) out.push_back(cur);
      cur = "";
    } else {
      cur += ch;
    }
  }
  return out;
}

bool listContains(const String &list, const String &value) {
  String v = value;
  v.toLowerCase();
  for (auto item : splitList(list)) {
    item.toLowerCase();
    if (item == v) return true;
  }
  return false;
}

// Host und Port aus "host:port" oder einer URL lesen
bool splitHostPort(String s, String &host, uint16_t &port) {
  int scheme = s.indexOf("://");
  if (scheme >= 0) s = s.substring(scheme + 3);
  int slash = s.indexOf('/');
  if (slash >= 0) s = s.substring(0, slash);
  int colon = s.lastIndexOf(':');
  if (colon < 1) return false;
  host = s.substring(0, colon);
  port = s.substring(colon + 1).toInt();
  return port > 0;
}

// ---------- Ping (ICMP, über lwIP) ----------

struct PingCtx {
  SemaphoreHandle_t done;
  uint32_t received;
  uint32_t totalMs;
};

void onPingSuccess(esp_ping_handle_t hdl, void *args) {
  auto *ctx = static_cast<PingCtx *>(args);
  uint32_t elapsed = 0;
  esp_ping_get_profile(hdl, ESP_PING_PROF_TIMEGAP, &elapsed, sizeof(elapsed));
  ctx->received++;
  ctx->totalMs += elapsed;
}
void onPingTimeout(esp_ping_handle_t, void *) {}
void onPingEnd(esp_ping_handle_t, void *args) { xSemaphoreGive(static_cast<PingCtx *>(args)->done); }

// Gibt true zurück, wenn mindestens eine Antwort kam. avgMs = mittlere Antwortzeit.
bool ping(const String &host, uint8_t count, uint32_t &avgMs) {
  avgMs = 0;
  IPAddress ip;
  if (!ip.fromString(host) && !WiFi.hostByName(host.c_str(), ip)) return false;

  esp_ping_config_t config = ESP_PING_DEFAULT_CONFIG();
  config.target_addr.type = IPADDR_TYPE_V4;
  config.target_addr.u_addr.ip4.addr = static_cast<uint32_t>(ip);
  config.count = count;
  config.interval_ms = 250;
  config.timeout_ms = 1000;
  config.task_stack_size = 3072;

  PingCtx ctx{xSemaphoreCreateBinary(), 0, 0};
  esp_ping_callbacks_t cbs;
  cbs.cb_args = &ctx;
  cbs.on_ping_success = onPingSuccess;
  cbs.on_ping_timeout = onPingTimeout;
  cbs.on_ping_end = onPingEnd;

  esp_ping_handle_t handle;
  if (esp_ping_new_session(&config, &cbs, &handle) != ESP_OK) {
    vSemaphoreDelete(ctx.done);
    return false;
  }
  esp_ping_start(handle);
  xSemaphoreTake(ctx.done, pdMS_TO_TICKS(count * 1300 + 2000));
  esp_ping_stop(handle);
  esp_ping_delete_session(handle);
  vSemaphoreDelete(ctx.done);

  if (ctx.received == 0) return false;
  avgMs = ctx.totalMs / ctx.received;
  return true;
}

// ---------- einzelne Prüfarten ----------

CheckResult checkWlan() {
  CheckResult r;
  if (WiFi.status() != WL_CONNECTED) {
    r.health = Health::Fail;
    r.detail = "nicht verbunden";
    return r;
  }
  uint32_t ms;
  IPAddress gw = WiFi.gatewayIP();
  if (ping(gw.toString(), 2, ms)) {
    r.health = WiFi.RSSI() < -80 ? Health::Warn : Health::Ok;
    r.detail = String(WiFi.RSSI()) + " dBm";
  } else {
    r.health = Health::Warn;
    r.detail = "Router antwortet nicht";
  }
  return r;
}

CheckResult checkPing(const ModuleConfig &m) {
  // Mehrere Adressen = Alternativen: eine Antwort reicht (z. B. 1.1.1.1 und 8.8.8.8)
  CheckResult r;
  auto hosts = splitList(m.target);
  if (hosts.empty()) {
    r.health = Health::Unknown;
    r.detail = "keine Adresse";
    return r;
  }
  uint16_t warn = m.warnMs ? m.warnMs : PING_WARN_MS;
  for (const auto &h : hosts) {
    uint32_t ms;
    if (ping(h, 3, ms)) {
      r.health = ms > warn ? Health::Warn : Health::Ok;
      r.detail = String(ms) + " ms";
      return r;
    }
  }
  r.health = Health::Fail;
  r.detail = "keine Antwort";
  return r;
}

CheckResult checkHttp(const ModuleConfig &m) {
  CheckResult r;
  String url = m.target;
  if (url.isEmpty()) {
    r.detail = "keine Adresse";
    return r;
  }
  if (url.indexOf("://") < 0) url = "http://" + url;
  HTTPClient http;
  http.setTimeout(TIMEOUT_MS);
  http.setConnectTimeout(TIMEOUT_MS);
  http.setFollowRedirects(HTTPC_STRICT_FOLLOW_REDIRECTS);
  WiFiClient plain;
  WiFiClientSecure secure;
  bool ok;
  uint32_t start = millis();
  if (url.startsWith("https://")) {
    secure.setInsecure();  // Erreichbarkeit zählt, nicht das Zertifikat
    ok = http.begin(secure, url);
  } else {
    ok = http.begin(plain, url);
  }
  if (!ok) {
    r.health = Health::Fail;
    r.detail = "ungültige Adresse";
    return r;
  }
  int code = http.GET();
  uint32_t ms = millis() - start;
  http.end();
  uint16_t warn = m.warnMs ? m.warnMs : HTTP_WARN_MS;
  if (code <= 0) {
    r.health = Health::Fail;
    r.detail = "nicht erreichbar";
  } else if (code >= 500) {
    r.health = Health::Fail;
    r.detail = "Fehler " + String(code);
  } else {
    // auch 401/403 heißt: der Dienst läuft
    r.health = ms > warn ? Health::Warn : Health::Ok;
    r.detail = String(ms) + " ms";
  }
  return r;
}

CheckResult checkPort(const ModuleConfig &m) {
  CheckResult r;
  String host;
  uint16_t port;
  if (!splitHostPort(m.target, host, port)) {
    r.detail = "Format: adresse:port";
    return r;
  }
  WiFiClient client;
  uint32_t start = millis();
  bool ok = client.connect(host.c_str(), port, TIMEOUT_MS);
  uint32_t ms = millis() - start;
  client.stop();
  if (ok) {
    r.health = (m.warnMs && ms > m.warnMs) ? Health::Warn : Health::Ok;
    r.detail = "offen";
  } else {
    r.health = Health::Fail;
    r.detail = "geschlossen";
  }
  return r;
}

CheckResult checkHomeAssistant(const ModuleConfig &m, const AppConfig &cfg) {
  CheckResult r;
  if (cfg.haUrl.isEmpty() || cfg.haToken.isEmpty()) {
    r.detail = "Home Assistant nicht eingerichtet";
    return r;
  }
  String entity = m.target;
  entity.trim();
  if (entity.isEmpty()) {
    r.detail = "keine Entität";
    return r;
  }
  HTTPClient http;
  http.setTimeout(TIMEOUT_MS);
  http.setConnectTimeout(TIMEOUT_MS);
  WiFiClient plain;
  WiFiClientSecure secure;
  String url = cfg.haUrl + "/api/states/" + entity;
  bool ok;
  if (url.startsWith("https://")) {
    secure.setInsecure();
    ok = http.begin(secure, url);
  } else {
    ok = http.begin(plain, url);
  }
  if (!ok) {
    r.health = Health::Fail;
    r.detail = "ungültige HA-Adresse";
    return r;
  }
  http.addHeader("Authorization", "Bearer " + cfg.haToken);
  int code = http.GET();
  if (code != 200) {
    http.end();
    r.health = Health::Fail;
    r.detail = code == 401 ? "Token ungültig" : code == 404 ? "Entität unbekannt" : "HA nicht erreichbar";
    return r;
  }
  JsonDocument filter;
  filter["state"] = true;
  JsonDocument doc;
  DeserializationError err = deserializeJson(doc, http.getStream(), DeserializationOption::Filter(filter));
  http.end();
  if (err) {
    r.health = Health::Fail;
    r.detail = "Antwort unlesbar";
    return r;
  }
  String state = doc["state"] | "";
  String okStates = m.okStates.isEmpty() ? String("on,home,online,ok,connected,open,true,running") : m.okStates;
  if (listContains(okStates, state)) {
    r.health = Health::Ok;
  } else if (listContains(m.warnStates, state)) {
    r.health = Health::Warn;
  } else {
    r.health = Health::Fail;
  }
  r.detail = state;
  return r;
}

CheckResult checkMulti(const ModuleConfig &m) {
  // Mehrere Geräte, z. B. Kameras: alle da = grün, einige weg = gelb, alle weg = rot
  CheckResult r;
  auto hosts = splitList(m.target);
  if (hosts.empty()) {
    r.detail = "keine Geräte";
    return r;
  }
  size_t up = 0;
  for (const auto &h : hosts) {
    uint32_t ms;
    if (ping(h, 2, ms)) up++;
  }
  if (up == hosts.size()) r.health = Health::Ok;
  else if (up == 0) r.health = Health::Fail;
  else r.health = Health::Warn;
  r.detail = String(up) + " von " + String(hosts.size());
  return r;
}

// ---------- Prüf-Aufgabe ----------

// Abhängigkeiten auflösen: fällt ein Modul aus (oder ist selbst grau), werden abhängige grau.
void applyDependencies(const std::vector<ModuleConfig> &mods) {
  auto &all = Status::all();
  for (const auto &m : mods) all[m.id].shown = all[m.id].raw;
  // mehrere Durchgänge für Ketten (WLAN -> Internet -> E-Mail)
  for (size_t pass = 0; pass < mods.size(); pass++) {
    bool changed = false;
    for (const auto &m : mods) {
      if (m.dependsOn.isEmpty()) continue;
      auto it = all.find(m.dependsOn);
      if (it == all.end()) continue;
      Health parent = it->second.shown;
      if ((parent == Health::Fail || parent == Health::Dependent) && all[m.id].shown != Health::Dependent &&
          all[m.id].raw != Health::Ok) {
        all[m.id].shown = Health::Dependent;
        changed = true;
      }
    }
    if (!changed) break;
  }
}

void checkTask(void *) {
  uint32_t lastRun = 0;
  bool first = true;
  for (;;) {
    AppConfig cfg;
    Config::lock();
    cfg = Config::get();
    Config::unlock();

    bool due = first || Status::takeCheckRequest() || (millis() - lastRun) >= cfg.intervalSec * 1000UL;
    if (!due) {
      vTaskDelay(pdMS_TO_TICKS(250));
      continue;
    }
    first = false;
    lastRun = millis();

    // veraltete Einträge entfernen
    Status::lock();
    auto &all = Status::all();
    for (auto it = all.begin(); it != all.end();) {
      bool exists = false;
      for (const auto &m : cfg.modules) exists |= (m.id == it->first);
      it = exists ? std::next(it) : all.erase(it);
    }
    Status::unlock();

    bool wifiUp = WiFi.status() == WL_CONNECTED;
    for (const auto &m : cfg.modules) {
      CheckResult res;
      if (m.type == CheckType::Wlan || wifiUp) {
        res = Checks::run(m, cfg);
      } else {
        res.health = Health::Fail;
        res.detail = "kein WLAN";
      }
      Status::lock();
      ModuleStatus &st = Status::all()[m.id];
      st.lastCheck = millis();
      st.detail = res.detail;
      if (res.health == Health::Fail) {
        if (st.fails < 255) st.fails++;
        // erst nach mehreren Fehlschlägen rot, damit kurze Aussetzer nicht flackern
        if (st.fails >= cfg.failsBeforeRed || st.raw == Health::Unknown || m.type == CheckType::Wlan) st.raw = Health::Fail;
      } else {
        st.fails = 0;
        st.raw = res.health;
      }
      applyDependencies(cfg.modules);
      Status::unlock();
      vTaskDelay(pdMS_TO_TICKS(20));
      if (Status::takeCheckRequest()) {
        // Neue Konfiguration oder "Jetzt prüfen": Durchlauf neu starten
        Status::requestCheck();
        break;
      }
    }
  }
}

}  // namespace

namespace Checks {

CheckResult run(const ModuleConfig &m, const AppConfig &cfg) {
  switch (m.type) {
    case CheckType::Wlan: return checkWlan();
    case CheckType::Ping: return checkPing(m);
    case CheckType::Http: return checkHttp(m);
    case CheckType::Port: return checkPort(m);
    case CheckType::HomeAssistant: return checkHomeAssistant(m, cfg);
    case CheckType::Multi: return checkMulti(m);
    default: {
      CheckResult r;
      r.detail = "keine Prüfung";
      return r;
    }
  }
}

void begin() { xTaskCreate(checkTask, "checks", 12288, nullptr, 1, nullptr); }

}  // namespace Checks
