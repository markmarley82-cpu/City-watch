#!/bin/sh
# Builds the Godot version as a web page into dist/godot/ (published with the
# browser game on GitHub Pages at .../City-watch/godot/).
#   tools/build-godot-web.sh /path/to/Godot_v4.3-stable
# Needs Godot 4.3 and its web export templates installed. Pictures are stored
# lossy (quality 0.82) for the web build only, to keep the download small; the
# PC project itself is left lossless. Every district but Watch Square goes in
# its own city-<name>.pck, downloaded when you first walk there.
set -e
GODOT="${1:-godot}"
python3 "$(dirname "$0")/godot-oath.py"
cd "$(dirname "$0")/../godot"
"$GODOT" --headless --import >/dev/null 2>&1 || true
for f in $(find assets -name "*.webp.import" -o -name "*.png.import" -o -name "*.jpg.import"); do
  sed -i 's/^compress\/mode=0/compress\/mode=1/; s/^compress\/lossy_quality=.*/compress\/lossy_quality=0.82/' "$f"
done
"$GODOT" --headless --import >/dev/null 2>&1 || true
DISTRICTS=$(ls assets/city | grep -v '^watch-square$' | tr '\n' ' ')
EXCL="tests/*, tools/*"
for d in $DISTRICTS; do EXCL="$EXCL, assets/city/$d/*"; done
cp export_presets.cfg /tmp/export_presets.cfg.keep
# Only the first (Web) preset leaves the districts out.
awk -v ex="$EXCL" 'BEGIN{n=0} /^exclude_filter=/{n++; if(n==1){print "exclude_filter=\"" ex "\""; next}} {print}' /tmp/export_presets.cfg.keep > export_presets.cfg
mkdir -p ../dist/godot
rm -f ../dist/godot/city-*.pck
"$GODOT" --headless --export-release "Web" ../dist/godot/index.html || { cp /tmp/export_presets.cfg.keep export_presets.cfg; exit 1; }
cp /tmp/export_presets.cfg.keep export_presets.cfg
"$GODOT" --headless --script res://tools/pack_districts.gd -- "$(cd ../dist/godot && pwd)" $DISTRICTS
# Put the PC project back to lossless pictures.
for f in $(find assets -name "*.webp.import" -o -name "*.png.import" -o -name "*.jpg.import"); do
  sed -i 's/^compress\/mode=1/compress\/mode=0/' "$f"
done
ls -la ../dist/godot
