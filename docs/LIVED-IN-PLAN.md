# A lived-in city: the plan (Mark, 15 December 2026)

Mark, on a call at 03:40–03:51: the gameplay is pretty good and the story is in place. Now **polish it and make it
feel lived in, like a proper world**, taking cues from the books. One big job, done all at once. ChatGPT's art comes first.

**Rule one still holds: lore is king.** Every quest and figure below is checked against
`docs/lore/CITY-WATCH-LORE-BIBLE.md`. Named book characters keep to their own jobs and appear lightly.

## What Mark said

1. **Street jobs are samey.** He has mostly seen pickpockets (they came in a fixed order, pickpocket first) and
   each paid about 1 merit: "a repetitive slog". Wants more variety.
2. **Side quests, not standard jobs.** Things "with a bit of interest" to them. "Eight's not a dozen." Spread out.
3. **Street life.** Folk feel like "mindless beasts wandering the same three steps over and over", and there is
   "only one type of troll, one type of dwarf". Wants people actually doing things, and more kinds of each.
4. **Tooltips should have a point.** Lots of rooms and tips, but "what's the point of them all" if there is no joke
   and no use. Some should be useful. His example: Ralph's tip says his nose never misses a treat, so drop a treat,
   Ralph gets up, walks over and eats it, and you find a clue in his bed. The useful ones have to be obvious.

## 1. Street jobs (code: Claude)

- **Shuffled**, never the same kind twice running, still suited to time of day and district.
- **Better pay:** 2–3 merit for a good outcome, fights 3.
- **Some grow a second step** (about one in four), paying 5–6: the pickpocket drops a fence's address, the brawl
  turns out to be over a debt, the ladder man's sack has someone else's candlesticks in it.
