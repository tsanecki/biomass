#!/bin/sh
set -eu

mkdir -p build
python3 tools/generate_avatars.py
python3 tools/generate_objects.py
python3 tools/generate_forms.py
python3 tools/generate_fonts.py
python3 tools/generate_level.py
python3 tools/generate_title.py
python3 tools/generate_enemies.py
python3 tools/generate_landing.py
mads src/biomass.asm -o:build/biomass.xex -t:build/biomass.lab
