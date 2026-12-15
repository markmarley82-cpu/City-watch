# The story: the agreed plan (Mark, 11 December 2026)

Mark agreed this on 11 December ("Yea good go with that"). Background and the ideas that were dropped are in
`docs/STORY-NOTES.md`. Rule one still comes first: lore is king, Snuff era. Mark's test for every idea: lore,
fun, serves the game, not complicated.

## The idea in one line

**Mr James Ledgsay**, the helpful stationer who checks everyone's papers for free, is behind the fakes. He
wants a paid, compulsory seal on every paper in the city, with himself running it. He wants the fee, not
Vetinari's job. His brothers are in on it.

## The three brothers

- **James Ledgsay**, the stationer: the respectable face. Checks papers for free, calls fakes fake (that is
  what builds his name), gives the new recruit a pencil ("A copper wants a sharp pencil"). Never lies at
  his counter. The game's Upper-room stationer is James.
- **Matthew Ledgsay**, the polite man in the long coat: the collector. Takes the fake fines in The Fine on
  the Nail, sold the clerk the "ready-sealed" permits in The Forged Permit, and collects on the last night.
- **Mark Ledgsay**, the forger who makes the fakes. Arrested in beat 3; will not name his brothers, which is
  why the story goes on after his arrest.
- The family link comes out late (a shared name on a ledger, a family likeness), with nothing new to build.

## Their father, Mark Ledgsay Senior (Mark, 11 December)

- Never on screen: **dead**. He was the city's licensed seal-cutter thirty years ago, lost the post and died
  bitter. His sons grew up on how the city cheated him. James wants the seal office back in the family (justice,
  to him); Matthew does as James says; Mark junior, named after him, cuts the plates because it is the nearest he
  can get to his father ("It was never about me").
- **Shown only at the end** (Mark, 11 Dec: no name confusion, and no "M. Ledgsay" in the records earlier, which
  would point at James too soon): the takings book's last tally is headed "For Father"; James, if proved: "He
  taught us all. Mark just had the hands for it."
- Small touch: Ledgsay's shop sign with "& Sons" painted out but faintly showing.

## Change agreed 15 December: a slow reveal you dig up, and a villain who thinks he's right

Mark, 15 Dec (voice): "I intended it to be not a surprise, but a slow reveal ... go check some old paperwork at the
library or the palace and find out the connection yourself ... then it'll put a motive to it." And: give James a
conviction, a man who believes the paperwork makes it legal (like Reacher Gilt, or Lord Rust, sure he is the
reasonable one).

Checked against the plan above: **the motive is already here** (Senior lost the seal-cutter's post and died bitter;
James wants the seal office back as justice), but the player is only *told* it at the very end. So the change is
how it comes out, not what it is:

- **Piece the family together yourself, slowly.** The clues already exist and just need pointing at: the portrait
  of Mark Ledgsay Senior on James's wall, the "& Sons" painted out on the shop sign, the brothers' likeness, the
  takings book. Each goes in the notebook when you notice it. No "M. Ledgsay" in the records early (Mark's 11 Dec
  rule still holds): you only go looking once the family link is in your notebook.
- **Then dig up the motive.** A lead in beat 4 or 5: the old appointments in the Guild Archives (or the Palace
  records): thirty years ago the city's licensed seal-cutter, M. Ledgsay, was struck off when the post was
  abolished (or given to a cheaper man). That is the *why*, found by you, before the ending.
