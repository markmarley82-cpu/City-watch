# Godot art migration — handover, 1 December 2026

Status: preparation specification, not converted artwork. Keep browser dist unchanged.
Target: Godot 4.x on PC (Windows 11, keyboard and mouse), 2D, existing painted style. The browser build stays the phone version; there are no iPhone or mobile targets for Godot.

## Coordinate contract
Retain 56x28 logical cells; projection screen=(28*(x-y),14*(x+y)). Preserve map origin from browser data; verify against gate and bridge landmarks. Use foot/contact point as sprite origin; record original canvas and trim offset. Building footprint, collision and occlusion are separate from image bounds. Y-sort dynamic entities and occluders by ground contact, not texture centre; split large structures when a single origin fails. Half-resolution variants retain identical world dimensions and origins.

## Work order
- [ ] Inventory runtime images under dist/assets and resolve references from dist code/data; exclude unused masters only after reference audit.
- [ ] Characters: all five recruit bodies, partners and actual combat enemies. Audit action/direction coverage and frame dimensions; preserve intended dwarf/troll proportions, align feet and attack contact across frames. Do not stretch images to common aspect ratio. Identify missing animations rather than silently substituting.
- [ ] Terrain: generate 56x28 logical tile atlas for roads, cobbles, river edges and countryside; preserve map cell IDs and walkability. Keep bridges, walls and towers as separate occluders when necessary.
- [ ] Static scenery: bake only non-occluding static layers into bounded chunks; prototype 16x16 logical cells, compare memory and frame timing before adopting. No whole-city texture. Stream nearby chunks and preload next ring; separate day/night overlays where useful.
- [ ] Buildings/interiors: retain footprint and entry coordinates; separate foreground roof/wall pieces where needed; verify all nine gate approaches and seven bridges.
- [ ] Lighting: preserve day artwork, separate emissive windows and lanterns where available, avoid double lighting baked night images.
- [ ] UI: preserve existing icons, parchment and brass; use nine-slice only for panels with stretch-safe centres. Keep portraits and memorial frames in original aspect ratio. Design for mouse and keyboard (hover states, keyboard shortcuts), not touch, with layouts for 16:9 screens from 1080p to 4K.
- [ ] Full-size art is the default (HD recruit sheets, 256x192 cells). Half-resolution variants, in a separate folder, are only a low-graphics option: downsample each dimension by 50%, no upscaling; preserve alpha. Atlas padding/extrusion to avoid seams. Atlases can start at 4096px.
- [ ] Validate import in Godot and test on PC at 1080p and 4K; no completion claim without evidence.

## Proposed output
godot-assets/generated/{full,half}/ with characters, combat, terrain, buildings, bridges, walls, interiors, lighting, ui, portraits and manifests. Preserve source files. Manifest per asset: stable ID, source path/hash, output path/hash, original and output pixel dimensions, logical size, pivot in original pixels, trim rectangle, atlas region, frame/action/direction and duration where applicable, footprint and layer where applicable. Missing metadata must remain explicitly unknown. Retain attribution.

## Godot integration notes
Use TileMapLayer for terrain, Sprite2D/AnimatedSprite2D and SpriteFrames for actors, Node2D y-sort for dynamic occlusion, AtlasTexture regions and nine-patch UI. Import source textures; do not commit generated .godot cache. Test filtering at actual camera zoom. Use desktop texture compression (S3TC/BPTC) where it looks right, compared against lossless for visual fidelity and memory; transparent art must be tested for halos. Do not globally enable mipmaps or compression without measuring.

## Acceptance
Manifest references all exist; no duplicated asset IDs; identical logical positions in full/half variants; no frame-to-frame foot jitter; all playable recruit actions and enemies verified; bridge/wall occlusion and river collisions checked; day/night and UI tested. Record actual frame-time percentiles, worst stalls and texture memory at 1080p and 4K, with repeatable patrol route and build SHA. Target at least 60 FPS at 1080p on onboard graphics; 144 FPS preferred on a Radeon RX 9070 XT (144 Hz monitor); report misses rather than hiding them. Browser build remains untouched. 
