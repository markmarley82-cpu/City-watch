# Opening cast delivery — 1 December 2026

Order: [#23](https://github.com/markmarley82-cpu/City-watch/issues/23).
Canonical candidate directory: [opening-characters-v1](../../art-review/opening-characters-v1/README.md).
Branch: `art/opening-characters-v1`.

Delivered all seven characters and portraits. The prior branch contained only
Hobb, the lookout and collector, with missing actions/costume issues recorded
in the manifest. The completed packet adds the four civilians, corrected
fighter sheets, dedicated action poses, matching portraits, a complete manifest
and measured validation report. A remaining wrong-facing lookout guard frame
in the recovered pack was excluded during assembly.

Validation: `python3 tools/check-opening-character-art.py` passes for 14
character files and 378 cells. Static and animated review boards cover alpha
on three surfaces, standing scale, walking and all three fighters' combat rows.
The candidate README records source identity, reproduction and limitations.

Status: complete art packet for integration review. Creative acceptance,
runtime placement, loop continuity in the actual renderer and physical-device
checks are pending. No `dist/` or `godot/` files changed in this delivery.
