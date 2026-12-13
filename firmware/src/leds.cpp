#include "leds.h"

#include <Adafruit_NeoPixel.h>
#include <time.h>

#include "config.h"
#include "status.h"

namespace {
Adafruit_NeoPixel strip;
uint8_t currentPin = 255;
uint16_t currentCount = 0;
Leds::Mode mode = Leds::Mode::Boot;
uint32_t modeSince = 0;
uint32_t lastUpdate = 0;

struct Rgb {
  uint8_t r, g, b;
};

// Farben bei voller Helligkeit; die Helligkeit wird danach skaliert.
const Rgb GREEN = {0, 255, 40};
const Rgb YELLOW = {255, 150, 0};
const Rgb RED = {255, 0, 0};
const Rgb GREY = {90, 90, 110};
const Rgb WHITE = {255, 255, 255};
const Rgb OFF = {0, 0, 0};

uint32_t scaled(const Rgb &c, uint16_t level) {
  // level 0..255
  return Adafruit_NeoPixel::Color((c.r * level) / 255, (c.g * level) / 255, (c.b * level) / 255);
}

bool isNight(const AppConfig &cfg) {
  if (!cfg.night.enabled) return false;
  time_t now = time(nullptr);
  if (now < 1700000000) return false;  // Uhrzeit noch nicht bekannt
  struct tm t;
  localtime_r(&now, &t);
  uint16_t m = t.tm_hour * 60 + t.tm_min;
  if (cfg.night.fromMin == cfg.night.toMin) return false;
  if (cfg.night.fromMin < cfg.night.toMin) return m >= cfg.night.fromMin && m < cfg.night.toMin;
  return m >= cfg.night.fromMin || m < cfg.night.toMin;  // über Mitternacht
}

void ensureStrip(uint8_t pin, uint16_t count) {
  if (pin == currentPin && count == currentCount) return;
  strip.clear();
  if (currentCount) strip.show();
  strip.updateType(NEO_GRB + NEO_KHZ800);
  strip.updateLength(count ? count : 1);
  strip.setPin(pin);
  strip.begin();
  strip.setBrightness(255);  // Helligkeit rechnen wir selbst
  currentPin = pin;
  currentCount = count;
}
}  // namespace

namespace Leds {

void begin() {
  Config::lock();
  AppConfig &cfg = Config::get();
  ensureStrip(cfg.ledPin, cfg.modules.size());
  Config::unlock();
  modeSince = millis();
}

void setMode(Mode m) {
  if (m == mode) return;
  mode = m;
  modeSince = millis();
}

void update() {
  uint32_t now = millis();
  if (now - lastUpdate < 30) return;
  lastUpdate = now;

  Config::lock();
  const AppConfig &cfg = Config::get();
  uint8_t pin = cfg.ledPin;
  std::vector<String> ids;
  for (const auto &m : cfg.modules) ids.push_back(m.id);
  uint16_t level = isNight(cfg) ? cfg.night.brightness : cfg.brightness;
  uint8_t dayLevel = cfg.brightness;
  Config::unlock();

  ensureStrip(pin, ids.size());
  uint32_t t = now - modeSince;

  if (mode == Mode::Boot) {
    // eine LED nach der anderen kurz weiß
    for (size_t i = 0; i < ids.size(); i++) {
      bool on = (t / 120) % (ids.size() + 2) == i;
      strip.setPixelColor(i, on ? scaled(WHITE, dayLevel / 2 + 4) : 0);
    }
    strip.show();
    return;
  }

  if (mode == Mode::Setup) {
    // langsames Atmen in Weiß: "Bitte WLAN einrichten"
    float phase = (sin(t / 700.0f) + 1.0f) / 2.0f;
    uint16_t l = 4 + phase * (dayLevel / 2);
    for (size_t i = 0; i < ids.size(); i++) strip.setPixelColor(i, scaled(WHITE, l));
    strip.show();
    return;
  }

  String ident = Status::identifyId();
  bool blinkOn = (now / 500) % 2 == 0;
  bool fastOn = (now / 150) % 2 == 0;

  Status::lock();
  auto &all = Status::all();
  for (size_t i = 0; i < ids.size(); i++) {
    uint32_t color = 0;
    if (ids[i] == ident) {
      color = fastOn ? scaled(WHITE, max<uint16_t>(level, 40)) : 0;
    } else {
      auto it = all.find(ids[i]);
      Health h = it == all.end() ? Health::Unknown : it->second.shown;
      switch (h) {
        case Health::Ok: color = scaled(GREEN, level); break;
        case Health::Warn: color = scaled(YELLOW, level); break;
        case Health::Fail: color = blinkOn ? scaled(RED, level) : 0; break;
        case Health::Dependent: color = scaled(GREY, max<uint16_t>(level / 3, 2)); break;
        default: {
          // noch nicht geprüft: schwach atmend
          float phase = (sin(now / 400.0f) + 1.0f) / 2.0f;
          color = scaled(WHITE, 2 + phase * max<uint16_t>(level / 4, 2));
        }
      }
    }
    strip.setPixelColor(i, color);
  }
  Status::unlock();
  strip.show();
}

}  // namespace Leds
