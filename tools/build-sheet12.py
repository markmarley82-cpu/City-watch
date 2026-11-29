"""Turn a 4x3 pose sheet (Mark's art, 28 Nov 2026) into a game atlas: 6 columns x 9 action rows.

Sheet order (left to right, top to bottom), facing left on a transparent background:
  0 idle, 1-3 walking steps, 4 guard, 5 wind-up, 6 strike, 7 knocked back,
  8 two-handed shove, 9 low reach (restrain), 10 hands up (surrender), 11 sitting down.
Every character is scaled from its own idle height to a shared target, so they all have
similar pixel detail. Feet sit on the cell's foot line; the body stays under the cell centre.
Run: python3 -I tools/build-sheet12.py <sheet.png> <atlas.webp> <portrait.webp> <cellW> <cellH> <footY> <targetHeight>
Prints the visible height (idle) for the manifest.
"""
import sys, json
from PIL import Image

sheet, atlas_out, portrait_out = sys.argv[1:4]
CW, CH, FY, TARGET = map(int, sys.argv[4:8])
FX = CW // 2
src = Image.open(sheet).convert('RGBA')
W, H = src.size
cw, ch = W / 4, H / 3

frames = []
for i in range(12):
    c, r = i % 4, i // 4
    cell = src.crop((round(c * cw), round(r * ch), round((c + 1) * cw), round((r + 1) * ch)))
    a = cell.getchannel('A').point(lambda v: 255 if v > 24 else 0)
    bb = a.getbbox()
    frames.append((cell, bb))

idle_bb = frames[0][1]
idle_h = idle_bb[3] - idle_bb[1]
# Horizontal anchor: the middle of the idle figure, in each source cell's own coordinates.
anchor_x = (idle_bb[0] + idle_bb[2]) / 2
scale = TARGET / idle_h
# Shrink if any pose would not fit sideways or upwards.
for cell, bb in frames:
    left, right = anchor_x - bb[0], bb[2] - anchor_x
    scale = min(scale, (FX - 2) / max(left, right, 1), (FY - 2) / max(bb[3] - bb[1], 1))

def place(i):
    cell, bb = frames[i]
    fig = cell.crop(bb)
    w, h = fig.size
    fig = fig.resize((max(1, round(w * scale)), max(1, round(h * scale))), Image.LANCZOS)
    out = Image.new('RGBA', (CW, CH), (0, 0, 0, 0))
    x = round(FX - (anchor_x - bb[0]) * scale)
    y = FY - fig.height
    out.alpha_composite(fig, (max(0, min(CW - fig.width, x)), max(0, y)))
    return out

ROWS = [
    [0, 0, 0, 0, 0, 0],      # idle
    [1, 2, 3, 1, 2, 3],      # walk
    [4, 5, 5, 6, 6, 4],      # attack (contact frame 3)
    [4, 4, 4, 4, 4, 4],      # guard
    [7, 7, 7, 4, 4, 4],      # hit
    [5, 8, 8, 8, 4, 4],      # shove (contact frame 3)
    [4, 9, 9, 9, 9, 4],      # restrain (contact frame 4)
    [10, 10, 10, 10, 10, 10],  # surrender
    [7, 11, 11, 11, 11, 11],   # down
]
cache = {}
atlas = Image.new('RGBA', (CW * 6, CH * 9), (0, 0, 0, 0))
for r, row in enumerate(ROWS):
    for c, i in enumerate(row):
        if i not in cache:
            cache[i] = place(i)
        atlas.alpha_composite(cache[i], (c * CW, r * CH))
atlas.save(atlas_out, 'WEBP', lossless=True, quality=100, method=6)

# Portrait: head and shoulders from the full-size idle pose, 192x224.
cell, bb = frames[0]
bw = bb[2] - bb[0]
side = round(bw * 0.78)
cx = (bb[0] + bb[2]) // 2
box = (cx - side // 2, bb[1] - round(side * 0.06), cx + side // 2, bb[1] - round(side * 0.06) + round(side * 224 / 192))
por = Image.new('RGBA', (box[2] - box[0], box[3] - box[1]), (0, 0, 0, 0))
por.alpha_composite(cell.crop((max(0, box[0]), max(0, box[1]), box[2], box[3])), (max(0, -box[0]), max(0, -box[1])))
por.resize((192, 224), Image.LANCZOS).save(portrait_out, 'WEBP', lossless=True, method=6)

vis = cache[0].getchannel('A').point(lambda v: 255 if v > 24 else 0).getbbox()
print(json.dumps({'visibleHeight': vis[3] - vis[1], 'scale': round(scale, 4), 'atlas': atlas.size}))