- **New kinds from the books:** an unlicensed thief (before the Thieves' Guild finds him), a troll and a dwarf
  squaring up in the street, a street preacher of some small god blocking the road, a beggar working another
  member's pitch, a runaway horse, a swamp dragon loose and getting excited, a golem carter accused of short
  delivery. Most use figures we already have or the new ones in the art job.

## 2. Side quests: sixteen, four per rank, spread across the city (code: Claude, art: ChatGPT)

A side quest is a short story, about ten minutes: something on the street starts it, it takes you into one or two
buildings, there is a chase, a scrap or a choice, and it ends with real merit (8–12), sometimes coins, and a line
in next morning's paper. Each one has a **useful tip**: a hover tip in a room that says plainly what you can do
there, and when you do it, something happens on screen.

| # | Rank | Quest | Where | The useful tip, and what happens | Book cue |
|---|---|---|---|---|---|
| 1 | Recruit | **The Dear Boots** | Cobbler, Cockbill Street | The cobbler's dear boots: "Ten years' wear, if you can find the money." A poor man's cheap boots let water in; the dear pair goes missing. Wet footprints with good soles lead to Cockbill Street. Arrest, or pay a share of the boots yourself. | *Men at Arms*: the Boots theory of economic unfairness |
| 2 | Recruit | **Robbed Twice** | Thieves' Guild registry | The register: every licensed job, by night and street. A gentleman with a Guild receipt (good for the year) is robbed again; the register shows a licensed man forgot to check. The Guild puts it right, as its rules say. | Thieves' Guild receipts |
| 3 | Recruit | **Gaspode's Price** | Market, Crooked Alley House | Gaspode looks at your pockets. Give him a pie and he tells you, quite distinctly, where the stallholder's cash box went. Nobody else hears him talk. | Gaspode, the talking dog who sells news for food |
| 4 | Recruit | **Before You Ask** | Mrs Cake's Lodging House | Mrs Cake answers your questions before you ask them, which is useful if you can work out which question she is answering. A lodger has vanished; she has already told you he is in the Bucket. | Mrs Cake, the medium who is "pre-emptive" |
| 5 | Lance-Constable | **The Excitable Dragon** | Sunshine Sanctuary for Sick Dragons | The fuel shelf: "Coal, charcoal and coke, labelled in Lady Sybil's hand." An escaped swamp dragon is overexcited on bad fuel. Coax it home with the right charcoal before it goes off bang. | *Guards! Guards!*: swamp dragons, diet and explosions |
| 6 | Lance-Constable | **A Heavy Loaf** | Corner Bakery, then the Tanty | The loaf on the counter: "Heavier than bread has any right to be." A prisoner's family is baking him something. Break it open: a file. | The Tanty, the city's prison |
| 7 | Lance-Constable | **Paid For** | Hobson's Livery Stable, the docks | A golem carter is accused of stealing a load. His slate: "He writes. Slowly. Ask him." He bought himself; the receipt proves he was elsewhere. The real thief is the man who reported it. | *Feet of Clay*: golems who buy their own freedom |
| 8 | Lance-Constable | **The Missing Exhibit** | Dwarf Bread Museum, then The Mended Drum | The empty case: "Do not touch. Do not drop. Do not attempt to eat." Someone has stolen a loaf of dwarf bread and used it in a brawl. Bring it back intact (it is). | Dwarf bread as a weapon |
| 9 | Constable | **An Old Grudge** | The Troll's Head and the Dwarf Ironmonger | The bar top: "Somebody has carved a rune into it. It is not a friendly rune." A troll and a dwarf blame each other; a human stirring it up for profit carved it. Settle it with witnesses, not by species. | *Thud!*: Koom Valley, old grudges, stirrers |
| 10 | Constable | **Overdue** | Unseen University library, Lantern & Quill | The Librarian: "Ook." A rare book is missing from the Library; you find it on sale at the bookshop. Return it. Say "monkey" in the choices and you are thrown out of a window (no harm, no merit). | The Librarian, and the M-word |
| 11 | Constable | **No Such Contract** | Assassins' Guild study | The client ledger: "Every contract, every fee, every name. The Guild is very particular." A merchant got a note saying he has been inhumed-to-order; the ledger says no such contract. It is extortion on paper far too good for the job. | The Assassins' Guild's rules; the paper thread |
| 12 | Constable | **Black Ribbon** | Biers, the coffee house on Pseudopolis Yard | A Black Ribboner (eleven years off blood) has had his Uberwald coffee stolen and is getting ideas. The urn at the coffee house: strongest coffee in the city, bought cheap this morning. | The League of Temperance; Maladicta's coffee (*Monstrous Regiment*) |
| 13 | Corporal | **Ralph's Nose** | Pet Shop, then J. Ledgsay, Stationer | Ralph: "His nose never misses a treat." Buy a dog biscuit at the Pet Shop, drop it in Ledgsay's shop: Ralph gets up, trots over, eats it, and in his bed is a bundle of unused toll tickets. An extra clue for The Last Night. | Mark's idea; the Ledgsay story |
| 14 | Corporal | **The Wrong Pitch** | Beggars' Guild reception | Queen Molly's pitch book: "Every pitch in the city, by street, in a hand you could cut cheese with." Foul Ole Ron is blamed for begging on a rich street; the man there is a fake beggar in new boots, taking from the Guild. | Beggars' Guild, Foul Ole Ron |
| 15 | Corporal | **Lilac** | Florist, then the Temple of Small Gods | The florist's lilac: "Out of season, at a price that is also out of season." Sprigs keep vanishing from the old graves behind the Temple of Small Gods. Keep watch: a flower girl is taking them to sell. Arrest her, or buy her stock and put it back. | *Night Watch*: the graves at Small Gods |
| 16 | Corporal | **In the Overhead** | The Clacks Tower | The shutter board: "Up in the overhead a name goes back and forth that nobody sends and nobody stops." A new manager is clearing the overhead to save money. Catch him, and the name goes back up. | *Going Postal*: "GNU John Dearheart" |

The Recruit quests are spread across the Watch's own patch; each later rank opens four in districts further out.

## 3. Street life (code: Claude, art: ChatGPT)

- **More kinds of people:** three more trolls, three more dwarfs, and a set of new townsfolk (lamplighter, doorstep
  sweeper, washerwoman, street preacher, clacks runner, gentlewoman, goblin porter, golem labourer, two children
  playing, a vampire in a black ribbon).
- **Folk with something to do:** every figure gets a "busy" loop (sweeping, haggling, lighting a lamp, playing,
  preaching, chatting). People walk somewhere and go in at a door instead of pacing; pairs stop and talk; traders
  call out; a queue forms at Dibbler's tray; children play in back streets; carts and drays pass through.
- **Day and night:** lamplighters at dusk, sweepers in the morning, the singers and the Shades after dark.

## 4. Useful tooltips (code: Claude)

- The sixteen tips above, each saying plainly what you can do.
- A pass over the rest: a tip that is neither funny nor useful gets rewritten or removed.

## Order of work

1. **The ChatGPT art job, first** (Mark, 15 Dec): issue "Art (ChatGPT): a lived-in city" and
   `docs/art/briefs/LIVED-IN-CITY-2026-12-15.md`.
2. Code that needs no new art: shuffled street jobs, the new pay, the second steps, people walking to doors,
   pairs talking, queues, carts passing.
3. Side quests, wired with placeholders that are only used until ChatGPT's art lands (never shipped as finished).
4. Wire each batch of ChatGPT art as it arrives, check it in the game, and report with proof.

## Changes while building (15 Dec)

- Quest 2 became **Robbed Twice** (a licensed robbery made twice), because the street jobs now have a thief with no licence.
- Quest 12 became the stolen coffee, because the case list already has *Watchman Bites Woman* (who bit whom).
- The pickle fork icon in the art job is now a sack of coffee.
