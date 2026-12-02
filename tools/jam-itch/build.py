#!/usr/bin/env python3
"""Build the City Watch jam entry for itch.io from dist/.

itch.io allows a browser game at most 1000 files and 500 MB unpacked, with no single
file over 200 MB. The game is thousands of small files, so they are packed into a few
pack files; sw.js serves them back to the game. Only dist/ is read; nothing in it changes.

    python3 tools/jam-itch/build.py            -> jam-build/ and city-watch-the-point-itch.zip

Like the Pages workflow, it first prepares a site copy (jam-site/): the game without test pages,
the half-size paintings phones use (tools/build-half-art.py), and, when Playwright is available,
the baked startup cache and prefetch list (tools/bake-startup-cache.js). Then it packs that copy.
"""
import gzip, hashlib, json, os, shutil, subprocess, sys, time, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DIST = ROOT / 'dist'
HERE = Path(__file__).resolve().parent
OUT = ROOT / 'jam-build'
ZIP = ROOT / 'city-watch-the-point-itch.zip'
SITE = ROOT / 'jam-site'
PACK_LIMIT = 40 * 1024 * 1024          # bytes per pack file
TEXT = {'js', 'mjs', 'json', 'css', 'html', 'txt', 'svg', 'md', 'webmanifest', 'xml'}
# Not part of the browser game: the old Godot web test, test pages, the Drive inventory.
SKIP_DIRS = {'godot', 'half'}  # dist/half is generated below, never copied
def skip(rel):
    parts = rel.split('/')
    name = parts[-1]
    return (parts[0] in SKIP_DIRS or name.startswith('play-') and name.endswith('.html')
            or name == 'source-inventory.json' or name == '.DS_Store')

# The packed copy must accept the jam loader (sw.js) as the page's service worker. The game's own
# storage guard refuses any service worker, so the packed copy of that guard lets this one through.
PATCHES = {
    'cw-lab-isolation.js': [(
        "        if (worker) {\n          if (worker.controller) throw",
        "        const jamLoader = !!(worker && worker.controller && /\\/sw\\.js\\?b=/.test(worker.controller.scriptURL));\n"
        "        if (worker && !jamLoader) {\n          if (worker.controller) throw")],
}
def patched(rel, data):
    for old, new in PATCHES.get(rel, []):
        text = data.decode('utf-8')
        if text.count(old) != 1: sys.exit('Jam patch no longer matches ' + rel)
        data = text.replace(old, new).encode('utf-8')
    return data

def prepare_site():
    if SITE.exists(): shutil.rmtree(SITE)
    shutil.copytree(DIST, SITE, ignore=lambda d, names: [n for n in names if skip(os.path.relpath(os.path.join(d, n), DIST).replace(os.sep, '/'))])
    subprocess.run([sys.executable, '-I', str(ROOT / 'tools/build-half-art.py'), str(DIST), str(ROOT / 'art-half-resolution'), str(SITE)], check=True)
    # Only the half-size paintings a phone used playing the jam slice (recorded in half-keep.json);
    # anything else loads at full size, as before. Keeps the zip under 400 MB to hand over.
    keep = set(json.load(open(HERE / 'half-keep.json')))
    index = json.load(open(SITE / 'half' / 'index.json'))
    for rel in list(index):
        if rel not in keep:
            del index[rel]; (SITE / 'half' / rel).unlink(missing_ok=True)
    for d in sorted((SITE / 'half').rglob('*'), reverse=True):
        if d.is_dir() and not any(d.iterdir()): d.rmdir()
    (SITE / 'half' / 'index.json').write_text(json.dumps(index, separators=(',', ':')))
    print('half-size paintings kept for the jam slice:', len(index))
    # The startup bake needs Node Playwright; the wrapper points it at an installed Chrome when given.
    bake = os.environ.get('CW_BAKE_CMD')
    if bake:
        r = subprocess.run(bake.split() + [str(SITE)], cwd=ROOT)
        print('startup bake', 'done' if r.returncode == 0 else 'FAILED (phones will run the checks themselves)')
    else:
        print('startup bake skipped (set CW_BAKE_CMD to run tools/bake-startup-cache.js)')

def main():
    prepare_site()
    files = sorted(p for p in SITE.rglob('*') if p.is_file())
    if OUT.exists():
        for p in sorted(OUT.rglob('*'), reverse=True):
            p.unlink() if p.is_file() else p.rmdir()
    (OUT / 'packs').mkdir(parents=True)
    digest = hashlib.sha1()
    packs, index, cur, cur_size = [], {}, None, 0
    def new_pack():
        nonlocal cur, cur_size
        if cur: cur.close()
        name = 'pack-%02d.bin' % len(packs)
        packs.append(name); cur = open(OUT / 'packs' / name, 'wb'); cur_size = 0
    new_pack()
    for p in files:
        rel = p.relative_to(SITE).as_posix()
        data = patched(rel, p.read_bytes()); digest.update(data)
        # itch.io serves the packs uncompressed, so text files are gzipped here and unzipped by sw.js.
        packed = 0
        if rel.rsplit('.', 1)[-1].lower() in TEXT and len(data) > 512:
            small = gzip.compress(data, 9, mtime=0)
            if len(small) < len(data) * 0.9: data, packed = small, 1
        if cur_size and cur_size + len(data) > PACK_LIMIT: new_pack()
        index[rel] = [len(packs) - 1, cur_size, len(data)] + ([1] if packed else [])
        cur.write(data); cur_size += len(data)
    cur.close()
    build = digest.hexdigest()[:10]
    (OUT / 'packs' / 'index.json').write_text(json.dumps({'build': build, 'packs': packs, 'files': index}, separators=(',', ':')))
    for name in ('index.html', 'sw.js'):
        (OUT / name).write_text((HERE / name).read_text().replace('__BUILD__', build))
    out_files = [p for p in OUT.rglob('*') if p.is_file()]
    total = sum(p.stat().st_size for p in out_files)
    biggest = max(p.stat().st_size for p in out_files)
    if ZIP.exists(): ZIP.unlink()
    with zipfile.ZipFile(ZIP, 'w', zipfile.ZIP_STORED) as z:
        for p in sorted(out_files): z.write(p, p.relative_to(OUT).as_posix())
    report = {'build': build, 'gameFiles': len(files), 'zipFiles': len(out_files), 'unpackedMB': round(total / 2**20, 1),
              'biggestFileMB': round(biggest / 2**20, 1), 'zipMB': round(ZIP.stat().st_size / 2**20, 1)}
    print(json.dumps(report))
    ok = len(out_files) <= 1000 and total <= 500 * 2**20 and biggest <= 200 * 2**20
    if not ok: sys.exit('Over the itch.io limits: ' + json.dumps(report))

if __name__ == '__main__':
    main()
