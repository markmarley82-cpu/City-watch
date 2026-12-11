#!/bin/sh
# Builds the Godot version for Windows (x86_64) into build/windows/ and zips it.
#   tools/build-godot-windows.sh /path/to/Godot_v4.3-stable
# Needs Godot 4.3, its Windows export templates, Node.js and npm. Pictures stay lossless.
set -e
GODOT="${1:-godot}"
python3 "$(dirname "$0")/godot-oath.py"
cd "$(dirname "$0")/../godot"
"$GODOT" --headless --import >/dev/null 2>&1 || true
rm -rf ../build/windows && mkdir -p ../build/windows
# Stamp the build with its commit, so the game can tell whether a newer one is out (scripts/updater.gd).
printf '{"sha": "%s"}\n' "${BUILD_SHA:-dev}" > data/build.json
"$GODOT" --headless --export-release "Windows" ../build/windows/CityWatch.exe
printf '{"sha": "dev"}\n' > data/build.json
# Stamp the exported unsigned PE directly; Wine/rcedit is not needed.
ROOT="$(cd .. && pwd)"
STAMP_DIR="$(mktemp -d)"
trap 'rm -rf "$STAMP_DIR"' EXIT
npm install --prefix "$STAMP_DIR" --no-audit --no-fund --ignore-scripts \
    --no-package-lock resedit@3.0.2 pe-library@2.0.1
(
    cd "$STAMP_DIR"
    node --input-type=module - "$ROOT/build/windows/CityWatch.exe" "$ROOT/godot/icon.ico" <<'JS'
import fs from 'node:fs';
import { Data, Resource } from 'resedit';
import { NtExecutable, NtExecutableResource } from 'pe-library';

const [, , exePath, icoPath] = process.argv;
const icoBytes = fs.readFileSync(icoPath);
const count = icoBytes.readUInt16LE(4);
const images = new Map();
for (let i = 0; i < count; i++) {
  const entry = 6 + 16 * i;
  const size = icoBytes[entry] || 256;
  const height = icoBytes[entry + 1] || 256;
  const length = icoBytes.readUInt32LE(entry + 8);
  const offset = icoBytes.readUInt32LE(entry + 12);
  if (size !== height || length === 0 || offset + length > icoBytes.length) {
    throw new Error('Invalid image in icon.ico');
  }
  images.set(size, icoBytes.subarray(offset, offset + length));
}
const sizes = [16, 32, 48, 64, 128, 256];
if (count !== sizes.length || sizes.some(size => !images.has(size))) {
  throw new Error('icon.ico must contain 16/32/48/64/128/256 px images');
}

const exe = NtExecutable.from(fs.readFileSync(exePath));
const res = NtExecutableResource.from(exe);
const groups = Resource.IconGroupEntry.fromEntries(res.entries);
if (!groups.length) throw new Error('No Windows icon group in Godot export');
const ico = Data.IconFile.from(icoBytes);
for (const { id, lang } of groups) {
  Resource.IconGroupEntry.replaceIconsForResource(
    res.entries, id, lang, ico.icons.map(({ data }) => data),
  );
}
res.outputResource(exe);
const stamped = Buffer.from(exe.generate());

// Check the rebuilt PE: each group must point to the exact six icon payloads.
const { entries } = NtExecutableResource.from(NtExecutable.from(stamped));
const iconGroups = entries.filter(entry => entry.type === 14); // RT_GROUP_ICON
if (iconGroups.length !== groups.length) throw new Error('Missing PE icon group');
for (const group of iconGroups) {
  const bytes = Buffer.from(group.bin);
  if (bytes.readUInt16LE(4) !== sizes.length) throw new Error('Wrong PE icon count');
  const seen = new Set();
  for (let i = 0; i < sizes.length; i++) {
    const entry = 6 + 14 * i;
    const size = bytes[entry] || 256;
    const height = bytes[entry + 1] || 256;
    const id = bytes.readUInt16LE(entry + 12);
    const icon = entries.find(icon =>
      icon.type === 3 && icon.id === id && icon.lang === group.lang); // RT_ICON
    if (size !== height || seen.has(size) || !images.has(size) ||
        !icon || !Buffer.from(icon.bin).equals(images.get(size))) {
      throw new Error(`Wrong PE icon resource for ${size} px`);
    }
    seen.add(size);
  }
}
fs.writeFileSync(exePath, stamped);
console.log('CityWatch.exe: verified embedded icon resources at', sizes.join(', '), 'px');
JS
)
cd ../build
rm -f CityWatch-windows.zip
(cd windows && zip -q -9 ../CityWatch-windows.zip CityWatch.exe CityWatch.pck)
unzip -tq CityWatch-windows.zip
test "$(unzip -Z1 CityWatch-windows.zip)" = "$(printf 'CityWatch.exe\nCityWatch.pck')"
ls -l CityWatch-windows.zip
