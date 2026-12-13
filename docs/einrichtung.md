# Einrichtung

## 1. Firmware installieren (im Browser)

Am PC mit **Chrome oder Edge** die Installationsseite öffnen, den Kopf per USB-C anschließen, **Installieren** klicken. Details stehen auf der Seite selbst (`installer/index.html`).

Die Installationsseite wird automatisch per GitHub Pages veröffentlicht, sobald im Repository unter *Settings → Pages → Source* „GitHub Actions“ eingestellt ist. Adresse: `https://<github-name>.github.io/statuswall/`.

Ohne GitHub Pages: Firmware selbst bauen und flashen, siehe unten „Für Entwickler“.

## 2. WLAN einrichten

1. Nach der Installation „atmen“ alle LEDs langsam weiß.
2. Mit dem Handy das WLAN **StatusWall-Setup** auswählen. Die Einrichtungsseite öffnet sich meist von selbst, sonst `http://192.168.4.1` aufrufen.
3. Heim-WLAN auswählen, Passwort eingeben, einen Namen vergeben (z. B. „StatusWall Oma“) und **Verbinden** drücken.
4. Handy wieder ins normale WLAN, dann `http://statuswall.local` öffnen (bzw. `http://statuswall-oma.local`). Klappt `.local` nicht (manche Android-Geräte): die IP-Adresse im Router nachsehen.

Ändert sich später das WLAN-Passwort: Die StatusWall öffnet nach 2 Minuten ohne Verbindung zusätzlich wieder den Hotspot **StatusWall-Setup**. Die WLAN-LED blinkt solange rot.

## 3. Module anlegen

Die Liste in der Weboberfläche entspricht der Reihenfolge an der Wand (oben → unten). Ab Werk sind **WLAN** und **Internet** angelegt.

Für jedes Modul an der Wand:

1. **„+ Modul hinzufügen“** (das neue ist das unterste)
2. **Name** eintragen (wie auf dem Label)
3. **Prüfart** wählen und Adresse eintragen
4. **„Jetzt testen“** – zeigt sofort das Ergebnis
5. **„LED an der Wand blinken lassen“** – zeigt, welches Modul an der Wand gemeint ist
6. **Speichern**

### Prüfarten

| Prüfart | Eintrag | Grün | Gelb | Rot |
|---|---|---|---|---|
| **WLAN** | – | verbunden, Router antwortet | Router antwortet nicht oder Empfang schwach | keine WLAN-Verbindung |
| **Ping** | Adresse(n), eine pro Zeile, z. B. `1.1.1.1` und `8.8.8.8` | eine Adresse antwortet | langsamer als 150 ms | keine antwortet |
| **Webseite** | URL, z. B. `http://homeassistant.local:8123` | Seite antwortet | langsamer als 2 s | nicht erreichbar / Serverfehler |
| **Port** | `adresse:port`, z. B. `192.168.1.20:445` (NAS) | Port offen | – | geschlossen |
| **Home Assistant** | Entität, z. B. `binary_sensor.drucker_online` | Zustand aus „Grün bei Zustand“ (Standard: on, home, online, ok …) | Zustand aus „Gelb bei Zustand“ | alles andere |
| **Mehrere Geräte** | eine Adresse pro Zeile, z. B. alle Kameras | alle erreichbar | mindestens eins weg | alle weg |

Die Grenzen für Gelb lassen sich pro Modul ändern („Gelb ab … ms“).

### Abhängigkeiten: nur die Ursache leuchtet rot

Unter **„Hängt ab von“** steht, welches Modul Voraussetzung ist. Fällt dieses aus, wird das abhängige Modul **grau** statt rot. Beispiel: Fällt das WLAN aus, leuchtet nur „WLAN“ rot, alles darunter grau.

Die Firmware belegt das automatisch vor: alles hängt vom WLAN ab, Home-Assistant-Prüfungen vom Home-Assistant-Modul. Nur in Sonderfällen ändern, z. B. „E-Mail“ hängt von „Internet“ ab.

