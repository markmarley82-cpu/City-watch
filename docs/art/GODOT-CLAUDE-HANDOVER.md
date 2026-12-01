# CLAUDE — READ FIRST: Godot artwork migration

Creative Director instruction: read the existing artwork audit before implementing the Godot port.

- [Full audit](https://github.com/markmarley82-cpu/City-watch/blob/godot-art-preparation/godot-assets/AUDIT-2026-12-01.md)
- [Migration specification](https://github.com/markmarley82-cpu/City-watch/blob/godot-art-preparation/godot-assets/README.md)

## Target platform (Mark, 1 December 2026)
The Godot version is for **PC**: Windows 11, keyboard and mouse. The browser build in `dist/` stays the phone version, so there are no iPhone or mobile targets for Godot.
- **Art size:** full-size art by default (HD recruit sheets, 256×192 cells). Half-size art is only a low-graphics option.
- **UI:** made for mouse and keyboard (hover states, keyboard shortcuts), not touch. Layouts for 16:9 screens at 1080p and above (no special 4K work).
- **Atlases:** can start at 4096 px. Use desktop texture compression (S3TC/BPTC) where it looks right.
- **Performance:** at least 60 FPS at 1080p on onboard graphics; 144 FPS preferred on a Radeon RX 9070 XT (144 Hz monitor). Test at 1080p.

## Implementation instructions
- Preserve existing painted art and 56×28 logical isometric grid. Do not bulk-convert PNG/WebP or repaint assets unnecessarily.
- Reuse HD recruit split-action atlases (256×192 cells, foot 128,184) as the default; the half-resolution versions (128×96, foot 64,92) are only for a low-graphics option. Preserve frame timings, kit layers, weapon attachments and logical scale. The current renderer loads recruit-art-hd.
- Reuse 100 existing cobble chunks and 30 bridge layer entries across seven bridges. Preserve anchors, placement and foreground occlusion. Reuse building window metadata, river and wall layouts.
- Test AVIF import or convert these three dockside files into separate Godot assets: ropeworker-lodging.avif, cooper-workshop.avif, factor-storehouse.avif (under dist/assets/dockside-002/).
- Silver-bearded dwarf p3_dwarf_01 lacks a matching approved study. Verify combat coverage for other characters.
- Startup inventory contains 541 PNG/WebP and 3 AVIF image paths; this is not a complete recursive audit. Verify lazy-loaded assets, actual image dimensions, missing references, import results and PC performance (1080p) before declaring migration complete.
- Keep original artwork and browser runtime unchanged. Godot-specific derivatives belong in a separate directory or branch.

Status: initial reference/manifest audit complete; binary inspection, conversion and Godot runtime testing pending.
