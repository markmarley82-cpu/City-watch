# Old houses: proposed repaint list for Mark

**Step 1 only, issue #316.** Nothing has been repainted. Please confirm the scope before any art batch starts.

The three #275 trials all trace to the older browser **Watch streets v5** set. Comparing the live district sprite lists on main (`85cd2e9`) with the browser source paths gives **36 active unrepainted houses** in the closely matching v3–v6 series. There are **six maybes** below, one of them no longer placed. This is a proposed scope, **not a reconstruction of an exact 44**.

How the identification was checked: the Godot converter names these textures from the first 12 hex digits of the SHA-1 of the browser-relative source path. I matched those names against the current Godot texture tree, verified the current non-pilot images against their browser-source Git blobs, and read the original image sizes. Districts in the main table are actual references in `godot/data/city-*.json`, not just folders containing spare copies. If a file is approved, integration should account for any spare copies too.

## Proposed houses (36)

| Godot file | Native size | Source set / image | Active districts |
| --- | ---: | --- | --- |
| `u-2c36f71764c6.webp` | 270 × 608 | watch-streets-v3 / bookbinder-house | d05, d19, d20, hidepark, northwest, watch-square |
| `u-acc2fb99cbba.webp` | 315 × 740 | watch-streets-v3 / bow-front-house | d05, d13, d19, d20, hidepark, northwest, watch-square |
| `u-04143c428450.webp` | 313 × 494 | watch-streets-v3 / copper-roof-house | d04, d09, d18, d19, d20, watch-square |
| `u-1b158e704b93.webp` | 305 × 716 | watch-streets-v3 / crooked-lime-house | d05, d19, d20, hidepark, northwest, watch-square |
| `u-381f9f440182.webp` | 410 × 889 | watch-streets-v3 / gable-house | d04, d05, d09, d18, d19, d20, watch-square |
| `u-4c5345295e4e.webp` | 333 × 506 | watch-streets-v3 / shingle-house | d05, d19, d20, hidepark, northwest, watch-square |
| `u-8e210ad387a5.webp` | 315 × 579 | watch-streets-v3 / slate-house | d04, d19, d20, hidepark, northwest, watch-square |
| `u-1012f0a7e480.webp` | 288 × 585 | watch-streets-v3 / stone-house | d05, d19, d20, hidepark, northwest, watch-square |
| `u-f884049d8f23.webp` | 246 × 542 | watch-streets-v4 / green-bay-house | d04, d09, d18, d19, d20, watch-square |
| `u-611c1dc6ab71.webp` | 239 × 537 | watch-streets-v4 / ochre-yard-house | d04, d09, d18, d19, d20, watch-square |
| `u-76a8a78c642b.webp` | 263 × 585 | watch-streets-v5 / bow-window-dwelling | d05, d09, d13, d19, d20, hidepark, watch-square |
| `u-ed9f75199b34.webp` | 260 × 532 | watch-streets-v5 / brick-bay-home | d17 |
| `u-1f226ca0ae48.webp` | 289 × 548 | watch-streets-v5 / buttressed-tenement | d05, d13, d17, d19, d20, hidepark, watch-square |
| `u-825422977651.webp` | 282 × 532 | watch-streets-v5 / crooked-brick-lodging | d05, d13, d19, d20, hidepark, watch-square |
| `u-232f747b261e.webp` | 238 × 569 | watch-streets-v5 / lime-plaster-home | d05, d13, d19, d20, hidepark, watch-square |
| `u-0f32ed4a3015.webp` | 239 × 628 | watch-streets-v5 / old-workshop-dwelling | d05, d09, d13, d17, d19, d20, watch-square |
| `u-13ec2239161e.webp` | 248 × 547 | watch-streets-v5 / repaired-brown-home | d05, d13, d17, d19, d20, hidepark, watch-square |
| `u-8fb849722c7e.webp` | 247 × 525 | watch-streets-v5 / rubble-stone-home | d05, d09, d13, d17, d19, d20, watch-square |
| `u-f3e7f0a735a0.webp` | 242 × 519 | watch-streets-v5 / stone-corner-home | d05, d13, d19, d20, hidepark, watch-square |
| `u-a4d17de4de3a.webp` | 276 × 473 | watch-streets-v5 / timber-repair-house | d05, d13, d19, d20, hidepark, watch-square |
| `u-7dec104db1d4.webp` | 251 × 500 | watch-streets-v6 / basketmakers-house | d05, d09, d18, d19, d20, watch-square |
| `u-b3b3decdb515.webp` | 176 × 513 | watch-streets-v6 / black-slate-frontage | d04, d09, d18, d19, d20, watch-square |
| `u-2ac820f3653d.webp` | 281 × 507 | watch-streets-v6 / blue-lime-dwelling | d05, d09, d18, d19, d20, watch-square |
| `u-b00026cbe20a.webp` | 192 × 417 | watch-streets-v6 / bowed-plaster-frontage | d04, d18, d19, d20, watch-square |
| `u-55e90c43166e.webp` | 312 × 447 | watch-streets-v6 / candleworkers-house | d05, d09, d13, d17, d18, d19, d20, watch-square |
| `u-87bfa10e128d.webp` | 250 × 428 | watch-streets-v6 / carters-corner-house | d05, d09, d13, d17, d18, d19, d20, watch-square |
| `u-2aaf5eb25679.webp` | 253 × 404 | watch-streets-v6 / copper-roof-repairer | d05, d19, d20, hidepark, watch-square |
| `u-75911460b29e.webp` | 221 × 429 | watch-streets-v6 / green-shutter-infill | d05, d19, d20, hidepark, northwest, watch-square |
| `u-1c3c9e2952a7.webp` | 286 × 556 | watch-streets-v6 / ironmongers-house | d04, d09, d18, d19, d20, watch-square |
| `u-ca7c5424e1a4.webp` | 269 × 505 | watch-streets-v6 / menders-house | d05, d09, d13, d17, d18, d19, d20, watch-square |
| `u-02a7f97676f3.webp` | 345 × 560 | watch-streets-v6 / moss-eaves-lodgings | d05, d19, d20, hidepark, northwest, watch-square |
| `u-25d631540f92.webp` | 272 × 436 | watch-streets-v6 / needle-front-workroom | d04, d18, d19, d20, hidepark, northwest, watch-square |
| `u-ba9c47fd5b4e.webp` | 197 × 481 | watch-streets-v6 / patched-corner-lodging | d05, d19, d20, hidepark, watch-square |
| `u-e52502068787.webp` | 242 × 663 | watch-streets-v6 / red-ochre-corner | d05, d09, d18, d19, d20, watch-square |
| `u-d655ae7d81d6.webp` | 257 × 440 | watch-streets-v6 / ropeworkers-house | d09, d18, d19, d20, watch-square |
| `u-75cbb5512d3c.webp` | 287 × 467 | watch-streets-v6 / tall-chimney-home | d05, d09, d18, d19, d20, watch-square |

