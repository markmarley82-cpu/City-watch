# Opening characters — complete delivery for issue #23

Seven character atlases and seven matching portraits. This replaces the partial
three-person delivery on `art/opening-characters-v1`.

| Character | Real action rows | Portrait |
| --- | --- | --- |
| Breathless runner | idle, walk | 96×112 |
| Pie trader | idle, walk | 96×112 |
| Robbed carter | idle, walk | 96×112 |
| Lookout | all nine | 96×112 |
| Dispatch clerk | idle, walk | 96×112 |
| Ernest Hobb | all nine | 96×112 |
| Hobb's collector | all nine | 96×112 |

Each transparent WebP atlas is 768×1440, with six columns and nine rows of
128×160 cells. The nominal root is (64,152). Row order: idle, walk, attack,
guard, hit, shove, restrain, surrender, down. The four civilians repeat idle
in their seven unused rows, as the order permits; those rows are **not** declared
as real actions. No separate night sheet is required.

## Fixes included

- Hobb has his ledger, waistcoat, whiskers and cudgel, articulated walking,
  and painted falling-to-prone frames rather than a rotated standing cutout.
- The lookout has dedicated shove, restrain and surrender poses. His original
  right-looking guard frame is excluded: left-facing guard frame 1 is used at
  guard start and both attack bookends. The clipped sixth source idle pose
  remains excluded, using the recovered pack's hold frame instead.
- The collector has a borrowed ochre Watch sash and a belt moneybag, his own
  face and build, left-directed attacks, and shove/restrain gestures.
- Runner, trader, carter and clerk have their own supplied identities and props.
- All seven portraits are present, replacing the earlier three-portrait subset.

## Review evidence

- [Contact sheet](contact-sheet.webp): standing figures and portraits at native size.
- [Idle/walk animation](idle-walk-review.webp): all seven people, six review frames.
- [Fight animation](combat-review.webp): all seven combat actions for the three fighters.
- All 162 fighter poses composited on [pale](alpha-pale.webp),
  [dark](alpha-dark.webp) and [cobbled](alpha-cobbles.webp) backgrounds.
- [Measured packing report](packing-report.json): alpha bounds, unique frame
  counts, idle heights and SHA-256 for each atlas and portrait.

The review animations use a common 160 ms interval for inspection; integrations
should retain the engine's per-action timings. The report's silhouette bounds
use alpha >16. Low-opacity antialiasing can extend beyond those bounds. Figures
stand roughly 100–105 px tall; the runner's breathing cycle reaches 110 px.
Lunges and prone frames remain inside their cells. Pose silhouettes naturally
change height. A nominal root does not certify a stationary anatomical foot
during every painted action.

Passed automated checks: fourteen file dimensions, transparent alpha, 378
nonempty cells, no opaque silhouette touching a cell edge, variation in each
declared action, permitted civilian idle repeats, and manifest declarations.
Visual inspection covered identity, attack direction, corrected lookout guard,
distinct action gestures, prone end poses and actual composited alpha.

**Delivery status: complete art packet for integration review.** Creative
acceptance, runtime placement/animation continuity and physical-device testing
remain pending. The browser and Godot builds still use their existing art;
this delivery does not register or replace runtime files.

## Source and reproduction

Recovered from `City-Watch-Opening-Cast.zip` (4,480,306 bytes), saved 1 December
2026. SHA-256:
`24cc5d70e33a7bd4706d508e1091772b36ff924b0dbe401635d99836f6073a27`.
The supplied pack identifies the paintings as image-generated. The original
generation prompts and high-resolution source sheets are not present in this
ZIP; this delivery does not claim to include them.

With Pillow installed and that ZIP unpacked:

```sh
python3 tools/prepare-opening-character-art.py PATH/TO/opening-characters-v1
python3 tools/check-opening-character-art.py
```

Preparation copies the supplied paintings, selects the corrected lookout guard
cells, and rebuilds review boards. It does not paint new poses or rotate figures
to manufacture animation. The manifest retains `reviewOnly: true` until the
integrator accepts these files. See [issue #23](https://github.com/markmarley82-cpu/City-watch/issues/23).
