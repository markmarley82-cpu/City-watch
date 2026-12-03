# City Watch PC — remaining armour repaint prompt

The notebook, menu, oath and Dis-organiser can use the artwork already delivered in #67. Their PC integration is a separate code change. The remaining visual art job is the recruit armour: the current overlays have a noisy mail-like texture rather than a readable plain steel breastplate. A silhouette compositing fix prevents floating armour pixels; it does not repaint these textures or certify their anatomical fit.

## Copyable production prompt — one source sheet at a time

Edit the attached City Watch recruit body sprite sheet to create a matching transparent armour overlay. Match the exact existing painted character style, dark outlines, warm light, muted steel, leather and cloth. Fit a plain, slightly battered steel Watch breastplate to the torso in every frame: curved solid metal, clear collar and arm openings, modest edge highlights, leather side straps. Keep arms, hands, face, beard, helmet, weapons, belt, legs and boots unobscured. Respect the character's actual pose and the arm that passes in front of the plate. Give dwarfs and trolls armour shaped for their own bodies. No generic human plate pasted onto a troll. No chainmail pattern, scales, excessive studs, spikes, glowing trim, anime or glossy 3D finish.

Use the attached body as the exact registration reference. Preserve every frame's position, scale, facing, foot anchor and cell boundaries. Deliver armour pixels only on genuine transparency. Everything outside the armour stays transparent; do not include the body, labels, cell borders, watermarks or a checkerboard background. Do not add armour outside the wearer's silhouette. Reopen the exported file, composite it over its own body sheet and inspect every frame in both displayed facings before delivery. An attractive study or contact sheet is not the requested game asset.

## Exact deliverables

Five names, preserving the original designs:

- `watch-recruit`
- `watch-recruit-female`
- `watch-recruit-dark`
- `dwarf-recruit`
- `troll-recruit`

For each name, supply seven combat overlays, 1536 × 192 px, six 256 × 192 cells, one row. The folders are `idle`, `walk`, `truncheon`, `guard`, `hit`, `restrain`, `down`. Candidate paths:

`art-review/pc-armour-v2/recruit-hd/<action>/<name>-watch-breastplate.webp`

Also supply one room overlay per name, 1152 × 384 px, six columns × two rows of 192 × 192 cells, matching its existing room body exactly:

`art-review/pc-armour-v2/recruit/<name>-watch-breastplate.webp`

Total: **40 transparent lossless WebPs**. No existing source art is replaced as part of this art packet. No code change is required to produce the packet. The corresponding registration references are `godot/assets/recruit-hd/<action>/<name>-body.webp` and `godot/assets/recruit/<name>-body.webp`.

Check exact dimensions, lossless encoding, real alpha, pose registration, limb occlusion, no coloured fringe on light/dark backgrounds, and recognisability at normal play scale. Upload the completed files on `art/pc-armour-v2` with a pull request and commit hash. Do not mark the full repaint complete until all 40 outputs pass these checks.