### Home Assistant verbinden

Nur für die Prüfart „Home Assistant“ nötig:

1. In Home Assistant am besten einen eigenen Benutzer ohne Administratorrechte anlegen (z. B. „statuswall“).
2. Als dieser Benutzer: **Profil → Sicherheit → Langlebige Zugangs-Token → Token erstellen**.
3. In der StatusWall unter **Einstellungen → Home Assistant** die Adresse (`http://homeassistant.local:8123`) und den Token eintragen, speichern.

Der Token wird auf der StatusWall gespeichert und in der Weboberfläche nicht wieder angezeigt.

## 4. Einstellungen

- **Helligkeit tagsüber** und **Nachtmodus** (Standard 22–7 Uhr gedimmt; die Uhrzeit holt sich die StatusWall aus dem Internet).
- **Prüfen alle … Sekunden** (Standard 30).
- **Rot erst nach … Fehlschlägen** (Standard 2) – verhindert Flackern bei kurzen Aussetzern. Die WLAN-LED reagiert sofort.
- **Passwort** für die Weboberfläche (Benutzername `admin`). Empfehlenswert, wenn andere im WLAN nichts verstellen sollen.

## 5. Updates

Neue Firmware: Datei `statuswall-update.bin` von der Installationsseite laden und in der Weboberfläche unter **System → Firmware aktualisieren** hochladen. Einstellungen bleiben erhalten.

## Die LEDs verstehen

| LED | Bedeutung |
|---|---|
| alle laufen nacheinander kurz weiß | Start |
| alle atmen langsam weiß | WLAN noch nicht eingerichtet – Hotspot „StatusWall-Setup“ ist offen |
| eine atmet schwach weiß | wird gerade zum ersten Mal geprüft |
| eine blinkt schnell weiß | „LED an der Wand blinken lassen“ aus der Weboberfläche |
| grün / gelb / rot blinkend / grau | Status, siehe oben |

## Für Verwandte einrichten

- Reihenfolge von oben nach unten so wie der Weg ins Internet: **WLAN → Internet → Dienste** (E-Mail, Bank, Fernseher …). Dann ist die oberste rote Lampe immer die Ursache.
- Passwort für die Weboberfläche setzen.
- Name vergeben (z. B. „StatusWall Oma“), dann ist sie unter `http://statuswall-oma.local` erreichbar.
- Am Telefon reicht: „Welche Lampe ist rot?“

## Fehlerbehebung

| Problem | Lösung |
|---|---|
| Browser findet beim Installieren kein Gerät | anderes USB-Kabel (manche können nur laden); BOOT gedrückt halten, RESET drücken, BOOT loslassen |
| `statuswall.local` geht nicht | IP-Adresse im Router nachsehen (Gerätename = Name der StatusWall) |
| Ab einem Modul bleibt alles dunkel | Daten-Lötstelle dieses Moduls oder des Moduls darüber prüfen; Pfeil auf dem LED-Stück muss nach unten zeigen |
| Farben falsch (z. B. rot statt grün) | anderer LED-Typ; in `firmware/src/leds.cpp` die Farbreihenfolge `NEO_GRB` auf `NEO_RGB` ändern |
| Home Assistant: „Token ungültig“ | Token neu erstellen und eintragen |
| Home Assistant: „Entität unbekannt“ | Entitäts-ID in Home Assistant unter Einstellungen → Entitäten kopieren |

## Für Entwickler

```bash
cd firmware
pio run -t upload          # bauen und per USB flashen
pio device monitor         # Ausgaben ansehen
tools/build_release.sh     # Dateien für den Browser-Installer erzeugen
```

Die Weboberfläche liegt als normale HTML-Datei in `firmware/web/` und wird beim Bauen automatisch komprimiert in die Firmware eingebettet.

Schnittstelle (JSON): `GET /api/status`, `GET/POST /api/config`, `POST /api/test`, `POST /api/identify`, `POST /api/check`, `POST /api/update` (Firmware-Datei), `POST /api/restart`, `POST /api/wifi/reset`.
