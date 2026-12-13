#!/usr/bin/env bash
# Erzeugt alle STL-Dateien neu. Braucht OpenSCAD (https://openscad.org).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p stl labels
for p in modul kopf fuss testteil; do
  echo "STL: $p"
  openscad -q -D "part=\"$p\"" -o "stl/$p.stl" statuswall.scad
done
for n in 1 2 3 4 5; do
  echo "STL: schiene_$n"
  openscad -q -D 'part="schiene"' -D "plaetze=$n" -o "stl/schiene_$n.stl" statuswall.scad
  openscad -q -D 'part="schiene_oben"' -D "plaetze=$n" -o "stl/schiene_oben_$n.stl" statuswall.scad
done
# Fertige Labels
while IFS= read -r name; do
  [ -z "$name" ] && continue
  file="labels/$(echo "$name" | tr ' /' '__').stl"
  echo "Label: $name"
  openscad -q -D "text_label=\"$name\"" -o "$file" labels.scad
done < label_namen.txt
