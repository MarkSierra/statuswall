"""Packt die Weboberfläche (firmware/web/*.html) gzip-komprimiert in src/web_assets.h.

Wird von PlatformIO vor jedem Build automatisch ausgeführt (extra_scripts),
kann aber auch direkt aufgerufen werden:  python tools/embed_web.py
"""
import gzip
import os
import re

try:  # innerhalb von PlatformIO
    Import("env")  # noqa: F821  (von PlatformIO bereitgestellt)
    PROJECT_DIR = env["PROJECT_DIR"]  # noqa: F821
except NameError:  # direkter Aufruf
    PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

WEB_DIR = os.path.join(PROJECT_DIR, "web")
OUT = os.path.join(PROJECT_DIR, "src", "web_assets.h")


def symbol(name):
    return re.sub(r"[^A-Za-z0-9]", "_", name).upper()


def main():
    parts = [
        "// Automatisch erzeugt von tools/embed_web.py – nicht von Hand bearbeiten.\n",
        "#pragma once\n#include <Arduino.h>\n\n",
    ]
    for name in sorted(os.listdir(WEB_DIR)):
        if not name.endswith(".html"):
            continue
        with open(os.path.join(WEB_DIR, name), "rb") as f:
            raw = f.read()
        data = gzip.compress(raw, compresslevel=9, mtime=0)
        sym = symbol(name)
        parts.append(f"// {name}: {len(raw)} Bytes, gzip {len(data)} Bytes\n")
        parts.append(f"static const size_t {sym}_LEN = {len(data)};\n")
        parts.append(f"static const uint8_t {sym}[] PROGMEM = {{\n")
        for i in range(0, len(data), 20):
            parts.append("  " + ", ".join(f"0x{b:02x}" for b in data[i:i + 20]) + ",\n")
        parts.append("};\n\n")
    content = "".join(parts)
    old = None
    if os.path.exists(OUT):
        with open(OUT, "r", encoding="utf-8") as f:
            old = f.read()
    if old != content:
        with open(OUT, "w", encoding="utf-8") as f:
            f.write(content)
        print("web_assets.h aktualisiert")


main()
