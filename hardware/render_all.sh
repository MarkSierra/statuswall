#!/usr/bin/env bash
# Renders all STL files into stl/. Requires OpenSCAD (https://openscad.org).
# Labels are made with the label generator (web UI / website) or labels.scad.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p stl
for p in module head end_cap rail_end foot test_piece; do
  echo "STL: $p"
  openscad -q -D "part=\"$p\"" -o "stl/$p.stl" statuswall.scad
done
for n in 1 2 3 4 5; do
  echo "STL: rail_$n / rail_top_$n"
  openscad -q -D 'part="rail"' -D "slots=$n" -o "stl/rail_$n.stl" statuswall.scad
  openscad -q -D 'part="rail_top"' -D "slots=$n" -o "stl/rail_top_$n.stl" statuswall.scad
done
