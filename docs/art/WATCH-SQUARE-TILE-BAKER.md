# Watch Square offline tile preparation

Prepared against main commit `dc39d8221d977376838ea7cad4090e98ef0c0d4c` for Claude's tile pilot. The deliverable is an offline tile packager and pixel checks. Renderer capture, Watch Square artwork exports, tile streaming and physical iPhone verification remain integration work.

## Existing rendering contracts

The city uses `project` in `dist/city-core.mjs`, with `x = 28*(x-y)` and `y = 14*(x+y)`. Watch Square's current base `[126,132]` projects to `[-168,3612]`. Tile placement should use these global projected coordinates. `dist/bridge-core.mjs` uses another coordinate convention.

`paintTerrain` in `dist/city.mjs` owns the current ground composition. It includes paving, ground packs, steps, quay faces and foundation shadows. Several sources finish asynchronously. A capture must wait for the relevant sources and deferred surface jobs, then verify the capture visually against the current renderer. Boot readiness alone cannot establish complete terrain readiness. Export at zoom 1, with camera transforms removed and animations frozen, to preserve one output pixel per projected unit.

Scenery is interleaved with moving actors by `compareSceneDepth`, `inFront`, bridge ordering, resident ordering and local cutaway masks. A distant roof can still cover an NPC. Keeping only buildings near the player live needs a depth proof for every baked band. Ground-only tiles provide the first safe comparison. Then introduce separately ordered scenery bands or cropped individual building sprites where the actor ordering permits them.

Every building that fades needs its complete image excluded from the underlying tiles and retained in the live scenery list, including its local cutaway layers and window emission. The terrain behind that building must already be present in the baked ground. Preserve the source alpha, foot anchors, scenery ids and collision data used by `cutaways` and resident occlusion.

The current ground night tint is applied after `groundCache.draw`. `windowLighting.beginFrame`, `drawGround`, `drawActor` and `drawPlayerLantern` add further lighting. A pre-tinted night ground needs a receiver path that avoids applying the ground tint twice. Dawn, dusk and clock transitions also need explicit handling. Player lantern light, moving shadows and fade-dependent light should stay live. Compare a frozen day and night reference before choosing how much stationary lighting to bake.

## Offline packager

Run from the repository root with Node and the existing `sharp` dependency available.

```sh
node tools/bake-city-tiles.cjs /path/to/watch-square-job.json /path/to/new-watch-square-tiles
node tools/check-city-tile-baker.cjs
```

Supply already rendered layers in their paint order, each at its final pixel size. Each file's upper-left corner has an integer position in global projected pixels. Camera UI, people, carts and any live building must be absent from these input layers. The packager copies their pixels into globally aligned tiles and records the layers' SHA-256 hashes. It handles negative coordinates, alpha, ordered overlapping layers, separate depth bands and explicit day/night sources. Layer selection and depth correctness are the renderer exporter's responsibility.

An illustrative job follows. Its source PNGs must come from the renderer export. Bounds specify the requested area, with tile cores rounded out to the global grid.

```json
{
  "schema": 1,
  "id": "watch-square-pilot",
  "sourceRevision": "commit-used-for-capture",
  "bounds": [-1192, 2844, 856, 4380],
  "tileSize": 512,
  "gutter": 2,
  "bands": [
    {
      "id": "ground",
      "kind": "ground",
      "liveObjectIds": ["ids-from-the-exported-scene"],
      "day": [{"file": "watch-square-ground-day.png", "x": -1194, "y": 2842}],
      "night": [{"file": "watch-square-ground-night.png", "x": -1194, "y": 2842}]
    }
  ]
}
```

Render source coverage out to the rounded tile cores plus the gutter. Pixels outside the supplied layers are transparent. `liveObjectIds` documents the live selection for the receiver to check. The packager cannot verify that those objects were excluded from the rendered source pixels.

Output contains lossless WebP tiles and `manifest.json`. Each band/variant has `runtime_files` shaped for the existing `GroundPainter`, including `sharedFile` paths for nested directories. Each record has its padded `screen_box`, padded `dimensions`, `core_box`, `source_rect`, encoded byte count and hash. The exporter writes to a temporary sibling directory and publishes the finished pack. An existing output directory causes an error.

`GroundPainter` can provide an initial static preview per band and variant. It currently draws full padded boxes, chooses visibility from those boxes and has no ahead-of-camera prefetch ring. The final receiver should crop each tile to `source_rect` and draw into `core_box` to prevent overlapping transparent gutters from being blended twice. Preserve the gutter pixels when sampling fractional camera positions. A fractional-zoom browser seam check is still required.

## Streaming and memory

A 512-pixel tile with a two-pixel gutter decodes to `516*516*4 = 1,065,024` bytes, about 1.016 MiB. Encoded WebP size measures download/storage costs. Decoded memory and upload work need separate budgets. Retaining both day and night variants doubles this cost. Depth bands multiply it again.

Size the resident set from the current projected viewport, zoom and prefetch ring. Pin visible tiles. Prioritise visible misses, then movement-direction prefetch, with bounded decode concurrency. Evict only unpinned tiles and close their ImageBitmaps. Rapid reversals, a cancelled decode and out-of-order completion must preserve the current generation's entries. Allow capacity for both variants during clock transitions or design a bounded transition path.

Readiness should distinguish downloaded bytes, completed decode and the first draw/upload. Preloading bytes alone cannot establish a hitch-free first draw. Test first entry, revisits, and a walking loop longer than the cache. Disable original ground/scenery source loads for content supplied by ready tile bands, while retaining the sources required by live buildings and the fallback region. Otherwise the original loading pressure continues alongside the tile pack.

At the boundary of the pilot, use an explicit complete coverage test before selecting the baked path. An incomplete set must retain a coherent fallback. Inspect tile edges and transitions between the pilot and the live renderer while walking in every direction.

## Verification handoff

The current `?perf=2` frame measurements separate timed JavaScript from the remainder of a frame interval. A large remainder can include browser scheduling, decoding, upload, compositing and other work. That number alone cannot identify graphics-chip saturation. Tile composition is a reasonable experiment for the reported loading stalls. Confirm its effect with the same route and device.

Record these comparisons with the same saved game, zoom, crowd, clock, frame cap and device pixel ratio. Let the phone cool between runs when necessary.

| Check | Evidence to collect |
| --- | --- |
| First walk and repeated loop | Median, p95, p99 and longest frame interval, plus counts above 100, 250 and 500 ms |
| Resource behaviour | Visible tiles ready, pending decodes, first draws, cache hits, evictions and decoded MiB |
| Visual fidelity | Frozen reference screenshots for day/night, fractional zoom, doors, roofs and tile boundaries |
| Actor depth | Player, partner, residents and cart moving on both sides of retained buildings |
| Cutaways | Each retained building fades with its ground revealed and no duplicate baked silhouette |
| Coverage changes | Pilot boundary crossing, fast reversal, missing tile, retry and day/night transition |
| Sustained play | Several minutes of movement, a loop larger than the cache, background/resume |

The packager's checks verify exact reconstruction of an unsplit layered composition, matching gutter pixels, negative positions, alpha, day/night outputs, band isolation and invalid input handling. They do not establish Watch Square performance or scene depth correctness. Those remain the pilot's device and renderer checks.