- **James's conviction.** He never thinks he is a criminal. Every fake carries a proper-looking seal, every fine a
  receipt; to him a signed, sealed paper *makes* a thing right, and the city's paper was never honest anyway, so
  his is merely better. His lines should argue it calmly ("Everything I sold was properly sealed, Corporal. That is
  rather more than the city ever managed."). The ending lands harder when he is sure he is the reasonable one.
- Lore check: Guild records and Palace clerks are in keeping (the Guild of Engravers is gone by this era, so the
  post was a city appointment, not a guild one).

Status: **agreed as direction, not built yet.**

## Five beats, one per rank, with action in every one

1. **Recruit.** Collar a purse-snatcher who waves a Thieves' Guild licence; keep it in the notebook. Get a
   pencil from the stationer, who is checking a trader's genuine receipt for free.
2. **Lance-Constable.** Mister Vimes sends you, with Sergeant Littlebottom, on The Forged Permit. Compare the
   wax, read the register, hear the driver. At the clerk's counter the long-coat man bolts: a short chase.
   The Thieves' Guild shows a true licence; a tiny backwards mark picks out the thief's as the first fake.
3. **Constable.** Choose your partner, follow the paid hands (Hobb, if you proved him), arrest the forger.
4. **Corporal.** A real detour is announced, then a toll turns up for it with a sharp seal: somebody is still
   making them. A scrap at the toll.
5. **The last night.** With your own lance-constable: follow the collector, hear the order and seize the
   fake on Ledgsay paper (proved), or stop the collection early (traders safe, petition dead, organiser
   reported as unproved). The Bakers, the petition's sponsor, get their money back and step aside. Then a
   short exchange at the Palace and a repayment to someone who paid. No speech, no medal.

## Keeping it simple

- **The thread repeats rather than grows:** the same paper mark in every forgery case, the same long-coat man
  in three of them. A few lines and props in cases the game already has.
- **The 28 small cases are the day-to-day patrol work**, opening by rank (about seven per rank). The story is
  five beats.
- **The city remembers** (ChatGPT's note, #330): people you have helped nod or pass on a bit of news later.
- **Book characters keep to their own jobs, lightly:** Colon gives the small work, Vimes sends you on the case
  at promotion, Cheery reads the evidence, Vetinari has one short scene at the end. Moist and Leonard are cut.
- **Build in playable slices.** First slice: beat 1 and the promotion into beat 2. Mark tests it, then on.

## Still to settle (Mark)

- Whether the Temple of Small Gods stays optional in the last stretch.

## Pacing (Mark, 13 Dec)

About five patrol cases between story beats: ranks at 45 / 110 / 170 merit (were 8 / 22 / 40), and
The Last Night waits for three patrol cases after The Detour Toll. A new game reaches the Palace after about
23 cases (tests/story_whole.gd). Saves keep the rank they were given.

## Built so far (11 December 2026, all five beats)

- **Beat 1, The Licensed Purse** (CW-ST-01, `tools/godot-story-cases.py`): first in Colon's list. Mr Ledgsay's
  pencil, the stallholder, the lad in the red cap (chase, then a collar fight), his Guild licence kept.
- **The promotion:** reaching Lance-Constable sends you up to Vimes's office (`lm-vimes-office`); he shows you
  the permit, you lay the licence beside it, he promotes you and gives you The Forged Permit with Cheery.
- **Beat 2, The Forged Permit** (CW-SC-03, extended): Cheery's wax comparison, the driver, Mr Boggis's true
  licence (the key printed backwards on the thief's), the man in the long coat bolting from the clerk's counter
  with a pad of ready-sealed forms. Colon: "Same paper. Same feel."
- **The brothers' figures and portraits** (#378): James keeps his shop with his face beside his words; Matthew is
  the long-coat man in The Fine on the Nail and The Forged Permit.
- **Beat 3, The Back Room** (CW-ST-02): at Constable Vimes lays your papers out in a row and lets you choose your
  own partner. The clerk owns up to the Tuesday pads; Ledgsay calls the permit a forgery and asks you to sign his
  petition ("The Bakers have"); the engraver lets his back room; Mark is arrested at the press with the plates
  and will not say who pays him. Since 12 Dec the engraver shows you through to the back room itself (#390;
  Mark: the press stays at the engraver's), and the arrest happens there, at the press. Partner choice moved from Corporal to Constable.
- Art asked for beats 4 and 5: Vetinari (#380), the toll tickets and toll board (#381), Matthew's takings book (#382).
- **Woven through the patrol** (`tools/godot-story-cases.py`): the 28 cases open by rank (Recruit 9, Lance-Constable
  9, Constable 7, Corporal 5; the board says how many wait); every forgery is on paper "better than the job
  deserves" (the fine in the Shades, the lamp repair chit, the Brass Bridge notice); and near where a filed case
  happened, people say so in passing ("Got my purse back, officer").
- **Weak spots fixed (Mark, 11 Dec, "fix them"):**
  - *A real choice:* in The Back Room Ledgsay holds out a pen; sign his petition or say you'll think about it.
    Remembered as `story.petition` ("signed"/"refused"). Signed: he treats you as a friend and lets things slip
    (beat 5: he mentions his brother is out collecting tonight). Refused: he is cool and careful, and the last
    night gives you less warning.
  - *Not the end:* Mark says "It won't stop with me"; Colon: "Mister Vimes says it's not finished."
  - *More James:* a word at his shop door after The Forged Permit and after The Back Room (the second depends on
    the petition), once each.
  - *No more paper-comparing:* beats 4 and 5 use watching, following and the scrap instead. James turns up at
    the toll in beat 4 to "help", kind and useful.
- **Beat 4, The Detour Toll** (CW-ST-03): at Corporal Vimes: "If anybody charges a penny for that detour, I want to
  know who." The carter's sharp-sealed ticket on Short Street; watching the toll from a doorway (the long coat
  takes the bag at noon); Mr Ledgsay comes to help ("Somebody has new plates"); the collector fights and is
  collared ("Gentleman paid us. Long coat."). Colon: Vimes wants the long coat followed, all the way.
- **Beat 5, The Last Night** (CW-ST-04): Colon's spindle. Signed the petition: Ledgsay lets slip that his brother
  is out collecting tonight; refused: his shop is shut early. You follow the long coat's lantern into the Shades
  after dark, then choose: wait for the money to change hands, or stop him now. Wait: he is collared with the
  takings book ("For J.", "For Father", "M. Ledgsay"), held up on screen. Stop: the last three doors keep their pennies,
  he walks off with a bag nobody will swear to, not proved; the Bakers drop the petition anyway. The book holds a
  note in James's own tidy hand ("Shades, tonight. Last doors. J."), which is what proves him; it still proves him if
  Matthew gets away (`proved-away`). From ChatGPT's brainstorm #395, agreed by Mark 12 Dec.
- **The end:** after the report, the Watch House door takes you to the Oblong Office. Vetinari, short and dry;
  if proved, James's one true line ("He taught us all. Mark just had the hands for it."); if not, "Not proved is
  not the same as innocent." Then a Short Street trader gets her pennies back. No medal. The city still needs
  walking (`story.palace`).
- New art wired: Vetinari (#387), the takings book (#386), the junior lance-constable and Oblong Office (#388),
  Matthew with the lantern, the stationer redo (#318). Toll tickets and board (#389) not used yet.
