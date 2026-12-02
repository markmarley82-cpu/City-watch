#!/bin/sh
# Builds the Godot version for Windows (x86_64) into build/windows/ and zips it.
#   tools/build-godot-windows.sh /path/to/Godot_v4.3-stable
# Needs Godot 4.3 and its Windows export templates. Pictures stay lossless.
set -e
GODOT="${1:-godot}"
python3 "$(dirname "$0")/godot-oath.py"
cd "$(dirname "$0")/../godot"
"$GODOT" --headless --import >/dev/null 2>&1 || true
rm -rf ../build/windows && mkdir -p ../build/windows
"$GODOT" --headless --export-release "Windows" ../build/windows/CityWatch.exe
cd ../build && rm -f CityWatch-windows.zip && cd windows && zip -q -9 ../CityWatch-windows.zip CityWatch.exe CityWatch.pck && ls -la .. .
