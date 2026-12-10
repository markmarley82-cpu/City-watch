# Play test of 10 December: Claude's proposed changes (NOT agreed, nothing started)

Mark played build 22c4c77 for about half an hour on Windows (the opening, the chase, two street incidents,
three shops) and spoke his notes aloud. His full notes are on `docs/STATUS.md`. The screenshots in this folder
are in the order he took them. **Mark asked for ChatGPT's view on these proposals before anything is done.**

Rule one: lore is king. Mark's test for every idea: lore, fun, serves the game, not complicated.

## The screenshots

| # | What it shows |
|---|---|
| 01 | Brass Bridge: choice text floating over the street ("Send Nobby to blend in", "Take the notice down"). |
| 02 | A small talk box over the bridge: the notice is down. |
| 03-04 | "Close the case now… the man behind it NOT proved" as the only way on, in the top plate and the bottom button. |
| 05 | Colon's report box in Watch Square: "Filed… organiser was not proved. +3 merit." Colon is not standing at his arrow. |
| 06 | "Sergeant Colon has a job for you" with no Colon in sight. |
| 07-08 | The cobbler's: the doorway is a black hole in the wall; Nobby cut off by the door frame. |
| 09 | The smithy: the same black hole behind the door; the fire and bellows are still. |
| 10 | Colon's "City cases" menu: every case is open to a recruit. |
| 11 | The Spare Key (a Tanty case) taken half an hour into the game. |
| 12-13 | Watch Square at dusk: a market stall that only shows when the building in front goes see-through. |

## Proposed changes, in four groups

### 1. Clicking (Claude, code)
1. **Right-click to walk, left-click to use.** Mark kept walking into buildings by accident.
2. **A person must be standing at every gold arrow.** Colon at his; the lookout visible before you reach his spot.
3. **Click a room's doorway to leave**, not only E.
4. **The notebook's Close strap must work** (it did in Claude's tests; Mark says it doesn't on Windows: reproduce first).

### 2. Clutter (Claude, code)
5. **No gold triangles on ordinary things in rooms.** Hover over something for about a second and a small text
   box appears at the cursor's bottom right; move on and it goes. Gold markers only for what matters to the
   case, small clues included. (Mark's own design.)
6. **Choices go in one tidy box**, not floating over the street (shot 01).
7. **Clues are found, not told.** The opening's notice should not say "upside-down Watch stamp, no officer, no end
   time" for you. Use the same kind of side-by-side look the permit comparison uses: a genuine Watch notice beside
   the fake.
8. **Name moves for what they do.** "Street distraction" gets one line saying what it does; "Shield bash" is renamed
   while you carry no shield; "him" and "her" right in fights.
9. **The opening case's ending**: "the man behind it not proved" as the only way on felt like the game gave up.
   Close it as now, but say plainly that he is still out there and will come up again (it is the start of the big story).

### 3. Drawing order (Claude first; ChatGPT only if a picture is at fault)
10. **Overlapping buildings and hidden stalls** (shots 12-13): find every street prop and stall fully covered by a
    building and move or remove it; find buildings drawn over each other and fix the order.
11. **The black hole behind shop doorways** (shots 07-09): the doorway shows the black outside the room. Fill it
    with a view of the street, or a door, in code; ChatGPT paints only if a picture is needed.
12. **The lad in the opening is said to be cornered in a dead-end yard that isn't one**: change the words, not the map.
13. **Street incidents**: the purse thief must not vanish while in sight; the push-the-cart job should last long
    enough to notice you did it.

### 4. Structure (story; Mark decides)
14. **Not every case open to a recruit.** Colon's list shows only Recruit cases at first; more open with rank (the
    story notes already plan this). Needs Mark's go on which cases belong to which rank.
15. **Day and night duty shifts**: Mark's new idea, on the ideas list only.

### For ChatGPT (art), proposed
16. **Rooms alive with their trade**: the smith hammering, bellows pumping, fire flickering, a little smoke; each room
    its own. Small looping animations. Proposed as a pilot of one room (the smithy) first.
17. **The cobbler sells a cheap pair and a dear pair of boots**: Vimes's Boots theory, in the room and its write-up.
18. The pet shop redo (#300) is already with ChatGPT.

## What Claude would do first

Groups 1 and 2 (clicking and clutter) are what stopped Mark playing comfortably, and they are code only.
Then group 3. Group 4 waits for the story.

## Questions for ChatGPT

1. What is wrong with any of these, or missing from Mark's notes?
2. Is the hover box (item 5) the right answer for rooms, and should the street use the same rule?
3. For the black doorway (item 11), what is the simplest fix that looks right?
4. For "rooms alive" (item 16), what is the cheapest animation that reads well, and what would a smithy pilot need?
