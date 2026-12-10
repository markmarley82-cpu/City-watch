# Combat mock-ups for Mark (#317)

These are 1920 × 1080 stills, not game assets. All three use the same Brass Bridge lookout screen captured from the Windows release pack at `2b0dd536`, rendered in Godot 4.3 on Linux. The backdrop, lighting, menus, bars and text remain the real capture. The original HUD text deliberately stays in place even where the still illustrates a later rank or a later turn.

### A. Make a clean hit read — [mock-up](a-impact.webp)

A confirmed hit visibly rocks the lookout back: a little cloth dust marks the point of contact, one boot lifts, and the rest of the yard stays quiet. The first test needs just two 6-frame 256 × 256 transparent effects (coat dust and boot scuff; 1536 × 256 per strip), plus one 6-frame 320 × 448 recoil strip (1920 × 448) for the lookout if his existing hit pose doesn't sell the weight. About 12 new effect frames and up to 6 character frames; the existing attack art is reused where it fits. No blood, comic lettering or full-screen flash.

### B. Let tougher opponents stand differently — [mock-up](b-rank-progression.webp)

The first lookout still looks nervous; higher-rank postings can put you opposite a broader Shades bruiser who sinks low behind a tight forearm guard. The idea is a new silhouette and a readable warning, not tougher foes as palette swaps. One pilot opponent would need 6 frames each for idle, approach, guarded wind-up, swing, recovery, recoil, surrender and down: 48 frames at 320 × 448 (one 1920 × 3584 atlas), plus one 256 × 256 portrait if the case uses dialogue. Prove this one foe before making a set.

### C. Show the outcome you chose — [mock-up](c-arrest-finish.webp)

A peaceful arrest gets its own beat: the Watchman's truncheon goes away, the lad offers his hands, and the recruit closes the cuff. A knockout or a release should each end with a different pose, without new buttons. Start with one recruit/lookout pair: three 6-frame beats for both performers (36 frames at 320 × 448, or six 1920 × 448 strips), with existing down poses reused if suitable and one optional 96 × 96 cuff prop. More recruit bodies or opponents would need their own fits, so don't commission those until the first pair reads well.

**Recommendation:** B does the most for progression, since the player can see what made the new assignment harder before anyone takes a swing. A is the smallest first job if contact feedback is the immediate priority. Stop here for Mark to pick; no implementation yet.
