#include "net.h"

#include <DNSServer.h>
#include <ESPmDNS.h>
#include <Preferences.h>
#include <WiFi.h>
#include <time.h>

#include "config.h"
#include "leds.h"

namespace {
Preferences prefs;
DNSServer dns;
String storedSsid, storedPass;
bool apActive = false;
bool mdnsStarted = false;
uint32_t disconnectedSince = 0;
uint32_t lastReconnect = 0;
const uint32_t AP_AFTER_MS = 120000;  // bei Verbindungsproblemen Hotspot nach 2 Minuten zusätzlich öffnen

void startAp() {
  if (apActive) return;
  WiFi.mode(storedSsid.isEmpty() ? WIFI_AP : WIFI_AP_STA);
  WiFi.softAP(Net::setupSsid().c_str());
  dns.start(53, "*", WiFi.softAPIP());  // Captive Portal: jede Adresse zeigt auf die Einrichtungsseite
  apActive = true;
  Serial.printf("[net] Einrichtungs-Hotspot \"%s\" aktiv, http://%s\n", Net::setupSsid().c_str(),
                WiFi.softAPIP().toString().c_str());
}

void stopAp() {
  if (!apActive) return;
  dns.stop();
  WiFi.softAPdisconnect(true);
  WiFi.mode(WIFI_STA);
  apActive = false;
  Serial.println("[net] Einrichtungs-Hotspot beendet");
}

void onConnected() {
  Serial.printf("[net] verbunden mit %s, IP %s\n", storedSsid.c_str(), WiFi.localIP().toString().c_str());
  Config::lock();
  String tz = Config::get().timezone;
  Config::unlock();
  configTzTime(tz.c_str(), "pool.ntp.org", "time.cloudflare.com");
  if (!mdnsStarted) {
    String host = Config::hostname();
    if (MDNS.begin(host.c_str())) {
      MDNS.addService("http", "tcp", 80);
      mdnsStarted = true;
      Serial.printf("[net] erreichbar unter http://%s.local\n", host.c_str());
    }
  }
}
}  // namespace

namespace Net {

String setupSsid() { return "StatusWall-Setup"; }
bool hasCredentials() { return !storedSsid.isEmpty(); }
bool setupActive() { return apActive; }
String ssid() { return storedSsid; }

void saveCredentials(const String &s, const String &p) {
  prefs.begin("wifi", false);
  prefs.putString("ssid", s);
  prefs.putString("pass", p);
  prefs.end();
}

void clearCredentials() {
  prefs.begin("wifi", false);
  prefs.clear();
  prefs.end();
}

void begin() {
  prefs.begin("wifi", true);
  storedSsid = prefs.getString("ssid", "");
  storedPass = prefs.getString("pass", "");
  prefs.end();

  WiFi.persistent(false);
  WiFi.setHostname(Config::hostname().c_str());
  if (storedSsid.isEmpty()) {
    startAp();
    Leds::setMode(Leds::Mode::Setup);
    return;
  }
  WiFi.mode(WIFI_STA);
  WiFi.setAutoReconnect(true);
  WiFi.begin(storedSsid.c_str(), storedPass.c_str());
  disconnectedSince = millis();
}

void loop() {
  static bool wasConnected = false;
  if (apActive) dns.processNextRequest();
  if (storedSsid.isEmpty()) return;

  bool connected = WiFi.status() == WL_CONNECTED;
  if (connected && !wasConnected) {
    onConnected();
    stopAp();
  }
  if (!connected) {
    if (wasConnected) disconnectedSince = millis();
    // regelmäßig neu versuchen; die WLAN-LED zeigt den Ausfall an
    if (millis() - lastReconnect > 15000) {
      lastReconnect = millis();
      WiFi.disconnect();
      WiFi.begin(storedSsid.c_str(), storedPass.c_str());
    }
    // Falls sich das WLAN-Passwort geändert hat: Hotspot zusätzlich öffnen
    if (!apActive && millis() - disconnectedSince > AP_AFTER_MS) startAp();
  }
  wasConnected = connected;
}

}  // namespace Net