## Maybe (6; not part of proposed repaint scope)

| Godot file | Native size | Active districts | Why uncertain |
| --- | ---: | --- | --- |
| `u-c02b600e8c2d.webp` | 462 × 518 | d04, d18, d19, d20, hidepark, northwest, watch-square | Same Watch-streets series, but several joined premises on one sprite. |
| `u-d1e6f811ab14.webp` | 332 × 423 | d04, d18, d19, d20, hidepark, northwest, watch-square | Same Watch-streets series, but a connected workshop scene rather than a single court house. |
| `u-b3fd89fcada5.webp` | 320 × 495 | centre, d09, d17, d18, d19, east, watch-square | Nearby narrow boarding house, but from the University street art set and has no clear yard. |
| `u-c2b0105964fd.webp` | 325 × 654 | d07, d20, hidepark, northwest, watch-square | Nearby narrow frontage from a separate infill set; no visible court. |
| `u-7f2e5238f9d2.webp` | 480 × 540 | d04, d10, d16, d20, northwest, watch-square | Nearby ochre lodging, but a separate infill set with a broader, squatter profile. |
| `u-7b6046ceab56.webp` | 217 × 476 | None | Older Watch-streets source and still on disk, but no current district sprite references; do not repaint as active. |

## Already repainted (do not redo)

| Godot file | Native size | Active districts |
| --- | ---: | --- |
| `u-8e3ac6ee8d36.webp` | 254 × 485 | d05, d09, d13, d19, d20, watch-square |
| `u-a57b0b7b13cd.webp` | 241 × 479 | d05, d09, d13, d17, d19, d20, watch-square |
| `u-4f1c05ca5794.webp` | 246 × 663 | d05, d09, d13, d17, d19, d20, hidepark, watch-square |

## Extra copies and review

- `u-ed9f75199b34.webp` is active in d17; spare identical copies are under d05, d09, d13, d19, d20 and watch-square.
- `u-7b6046ceab56.webp` is stored in d05, d19, d20, hidepark, watch-square, but none of those districts references it as a sprite.
- The contact sheet uses a common scale so relative heights are visible; labels show native file sizes. The repainted split-gable pilot is a style reference, not a repaint candidate.
- No bridges, named replacement exteriors, props or newer generic roof packs are counted.
- No code, placements or game art changed.
