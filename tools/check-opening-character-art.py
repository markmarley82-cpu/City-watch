#!/usr/bin/env python3
"""Check issue #23's actual delivered files; emit measured packing-report.json."""
import hashlib
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
PACK = ROOT / 'art-review/opening-characters-v1'
PEOPLE = ['runner', 'trader', 'carter', 'lookout', 'clerk', 'hobb', 'collector']
ACTIONS = ['idle', 'walk', 'attack', 'guard', 'hit', 'shove', 'restrain', 'surrender', 'down']
FIGHTERS = {'lookout', 'hobb', 'collector'}


def main():
    manifest = json.loads((PACK / 'manifest.json').read_text())
    assert len(manifest) == 14
    assert len({e['file'] for e in manifest}) == 14
    report = {'characters': {}, 'nonemptyCells': 0, 'threshold': 16,
              'runtimeVerified': False, 'physicalPhoneVerified': False,
              'creativeApproval': False}
    for name in PEOPLE:
        stem = f'opening-{name}'
        path = PACK / f'{stem}.webp'
        atlas = Image.open(path).convert('RGBA')
        assert atlas.size == (768, 1440), name
        assert atlas.getchannel('A').getextrema() == (0, 255), name
        entry = next(e for e in manifest if e['file'] == path.name)
        assert entry['frameSize'] == [128, 160] and entry['grid'] == [6, 9]
        assert entry['footPoint'] == [64, 152]
        assert entry['realRows'] == (ACTIONS if name in FIGHTERS else ACTIONS[:2])
        rows, bounds = {}, {}
        all_frames = []
        for r, action in enumerate(ACTIONS):
            frames, boxes = [], []
            for c in range(6):
                im = atlas.crop((128*c, 160*r, 128*(c+1), 160*(r+1)))
                alpha = im.getchannel('A')
                bb = alpha.point(lambda v: 255 if v > 16 else 0).getbbox()
                assert bb and 0 < bb[0] < bb[2] < 128 and 0 < bb[1] < bb[3] < 160, (name, action, c, bb)
                # Composite before hashing, ignoring invisible RGB payloads.
                opaque = Image.new('RGB', im.size, (40, 40, 40))
                opaque.paste(im, mask=alpha)
                frames.append(hashlib.sha256(opaque.tobytes()).hexdigest())
                boxes.append(list(bb))
                report['nonemptyCells'] += 1
            rows[action] = len(set(frames))
            bounds[action] = boxes
            all_frames.append(frames)
            if action in entry['realRows']:
                assert rows[action] > 1, (name, action, 'static action')
            elif name not in FIGHTERS:
                assert frames == all_frames[0], (name, action, 'undeclared civilian row')
        portrait = PACK / f'{stem}-portrait.webp'
        pi = Image.open(portrait).convert('RGBA')
        assert pi.size == (96, 112) and pi.getchannel('A').getbbox(), name
        record = dict(atlas=[768, 1440], portrait=[96, 112], uniqueFramesByRow=rows,
                      boundsAboveThreshold=bounds,
                      idleHeights=[b[3]-b[1] for b in bounds['idle']],
                      sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                      portraitSha256=hashlib.sha256(portrait.read_bytes()).hexdigest())
        report['characters'][name] = record
    assert report['nonemptyCells'] == 378
    (PACK / 'packing-report.json').write_text(json.dumps(report, indent=2) + '\n')
    print('PASS: 14 file dimensions, 378 nonempty cells, transparent alpha, cell margins,')
    print('action variation, permitted civilian repeats, manifest declarations and SHA-256 hashes.')
    print('Facing, identity and pose meaning require visual review; runtime/phone acceptance remains pending.')


if __name__ == '__main__':
    main()
