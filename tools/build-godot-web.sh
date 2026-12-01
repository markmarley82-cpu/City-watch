#!/bin/sh
# Builds the Godot version as a web page into dist/godot/ (published with the
# browser game on GitHub Pages at .../City-watch/godot/).
#   tools/build-godot-web.sh /path/to/Godot_v4.3-stable
# Needs Godot 4.3 and its web export templates installed. Pictures are stored
# lossy (quality 0.82) for the web build only, to keep the download small; the
# PC project itself is left lossless.
set -e
GODOT="${1:-godot}"
cd "$(dirname "$0")/../godot"
"$GODOT" --headless --import >/dev/null 2>&1 || true
for f in $(find assets -name "*.webp.import" -o -name "*.png.import" -o -name "*.jpg.import"); do
  sed -i 's/^compress\/mode=0/compress\/mode=1/; s/^compress\/lossy_quality=.*/compress\/lossy_quality=0.82/' "$f"
done
"$GODOT" --headless --import >/dev/null 2>&1 || true
mkdir -p ../dist/godot
"$GODOT" --headless --export-release "Web" ../dist/godot/index.html
# Put the PC project back to lossless pictures.
for f in $(find assets -name "*.webp.import" -o -name "*.png.import" -o -name "*.jpg.import"); do
  sed -i 's/^compress\/mode=1/compress\/mode=0/' "$f"
done
ls -la ../dist/godot
