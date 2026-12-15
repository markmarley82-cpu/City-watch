# City Watch: The Lantern Files
## Lore bible and continuity register

**Edition:** 1.6 · 7 December 2026 · novel continuity through the end of *Snuff*  
**Repository edition:** Private Drive source titles are retained as provenance; their access links are omitted. Public citations and the lore content are unchanged.

**Scope:** Ankh-Morpork and the people, places, institutions and cases that matter to this game. This is a production reference, not an encyclopaedia of all Discworld.  
**Game baseline:** [Godot PC build #94, source at `1b941de`][pc]. Configuration and source were checked; this is not a playthrough or an assertion that every registered route, role or interior is reachable.

> **First rule: Respect Sir Terry Pratchett’s work.** Preserve the characters, the period and what the stories are saying, not just their names and costumes. If something conflicts with the books, don't quietly overwrite it: correct it, mark it as an intentional game-original exception for Mark to approve, or leave it out until it can be checked.

- **Put the books first.** Use the relevant novel passage for a contested claim, then author-approved companions for further detail. A publisher blurb confirms only what it says. Quill and Atlas are useful research guides, not authority to promote an inference into canon. Screen adaptations are a separate continuity.
- **Credit and write honestly.** Discworld and its original characters and settings were created by Sir Terry Pratchett. Our invented cases, dialogue, placements and designs are ours to identify as project material, not missing pages written by him. **Mark's ruling, 8 December 2026:** respect means staying as close to the books as possible, and this is a personal game, not for release in any public way. So the real names, ranks, mottoes, catchphrases and customs are used the way the books use them (the Times keeps its book motto; Captain Angua and Sergeant Littlebottom keep their book ranks). Our cases and their dialogue are still new stories, and pictures still come only from the project's own art jobs: no book art, maps or adaptation likenesses as game assets. A carefully researched reference does not by itself grant permission to distribute or sell anything; consult the [Estate and Narrativia guidelines][rights] separately if considering release.
- **Keep the point of the joke.** The humour can skewer pomp, abuse of power, greed, bureaucracy and the gap between the rule and what people do. Don't make a species, poverty or a vulnerable witness the joke by default. A talking animal, a peculiar custom or a magical problem can be funny without removing the person's agency.
- **Do not fill a gap with confidence.** A complete working reference records its exceptions and uncertainties. It does not invent addresses, uniform details or legal dates to avoid an empty field. Use **HOLD** plus what evidence would settle it.

### Contents

1. [Setting and evidence rules](#1-setting-and-evidence-rules)
   - [The Snuff boundary: before, during and after](#the-snuff-boundary-before-during-and-after)
2. [The Watch and the recruit](#2-the-watch-and-the-recruit)
   - [Watch stations: past and present](#watch-stations-past-and-present)
3. [People and portrayal](#3-people-and-portrayal)
   - [Cast and case boundaries for new briefs](#cast-and-case-boundaries-for-new-briefs)
4. [The city and its crossings](#4-the-city-and-its-crossings)
5. [Civic institutions and places](#5-civic-institutions-and-places)
   - [Canon checks for the beat](#canon-checks-that-matter-most-on-the-beat)
   - [Case locations and supporting cast](#case-locations-and-supporting-cast-evidence-crosswalk)
   - [Case and prop continuity corrections](#case-and-prop-continuity-corrections)
   - [Passage notes from forums and fan indexes](#passage-notes-from-the-forums-and-fan-indexes)
6. [Communities and everyday life](#6-communities-and-everyday-life)
   - [Civic habits that show up on the street](#civic-habits-that-show-up-on-the-street)
7. [The papers, post and clacks](#7-the-papers-post-and-clacks)
8. [Cases and original story](#8-cases-and-original-story)
9. [Art and writing continuity](#9-art-and-writing-continuity)
   - [Lore approval checklist](#lore-approval-checklist-for-a-new-scene-or-asset)
10. [Open decisions and release boundaries](#10-open-decisions-and-release-boundaries)
11. [PC gazetteer and asset indexes](#11-pc-gazetteer-and-asset-indexes)
   - [How the street names are sourced](#how-the-street-names-are-sourced)
12. [Sources and maintenance](#12-sources-and-maintenance)

## 1. Setting and evidence rules

**The premise:** A new Watch recruit walks the beat in a crowded, working city. The streets generate trouble because residents have jobs, bills, loyalties, shortcuts and secrets. The recruit makes sense of that trouble by listening, looking, recording and using proportionate authority. Fighting is part of the job, not the reason every problem exists.

**The era:** Broad *Snuff*-era Ankh-Morpork, the project's chosen frame. The Watch is an established, mixed institution under Commander Vimes, not the failing handful from the start of *Guards! Guards!*. The paper, restored Post Office and clacks belong in the setting. “Broad” leaves the exact date and how widely the consequences of *Snuff* have spread open; do not make a specific novel event happen yesterday unless a story explicitly needs and approves it. Use relative continuity rather than inventing a year. [Official Watch reading order][reading] · [Snuff][snuff] · Quill dwarf and era brief (project research)

| Label | Meaning |
|---|---|
| **BOOK** | Supported by the novels or an official guide. Cite the book or guide for specific claims; a synopsis is not evidence of a floor plan or exact outfit. |
| **PC** | Named, configured or scripted in the cited PC baseline. A texture, room file, tag or line of dialogue alone does not prove an active spawn, usable door or successful playthrough. |
| **PROJECT** | A game-original story, design or deliberate interpretation. Carry it forward as project continuity where approved; never recast it as Pratchett's canon. |
| **PROPOSAL / HOLD** | Researched, drafted, under review or not independently verified in the build. Do not integrate, treat as approved, or use it to relocate a door. |

For **book truth**, prefer the novel and authorised city guide over a fan summary. For **what the player sees or can do**, prefer the tagged PC files plus a real playtest over an old sheet or the name of an asset. A creative choice made by Mark can override a book inference for this game; record it as **PROJECT**, not **BOOK**. Neither a Drive document named “CURRENT” nor an open art pull request overrides the current build or approves staging. [Project source rules][agents] · Quill source register (project research)

### Timeline anchors

| Book or strand | What carries into the game's era | What not to replay as current |
|---|---|---|
| *Guards! Guards!* | Early Night Watch, Carrot's arrival, Lady Sybil and swamp dragons; the city already has entrenched civic habits. [Book][guards] | The dragon crisis or the exact four-person roster as the present-day default. |
| *Men at Arms* | Watch recruitment broadens; Angua, Detritus and Cuddy matter to the institution's history. [Book][men] | Cuddy is not an ordinary present-day recruit; historical rank labels are not today's ranks. |
| *Feet of Clay* | The Watch's investigations, Cheery's forensic work, and golems as people whose autonomy matters. [Book and extract][feet] | The novel's crimes, death or poisoning as ongoing in the game's streets. |
| *Jingo* / *The Fifth Elephant* | A defence of civic duty over factional loyalties; international and dwarf politics have consequences for city residents. [Jingo][jingo] · [Fifth Elephant][fifth] | An active war, diplomatic visit or ceremonial crisis without a separate brief. |
| *Night Watch* | Vimes's past, the city uprising and lilac remembrance. Keep past, commemoration and current duty distinct. [Book][night] | Old-regime officeholders or the young Watch roster as present-day residents. |
| *Thud!* / *Snuff* | Dwarf–troll history, conflict and coexistence; the Vimes family; goblins as people with their own skills and communities. [Thud!][thud] · [Snuff][snuff] | A blanket claim that every district or institution now treats goblins equally, or a fixed location for Vimes during the events of *Snuff*. |
| *The Truth* / *Going Postal* / *Making Money* | Print journalism, the restored postal service, clacks competition and post-reform banking are available reference points. [Truth][truth] · [Postal][postal] · [Money][money] | Treating the Post Office's opening disrepair as its permanent state, merging the Bank with the Mint, or assuming the cast and infrastructure of *Raising Steam* is already in every street. |

### The *Snuff* boundary: before, during and after

**Contains *Snuff* spoilers.** The book is the eighth City Watch novel and the thirty-ninth Discworld novel, published in 2011. “Through *Snuff*” is the reference cutoff for this bible. It is **not** an instruction to set every game scene on the book's exact dates. The authorised 2012 *Compleat Ankh-Morpork* city map brought the cartography up to *Snuff*; its publication date is not a date inside the game. *Raising Steam* is beyond the cutoff. [Official *Snuff* synopsis][snuff] · [Authorised cartography history][city-map-history] · Late-city crosswalk (project research)

| Window | Book events and city context | Default for this project |
|---|---|---|
| **Before the country holiday** | Vimes is Commander of the City Watch and Duke of Ankh. He and Sybil have Young Sam; his policing is shaped by what happened in *Night Watch*, *Feet of Clay* and *Thud!*. The Times, restored Post Office, clacks and the banking changes of *Making Money* already belong to the late city. | These institutions and established relationships can appear normally. Don't put news of the *Snuff* investigation or its outcome into a pre-holiday scene. |
| **During the holiday and investigation** | Vimes, Sybil and Young Sam go to Crundells, commonly called **Ramkin Hall**. Vimes works with local constable **Feeney Upshot** after encountering violence and forced trafficking of goblins; local landowner power and different jurisdiction matter. This is not simply another case on the Ankh-Morpork beat. [Novel preview][snuff-preview] · [Book and publication notes][snuff-colin] | If a mission explicitly overlaps these events, account for Vimes being away and the evidence the city actually has at that time. Otherwise keep the game's existing broad-era Watch presence; don't relocate him or transfer command based on the novel premise alone. |
| **By the end of *Snuff*** | The case becomes a public question of who is recognised as a person under the law. Vetinari tells Vimes that Ankh-Morpork and several other states are passing laws recognising goblins as sapient and bringing them under common-law protection and obligations. This is a legal change, not retroactive prosecution, universally instant enforcement, or the first moment goblins had culture or agency. [*Snuff*, Doubleday ed., pp. 370–71, passage reproduced in the source][snuff-law] | A story specifically set **after** the decision can show new protections and old prejudice coexisting. Have the Watch investigate harm to a goblin as harm to a person. Don't write “goblins are vermin” as an official neutral tooltip, or invent a uniform global policy. |
| **Beyond the cutoff** | *Raising Steam* brings the railway and a new phase of industrial change. Later depictions of technology, offices, and public roles may be useful research, but are not proof of the *Snuff*-window state. [Raising Steam][raising-steam] | No operating railway, rail stations, fixtures, timetable-based cases or imported later appointments by default. Post, road, river and clacks already give the city plenty of connections. |

**Practical decision:** Keep the PC stories in the broad late-city window unless a brief explicitly keys a scene to the holiday or the reform. If someone is writing a goblin-law case, label it **before recognition**, **during the argument**, or **after recognition** before making dialogue, notices or art. A goblin shopkeeper, porter or witness does not in itself fix a date. Canon changes the background; it doesn't switch on a PC quest, a new entry in the Watch roster, or a new map route.

### The people and places *Snuff* adds to the reference

| Person or place | What to carry forward | What stays out of the PC canon unless separately approved |
|---|---|---|
| **Vimes, Lady Sybil and Young Sam** | Sam is both a working copper and a man with privilege he doesn't comfortably inhabit. Sybil has social influence and acts in her own right; Young Sam's enthusiasm for his natural-history reading is ordinary family life amid the larger case. [*Snuff* preview][snuff-preview] · [The World of Poo][poo] | Don't turn Sybil into passive quest furniture or place the child in a routine police encounter. A city case at their house is not a reenactment of the holiday. |
| **Willikins** | The family's butler, formally capable and streetwise, accompanies Vimes in the Shires. His position gives him access and knowledge, not a badge or a regular Watch posting. [*Snuff*][snuff] · [Book notes][snuff-colin] | The PC room and Family Silver scene explicitly name this butler Willikins. Do not substitute his portrait for unnamed servants elsewhere. [PC rooms][rooms] · [Cases][cases] |
| **Feeney Upshot** | Local Shire constable. Vimes works through and alongside a local officer rather than pretending every district is his to command. Feeney's understanding of whose law deserves protection develops in the story. [*Snuff*, Doubleday ed., pp. 251–52, passage reproduced in the source][snuff-law] | Not an Ankh-Morpork squad member, trainee or default city witness. Don't put him in Pseudopolis Yard without an explicit reason. |
| **Miss Felicity Beedle / Tears of the Mushroom** | Beedle is the author associated with Young Sam's reading and teaches goblin pupils. Tears of the Mushroom is a named goblin musician; her harp playing is part of how Sybil brings the issue to public attention. Use her name, skill and choices; never portray the music as what makes goblins worthy of rights. [*Snuff*, the Beedle and concert scenes][snuff] · [The World of Poo][poo] | The recital is a book event, not an available Opera House show or the cause of an unrelated case. A goblin musician or teacher can be game-original without being assigned either person's name. |
| **Gravid Rust / Stratford** | Keep privileged involvement in exploitation distinct from the men who directly carry it out. The investigation targets specific people and conduct, not one surname, trade or species. [*Snuff*][snuff] · [Book notes][snuff-colin] | No automatic current villain role, guaranteed conviction or recurring arrest scene. Do not conflate Gravid Rust with Lord Rust. |
| **Crundells / Ramkin Hall** | The country estate in the Shires, distinct from the family's **city home on Scoone Avenue**. The novel describes deliveries from the estate to that city address. [Novel preview][snuff-preview] | The PC **Ramkin House** entry at Scoone Avenue is the city address. Do not impose the estate's rooms, caves, land or jurisdiction on its portrait, plan or Family Silver case. [PC landmark register][landmarks] |
| **The Goblin's Head, Hangman Hill and the river journey** | These are Shires/river story settings, not landmarks created by the Ankh-Morpork scene list. The boat journey and Old Treachery belong to the novel's river episode, not the city bridge pursuit. [*Snuff*][snuff] · [Book notes][snuff-colin] | Do not rename the city **Troll’s Head**, use **The Cut** for the book's river geography, or make a city passage navigable because a book scene occurs on water. |
| **Vetinari, Drumknott and Captain Carrot** | At the start of *Snuff*, Carrot delivers the supposed badge envelope; Vetinari and Drumknott recognise the circumstances of Vimes's departure. That scene is useful evidence for Carrot's title and for how discreet civic administration feels. [Novel preview][snuff-preview] | It does not establish a permanent acting-commander appointment, a public route into the Oblong Office, or a playable badge swap. |

### Late-era anchors not to miss

- **Dwarf–troll relations after *Thud!*:** Koom Valley is disputed history, not proof either population is naturally treacherous. The investigation challenges the old story people use to justify present hostility. Write cooperation and lingering grievance at the level of individual people and institutions; don't require either open war or instant reconciliation. If a scene hinges on the exact Koom Valley discovery, verify it directly in *Thud!* before writing evidence text. [*Thud!*][thud] · Dwarf lore brief (project research)
- **The Summoning Dark:** Carry it forward, if a scene calls for it, as a consequence of Vimes's particular experience in *Thud!* and a presence relevant to him in *Snuff*. It is not a recruit skill, a standard Watch badge motif, an automatic clue detector or grounds to ignore witnesses. Keep it distinct from Vimes's own discipline and judgement. [*Thud!*][thud] · [Book notes][snuff-colin]
- **Golem and goblin history are different:** *Feet of Clay* concerns golem free will; the *Snuff* legal change concerns goblins. Don't take the date of one as the date for the other. A golem worker's job, conditions and choices are plot facts to establish, not a shorthand for ownership. [*Feet of Clay*][feet] · [*Snuff* legal passage][snuff-law]
- **University and popular culture:** *Unseen Academicals* makes city football and a public-facing University event available to the era. The faculty, kitchen workers, spectators and players have different stakes. A match, a stand, a club affiliation or a named football figure still needs its own brief; a ball or poster doesn't put a stadium in Sator Square. Mr Nutt is an orc, not a goblin label or a generic enemy template. [Unseen Academicals][academicals]
- **Small freedoms and customs:** *Snuff* opens with Pastor Oats's account of **Unggue**, a goblin religious practice concerned with preserving what was part of the body, often in skilfully made pots. The text describes variation in observance; it is not a biological universal. Distinguish carefully crafted religious objects from ordinary earthenware, modern drug paraphernalia or trophy loot. Goblin speech, names, craft, song and music represent lives already lived before the law changed. [Novel preview, opening passage][snuff-preview] · [Pratchett interview][pratchett-snuff-interview]

## 2. The Watch and the recruit

**BOOK:** The Watch is the city's police service. Its people and values develop across the books. Vimes is an experienced commander who remains a street copper at heart. Colon knows what a street looks like on a normal shift; Nobby understands dodges and unwritten rules; Carrot takes people and duty seriously. What makes a Watch officer is the job and conduct, not ancestry. [Official character guide][characters-official] · [Men at Arms][men]

**PC opening:** A new recruit is wanted at **Pseudopolis Yard**. The badge briefing comes from **Sergeant Colon**. A runner reports a carter robbed on **Brass Bridge** and Colon sends the recruit with **Nobby**; the trail leads into the opening investigation. Protect this relationship: Pseudopolis Yard is the game's opening Watch base, not the same address as the separately registered **Treacle Mine Road Watch House** or **Dolly Sisters Watch House**. “Watch Square” is useful project map language, not a reason to rename the in-world Pseudopolis Yard address. [Title and recruit setup][main] · [Opening briefing and street script][city] · [Landmark registry][landmarks]

**PROJECT and PC conventions:** The recruit is an original player character, not a replacement for Vimes or a secretly royal Carrot. Keep the Watch oath recognisable as a sworn duty and the notebook as an officer's working record, not an all-seeing narrator. The badge and lantern identify the job; rank, equipment and mentor access are game progression. Use the actual current role/rank data when writing an unlock. Do not promote historic book rank descriptions into an unlock table. Nobby opening assignment does not mean he is the only later partner.

**Case work:** A victim's grievance, a witness account, a newspaper allegation and admissible proof are different. Give people a reason to be mistaken as well as a reason to lie. Reliable clues can be physical details, the timing of a shift, who held a key, or which receipt fits the actual object. Arrest, warning, return of property, clarification and filing can be distinct outcomes. Avoid treating a wrong accusation as harmless flavour. Quill civic life register (project research) · [PC case definitions][cases]

**Jurisdiction:** A guild licence is not permission to do anything. Check issuer, scope and harm; the Watch can question wrongdoing, while civic guilds remain organisations with a public and economic role. The Patrician rules the city; the Watch should not behave like his ceremonial household guard. A Palace approach is not authority to enter a private room.

### Watch stations: past and present

| Place | Evidence and period | Use in the game |
|---|---|---|
| **Treacle Mine Road Watch House** | The original station of Vimes's small Night Watch in *Guards! Guards!* and a key station in the earlier events revisited in *Night Watch*. Bernard Pearson's account records separate models of Treacle Mine Road and Pseudopolis Yard. L-Space's book trail distinguishes the old building's destruction and subsequent rebuilding from those earlier events. [Watch House models][watch-houses] · [Treacle Mine Road source trail][treacle-fan] | Treat an early Watch House painting as a period reference, not proof the late building has the same rooms or roster. The republic, street barricades and revolutionary notices are historical, not the default state of the working PC station. |
| **Pseudopolis Yard** | Distinct later Watch House. A fan annotation to *Guards! Guards!* points to the late conversation offering the Yard premises; printed page numbers vary. Its existence is independently supported by the authorised Watch House model. [Novel passage locator][yard-passage] · [Watch House models][watch-houses] | The opening game uses Watch Square; keep the public desk, entrance and recruitment here. Do not copy a novel date, staffing arrangement or complete plan from the model. |
| **Dolly Sisters Watch House** | The station has a literary trail beyond merely borrowing the district name: a *Feet of Clay* letter refers to Dolly Sisters and Long Wall among the expanding Watch houses. L-Space also points to the Dolly Sisters station in the earlier *Night Watch* story. Treat the letter and historical references as leads unless using a checked edition. [District and station lead][dolly-fan] · [Watch station register][watch-stations] · [Night Watch scene locator][dolly-nw-lead] | This is a distinct local house, not the main HQ. A similar name at two times doesn't prove a single surviving building or a continuous posting. The PC desk constable, room and street entrance are game decisions. |
| **Chittling Street and Long Wall** | The *Feet of Clay* station list has a case-relevant clue for patrol writing: Chittling Street was intended to be handy for the Shades; Long Wall is another station, not a nickname for Dolly Sisters. [Watch station register][watch-stations] · [Feet of Clay source locator][chittling-lead] | Both are leads for lore, not destinations established by the PC landmark registry. Do not promise a working jail, report desk or alternate starting route. |
| **Cable Street Particulars** | The name concerns a historically distinct secret-police organisation in *Night Watch*, not a description of every constable on Cable Street; the novel's official synopsis distinguishes secret police from the other people of the city. [Estate Night Watch reference][nw-estate] · [Cable Street entry][cable-fan] | Never use a Particulars badge or the historical headquarters to dress Gimlet’s frontage or an ordinary modern Watch beat. A later appearance would need its own source and story authority. |

## 3. People and portrayal

### Watch, family and civic power

| Person | BOOK anchor and useful character rule | Game-facing continuity |
|---|---|---|
| **Samuel Vimes** | Commander; knows the city from the pavement up. Suspicious of privilege and harsh on himself. Thin-soled boots let him read the street. [Official profile][characters-official] | Give him hard questions, briefing and judgement, not a grand speech for every small job. Keep him visually different from a shiny parade commander. |
| **Carrot Ironfoundersson** | Human by body, dwarf by upbringing and claimed belonging; tall, forthright, remembers real people. [Men at Arms][men] · Dwarf brief (project research) | Human-scale silhouette. Never use a dwarf body rig to express his culture. Plain sincerity is not stupidity. |
| **Fred Colon** | Long-serving sergeant; familiar custom, routines and an instinct to avoid needless excitement. [Men at Arms][men] | Opening badge and briefing. Show a seasoned Watchman, not another Vimes. |
| **Cecil Wormsborough St John “Nobby” Nobbs** | Corporal Nobbs, ingrained street survivor; not a generic brave guard or monstrous species gag. [Men at Arms][men] | Opening companion. A visibly separate small, wiry silhouette and a gait with real weight transfer. |
| **Angua von Überwald** | Werewolf Watch officer and tracker. Her work and self-control matter more than the reveal. [Men at Arms][men] · [Feet of Clay][feet] | Human and wolf forms must be deliberate, not a portrait/actor collision. No automatic transformation rule invented from costume/on-screen moon art. |
| **Detritus** | Troll officer; developed soldier, trainer and colleague. Thinking affected by temperature in book tradition; never just “the stupid one”. [Men at Arms][men] · [Thud!][thud] | Keep scale, armour and cap consistent between modes. The Piecemaker is an oversized fantasy ballista with a bundle of arrows as an art cue, not a modern weapon or this new street troll's prop. |
| **Cheery Littlebottom** | Dwarf and forensic investigator; individual self-expression is central. [Feet of Clay][feet] · Dwarf brief (project research) | Dwarf-scale standing figure and distinct face; use forensic/work context rather than caricaturing femininity as a costume gag. |
| **Cuddy** | Dwarf recruit important to early Watch history and Detritus. [Men at Arms][men] | Historical reference only unless an explicitly framed flashback is approved. |
| **Sergeant Stronginthearm / other dwarf officers** | Named Watch families and surnames do not make interchangeable officers. | Keep identity and period-specific roster separate from the shop Burleigh & Stronginthearm. Do not invent a living current-duty portrait based solely on a surname. |
| **Specialist officers: Reg Shoe, Visit, Igor, Sally** | The expanded Watch includes different communities; each named specialist has an individual history. [Fifth Elephant][fifth] · [Thud!][thud] · Quill roster (project research) | Canon eligibility is not a cast or spawn assignment. Do not silently recast a generic zombie, Omnian, Igor or vampire as a named Watch officer. |
| **Lady Sybil Ramkin / Vimes** | An imposing aristocrat, Vimes's wife and a serious swamp-dragon advocate. [Guards! Guards!][guards] · [The World of Poo][poo] | Ramkin House, the hospital and the Sanctuary are distinct sites. Do not use her as a generic keeper or confuse her official title with her household role. |
| **Young Sam** | Vimes and Sybil's son; family duties humanise Vimes. [Thud!][thud] · [The World of Poo][poo] | Family continuity includes his interest in natural-history reading in *Snuff*. It is not permission to make him a regular beat NPC. |
| **Havelock Vetinari** | Patrician; controlled, observant, quietly political. The title is not king. [Royal Art Museum extract][ua-extract] · Quill Palace brief (project research) | Sparse, precise language; no royal coronation trappings for current rule. Public dealings start through the approved public Palace route. |
| **Drumknott** | Patrician's disciplined secretary; the paperwork is part of government, not a joke about incompetence. Quill Palace brief (project research) | A named clerk is not an alias for all desk staff. Show permission and purpose at doors. |
| **Willikins / Leonard of Quirm** | Willikins belongs to the Ramkin/Vimes household context; Leonard is an inventor associated with Vetinari. [Snuff][snuff] · Quill roster (project research) | Use Willikins where the game identifies him, including Ramkin House and The Family Silver. Do not put Leonard in his *old* workshop just because it is named for him. [PC rooms][rooms] · [Cases][cases] |

### Street, shops, press and university

| Person or group | Identity guardrail |
|---|---|
| **Cut-Me-Own-Throat Dibbler** | A roaming seller and opportunist with a pitch for everything. Give him stock, patter and timing; not a generic tradesman portrait. The pitch may be implausible, but the scene should be clear about what he is doing. Quill roster (project research) |
| **Foul Ole Ron** | Canting Crew member; ragged and famously malodorous. **PROJECT:** retain the existing art and smell effect across facings. He's a Times seller in the paper-seller brief, not one of the three assets to redraw. Quill roster (project research) · [Paper-seller brief][papers-art] |
| **Coffin Henry / the Duck Man** | Canting Crew personalities. Henry is thin and coughing; the Duck Man is shabby-genteel and politely oblivious to the live duck on his head. **PROJECT:** these two sell the Times. Keep the duck in every required pose and portrait; never assume the park duck is the same actor. [The Truth][truth] · [Paper-seller brief][papers-art] |
| **Inquirer hawker** | Original game seller, loud and checked-waistcoated; sells the rival paper, not both. Do not give him a canon name. [Paper-seller brief][papers-art] |
| **Gaspode** | Small, scruffy, talking terrier-like dog. People need not all understand or believe him. Not a large pet, lapdog or heroic wolf. Distinguish him from ordinary cats, dogs and wildlife. [Moving Pictures][moving] · Quill roster (project research) |
| **Gimlet** | Dwarf proprietor of Gimlet's Hole Food Delicatessen. Do not collapse other dwarf businesses into him or assume one shop name for every era. Place at scale and behind the counter at his real floor contact. Quill roster (project research) · [PC rooms][rooms] |
| **Mrs Cake** | Spiritual medium and lodgings proprietor. A named landlady is not interchangeable with the fortune-teller counter or a generic witch. Quill roster (project research) |
| **William de Worde, Sacharissa Cripslock, Otto Chriek** | Distinct Times roles: editor/reporting, news work, and iconography respectively. Otto is not just a camera prop or the default in every print room; his presence needs a real actor binding. [The Truth][truth] · Quill roster (project research) |
| **Moist von Lipwig, Adora Belle Dearheart, Stanley, Groat** | Moist is the institutional reformer, not a generic clerk. Adora Belle has her own loyalties and work, not merely an attachment to Moist. Stanley and Groat are individually characterised postal figures, not a warrant to assign an exact late-era counter rota. [Going Postal][postal] · Quill Post and Bank brief (project research) |
| **Ridcully, Ponder Stibbons, the Librarian, Modo** | Archchancellor; technically minded wizard; orangutan Librarian; gardener. Their occupations are distinct. The Librarian is an orangutan, not a monkey or a human wizard portrait. Not all wizards are interested in everything that happens in the city. Quill University register (project research) |
| **Hex** | University thinking apparatus with local constraints, not an infallible all-city oracle or a narrator answering every clue. A report can be misread or misrepresented. Quill University register (project research) |
| **Harry King, Hobson, shopkeepers and market workers** | A name denotes an individual or establishment, not an automatic encounter. Harry King's civic wealth has a material trade behind it; Hobson's stable should read as working stock and circulation. Keep unnamed shop and street roles unnamed unless named evidence exists. [PC rooms][rooms] · Quill civic life (project research) |

### Cast and case boundaries for new briefs

The roster in §11C lists the **configured name and actor ID** for every room. An actor may be optional, absent in a particular release/save, or shown under a different speaker label when a case runs. A reused actor ID is an implementation choice, not proof two shopkeepers, constables or priests are the same person. [PC room definitions][rooms] · [PC case definitions][cases]

| Check | Working rule |
|---|---|
| **Biers and the Watch** | The Biers room names its barman Igor. That supports using the name in the pub, not using Watch Igor's portrait or giving the barman the Watch laboratory role. The *Hogfather* passage and a secondary lead on his identity are in §5. |
| **Offler and Blind Io** | In the pinned room data both priests use `lm-priest-of-io` and `priest-of-io.webp`. Treat the reused art as a continuity risk, not an in-world shared priesthood. Retain the two institutions' names and examine the actual iconography before ordering a redraw. This reference does not change the asset. |
| **Royal Art Museum** | The room actor is the attendant; the forgery scene calls its speaker the curator; the novel names Rudolph Scattering as a night guard. Three different descriptions, not automatic aliases. |
| **Crumley’s, Boathouse and generic rooms** | Crumley’s assistant shares an actor with office and stationery templates; the boatman shares one with a dockside storeman. Use what the role does and where they stand to guide the scene; don't write a shared identity, repeat a portrait as a named character without a binding, or interpret a template as a canonical room. |
| **Named guild figures** | The room register names Lord Downey (Assassins), Boggis (Thieves), Doctor Whiteface (Fools) and Queen Molly (Beggars). Authored guild diaries and the cast sources support separate institutions. Exact tenure and personal wardrobe at the game's date should follow the relevant passage; the lobby/records route does not make every staff member its head. [Archives I][archives-one] · [Archives II][archives-two] · Quill cast (project research) · [Guild reference leads][guild-reference] |
| **Carrot and Angua** | The Estate describes Carrot's sturdy shape as the reason for his nickname, not simply his hair colour. Angua's established tracking role is different from every other Watch officer’s. Use these recognisable traits without guaranteeing supernatural knowledge in a case. [Estate Carrot profile][carrot-estate] · [Estate Angua profile][angua-estate] |
| **The Librarian and named University staff** | The Estate explicitly identifies the Librarian as an orangutan. The bledlow and the Tower of Art student in the PC file are unnamed roles; do not use the Librarian, Ridcully, Ponder or Modo for them on the strength of the institution alone. [Estate Librarian profile][librarian-estate] · [PC rooms][rooms] |
| **Case authority, all 28 records** | Every `CW-NC`, `CW-SC`, `CW-MY` and `CW-IN` entry in the pinned city-case file is a game-original investigation. Where a named person or institution is borrowed, only their sourced identity and traits carry over, not the plot or the evidence. The file's note mentions a separate bridge-closure pilot; it isn't a 29th record in this dataset. Consult the case list and the scene itself before quoting a clue in an art brief. [PC case source][cases] |

## 4. The city and its crossings

**BOOK:** Ankh-Morpork is one city made of unequal neighbourhoods, built around the River Ankh. Distinguish Ankh, Morpork and the Isle of Gods; the latter is not just another name for the University or the whole centre. The river is notoriously foul and thick; don't paint it like an alpine stream. **The Cut** is a distinguishable waterway and route problem, not another label for the whole river. The city is not a uniform concentric plan. [Compleat Ankh-Morpork guide][guide] · Quill whole-city register (project research) · Atlas layout notes (project research)

**PC:** The release source indexes 27 map areas and 51 street/place label records. These are map structures, not 27 canon districts or 51 total streets in Discworld. Housing density, navigable paths, labels and documented lore are different layers. See §11 for the exact street index and map data links.

### Orientation by district and use

| District or route | How it should read | Boundary |
|---|---|---|
| **Pseudopolis Yard / Watch Square** | Watch duty, civic access, ordinary people passing through; direct sightlines to the public Watch entrance. | Not every square-side building is Watch property. Keep public and service doors distinct. |
| **Upper & Lower Broad Way / Palace–Opera axis** | Civic and theatre frontage, Brass Bridge connective spine, official bustle and deliveries. | Don't collapse Upper, Lower and Widdershins Broad Way into one address; don't infer actual in-game road connections from lore prose. |
| **The Shades** | Close overhangs, narrow lanes, uneven paving, crowded housing, repair and street commerce. A community, not a monster district. | Tight alleys still need intentional walk/readability; darkness is not a substitute for geography. |
| **Docks, Wharfinger Street and the Cut** | Cargo has origins, handlers, tally marks and destinations. Quays, chandleries, warehouses, rope and boats feel used. | Preserve loading lanes and thresholds. Water and a painted landing must not silently imply a usable route. |
| **The Cattle Market / market approaches** | People, stalls, goods, mess underfoot and space for carts; different rhythms at opening and closing. | Distinguish a stall, Market Hall, yard and the broader district; avoid arbitrary doors. |
| **Street of Small Gods and Temple Quarter** | Worship, trade and local civic life. Small Gods touchpoints, Blind Io and Offler each need distinct identity. | The Temple of Small Gods, individual temples and Small Gods Cemetery are not the same building. |
| **Sator Square / Unseen University** | Major public gate, distinct campus core, courtyards and corridors with academic control. | Libraries, laboratories, Tower of Art and an Octangle do not share automatic public access. |
| **Dimwell, Treacle Mine Road, Dolly Sisters, Cockbill Street** | Working neighbourhoods with their own jobs, shops, routes and history. A Watch post does not make every nearby street a police precinct. | Retain the game's distinct Watch Houses and labels; street nicknames are not proof of a whole canon district. |
| **Lantern Row and the Old Crypt** | Warm local lighting, visible paving joins, a neighbourhood that works before it is a quest location. | Can be a project district/beat; don't claim that the current mapped block is a book plan. |
| **Hide Park / Park Lane** | A genuine park: paths, trees, varied views, public speech, grass and water, not just an empty city plot. PC registry includes gates, bandstand, boathouse and Speakers’ Corner. | The project pond is not Mort Lake. Verify entrances in the current PC build; a painted gap is not access. Hide Park plan (project research) · [PC landmarks][landmarks] |
| **City walls and gates / Sto Plains** | Old defensive works absorbed into a working city; hard-used gates and patched masonry, rural land beyond. | The game’s outer-wall band, gate approach geometry and wall dimensions are production decisions. A real gate name is not evidence of a walkable exit in the game. |

### Crossing register

**Name distinction:** New, Brass, Contract, Pon’s and Misbegot are named bridges in the PC street registry. Quill’s research also distinguishes Body Street and Salis Street Cut crossings from the larger River Ankh bridges. A named crossing is not proof of current collision, route or bridge animation. Quill route evidence (project research) · [PC street registry][streets]

| Crossing | Keep / distinguish |
|---|---|
| **Brass Bridge** | Early-game scene of the purse pursuit; major civic crossing on the Broad Way axis. The hippos are its memory hook. Quill records eight in the reference and Mark's explicit artistic licence for their treatment; the material, art direction and screen bearings should not be elevated into book geography. |
| **Misbegot Bridge** | The lived-in, narrow bridge associated with Treacle Mine Road and Wharfinger Street in the lore register. Houses and roofs are not proof of a through-route or usable doors. |
| **Pon’s Bridge** | A distinct Isle-of-Gods crossing in Quill’s lore research, associated with Sheer Street. Do not reuse Brass Bridge's hippos here. |
| **Contract Bridge** | Commercial crossing toward the Cheapside/Mended Drum side in the lore notes. A card joke may be an original detail, never a canon requirement on the parapet. |
| **New Bridge** | A separately named crossing, associated with Holofernes Street in the lore notes. The name does not license a modern-looking bridge. |
| **Body Street Cut crossing / Salis Street Cut swingbridge** | Distinct connections from the larger river bridges. Crossing identity and game animation are different: do not promise the swingbridge opens unless implemented. |
| **Ankh, Maudlin, Bridge of Size, Water and Wood Bridge** | Additional named research references in Quill's bridge index. Don't equate named-reference existence with PC integration, invent exact ornament, or assume Wood Bridge is proved wooden by the name. Bridge Register (project research) |

## 5. Civic institutions and places

| Institution | Book anchor / project use | Production checks |
|---|---|---|
| **The Patrician's Palace** | Government in a former royal seat, not a royal court under a present king. Quill's public reception, administrative core, private range and service spaces are a zoning brief, not a canonical floor plan. | The PC room is explicitly a Palace waiting room. Do not promote a private/court/service drawing into a second public entrance. Palace brief (project research) · [PC rooms][rooms] |
| **Guilds** | Trade, mutual protection, regulation and politics. Thieves, Assassins, Seamstresses, Alchemists and civic trades have different interests, practices and signs. | Identify the actual institution and what a scene proves. No invented central guildhall, named member, formal rank or universal uniform from a generic “guild” asset. Rat-catcher role, vendor and street-rat art are three different things. Civic register (project research) |
| **Unseen University** | Working college, with Ridcully, faculty, Library and specialist work. Use magical absurdity to complicate responsibility, not remove evidence. | Gate to Octangle to the appropriate interior; keep Great Hall, clacks, Library and High Energy Magic distinct. A research proposal does not create an actionable room. University register (project research) |
| **Opera House** | Theatre and workplace of *Maskerade*: performers, divisions of front and backstage work, deliveries and rehearsal. | Behind-stage access must be justified. Keep an opera disturbance in the game separate from the novel's mystery. [Maskerade][mask] |
| **Dwarf Bread Museum / Royal Art Museum** | Dwarf bread has its own cultural weight; the Royal Art Museum is a separate civic institution. | The current painted/room identity is not a licence to mix the collections or conflate the museum's location with every dwarf shop. [City guide][guide] · [Royal Art Museum extract][ua-extract] |
| **Temple of Blind Io / Offler / Temple of Small Gods** | Different formal cults and civic spaces; humour through human practice, not by making every worshipper interchangeable. | Separate iconography and rooms. No unsupported claim that identical architecture is canon. In-game case titles are original, not proof of book events. |
| **Small Gods Cemetery** | A civic cemetery with its own mood and memorial associations. | Treat notices, ceremony and aftermath with restraint. Memorial artwork is not campaign canon or a shop point. |
| **Ramkin House / Lady Sybil Free Hospital / Sunshine Sanctuary for Sick Dragons** | Household, public care and a specialist dragon institution are three different purposes. | Visitors, patients, patients' species and policies differ. Don't move a case lead between them merely because Lady Sybil links the names. |
| **The Tanty** | Prison and custody environment, not a second Palace entrance or Watch House. | Match its gatehouse, authority, staff access and any case-related key to the actual route. |
| **Gimlet's, the Bucket, the Mended Drum, Harga's, the Troll's Head, Biers, the Stab in the Back** | Distinct places to eat, drink, talk and overhear; not skins for one generic pub. | Match keeper height, counter placement and actual shop list. Troll's Head items are not missing building art. The cold store is not a warm office; show cold breath where justified. |
| **Harry King's Yard, Hobson's Livery Stable, Bearhugger's Distillery** | Material institutions: waste, animals and drink all have a chain of work. | Hobson's stalls face a usable aisle; barrel racks need routes between; keep process, access and character placement legible. |
| **Pork Futures Warehouse** | Discworld's commodity joke realised as a game place; the warehouse, its clerk and the case are distinct layers. | Use the PC **Morpork Street** landmark. Exterior, work space, cold store and warm office must not imply the same temperature. [PC landmarks][landmarks] · [Inquirer case data][cases] |

### Canon checks that matter most on the beat

| Subject | What the source establishes | What the game must not assume |
|---|---|---|
| **The Watch's oath and Vimes's authority** | *Night Watch* ties the oath to law, public trust and protecting the innocent. It isn't personal loyalty to the Patrician or automatic obedience to one's commanding officer. The incongruous old oath survives institutional change. [Night Watch][night] · [Novel passage references][snuff-law] | Don't rewrite the oath as service to a monarch on the throne in the game's present. A badge allows public duty, not unchecked searches or punishment. The approved game's own oath text is a production asset, not a book quotation. |
| **The two Watch addresses** | Treacle Mine Road and Pseudopolis Yard are distinct Watch House identities with different histories, not interchangeable names. [Authorised model-maker’s account][watch-houses] · [The Watch diary material][archives-two] | Keep the PC opening at its current Pseudopolis Yard Watch base. A Treacle Mine Road design can draw on earlier Watch history without making its exact book-era building condition or staffing true today. Dolly Sisters is a separate PC Watch House. |
| **The Glorious Twenty-Fifth of May** | *Night Watch* ties the date to remembrance of the uprising and the people lost. The lilac carries that memory; it isn't a generic party or civic heraldic flower. [Penguin edition notes][night-penguin] · [Night Watch][night] | No default carnival, fireworks, repeat uprising, or “Sir Terry Day” stamped on in-world grave markers. The real-world dedication and in-world remembrance are different. Ordinary lilac petals need not always be a memorial trigger. |
| **Assassins’ Guild and Thieves’ Guild** | Both are established but distinct city institutions with their own customs. The Assassins’ Guild trains people, as illustrated by Teppic in *Pyramids*. The Thieves’ Guild is organised rather than a catch-all for anyone who steals. [Pyramids][pyramids] · [Authorised diaries, Archives I][archives-one] | A burgled shop doesn't prove which guild was involved. A guild symbol on a sign is not a warrant, proof of membership, or evidence of the exact appearance of every member. If an encounter turns on an official licence, the current case must say what it permits and how to check it. |
| **Religion and the small gods** | The world supports different forms of belief. *Small Gods* specifically deals with Om and Brutha and with faith versus institutional power. [Small Gods][small-gods] | Don't make Om the same god as Blind Io or Offler, identify all city temples as Omnian, or assume a named temple's PC plan is copied from a book. A shrine, temple and Small Gods Cemetery have different functions. |
| **Folklore versus material evidence** | The Brass Bridge hippos and the city's foundation story sit in the lore register as heraldry and folklore, not engineering records. Quill traces eight hippos to the published folklore source. Mark's weathered stone interpretation is a game art choice. [The Folklore of Discworld][folklore] · Quill bridge register (project research) | Don't certify a uniform material, statue placement or exact screen bearing as canon when the textual evidence is uncertain. And don't put the same hippos on every bridge. |
| **Family and moral stakes** | Vimes's commitment to reading to Young Sam matters to *Thud!*; the reading interests and Sybil's choices matter again in *Snuff*. These are specific relationships, not generic comic cutaways. [Where’s My Cow?][cow] · [Snuff][snuff] | The book's bedtime routine is a character cue, not a scheduled restriction on every in-game briefing. |
| **Dorfl and the role of a golem** | Dorfl's journey to free will and Watch service belongs to *Feet of Clay*. It is not the same development as the change for goblins in *Snuff*. [Feet of Clay][feet] · [Novel passage references][snuff-law] | No generic “golem worker” is automatically Dorfl; a new role needs the actor’s own identity, agency and job. |
| **Living streets and exceptional animals** | Gaspode is an individual. Mr Tiddles is a particular Post Office cat, and Maurice and the educated rats belong to their own story. [Official notable cats reference][disc-cats] · [The Amazing Maurice][maurice] · Quill recurring cast (project research) | An ordinary wall cat or drain rat does not acquire a name, a voice or a story from looking similar. The Duck Man's duck stays with him; Hide Park's duck remains an independent ambient animal. |
| **Calendar, seasons and technologies** | Weather, calendars and public occasions matter, but the broad *Snuff* window is not a single dated in-world day. *Hogfather* supplies Hogswatch reference; later rail culture belongs to *Raising Steam*. [Hogfather][hogfather] · [Raising Steam][raising-steam] | Use a holiday only when the scene is dated for it; use the game's own day and time source for cues. Don't insert modern signage, police ranks, electric-looking lights, or an operating railway just to signal “late city”. |

### Case locations and supporting cast: evidence crosswalk

This table distinguishes **BOOK** (a novel passage, including a linked edition excerpt), **COMPANION** (an authored map or published reference), **PROJECT / PC** (a game decision or verified registration), **LEAD** (a secondary pointer to check, not canon sign-off), and **HOLD** (not established). The source in each row supports the specific claim, not the full design. Case IDs point to §8; exact door and room IDs remain in §11. The PC checks below read the pinned build's case and room definitions, not live placement.

| Location or person | Evidence and limit | What to do in this game |
|---|---|---|
| **Dwarf Bread Museum, Whirligig Alley** | **COMPANION:** Pratchett and Briggs's original city map names the museum in Whirligig Alley. **BOOK:** Carrot and Angua see a runic sign, a ticket desk, dusty display cases and many forms of weaponised baking. [Author’s map listing][streets-authored] · [Feet of Clay passage][feet-extract] | Those are reliable art anchors; the PC floor, aisle sizes and the exact runes are not supplied by the passage. This is a museum, not the working bakery on Treacle Mine Road. |
| **Mr Hopkinson / current museum keeper** | **BOOK:** Hopkinson was human and a scholar of offensive baking; he dies in *Feet of Clay*. The Battle Bread of B’hrian Bloodaxe was there on a short loan in that story. [Feet of Clay passage][feet-extract] · [Publisher's synopsis][feet-apple] | **PC:** `CW-IN-06` and `lm-museum-keeper` name only “The keeper.” Do not reuse Hopkinson or make the loan permanent. Do not label the case's battle scone as the Bloodaxe loaf. [Rooms][rooms] · [Cases][cases] |
| **Royal Art Museum / Rudolph Scattering** | **BOOK:** *Unseen Academicals* opens here. Scattering is a nervous new night guard; the basement has storeroom shelves, drawers, old pottery and statuary. The author distinguishes him from the curator. [Unseen Academicals passage][ua-extract] | **PC:** `lm-museum-guard` is “The attendant”; `CW-IN-08/wall` speaks as “The curator.” Do not rename either Scattering. Use the room's gallery/frame for the forgery case; the novel's basement does not prove an accessible cellar or a specific Broad Way entrance. |
| **The Bucket / Mr Cheese** | **BOOK:** *The Truth* puts the tavern in Gleam Street and names its thin, dry proprietor Mr Cheese. The Watch treats it as its unofficial pub; Cheese rents out old sheds and cellars at the back. [The Truth, edition sample][truth-edition] | **PC:** `lm-mr-cheese` and `CW-IN-04/cheese` explicitly agree. A restrained, narrow-silhouetted publican behind the bar fits the passage. The cask inspection, exact counter position and floor plan belong to the game. |
| **Gleam Street printing / Gunilla Goodmountain** | **BOOK:** *The Truth* puts Goodmountain and the new printing operation in a Gleam Street cellar. **OFFICIAL CONTEXT:** movable-type news changes the city's access to information; the novel distinguishes a newspaper's power from the truth of any one story. [The Truth, edition sample][truth-edition] · [Estate essay on city technology][modern-city] | The printer is not interchangeable with the editor or iconographer. **PC:** “The editor” and “The newsman” are displayed roles, not automatic William/Sacharissa/Otto actor aliases. Apply the game's separate room/asset bindings before drawing any portrait. |
| **Mended Drum** | **AUTHORISED REFERENCE:** the Discworld Emporium uses this late-era tavern name. [Emporium tavern reference][drum-official] | Use the registered late-era **Mended Drum** name for `CW-NC-08`. Keep this pub separate from the Bucket and its keeper. A uniform room footprint or imported official sign design is not needed. |
| **Pork Futures Warehouse** | **BOOK:** finance becomes physical: pork bought before it exists has somewhere to be, and the storage is supernaturally cold. The warehouse also appears in *Men at Arms*, where the cold nearly kills Detritus. The explanation of the futures comes from *Thief of Time*. [Men at Arms][men] · [Thief of Time passage cited in research][pork-passage] · [Warehouse reference lead][pork-lead] | **PC:** Morpork Street, glass office, numbered rails, limited breath effect, clerk and accounting fraud are a specific game treatment. Let breath and frost mark the cold store; ordinary dry paperwork belongs in the office. Neither the address nor the exact ironwork follows from the cited passage. |
| **Gimlet Gimlet** | **PC + LEAD:** the room explicitly names Gimlet. Quill identifies the dwarf deli proprietor; the Cable Street entry and later, separate Yo Rat! concern are corroborating research leads, not proof every menu or branch was the same. Quill cast (project research) · [Deli source lead][gimlet-lead] | The Cable Street registration is the game address. Keep the dwarf-scaled actor on the floor behind the counter, not on a shelf. Do not call him Gimlet Gimletsson or turn a generic food shop into Yo Rat! by changing its sign. Retain a separate address/menu entry for each premises if ever needed. |
| **Hobson’s Livery Stable / stable lad** | **LEAD:** a named hiring and stabling business; *The New Discworld Companion* is the next point of verification for multiple levels and the business's proprietor. [Livery source lead][hobson-lead] | **PC:** `lm-stable-hand` and `CW-IN-02/stable` use the unnamed stable lad, not Hobson himself. Keep useful stalls on both sides of the through-aisle as the artwork brief requires. No extra floor or horse mechanic is established by the current room. |
| **Harga and the House of Ribs** | **LEAD:** *Moving Pictures* supplies an eatery reference; the companion trail names Sham Harga. [Moving Pictures][moving] · [Harga source lead][harga-lead] | **PC:** `lm-harga` and `CW-IN-01/harga` both use “Harga.” The docks address, present menu and missing delivery are PC details. Keep this an eating house with a real food-service counter, not the Bucket or a second deli. Do not add Death as a cook just because an earlier story used that joke. |
| **Sunshine Sanctuary / dragon keeper** | **AUTHORISED ADAPTATION:** the licensed tabletop quickstart independently names Lady Sybil’s Sunshine Sanctuary. It is not authority for this game's plot, map or keeper. [Licensed quickstart][sanctuary-tabletop] · [Estate announcement][tabletop-estate] | **PC:** Morphic Street sanctuary, Scoone Avenue house, and Goose Gate hospital are three separate addresses. `lm-dragon-keeper` is an unnamed employee, not Sybil. In `CW-IN-07`, the pen and its latch are at the Sanctuary; the coal cellar is at Ramkin House. |
| **Willikins / Ramkin House** | **BOOK:** *Snuff* establishes the household relationship and shows Willikins accompanying and assisting Vimes. [Snuff preview][snuff-preview] | **PC:** `lm-ramkin-butler` is explicitly named **Willikins** in the room and `CW-IN-09/butler` uses him by name. A generic butler elsewhere is not the same actor. Do not substitute country-house art for the Scoone Avenue house. Keep him capable and observant, not a generic timid servant. |
| **Opera House** | **BOOK:** *Maskerade* establishes a large, rambling Ankh-Morpork theatre and a backstage culture as well as public performances. [Maskerade passage][mask-extract] | A painted public entrance does not grant backstage access. The PC `opera` case-place is outside in the gutter; do not move that evidence under the stage or import a named figure from the novel just because the location matches. |
| **University Great Hall / bledlow** | **COMPANION:** the University diary is an authored reference for university life. The *Unseen Academicals* setting gives further evidence of a working university rather than a generic wizard palace. [University diary][archives-one] · [Unseen Academicals][academicals] | **PC:** room and `CW-IN-05` identify an unnamed bledlow, a university attendant, not Ridcully, the Librarian or a named guard. The hat peg, laundry token and joke-shop item follow the case brief; don't add an official regalia crest because a hat is pointed. |
| **Fools’ Guild / Guild records** | **COMPANION:** Pratchett and Briggs's distinct Fools’ Guild diary is reprinted in *Archives II*. The University, Assassins, Thieves and Post Office material is in volume I. [Bibliography of diaries][diaries] · [Archives II][archives-two] · [Archives I][archives-one] | Keep the guild purpose visible in each room; no transfer of heraldry, security rights or apprentices between institutions. The PC “Hall of Faces” and its exact layout are not confirmed by the diary's publication listing. The Guild Archives room does not prove each guild keeps its records there. |
| **Reg Shoe / a general undead actor** | **BOOK REFERENCE:** Reg has a distinct pre-Watch identity as a Dead Rights activist in *Reaper Man*. [Estate book synopsis][reaper] | A generic zombie can be a resident, worker or witness without being Reg. Do not use undead appearance as evidence against them. A joke about activism should not turn the activist into a catch-all suspect. |
| **Dibbler / a general street hawker** | **OFFICIAL CHARACTER REFERENCE:** Dibbler's defining function is an itinerant pedlar with an eye for the next scheme. [Estate character entry][dibbler-official] | Give him the distinctive pitch and whatever stock the particular scene calls for. Do not turn every loudly selling NPC into Dibbler or every sale into the same sausage gag. The Inquirer hawker remains a separate, original character. |
| **Tanty and its warder** | **PC:** The Tanty is a prison on the Lag Lane registration; the scene and room use a named role only, “The warder.” [PC landmarks][landmarks] · [Rooms][rooms] · [Cases][cases] | **HOLD:** exact gates, official insignia and a late-era warder roster in the books. A game brass button design, key ring and wardrobe do not establish those details. Not a Watch station; use the case's authority and avoid suggesting the doors open merely with the player’s badge. |
| **Bearhugger’s Distillery** | **PC:** chalked outgoing casks, weight records, drink brand in `CW-IN-04`, and an unnamed cellarman in the room. **HOLD:** an exact novel-supported plot, trademark/stamp design and rack count. [Rooms][rooms] · [Cases][cases] | Keep enough passage between racks to inspect casks. The little bear is the game's specific comparison mark against a thumbprint, not a recovered official logo. Do not rename the cellarman Bearhugger. |
| **Boffo’s, Crumley’s and the Short Street toy shop** | **PC:** three distinct shop labels and door IDs. `CW-IN-05/boffo` is at the novelty shop; no named keeper testifies in that scene. [PC landmarks][landmarks] · [PC cases][cases] | The toy shop, department-store frontage and novelty stock must not silently swap. Keep the squirting hat and order evidence game-original; hold exact book addresses and manufacturers until a specific text or published gazetteer entry is checked. |
| **Mrs Cake, Biers, Teemer & Spools and smaller premises** | **PC:** Mrs Cake is a named room actor. Biers and Teemer & Spools are separate registered premises; Quill’s cast is a lead for Mrs Cake's portrayal. [PC rooms][rooms] · [PC landmarks][landmarks] · Quill roster (project research) | Keep the medium’s working lodgings separate from the generic fortune-teller interior. **HOLD:** the complete published addresses, owner rosters and signage for lesser shops. If using Biers, check the specific barman’s spelling/identity rather than using a Watch Igor portrait by default. |
| **Hide Park's gates, bandstand, pond and boathouse** | **PC / PROJECT:** these are registered or painted park landmarks and uses; some aren't room destinations. Quill's park material is useful for context, not proof of exact dimensions. Hide Park plan (project research) · [PC landmarks][landmarks] | Preserve Hide Park spelling, water and a credible public route. Do not present the park pond as Mort Lake or a generic duck as the Duck Man’s duck. Hold claims about the book’s exact park fixtures and the position of individual entrances. |

### Case and prop continuity corrections

The incidents below are original game stories even where they use book places or people. These corrections specify what the current case actually establishes; they don't change dialogue, art, spawn bindings or reveal triggers. [PC case source: all nine `CW-IN` records][cases] · [Room NPCs and roles][rooms]

| Case | Match the proof, not just the headline |
|---|---|
| **CW-IN-01 · Pork That Isn’t There** | `ledger` compares the paper count with the number of hooks on rail two; `clerk` at the counting-house supplies the same sale entered twice; `harga` supplies the buyer's loss. Keep the two ink entries and hook count distinct. Do not paint a missing hook, a theft in progress or a culprit the player hasn't established. |
| **CW-IN-02 · Watchman Bites Woman** | The Inquirer hears hearsay. The hospital examines an injury; the stable lad’s log attaches it to a hired horse. These are distinct kinds of evidence. A keeper can show a ledger without being its owner; do not turn the headline into a portrait of Nobby. Lady Sybil is not the doctor. |
| **CW-IN-03 · The Spare Key** | The warder’s worn empty hook, the locksmith's declined commission and the pawnbroker's actual iron key and pledge tag are three clues. A pawn ticket belongs here. Do not show a missing prisoner or turn a declined commission into a successful duplicate. |
| **CW-IN-04 · Short Measure** | The Bucket cask presents red wax and a thumbprint where a bear mark is expected. The distillery's dispatch information is in chalk and the dray book. The coaching inn’s jug is the third link. The publican is a complainant, not a confession portrait. |
| **CW-IN-05 · A Hat Goes Missing** | The case has a real hat, a milliner's order with a UU laundry token, and evidence of a shop-bought trick hat. A joke hat is not University uniform. Keep shop card/order paperwork separate from anything the bledlow actually saw. |
| **CW-IN-06 · The Holy Scone** | The Temple still has its rounded, slightly crumbly object on its cushion. The crucial item at the relic shop bears a museum number; there are also two pumice imitations. This is not the dwarfs’ **Scone of Stone** from *The Fifth Elephant*, nor the temporary Bloodaxe exhibit in *Feet of Clay*. [The Fifth Elephant][fifth] · [Feet of Clay passage][feet-extract] |
| **CW-IN-07 · The Smoking Basket** | The pen shows a lifted latch and carbon residue. In the Ramkin cellar the lantern reveals scorch on a scuttle; nothing in that description says that a dragon's tail is visible there at that moment. The final report can establish the hatchling was recovered. Do not have early evidence art give that reveal away. |
| **CW-IN-08 · The Painting That Dried Twice** | Gallery evidence: wet corner/thumb smear and new tacks in an old frame. Later comparison: a recorded size mismatch, corroborated by trade evidence. Do not put the hidden original on display beside the copy before the investigation or identify the unnamed cleaner as the guard from the book. |
| **CW-IN-09 · The Family Silver** | Willikins records eleven missing spoons and the timing. The Filigree Street goldsmith refused a crested spoon with one end partly melted; the rag-and-bone man explains the ash trail. **No pawn ticket is described here.** If art includes a ticket, it follows a different clue or an older brief, not this case source. Do not amend the story or integration without a separate decision. |

**Other first-pass boundaries.** The four `CW-NC` records in this file are the project's authored city cases, like the fourteen `CW-SC` records and `CW-MY-01`; none is a lost Pratchett short story. This includes the game’s individual fines, receipts, night-soil workers, licence notices, ledger marks and witnesses. Use the current registry's exact place names for navigation. **Crust Hall**, the **Netmender’s Shack**, the **Lantern & Quill**, the **Old Crypt** case route, individual pawnbrokers and tradespeople should stay labelled **PC** wherever the only evidence is game data or a Drive production note. Passing through a known street or a named guild doesn't make every doorstep on that route sourced.

**Remaining checks, in order of value.** First, compare the disputed or blank addresses of case-relevant lesser premises with entries or map keys in *The Compleat Ankh-Morpork*: Bearhugger’s, Hobson’s, the Tanty, Boffo’s and Biers. Next, check the novel passage before assigning a keeper's proper name, a title/rank, or a particular costume. Only ask for canonical room measurements if a source purports to provide them; otherwise preserve the accepted gameplay footprint as an original design. [Published city guide][guide]

### Passage notes from the forums and fan indexes

These are evidence notes for the art and writing team, not dialogue to lift into the game. A fan transcription supplies a passage locator, not the authority of a checked edition. “Publisher extract” below means the wording was checked there. An official design or stamp is labelled separately from the books.

| Topic | Passage or source trail | What it supports, and what it doesn't |
|---|---|---|
| **The Tanty** | **BOOK, publisher extract:** *Making Money*, Penguin sample, PDF p. 19. Moist thinks of Owlswick Jenkins in “one of the condemned cells down in the Tanty”. [Penguin sample][tanty-extract] | Confirms a city prison with a condemned section and distinguishes the inmate from any warder. It doesn't place the gate. The fan index traces **Rim Bank** to *The New Discworld Companion* and reads **Lag Lane** from the 1994 companion endpaper by the Opera House. Useful cartographic lead, not a second independent confirmation. Keep the PC Lag Lane address and look up the actual endpaper before assigning official coordinates. [Map and edition lead][tanty-fan] |
| **Biers and Igor** | **BOOK PASSAGE LEAD:** the L-Space quote file transcribes *Hogfather*: “Biers was where the undead drank.” The next sentence names Igor the barman. Readers also point to Angua taking Cheery there in *Feet of Clay*. [Hogfather quotation index][biers-quotes] · [Reader’s Feet of Clay scene lead][biers-thread] | Treat it as a regulars’ pub with undead patrons, not a dungeon inhabited exclusively by monsters. The overlap in names with Watch Igor isn't an actor binding. Pratchat identifies the barman as a human named Igor, rather than an Überwald Igor; retain that as a **lead** until the scene or companion text is checked. Don't give the optional PC barman a stitched face on name alone. [Pratchat note][biers-igor] |
| **Cockbill Street is poor, not uniformly dirty** | **BOOK PASSAGE LEAD:** the r/discworld discussion transcribes Vimes returning to Cockbill Street in *Feet of Clay*. He contrasts the street's severe cleanliness and residents' determination to buy soap with how little they have. The fan gazetteer puts the street in/at the edge of the Shades, whereas the quoted narration places the approach beyond the Shades. [Reader’s passage transcription][cockbill-thread] · [Gazetteer lead][cockbill-wiki] | Use worn materials kept clean: a scrubbed bare table, mended steps and patched clothes, not piles of garbage everywhere. No need to reconcile those neighbourhood boundaries for art. The scene and fan map do not show which house was Vimes's, so don't put a Vimes family sign on the registered PC house. |
| **Vimes's boots and the cobbles** | **BOOK, Estate-hosted extract:** *Men at Arms* describes worn boots so thin Vimes knows where he is “by the feel of the cobbles”. The passage gives the economic reason he keeps buying boots that wear out. [Estate extract][vimes-boots] | Wear distinguishes class and mileage; Vimes's city knowledge comes from actual patrols. Keep different surfaces readable underfoot. His pay and the book-era price of a good pair are not player economy values or a current uniform spec. |
| **Teemer and Spools** | **AUTHORISED REFERENCE:** the Emporium credits the pair with printing the Post Office halfpenny and the Lady Sybil Free Hospital sixpence. L-Space also points to *Making Money* for paper currency, but the Penguin preview checked here doesn't reach that detail. [Post Office halfpenny][teemer-halfpenny] · [Hospital sixpence][sybil-stamp] · [Printer lead][teemer-wiki] | Distinguish a jobbing or specialist printer doing institutional work from the Times newsroom. Cases, gummed sheets, proofing and stacks of dry impressions fit; do not assign a particular press model, street address, current proprietor portrait or security method from the stamps. The game print shop isn't proof of a mint or a note-printing route. |
| **Lady Sybil Free Hospital** | **AUTHORISED REFERENCE:** the same hospital sixpence depicts it as a distinct institution associated with Sybil and Vimes's philanthropy. [Hospital sixpence][sybil-stamp] | Confirms the institution independently of `CW-IN-02`. Its Goose Gate address and treatment-room layout remain PC data. The stamp design is a reference, not a sheet to trace or proof that this room is a dragon ward. |
| **Blind Io’s temple and the scone** | **AUTHORISED REFERENCE:** the Emporium’s Blind Io fivepence describes Io as chief of the gods. [Blind Io fivepence][io-stamp] | Keeps his cult distinct from Offler and Om. This doesn't establish the architecture, priest’s outfit, temple emblem or the case's stone-cushion ritual. Use the exact case clue for the crumbly object, not the stamp or a famous dwarf relic. |
| **Boffo and Tenth Egg Street** | **BOOK LOCATOR + LEAD:** the licensed *Wintersmith* preview indexes chapter 3, “The Secret of Boffo”. A forum quotes *Making Money*, chapter 5, naming “the Boffo Novelty and Joke Shop, in Tenth Egg Street” and identifying J. Proust as proprietor. L-Space points to *Wintersmith* for Miss Treason’s theatrics and *I Shall Wear Midnight* for the Proust family. It lists No. 4 Tenth Egg Street. [Licensed chapter index][wintersmith-preview] · [Making Money passage locator][boffo-forum] · [Shop and book trail][boffo-fan] | Novelty goods help people put on a show: practical false props, not generally enchanted shop stock. The PC street matches the chapter transcription; the house number and Proust family assignment remain leads, not a new case binding. The squirting hat remains original to this game. |
| **Bearhugger's whisky** | **BOOK PASSAGE LEAD:** the L-Space brand entry identifies Jimkin Bearhugger and points to the distillery scene in *Guards! Guards!*. It distinguishes city production from spirits bottled from elsewhere. [Brand and book trail][bearhugger-wiki] | Treat whisky as a business with stock, loading and records, not a row of decorative casks. For `CW-IN-04`, the bear impression and the thumbprint are game evidence. Nothing in the source trail proves the building's exact address, number of vats or a canonical graphic for the bear seal. |
| **Vetinari's appearance across books** | **ATTRIBUTED AUTHOR COMMENT:** the *Annotated Pratchett File* preserves Sir Terry’s reply in the old `alt.fan.pratchett` discussion about early Patrician inconsistencies. He thought it was the same Patrician and describes him as becoming thinner and more austere. The archive is an attributed comment, not a novel excerpt or a complete chronology. [Archived author discussion][patrician-usenet] | Use the established late-era Vetinari for a *Snuff*-period portrait. Don't invent a second ruler or reintroduce the early styling into the modern Palace to reconcile inconsistent descriptions. Snapcase and other earlier Patricians stay distinct. |
| **Watch badge material** | **AUTHORISED REFERENCE:** the Discworld Emporium’s Special Constable replica uses an antique copper finish on pewter and quotes the exchange about the name “coppers”. [Emporium Special Constable badge][watch-badge-ref] | Copper-coloured wear is a plausible art cue. The replica's shape, dimensions and base metal aren't universal Watch insignia or art the game should copy. Where badges matter as evidence, the scene’s own badge and chain of custody take priority. |

**What to look up next:** check the actual Tanty endpaper or gazetteer entry, the *Hogfather* Biers scene for the exact barman description, and the *I Shall Wear Midnight* visit to Boffo for the shop's premises and proprietors. The book names above are useful search targets, not a claim that the full editions were available. Preserve unsourced addresses and exact room plans as PC choices.

## 6. Communities and everyday life

### People first

| Community | Grounded portrayal | Avoid |
|---|---|---|
| **Dwarfs** | Solid silhouettes, recognisable individual faces, crafts, civic jobs and family loyalties. Traditional axes, metalwork, mining, runic marks and the lore of Tak can all matter; city dwarfs do not have one occupation or one attitude. Beards and dress carry cultural meaning, not rigid physical requirements. | A single racial costume; everyone permanently carrying an axe regardless of the scene; Cheery reduced to a visual joke. A beard or weapon is not proof of a rank, sect or occupation. |
| **Trolls** | Mineral bodies with convincing mass, different faces/clothes, distinct size and gait; Detritus is a separate named officer. Cold and heat can influence some scenes, but do not invent system rules from lore shorthand. | Treating trolls as animated rubble, uniformly stupid, or always hostile. Don't paint equipment at human scale and just enlarge it. |
| **Goblins** | A people with intelligence, skills, customs and language; make individuals with work, opinions and aims. By the end of *Snuff*, legal recognition is changing; do not make prejudice disappear overnight or backdate the reform. See the era table in §1. | A mandatory enemy species, or a universal legal assumption. One game-original goblin porter does not occupy a canonical named job. |
| **Golems** | People with distinctive bodies and a social history of labour and control. Where a golem appears, know who it works for, whether it works by choice and what it says or communicates. | Generic robots, interchangeable tools or a whole racial trait that solves a case automatically. |
| **Werewolves, vampires, undead and Igors** | Individual motives and vocations. Use specific rules only when sourced for the character or approved as game rules. | Alignment by species or sweeping “all creatures do X” claims from an isolated gag. |
| **Humans and adopted identities** | Work, class, neighbourhood, family and choices matter; appearance needn't map to rank or virtue. Carrot's upbringing matters even though he is human. | A “default” human look for every district and trade. |

Dwarf evidence and original visual brief (project research) · Quill civic life research (project research) · [Feet of Clay][feet] · [Thud!][thud] · [Snuff][snuff]

### What makes a street inhabited

- **Labour leaves traces.** Things get laid out, used, repaired and put away. The same corner looks different at opening, after a cart delivery and after closing. Dirty work is part of the city, not always a joke at workers' expense.
- **Small receipts tell stories.** A familiar cobbler understands a repaired sole; a dock worker knows who took a turn; a shop ceiling or threshold tells you what the room was built to do. Give witnesses partial knowledge tied to work, time and place.
- **Ordinary citizens have a day.** Lamps, errands, laundry, callers, newspaper pitches, market clean-up, church traffic and the shift home each belong in particular places and times. Avoid populating every street with the same actors or identical clutter.
- **Animals are not interchangeable.** PC scripts have street cats, pigeons and moths; their existence doesn't assign every decorative strip a spawn. Park ducks, quay gulls, drain rats, a doorstep sweeper and the wall cat are relevant art or placement leads, not new rules proved by this file. A fantasy city with street cats doesn't mean Gaspode is an animal decoration. [PC street life][street-life-pc] · [Street-life art PR][street-pr]
- **Routines reveal class and power.** Who can afford a second pair of boots, who gets a receipt, who has time to queue, and who speaks safely to the Watch can tell more than a villain's speech. Quill civic register (project research)
- **Direction words:** *Hubwards* and *rimwards* refer to the Disc's centre and edge; *turnwise* and *widdershins* are rotational directions. Do not translate them to guessed fixed screen axes. Prefer the named street and a verified approach on the game's map. *Quay* is pronounced “key”. [Discworld map][mapp] · [PC street registry][streets]

### Civic habits that show up on the street

- **Football is local allegiance before it is respectable sport.** In the publisher extract of *Unseen Academicals*, characters speak of risky old street football and a Watch tendency to overlook it in back streets. Juliet keeps her colours handy because matching a neighbourhood matters. This is period dialogue, not a standing policing rule for the whole game. For art, a worn scarf tied at the wrist says more than a modern football kit. Keep Dimwell and Dolly Sisters distinct; verify a team's palette before naming it on a scarf or sign. [Penguin book extract][football-extract] · [Publisher’s story notes][football-smythe]
- **Hogswatch cheer and May remembrance are not the same event.** The *Hogfather* extract gives a child's seasonal letter centred on ordinary comforts and small gifts. The licensed *Night Watch* notes tie lilac and the hard-boiled egg to the Glorious Twenty-Fifth. A bit of coloured paper in a window, a letter or a sprig are possible original cues for their respective seasons. Do not make the egg a Watch ration, the lilac an all-year uniform item, or a midwinter visit a confirmed NPC routine. [Hogfather extract][hog-extract] · [Glorious 25th edition][nw-25] · [Hard-boiled egg reference][nw-egg]
- **Hide Park has a literary/art reference for water and public life.** L-Space points to the park illustration in *The World of Poo*, p. 26 in the edition it cites, and to a small lake and public speakers. That is a verification route, not proof of the game's lake outline, every painted gate, or a licensed obligation to add a concert. Keep the paths available for more than scenery. [Official book entry][poo] · [Illustration/page lead][hide-fan]
- **A stamped receipt and a licence are not interchangeable.** The Thieves' Guild's own diary is an authored source; the fan entry distinguishes membership, the fiction of a regulated taking, paid premiums and proof of prior payment. In the game, a receipt can corroborate what happened but can't authenticate itself, validate every use of force or create a universal exemption from arrest. An original form should leave evidence the player can check, and the scenario must say what it proves. [Guild diary collection][archives-one] · [Receipt and licence source trail][thieves-diary-lead]
- **City, Watch, guild and stamp emblems are separate.** Published stamp artwork uses Ankh-Morpork's hippos in the city's coat of arms. It does not make the coat of arms a Watch rank mark or settle the material and silhouette of the individual Brass Bridge statues. Keep original project lettering and assets; do not trace the stamp or assume every city official wears its design. [Authorised coat-of-arms stamp][city-stamp] · [Watch badge reference][watch-badge-ref]
- **Year names are a voice cue, not a chronology fix.** *The Discworld Almanak* explicitly uses *The Year of the Prawn*. Real-world stamp releases similarly use annual in-world labels. Neither dates this particular *Snuff*-era patrol. Preserve the chosen game date/display, and use relative novel-era notes where testimony depends on whether a reform or historical event has happened. [Almanak bibliography][diaries] · [Example official issue date label][teemer-halfpenny]

## 7. The papers, post and clacks

| System | What belongs in the era | Do not infer |
|---|---|---|
| **The Ankh-Morpork Times** | A working newspaper with print, reporting, editors, iconography, sales and deadlines. A useful source of leads, but not a deposition. Use the actual in-game issue/section when a reader follows up. The game's Wintler vegetable material is a section with original captions, not twelve recovered book illustrations. [The Truth][truth] · [PC editorial data][editorial] | Every printed claim true; every staff member live in the office; an invented slogan put into canon. |
| **The Ankh-Morpork Inquirer** | A rival paper. In the game, lurid headlines start enquiries; the recruit can find a less glamorous explanation. The two papers should be immediately distinguishable. [PC case definitions][cases] · [PC editorial data][editorial] | The same hawker selling both; a report treated as a verdict; an Inquirer issue becoming a Watch order without the game's trigger. |
| **Post Office** | Restored working public institution with counters and sorting/dispatch. Moist's reform belongs to the era, but current appointments beneath him and precise workrooms need verification. [Going Postal][postal] · Quill Post/Bank brief (project research) | Perpetual dereliction, compulsory route through private sorting, or an invented current job for a named clerk. |
| **Royal Bank / Royal Mint** | Separate institutions, with the Mint next door in *Making Money*. Banking, minting and governing are different jobs. Show public/staff/security transitions, coins and derived game economics clearly. [Making Money][money] · Quill Post/Bank brief (project research) | Making the Bank, Mint and Palace one building; making an unusual cellar part of a routine public tour; extrapolating real-player currency rules from book finance. |
| **Clacks** | Working semaphore network, shutter signals and operators, with the Grand Trunk as a business rather than a synonym for every tower or guild. It coexists with postal work. The tower is a structure with a base, approach and vertical working space. [Going Postal][postal] · Quill clacks brief (project research) | Wireless messaging, automatic proof of who sent something, an unverified clacks guildhall, a memorial signal given a new quest function. |
| **Memorial** | The game's Sir Terry Pratchett tribute and any clacks memorial presentation are project commemoration. | Treating the real author as a normal street NPC or requiring the tribute to advance a case. |

## 8. Cases and original story

**PC opening case:** **Thief on Brass Bridge**. Badge and briefing at Pseudopolis Yard → Colon sends you and Nobby to investigate a robbed carter → pursuit and the subsequent encounter/report use the actual scripts. Keep the object, affected person, geography and companion consistent; no setting-book claim is made for this sequence. [PC introduction][main] · [PC opening and encounter logic][city]

**PC case register:** 28 records in the tagged city-case file. Being in that file is stronger than a story pitch but weaker than a tested end-to-end path. Newspaper selection, other prerequisites, remaining art, or destination binding determine what a player can reach. Read the exact current case record for clue gates and endings. [Cases][cases] · [Case extras][case-extras]

| ID | Case | Setting and fair clue principle |
|---|---|---|
| CW-NC-08 | A Receipt for a Raincoat | Market / Mended Drum. A real receipt can describe the wrong coat; identify the physical coat first. |
| CW-NC-12 | The Fine on the Nail | Shades / Market. Check whether fines are legitimate and who actually paid; a notice on display isn't authority. |
| CW-NC-05 | The Bread at the Wrong Door | Docks / Crust Hall / Netmender’s Shack. A bakery wrapper alone doesn't prove the bakers diverted bread. |
| CW-NC-43 | The Sack With Two Tags | Quay / Post Office / bonded warehouse / Netmender’s Shack. Trace the two tags without assuming who switched them or opening the sack. |
| CW-SC-01 | The Missing Bell | Temple of Small Gods. Trace the actual object and movement before reporting why it vanished. |
| CW-SC-02 | A Pie of Questionable Origin | Market Hall. Find what's taking the pies, not the most obvious person to accuse. |
| CW-SC-03 | The Forged Permit | Guild Archives. Test an unusual seal against records, rather than assuming it proves forgery. |
| CW-SC-04 | Lights on the River | Quay. Determine what the lights are and whether they put boats at risk. |
| CW-SC-05 | The Unpaid Watchman | Shades. Separate the worker's account from evidence that can stand without the employer's reply. |
| CW-SC-06 | The Clock That Struck Thirteen | Old Crypt corner. Check the clock and the circumstances before calling it deliberate sabotage. |
| CW-SC-07 | The Bookseller’s Secret | Lantern & Quill. Identify who leaves the notes and what they intend. |
| CW-SC-08 | The Lost Watch Badge | Watch Square. Possession alone doesn't identify the badge's owner or make its holder an officer. |
| CW-SC-09 | The Disappearing Door | Crooked Alley, the Shades. Find out what the door really is and clear the public way. |
| CW-SC-10 | A Very Expensive Fish | Quay. Trace the fish; the existence of a debt isn't a title to it. |
| CW-SC-11 | The Night-Soil Dispute | Market Hall. Reconstruct a missed collection from work records before naming someone. |
| CW-SC-12 | The Phantom Watchman | Watch Outpost. Check the identity before someone mistakes him for an officer and acts on it. |
| CW-SC-13 | An Unfortunate Portrait | Lawyers’ Guild. Altering the portrait and a complaint about pay are separate facts. |
| CW-SC-14 | The Lantern Tax | Lantern Row. Establish who levied each charge and who could authorise it. |
| CW-MY-01 | The Thirteenth Chime | Across the city. Longer enquiry: physical evidence and both accounts matter. Not the same case as CW-SC-06. |
| CW-IN-01 | Pork That Isn’t There | Pork Futures Warehouse. Determine whether a shortage is physical or only in the books. |
| CW-IN-02 | Watchman Bites Woman | Gleam Street / hospital. Identify what actually bit the woman; get the story corrected. |
| CW-IN-03 | The Spare Key | The Tanty. Locate the missing key and determine whether it was used. |
| CW-IN-04 | Short Measure | Bearhugger’s Distillery / the Bucket. Find where the whisky changed between dispatch and sale. |
| CW-IN-05 | A Hat Goes Missing | Unseen University. Follow the route out of the Great Hall; do not take a wizard's status as proof. |
| CW-IN-06 | The Holy Scone | Temple of Blind Io. Identify and return the actual object without turning the dispute into a prescribed holy war. Not the Scone of Stone simply because the words sound similar. |
| CW-IN-07 | The Smoking Basket | Sunshine Sanctuary. Find the missing hatchling and trace who moved it; don't depict unseen proof in early art. |
| CW-IN-08 | The Painting That Dried Twice | Royal Art Museum. Explain the wet finish and find the original. A picture should support the scene actually revealing its clue. |
| CW-IN-09 | The Family Silver | Ramkin House leads to the goldsmith. Keep estate, workshop and clue distinct; Filigree Street is the goldsmith's current registry address. Do not let an evidence image imply a pawnshop if the lead is to the goldsmith. |

**PC side quests (15 Dec 2026, `tools/godot-side-quests.py`, plan `docs/LIVED-IN-PLAN.md`):** sixteen short quests, four per rank, started by somebody on the street and reported back to them (Colon never hands them out). Book characters appear in their own jobs only.

| ID | Quest | Setting and book cue |
|---|---|---|
| CW-SQ-01 | The Dear Boots | Short Street cobbler, Cockbill Street. Vimes's Boots theory (*Men at Arms*). |
| CW-SQ-02 | Robbed Twice | Thieves' Guild registry, Mr Boggis. A Guild receipt protects the holder for the year. |
| CW-SQ-03 | Gaspode's Price | Market, Crooked Alley House. Gaspode trades what he knows for food; only the player hears him talk. |
| CW-SQ-04 | Before You Ask | Mrs Cake's, the Bucket. Mrs Cake answers questions before they are asked (*Reaper Man*). |
| CW-SQ-05 | The Excitable Dragon | Sunshine Sanctuary, Morphic Street. Swamp dragon diet and explosions (*Guards! Guards!*). Not the hatchling of CW-IN-07. |
| CW-SQ-06 | A Heavy Loaf | The Tanty, Corner Bakery. A file baked in a loaf; the prisoner is in for debt. |
| CW-SQ-07 | Paid For | Hobson's Livery Stable, the quay. A golem who bought himself (*Feet of Clay*); he writes on his slate. |
| CW-SQ-08 | The Missing Exhibit | Dwarf Bread Museum, Mended Drum. A battle crumpet used as a weapon. |
| CW-SQ-09 | An Old Grudge | Troll's Head, Treacle Mine Road ironmonger. Koom Valley grudges stirred by a human bookmaker (*Thud!*). |
| CW-SQ-10 | Overdue | Unseen University, Lantern & Quill. The Librarian and the M-word. |
| CW-SQ-11 | No Such Contract | Assassins' Guild, Lord Downey. The Guild keeps every contract and never sends notes; the note's paper is "better than the job deserves". |
| CW-SQ-12 | Black Ribbon | Biers (Igor), Pseudopolis Yard coffee house. A League of Temperance vampire kept on the wagon by coffee. |
| CW-SQ-13 | Ralph's Nose | Polestaff Lane pet shop, J. Ledgsay. After *The Detour Toll*: unused toll tickets under Ralph's blanket. |
| CW-SQ-14 | The Wrong Pitch | Beggars' Guild, Queen Molly, Foul Ole Ron and Gaspode. Pitches kept by street. |
| CW-SQ-15 | Lilac | Temple of Small Gods graves, Salis Street florist. The lilac on the old graves (*Night Watch*), kept quiet and respectful. |
| CW-SQ-16 | In the Overhead | Clacks Tower. "GNU John Dearheart" in the overhead (*Going Postal*). |

**NPCs and evidence:** Treat a generic keeper or actor tag as a role until dialogue and cast IDs prove a named person. Each clue should have a source, reveal scene and reason to matter. The same visual (a key, a ticket, a spoon, a badge) can belong to different cases; bind it to the actual case and scene. Locked or staged illustrations must not become earlier leads. Newspaper case names, suspect names, portrait paths, and item tags are independently fallible; test each separately.

**Named officers' ranks, BOOK:** Commander Vimes, Captain Carrot, Captain Angua, Sergeant Colon, Sergeant Detritus, Sergeant Littlebottom, Corporal Nobbs, as of *Snuff*. The PC partner list uses these.

**Partner and rank rules, PC not BOOK:** Recruit at 0 merit, Lance-Constable at 8, Constable at 22, Corporal at 40. The PC registry shows breastplate, truncheon and partner-selection rewards in progression; Nobby accompanies the recruit before partner choice. Other partner entries include Carrot, Angua, Detritus and Cheery. Use their strengths for flavour and witness approaches; do not quote stats as in-world lore. [PC partner and rank registry][partners]

## 9. Art and writing continuity

### Art

1. **Use the PC reference in the same context.** Match the approved title-poster caricature for new character art: expressive storybook faces, readable shapes, consistent resolution and finish. No anime or photographic redraws. Preserve the game's camera angle unless the brief changes it. City art uses its own painted isometric language; the Atlas is flattened parchment cartography, not a rooftop art render.
2. **Separate what is painted from what works.** A door must match the registered destination and actual walkable floor/foreground; an Atlas drawing does not move a game building. Mark asks for artwork only in art tasks: no code, collision, script, scene, placement or integration edits. [Repository ownership][agents]
3. **Atlas:** At far zoom show city orientation (river, bridges and districts); then streets; then named places/usable doors only as the view closes in. Retain shared map geometry, let lower-level labels give way rather than pile up. Match the existing parchment/line style; no satellite presentation and no fish in the rivers. Use subtle texture. A landmark belongs in its block with a foundation and street edge, not pasted over the roofs. Waypoint artwork and waypoint behaviour are separate responsibilities. [PC Atlas label rules][agents] · [Atlas art review][atlas-pr]
4. **Buildings:** Verify city plot, roof and door scale; don't paint a route through the middle of a solid. Rivers, walls, paving and the dry bank at bridges should meet cleanly. Side doors, checkpoints, private stairs and windows aren't public shortcuts. A submitted image is not a shipped building.
5. **Interiors:** A room is an actual workplace. Keep counters, aisles, door size and foreground layers consistent with the brief and scene. Examples: keep Gimlet dwarf-sized behind the counter; keep a usable aisle at Hobson's; leave walking space between distillery racks; keep requested neutral surfaces blank for future placement. Check footprints and floor contact rather than judging height from a cropped thumbnail.
6. **Characters:** Ground each boot and verify left/right alternation and weight transfer in playback. A numeric y baseline does not prove planted feet; check horizontal drift too. Keep hats, badges, equipment, pages and props attached to the right hands or visible stow points. Check size consistency between poses (especially wide gestures), main sprites versus portraits, pupils and finger counts at native size; check recognisability at intended game size. A repeated final pose can be an intentional hold, not a substitute for the action.
7. **Ambient art:** Assign a reason and a place to each detail. Use small activity and street-specific wear before clutter: a broom at a doorstep, gulls at the quay, ducks at a park pond, chalk on a quiet courtyard, ribbons or paper near people who use them. A visual proposal does not authorise live objects or spawns.
8. **Use original art and text.** Work from sourced traits rather than tracing a licensed illustration, lifting dialogue, or copying a published map. A released book illustration can guide interpretation, not become this project's asset.

### Writing, naming and tone

- Write British English for player copy. Keep source names and accents (Ankh-Morpork, Pseudopolis Yard, Unseen University, Überwald, Thieves’ Guild, Cut-Me-Own-Throat Dibbler) and use exact PC location strings where they affect a link.
- Make the Watch procedural and human. Let a small absurdity arise from how a real workplace operates. Vimes challenges abuse, Carrot accepts responsibility, Colon observes routine and Nobby sees the loophole. Don't give everyone the same quippy voice.
- Use faction humour about authority, hypocrisy and convenience rather than reducing a people's identity or poverty to a punchline.
- Use original in-game banter. Labels on generic newspapers, signs and clue props may be marks when the brief says no words; do not plant accidental readable names, false headlines or double identities.
- Separate **local nickname**, **atlas display label**, **registered door**, **room name** and **case destination**. A current style reference can depict a canon place while the precise footprint and route remain game-original.
- Use the exact style/spelling deferred by instruction: **Hide Park** (not Hyde Park in the PC data), **quay** pronounced “key”, **Pork Futures Warehouse**, **Piecemaker**, **Foul Ole Ron**. Source data sometimes uses straight apostrophes; don't make punctuation variants new locations.

### Lore approval checklist for a new scene or asset

Before approval, put the answers in the brief, not in somebody's memory:

1. **Name and identity:** What exact person, building, institution or object is this? Is another asset using the same name for a different role?
2. **Source and timing:** What book passage, authorised reference or exact PC record supports it? Does it hold before, during or after *Snuff*? If the source is only a screenshot, old plan or adaptation, what remains unverified?
3. **Place:** Which address, entrance, scale and room are intended? A canonical address and a game-original visual can coexist, but don't infer an additional route, public door or private occupant from the art.
4. **Character and point of view:** Does the person act like themselves? If a witness, sensational paper or prejudiced official makes a claim, is the text clear that it is their claim rather than the game's voice?
5. **Practical continuity:** Match portrait, outfit, prop, size, location and case evidence across uses. Don't place a clue in a room or picture earlier than the story reveals it.
6. **Original work and sign-off:** Credit the source, identify the project's additions and get Mark's call on deliberate deviations. An uncertain detail stays **HOLD**, not “approved because it looks good”. Art approval, implementation and release clearance are separate decisions.

**Examples:** A dwarf keeper can look unmistakably dwarfish without being given a Watch badge or mine uniform. An old stone hippo can be the approved art for Brass Bridge without claiming stone is settled in every text. A headline can accuse the wrong person because it is the Inquirer; the notebook must not treat it as evidence until the case establishes something independent.

## 10. Open decisions and release boundaries

| Question | Safe default until decided or verified |
|---|---|
| How far into or after *Snuff* is a particular case? | The reference includes the book's ending, but the general game date stays broad. Date any case using the holiday or the reform relative to those events; don't infer a universal rule or replay a novel climax. |
| How much of the Palace or University is open? | Only current verified public access and approved releases. Named buildings and room definitions alone are not a playtest. |
| Are all listed PC cases active? | Check actual case entry conditions or a current save. The 28-record total is not a claim all start on a new recruit save. |
| Are the new small animal strips, paper sellers and fighters active? | PRs and build status are separate. Use shipped asset files plus runtime bindings and a walk/play test before claiming an encounter. PR #265 (street-life additions), #267 (paper sellers), and #268 (fighters) are art deliverables, not proof of placement. [#265][street-pr] · [#267][paper-pr] · [#268][fighters-pr] |
| What if a new Drive note disagrees with a current location? | Treat it as a discrepancy. Use present PC data for the build and the book/guide for book lore. Record an approved project exception explicitly; no silent rename or move. |
| Where is the author memorial placed in campaign continuity? | Editorial commemoration, not part of the novel chronology or investigative evidence. Do not tie a completion gate to it without a separate directive. |
| What exactly is the official map scale or floor plan? | Cite the published guide for names/relationships and PC data for gameplay dimensions; colour choices, footprints, interiors and room joins may be original. |

## 11. PC gazetteer and asset indexes

*The indexes below are data snapshots from build #94's source, not a list of all canonical places and not navigation verification. “Room ID” means an association recorded in the landmark data, not that the door was tested.*

### A. Named PC street and place labels

Body Street, Brass Bridge, Brewer Street, Cable Street, Cheapside, Cockbill Street, Contract Bridge, Dimwell Street, Dolly Sisters, Don't Look Back Lane, Edgeway Road, Elm Street, Filigree Street, Gleam Street, God Street, Goose Gate, Hide Park, Holofernes Street, Hubwards Gate, Lag Lane, Lower Broad Way, Misbegot Bridge, Morphic Street, Morpork Street, New Bridge, Park Lane, Plaza of Broken Moons, Pleaders’ Row, Polestaff Lane, Pon's Bridge, Pseudopolis Yard, Quilldaisy Street, Salis Street, Sator Square, Scoone Avenue, Sheer Street, Short Street, Street of Bookkeepers, Street of Cunning Artificers, Street of Small Gods, Tenth Egg Street, The Cattle Market, The Cut, The Docks, The Maul, The Shades, Three Lamps Lane, Treacle Mine Road, Upper Broad Way, Wharfinger Street, Whirligig Alley.

#### How the street names are sourced

All 51 PC labels are covered below, grouped by evidence and function. Not every named approach is a separate district. A source may support a name or a relationship without supporting the playable route.

| Registered labels | Source boundary |
| --- | --- |
| Brass Bridge; Lower Broad Way; Upper Broad Way; Pseudopolis Yard | Map-supported civic spine, with fan map readings linking the Yard, Brass Bridge and Palace. Keep each PC label distinct; civic association is better supported than the exact road joins. [Broad Way lead][broad-way-fan] · [Yard route lead][yard-pubs] |
| Salis Street; The Cut; Park Lane; Edgeway Road | Secondary route reconstruction links the Yard across the Cut towards Park Lane and Edgeway Road; the published map remains the authority for exact connections. Do not confuse the Cut crossing with Brass Bridge or assume the PC swing mechanism works. [Salis Street lead][salis-fan] · [Yard route lead][yard-pubs] |
| Body Street; Contract Bridge; Misbegot Bridge; New Bridge; Pon's Bridge; Holofernes Street; Wharfinger Street; Sheer Street | See the crossing register for map leads, including Body Street's separate Cut crossing. Names and general approaches do not certify bridge clearance, navigable entrances or precise battle/quest positions. Quill bridge research (project research) · Quill street relationships (project research) |
| Goose Gate; Hubwards Gate | Distinct gate names in the city gate index. A gate name is not a compass bearing: the same index warns about the orientation of the Hubwards–Rimwards axis. Neither a hospital door nor a drawn gate proves a city exit works. [Gate-name index][gate-index] · [Axis source trail][rim-gate] |
| Gleam Street | Book passage names the street and puts the Bucket there, amid mostly rear yards and warehouses. This supports quieter working frontage, not shiny paving or exact positions for both papers. [The Truth extract][truth-edition] |
| Sator Square | University approach attested in an authorised reference. Distinguish it from the Plaza of Broken Moons; the Coffee House is a separate PC plot. [University reference][uu-guide] |
| Plaza of Broken Moons; Short Street; Hide Park | Names documented by a specialist catalogue's inspection of Pratchett and Briggs's 1993 folding city map. Short Street's length is part of the joke, not an instruction to normalise its scale; the mapped park doesn't attest each PC fixture. [1993 map catalogue detail][map-catalogue] · [Estate map entry][streets-authored] |
| Whirligig Alley | The authored map listing explicitly puts the Dwarf Bread Museum here. It does not make this alley a separate playable museum door without the PC binding. [Estate map entry][streets-authored] |
| Cable Street | Two independent uses to keep separate: historical Particulars (novel source trail) and Gimlet's deli location (business source trail). Current beat and storefront are PC. [Street reference][cable-fan] · [Deli lead][gimlet-lead] |
| Cockbill Street; Dolly Sisters; Treacle Mine Road; Dimwell Street | Named neighbourhood/station or book scene anchors are described in §§2, 4 and 5. The football extract supports Dimwell as a neighbourhood allegiance, not the PC coordinates of Dimwell Street. [Football extract][football-extract] · [Street passage lead][cockbill-thread] · [Station lead][dolly-fan] |
| The Shades | Named in the published city-map description; distinguish district from individual alleys, pursuable doors and wider stereotypes. [Estate map entry][streets-authored] |
| The Cattle Market; The Maul; The Docks | Trade and district cues, not aliases. Cattle Market is a drovers' approach, the Maul a commercial frontage, The Docks a working waterfront. Case and doorway geometry stay PC. [Cattle Market lead][cattle-fan] · [Maul shop lead][crumley-fan] · Quill city routes (project research) |
| God Street; Lag Lane; Scoone Avenue; Tenth Egg Street; Street of Cunning Artificers | Address leads are attached to distinct places: Curry Gardens, the Tanty, city Ramkin House, Boffo's, and Leonard's earlier street. See the §11B terms for how much each lead supports. These do not establish house numbers or usable thresholds. [Curry Gardens lead][curry-fan] · [Tanty lead][tanty-fan] · [Boffo passage lead][boffo-forum] · [Old workshop lead][artificers-fan] |
| Cheapside; Don't Look Back Lane; Elm Street; Filigree Street; Morphic Street; Morpork Street; Pleaders’ Row; Street of Bookkeepers; Street of Small Gods; Brewer Street; Polestaff Lane; Quilldaisy Street; Three Lamps Lane | Use the exact registered PC names for the shops and cases; this pass does not independently verify these labels' book spellings, placement or all business associations. No inference of invention from an unchecked source. [PC street registry][streets] · [PC landmarks][landmarks] |

### B. PC landmark register

103 named records. A blank street is a blank source field, not an inferred address. Registry names and case copy sometimes differ in punctuation. **BOOK** means the place or institution is attested in a work or quoted passage; **AUTH** is an authored companion or authorised setting reference; **LEAD** is a secondary reference to check before calling the detail canon; **PC** means the stated detail is verified only in the game data. A tagged identity does not prove a building’s plot, floor plan, keeper or exact late-era opening hours. [PC landmark source][landmarks]

| Landmark | Registered street or area | Door ID | Associated room ID | Lore status and production boundary |
| --- | --- | --- | --- | --- |
| Apothecary | Body Street | landmark:body-street-apothecary | lm-shop-fine | **PC:** Body Street stop for burn salve in The Smoking Basket. Not the Sanctuary or a named physician's practice. |
| Artificers' Workshop | Street of Cunning Artificers | landmark:artificers-workshop | lm-artificers-workshop | **PC:** City craft on a sourced street is plausible, but the exact shop, bench layout and local artificer are PC. Not Leonard's building by default. [Street lead][artificers-fan] |
| Astrologer | Plaza of Broken Moons | landmark:broken-moons-astrologer | lm-shop-fortune | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Barber | Short Street | landmark:short-street-barber | lm-shop-fine | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Bearhugger's Distillery | — | landmark:bearhuggers-distillery | lm-bearhuggers-distillery | **LEAD:** Named brand and production site have a book-scene lead. Exact PC aisle, mark and short-measure fraud are original. [Brand lead][bearhugger-wiki] |
| Biers | — | landmark:biers | lm-biers | **LEAD:** Hogfather passage located; PC barman is explicitly named Igor. Keep separate from Watch Igor, and don't assign a species solely from the name. [Passage lead][biers-quotes] · [Pratchat][biers-igor] |
| Boatwright | The Cut | landmark:the-cut-boatwright | lm-shop-craft | **PC:** Local working trade or facility; registered placement and shared layout are PC, not a sourced owner or exclusive franchise. |
| Boffo Novelty and Joke Emporium | Tenth Egg Street | landmark:boffo-joke-shop | lm-boffo-joke-shop | **LEAD:** Making Money chapter locator supports Tenth Egg Street and J. Proust. Room only supplies an unnamed shopkeeper. [Forum passage locator][boffo-forum] · [Shop lead][boffo-fan] |
| Bookbinder | Holofernes Street | landmark:holofernes-bookbinder | lm-shop-stationer | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Brewhouse | Brewer Street | landmark:brewer-street-brewery | lm-shop-dockside | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Burleigh & Stronginthearm | Street of Cunning Artificers | landmark:burleigh-and-stronginthearm | lm-burleigh-and-stronginthearm | **LEAD:** Named dwarf firm in the novel index; PC calls the keeper Mr Stronginthearm. Not the Watch officer of the same surname. Use the names as a trade identity, not a technical spec. [Firm source lead][burleigh-fan] |
| Candle Maker | Street of Small Gods | landmark:small-gods-candle-maker | lm-shop-craft | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Chalky's Yard | — | landmark:chalkys-yard | lm-shop-dockside | **PC:** Keep yard and wares as registered; no verified book address or keeper name. A shared shop item does not make the Troll’s Head a branch. |
| Clacks Tower | — | landmark:clacks-tower | lm-clacks-tower | **AUTH:** Clacks technology established; particular tower and operator are PC. Shutters, line of sight and operator work matter; do not imply transmission from the still art. [Estate technology reference][modern-city] |
| Clerks’ Eating House | Upper Broad Way | landmark:upper-broad-way-clerks-eating-house | lm-shop-eating-house | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Clockmaker | Street of Cunning Artificers | landmark:artificers-clockmaker | lm-shop-clockmaker | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Coaching Inn | Edgeway Road | landmark:edgeway-coaching-inn | lm-shop-tavern | **PC:** Edgeway Road stop in Short Measure, not a branch of the Bucket. Case tapster is a role. |
| Cobbler | Short Street | landmark:short-street-cobbler | lm-shop-cobbler | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Cockbill Street | Cockbill Street | landmark:cockbill-street-house | lm-cockbill-street-house | **LEAD + PC:** Vimes's remembered street is a literary lead, not evidence this particular house was his. Use clean-but-poor material cues. [Street passage lead][cockbill-thread] |
| Coffee House | Sator Square | landmark:sator-coffee-house | lm-shop-eating-house | **PC:** One of two PC coffee-house plots; keep the street and door identity separate. Reused eating-house interior does not make them the same business. |
| Coffee House | Pseudopolis Yard | landmark:yard-coffee-stall-house | lm-shop-eating-house | **PC:** One of two PC coffee-house plots; keep the street and door identity separate. Reused eating-house interior does not make them the same business. |
| Cooperage | Brewer Street | landmark:brewer-street-cooperage | lm-shop-craft | **PC:** Local working trade or facility; registered placement and shared layout are PC, not a sourced owner or exclusive franchise. |
| Counting House | Street of Bookkeepers | landmark:bookkeepers-counting-house | lm-shop-office | **PC:** Place for paper records, ink and a clerk. The pork ledger lead does not place the clerk at the warehouse or give them a canonical name. |
| Crumley's | The Maul | landmark:crumleys | lm-crumleys | **LEAD:** Hogfather reference places it in the Maul; keep distinct from the Short Street Toy Shop. Holiday display isn't year-round evidence. [Crumley's lead][crumley-fan] |
| Customs Shed | Wharfinger Street | landmark:wharfinger-customs-shed | lm-shop-dockside | **PC:** Local working trade or facility; registered placement and shared layout are PC, not a sourced owner or exclusive franchise. |
| Dolly Sisters Watch House | Dolly Sisters | landmark:dolly-sisters-watch-house | lm-dolly-sisters-watch-house | **PC + LEAD:** The district and its own Watch House have book leads; the current plan, desk constable and staffing are PC. See §2. [Dolly Sisters source lead][dolly-fan] · [Watch stations lead][watch-stations] |
| Dwarf Bakery | Treacle Mine Road | landmark:treacle-dwarf-bakery | lm-shop-bakery | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Dwarf Bread Museum | Whirligig Alley | landmark:dwarf-bread-museum | lm-dwarf-bread-museum | **BOOK + AUTH:** Museum and displays in the novel; Whirligig Alley explicitly named on the map. Keeper is not Hopkinson in the current room. [Feet of Clay extract][feet-extract] · [City map][streets-authored] |
| Dwarf Ironmonger | Treacle Mine Road | landmark:treacle-dwarf-ironmonger | lm-shop-smithy | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Engraver | Holofernes Street | landmark:holofernes-engraver | lm-shop-stationer | **PC:** Case-linked trade counter; use the matching order, receipt or plate from §5. Shared interior or craft is not proof of a named proprietor. |
| Farrier | Edgeway Road | landmark:edgeway-farrier | lm-shop-smithy | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Fishmonger | The Cut | landmark:the-cut-fishmonger | lm-shop-food | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Florist | Salis Street | landmark:salis-street-florist | lm-shop-fine | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Fortune Teller | Don't Look Back Lane | landmark:dont-look-back-fortune-teller | lm-shop-fortune | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Gentlemen’s Outfitter | Lower Broad Way | landmark:broad-way-outfitter | lm-shop-fine | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Gimlet's Hole Food Delicatessen | Cable Street | landmark:gimlets-delicatessen | lm-gimlets | **LEAD:** Dwarf proprietor and Cable Street supported by Quill and the deli entry; keeper is Gimlet in the PC room. Separate this from Yo Rat! Quill (project research) · [Deli source lead][gimlet-lead] |
| Gin Shop | The Shades | landmark:shades-gin-shop | lm-shop-tavern | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Glassblower | Plaza of Broken Moons | landmark:broken-moons-glassblower | lm-shop-craft | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Goldsmith | Filigree Street | landmark:filigree-goldsmith | lm-shop-fine | **PC:** The Family Silver points here, not to the pawnbroker. Keep the Filigree Street registered entrance and the partly melted crested spoon separate from any pawn ticket. |
| Guild of Seamstresses | Sheer Street | landmark:seamstresses-guild | lm-seamstresses-guild | **AUTH:** Guild identity and motto attested in an authorised object. Do not treat Sheer Street placement or the desk clerk's identity as proved by the thimble. [Guild reference][seam-thimble] |
| Harga's House of Ribs | the docks | landmark:hargas-house-of-ribs | lm-hargas | **LEAD:** Named eatery and keeper; use the docks address for the case but do not call that address independently verified. [Harga source lead][harga-lead] |
| Harry King's Yard | The Docks | landmark:harry-kings-yard | lm-shop-dockside | **LEAD:** Trade in reclaimed materials and waste is linked to Harry King. Staff and working yard location are PC data. [Character lead][harry-fan] |
| Hide Park Gates | Hide Park | — | — | **LEAD + PC:** Park and small lake have a companion lead. These gates and footing are PC; no door registered. [Park lead][hide-fan] |
| Hobson's Livery Stable | — | landmark:hobsons-livery-stable | lm-hobsons-livery-stable | **LEAD:** Hire/stabling and multiple levels have a companion lead. No canonical route, double-loaded aisle dimensions or owner-as-keeper inferred. [Livery lead][hobson-lead] |
| Instrument Maker | Street of Cunning Artificers | landmark:artificers-instrument-maker | lm-shop-clockmaker | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Lady Sybil Free Hospital | Goose Gate | landmark:lady-sybil-hospital | lm-lady-sybil-hospital | **AUTH:** Named institution independently attested. Goose Gate, exact room and anonymous doctor are PC data. [Hospital stamp][sybil-stamp] |
| Lamp Shop | Three Lamps Lane | landmark:three-lamps-lamp-shop | lm-shop-craft | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Law Stationer | Street of Bookkeepers | landmark:bookkeepers-law-stationer | lm-shop-stationer | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Leonard of Quirm's Old Workshop | Street of Cunning Artificers | landmark:leonards-old-workshop | lm-leonards-old-workshop | **LEAD:** Street association has a literary lead (*Wyrd Sisters*). Neither the exact workshop address nor Leonard still working there follows. [Artificers’ Street lead][artificers-fan] · [Leonard lead][leonard-fan] |
| Locksmith | Three Lamps Lane | landmark:three-lamps-locksmith | lm-shop-smithy | **PC:** Case lead for the refused key copy; don't portray a duplicate as already cut. |
| Lodging House | Don't Look Back Lane | landmark:dont-look-back-lodgings | lm-shop-eating-house | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Magical Supplies | Sator Square | landmark:sator-magic-supplies | lm-shop-fortune | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Milliner | Park Lane | landmark:ankh-milliner | lm-shop-fine | **PC:** Case-linked trade counter; use the matching order, receipt or plate from §5. Shared interior or craft is not proof of a named proprietor. |
| Money-Changer | Lower Broad Way | landmark:broad-way-bank-agent | lm-shop-office | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Morecombe, Slant & Honeyplace | Pleaders’ Row | landmark:morecombe-slant-honeyplace | lm-shop-office | **LEAD:** Genuine firm identity is a book lead; Pleaders’ Row is PC, and the shared office isn't evidence that Mr Slant works every desk. [Firm lead][law-fan] |
| Mrs Cake's Lodging House | Elm Street | landmark:mrs-cakes-lodging-house | lm-mrs-cakes | **LEAD:** Named medium and landlady; the registered Elm Street plot and room are the project's version. Quill roster (project research) · [Mrs Cake lead][cake-fan] |
| Music Shop | Salis Street | landmark:salis-street-music-shop | lm-shop-fine | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Net Loft | The Docks | landmark:docks-net-loft | lm-shop-dockside | **PC:** Local working trade or facility; registered placement and shared layout are PC, not a sourced owner or exclusive franchise. |
| Pawnbroker | Cheapside | landmark:cheapside-pawnbroker | lm-shop-pawnbroker | **PC:** Cheapside pledge leads include the spare iron key, not the Family Silver spoon. The shared pawnshop room isn't a common owner. |
| Pet Shop | Polestaff Lane | landmark:polestaff-pet-shop | lm-shop-fine | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Pie Shop | Cheapside | landmark:cheapside-pie-shop | lm-shop-bakery | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Poles and Staves | Polestaff Lane | landmark:polestaff-pole-shop | lm-shop-craft | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Pork Futures Warehouse | Morpork Street | landmark:pork-futures-warehouse | lm-pork-futures-warehouse | **BOOK:** Commodity joke and cold store occur in the books; Morpork Street and the accounting inquiry are PC. [Thief of Time passage][pork-passage] |
| Public Scrivener | Quilldaisy Street | landmark:quilldaisy-scriveners | lm-shop-stationer | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Rag and Bone | The Shades | landmark:shades-rag-and-bone | lm-shop-dockside | **PC:** The Family Silver clinker lead, not a second goldsmith. Use the room/scene for the keeper and the exact item clue. |
| Ramkin House | Scoone Avenue | landmark:ramkin-house | lm-ramkin-house | **LEAD:** Book trail places Sybil's city house on Scoone Avenue; Snuff's country estate remains distinct. PC case explicitly names Willikins. [City house lead][sybil-fan] · [Snuff][snuff-preview] |
| Relics and Amulets | Street of Small Gods | landmark:small-gods-relic-shop | lm-shop-fortune | **PC:** Trade counter in The Holy Scone; not part of the Temple of Blind Io or the Dwarf Bread Museum. |
| Rope Walk | Dimwell Street | landmark:dimwell-rope-walk | lm-shop-craft | **PC:** Local working trade or facility; registered placement and shared layout are PC, not a sourced owner or exclusive franchise. |
| Royal Art Museum | Broad Way | landmark:royal-art-museum | lm-royal-art-museum | **BOOK:** Museum, night guard and basement in the novel. Broad Way plot, foreground and forgery scene are PC. [Unseen Academicals extract][ua-extract] |
| Sailmaker | Dimwell Street | landmark:dimwell-sailmaker | lm-shop-craft | **PC:** Local working trade or facility; registered placement and shared layout are PC, not a sourced owner or exclusive franchise. |
| Second-Hand Tailor | Sheer Street | landmark:sheer-street-pawn-tailor | lm-shop-pawnbroker | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Shatta | The Maul | landmark:shatta | lm-shop-fine | **LEAD:** Book trail ties the Maul shop to fashion, dwarfs, Madame Sharn and Pepe; verify the scene before binding named staff. [Novel setting][academicals] · [Shop lead][shatta-fan] |
| Ship’s Chandler | Wharfinger Street | landmark:wharfinger-chandler | lm-shop-dockside | **PC:** Local working trade or facility; registered placement and shared layout are PC, not a sourced owner or exclusive franchise. |
| Short Street Toy Shop | Short Street | landmark:short-street-toy-shop | lm-toy-shop | **PC:** Dedicated toymaker and this shop are PC unless an exact source is found. Don't copy Crumley's department-store frontage or Boffo's props. |
| Small Gods Cemetery | Street of Small Gods | — | — | **PC + BOOK CONTEXT:** Remembrance and lilac are book-grounded; cemetery placement and approach are PC in this register. Don't treat it as a Temple entrance. [Night Watch][night-penguin] |
| Smokehouse | The Docks | landmark:docks-smokehouse | lm-shop-food | **PC:** Local working trade or facility; registered placement and shared layout are PC, not a sourced owner or exclusive franchise. |
| Speakers’ Corner | Hide Park | — | — | **PC:** A named PC place and park use. Don't infer exact location of a book speech or a usable interior. |
| Stationer | Upper Broad Way | landmark:upper-broad-way-stationer | lm-shop-stationer | **PC:** Case-linked trade counter; use the matching order, receipt or plate from §5. Shared interior or craft is not proof of a named proprietor. |
| Steam Laundry | Sheer Street | landmark:sheer-street-laundry | lm-shop-dockside | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Sunshine Sanctuary for Sick Dragons | Morphic Street | landmark:dragon-sanctuary | lm-dragon-sanctuary | **AUTH:** Named Sunshine Sanctuary supported independently in licensed material. Official design, caretaker and exact pen route are not implied. [Licensed reference][sanctuary-tabletop] |
| Tea Rooms | Quilldaisy Street | landmark:quilldaisy-tea-rooms | lm-shop-eating-house | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Teemer & Spools | — | landmark:teemer-and-spools | lm-teemer-and-spools | **AUTH:** Official ancillary material supports stamp printing. Floor plan, printer at the counter and canonical street remain unproven. [Stamp credit][teemer-halfpenny] |
| Temple of Blind Io | Street of Small Gods | landmark:temple-of-blind-io | lm-temple-of-blind-io | **AUTH + PC:** Io attested; church design, address and Sacred Stone case are PC-specific. [Blind Io stamp][io-stamp] |
| Temple of Offler | Street of Small Gods | landmark:temple-of-offler | lm-temple-of-offler | **LEAD + PC:** Crocodilian deity is distinct from Blind Io. Current PC room reuses Io's priest record; this is not canon continuity. [Offler lead][offler-fan] · [PC rooms][rooms] |
| The Ankh-Morpork Inquirer | Gleam Street | landmark:inquirer-office | lm-inquirer-office | **BOOK:** Rival paper is established. Use the PC address and anonymous newsman; no exact novel print-room plan verified. [Estate press reference][modern-city] |
| The Ankh-Morpork Times | Gleam Street | landmark:times-office | lm-times | **BOOK:** The Times and Gleam Street printing are evidenced; this exact office, press hall and editor actor are the PC version. [The Truth extract][truth-edition] · [Estate press reference][modern-city] |
| The Bandstand | Hide Park | — | — | **PC:** A park fixture, not a proved book building or door. Keep public approach clear. |
| The Boathouse | Hide Park | landmark:hide-park-boathouse | lm-hide-park-boathouse | **PC:** The boatman and room are PC. Keep the land and water thresholds separate; water frontage doesn't prove usable boat travel. |
| The Bucket | Gleam Street | landmark:the-bucket | lm-bucket | **BOOK:** Gleam Street and Mr Cheese are explicit. The counter layout and the whisky case are game-specific. [The Truth extract][truth-edition] |
| The Butcher's Eagle | the Cattle Market | landmark:butchers-eagle | lm-butchers-eagle | **LEAD:** Drovers' pub associated with the slaughterhouse and Cattle Market; current landlord and plot are PC. [Pub lead][eagle-fan] |
| The Curry Gardens | God Street | landmark:curry-gardens | lm-curry-gardens | **LEAD:** God Street restaurant lead; don't infer an exact menu or identify the unnamed cook with a book character. [God Street lead][curry-fan] |
| The Gong Tower | Street of Bookkeepers | landmark:gong-tower | lm-gong-tower | **PC:** Gong-keeper and Street of Bookkeepers location are in the PC records. Exact published name, address and gong function not verified; not a Clacks tower. |
| The Singing Hippos | Lower Broad Way | landmark:singing-hippos | lm-singing-hippos | **LEAD:** Guide pointer places it on the Lower Broad Way corner opposite the Watch House. Not Brass Bridge’s statues. [Gazetteer lead][yard-pubs] |
| The Stab in the Back | Pseudopolis Yard | landmark:stab-in-the-back | lm-stab-in-the-back | **LEAD:** Fan gazetteer explicitly points to the published guide for this Yard pub. PC landlady is unnamed. [Gazetteer lead][yard-pubs] |
| The Tanty | Lag Lane | landmark:the-tanty | lm-the-tanty | **BOOK:** Prison and condemned section named in Making Money. Lag Lane is PC and a companion endpaper lead, not verified from the novel. [Extract][tanty-extract] · [Address lead][tanty-fan] |
| The Tower of Art | Unseen University | landmark:tower-of-art | lm-tower-of-art | **AUTH:** Distinct University tower and silhouette are supported; student, doorway and playable interior are PC details. [University model and account][uu-model] |
| The Troll's Head | the Shades | landmark:trolls-head | lm-trolls-head | **LEAD:** Disreputable tavern in *Sourcery* according to the literary index. PC menu entries aren't proof of a novel menu or a specific sign design. [Venue lead][troll-head-fan] · [Sourcery index][sourcery-fan] |
| Theatrical Costumier | Pseudopolis Yard | landmark:yard-theatrical-costumier | lm-shop-fine | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Treacle Mine Road Watch House | Treacle Mine Road | landmark:treacle-mine-watch-house | lm-treacle-mine-watch-house | **AUTH:** Historical Watch address; the older house and late-era building are not necessarily identical. [Authorised Watch House account][watch-houses] · [Novel and rebuild lead][treacle-fan] |
| Undertaker | Body Street | landmark:body-street-undertaker | lm-shop-office | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Unseen University | Sator Square | landmark:university-gates | lm-university-great-hall | **AUTH:** Sator Square approach and University site are supported; Great Hall, Library, Tower and the High Energy Magic Building stay distinct. [Campus reference][uu-guide] |
| Wigmaker | Filigree Street | landmark:filigree-wigmaker | lm-shop-fine | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |
| Wine Merchant | Park Lane | landmark:ankh-wine-merchant | lm-shop-fine | **PC:** Registered plot and trade in the PC data. No separate book address, proprietor or physical interior verified for this exact establishment. |

### C. PC interior register

98 room definitions, including shared interiors and rooms not present as separate Atlas labels. All room layouts below are PC data. A configured room name and actor ID are not a claim of access, unique art, live NPC placement or a source for a book identity. A case can set its own speaker. [PC room source][rooms]

| Room label | Room ID | Configured occupant or role | Actor ID |
| --- | --- | --- | --- |
| Alchemists’ Guild · workroom | guild-alchemists | Alchemists’ assistant | `guild-alchemists-assistant` |
| Ankh-Morpork Post Office | landmark-post-office | The post boy | `shop-post-office-hall` |
| Apothecary | street-apothecary | The apothecary | `shop-apothecary` |
| Artificers’ Workshop | lm-artificers-workshop | The artificer | `lm-artificer` |
| Assassins’ Guild · study | guild-assassins | Lord Downey | `guild-lord-downey` |
| Bakers’ Guild · Crust Hall | guild-bakers | Bakers’ guild worker | `guild-bakers-worker` |
| Bakery | lm-shop-bakery | The baker | `lm-guild-bakers-worker` |
| Barrel-maker | street-cooper | The barrel-maker | `shop-cooper` |
| Bearhugger’s Distillery | lm-bearhuggers-distillery | The cellarman | `lm-distillery-cooper` |
| Beggars’ Guild · reception | guild-beggars | Queen Molly | `guild-queen-molly` |
| Biers | lm-biers | Igor | `lm-biers-barman` |
| Boffo Novelty and Joke Emporium | lm-boffo-joke-shop | The shopkeeper | `lm-boffo-shopkeeper` |
| Bonded warehouse | street-bonded-warehouse | The warehouse clerk | `shop-bonded-warehouse` |
| Burleigh & Stronginthearm | lm-burleigh-and-stronginthearm | Mr Stronginthearm | `lm-weaponsmith` |
| Butchers’ Guild · hall | guild-butchers | Butchers’ worker | `guild-butchers-worker` |
| Butcher’s shop | street-butcher | The butcher | `shop-butcher` |
| Clacks Tower | lm-clacks-tower | The operator | `lm-young-citizen` |
| Clockmaker | lm-shop-clockmaker | The clockmaker | `lm-artificer` |
| Cloth worker’s counter | street-cloth | No standing NPC registered | — |
| Cobbler | lm-shop-cobbler | The cobbler | `lm-cobbler` |
| Cobbler | street-cobbler | The cobbler | `shop-cobbler` |
| Cockbill Street | lm-cockbill-street-house | The householder | `lm-townswoman` |
| Cooper’s workshop | street-cooper-workshop | The cooper | `shop-cooper-workshop` |
| Corner Bakery | landmark-bakery | The baker | `shop-corner-bakery` |
| Corner provision shop | street-provision-shop | The shopkeeper | `shop-corner-provision-shop` |
| Crumley’s | lm-crumleys | The assistant | `lm-clerk-woman` |
| Curry house | street-curry-house | The cook | `shop-curry-house` |
| Dock Warehouse | landmark-warehouse | The warehouseman | `shop-dock-warehouse` |
| Dolly Sisters Watch House | lm-dolly-sisters-watch-house | The desk constable | `lm-watchman-beat` |
| Dye workshop | street-dyer | No standing NPC registered | — |
| Eating House | lm-shop-eating-house | The waiter | `lm-tavern-worker` |
| Fools’ Guild · Hall of Faces | guild-fools | Doctor Whiteface | `guild-whiteface` |
| Gimlet’s Hole Food Delicatessen | lm-gimlets | Gimlet | `lm-gimlet` |
| Guild Archives | landmark-archives | The archivist | `shop-guild-archives` |
| Guild of Seamstresses | lm-seamstresses-guild | The lady at the desk | `lm-seamstress` |
| Harga’s House of Ribs | lm-hargas | Harga | `lm-harga` |
| Hobson’s Livery Stable | lm-hobsons-livery-stable | The stable lad | `lm-stable-hand` |
| Lady Sybil Free Hospital | lm-lady-sybil-hospital | The doctor | `lm-hospital-doctor` |
| Lantern & Quill | landmark-bookshop | The bookseller | `shop-lantern-and-quill-bookshop` |
| Lawyers’ Guild · records room | guild-lawyers | Lawyers’ records clerk | `guild-lawyers-clerk` |
| Leonard of Quirm’s Old Workshop | lm-leonards-old-workshop | No standing NPC registered | — |
| Lodging house | street-lodging | The landlady | `shop-lodging` |
| Lodging house parlour | street-parlour | No standing NPC registered | — |
| Market Hall | landmark-market | The stallholder | `shop-market-hall` |
| Mrs Cake’s Lodging House | lm-mrs-cakes | Mrs Cake | `lm-mrs-cake` |
| Musicians’ Guild · upstairs rooms | guild-musicians | Musicians’ registration clerk | `guild-musicians-clerk` |
| Netmender’s Shack | landmark-netshack | The net-mender | `shop-netmenders-shack` |
| Office | lm-shop-office | The clerk | `lm-clerk-woman` |
| Old Crypt | landmark-crypt | The crypt-keeper | `shop-old-crypt` |
| Opera House | landmark-opera | The doorman | `shop-opera-house-foyer` |
| Parlour | lm-shop-fortune | The fortune teller | `lm-townswoman` |
| Patrician’s Palace · waiting room | landmark-palace | The clerk | `shop-palace-waiting-room` |
| Pawnbroker | lm-shop-pawnbroker | The pawnbroker | `lm-pawnbroker` |
| Pawnbroker | street-pawnbroker | The pawnbroker | `shop-pawnbroker` |
| Pork Futures Warehouse | lm-pork-futures-warehouse | The clerk | `lm-pork-clerk` |
| Quay lodging | street-quay-lodging | The keeper | `shop-quay-lodging` |
| Ramkin House | lm-ramkin-house | Willikins | `lm-ramkin-butler` |
| Rope-maker’s shed | street-rope-maker | The rope-maker | `shop-rope-maker` |
| Royal Art Museum | lm-royal-art-museum | The attendant | `lm-museum-guard` |
| Royal Bank of Ankh-Morpork | landmark-bank | The teller | `shop-royal-bank-hall` |
| Royal Mint | landmark-mint | The coiner | `shop-royal-mint-floor` |
| Seamstress’s workroom | street-seamstress | No standing NPC registered | — |
| Ship chandler | street-ship-chandler | The chandler | `shop-ship-chandler` |
| Shop | lm-shop-food | The shopkeeper | `lm-produce-vendor` |
| Short Street Toy Shop | lm-toy-shop | The toymaker | `lm-toymaker` |
| Showroom | lm-shop-fine | The proprietress | `lm-townswoman` |
| Smithy | lm-shop-smithy | The smith | `lm-smithy` |
| Smithy | street-smithy | The smith | `shop-smithy` |
| Stationer | lm-shop-stationer | The stationer | `lm-clerk-woman` |
| Store | lm-shop-dockside | The storeman | `lm-docker` |
| Sunshine Sanctuary for Sick Dragons | lm-dragon-sanctuary | The keeper | `lm-dragon-keeper` |
| Taproom | lm-shop-tavern | The tapster | `lm-tavern-worker` |
| Teemer & Spools | lm-teemer-and-spools | The master printer | `lm-teemer-printer` |
| Temple of Blind Io | lm-temple-of-blind-io | The priest | `lm-priest-of-io` |
| Temple of Small Gods | landmark-temple | The priest | `shop-small-gods-temple` |
| Tenement room | street-tenement | No standing NPC registered | — |
| The Ankh-Morpork Inquirer | lm-inquirer-office | The newsman | `lm-inquirer-hack` |
| The Ankh-Morpork Times | lm-times | The editor | `lm-times-editor` |
| The Boathouse | lm-hide-park-boathouse | The boatman | `lm-docker` |
| The Bucket | lm-bucket | Mr Cheese | `lm-mr-cheese` |
| The Butcher’s Eagle | lm-butchers-eagle | The landlord | `lm-eagle-landlord` |
| The Curry Gardens | lm-curry-gardens | The cook | `lm-curry-cook` |
| The Dwarf Bread Museum | lm-dwarf-bread-museum | The keeper | `lm-museum-keeper` |
| The Gong Tower | lm-gong-tower | The gong-keeper | `lm-scholar` |
| The Mended Drum | landmark-drum | The barman | `shop-mended-drum-taproom` |
| The Singing Hippos | lm-singing-hippos | The landlord | `lm-hippos-landlord` |
| The Stab in the Back | lm-stab-in-the-back | The landlady | `lm-stab-barmaid` |
| The Tanty | lm-the-tanty | The warder | `lm-tanty-warder` |
| The Temple of Offler | lm-temple-of-offler | The priest | `lm-priest-of-io` |
| The Tower of Art | lm-tower-of-art | A student | `lm-student-wizard` |
| The Troll’s Head | lm-trolls-head | The barman | `lm-trolls-head-barman` |
| Thieves’ Guild · registry | guild-thieves | Boggis | `guild-boggis` |
| Timber repair workshop | street-timber-workshop | The carpenter | `shop-timber-repair-workshop` |
| Treacle Mine Road Watch House | lm-treacle-mine-watch-house | The duty constable | `lm-watchman-beat` |
| Unseen University | lm-university-great-hall | The bledlow | `lm-university-bledlow` |
| Upper-room stationer | street-stationer | The stationer | `shop-upper-room-stationer` |
| Watch Outpost | street-watch-outpost | The duty constable | `shop-watch-outpost` |
| Workshop | lm-shop-craft | The journeyman | `lm-young-citizen` |

### D. Case destination and role labels

52 place/role entries from the PC case file. A case place is where its record points, not an endorsement of an unsourced book claim. Use the ID, not a guessed room or portrait alias. [PC cases][cases]

| Case-place ID | Displayed place or contact |
| --- | --- |
| alchemists | the Alchemists’ Guild |
| alley | Crooked Alley House, the Shades |
| archives | the Guild Archives |
| bakers | Crust Hall, the Bakers’ Guild |
| bonded | the Bonded warehouse door |
| books | the Lantern & Quill bookshop |
| bridge | the Watch-side approach to Pon’s Bridge |
| butchers | the collection yard by the Butchers’ Guild |
| carrot | Captain Carrot, Watch Square |
| colon | Sergeant Colon, Watch Square |
| crypthouse | a house by the Old Crypt |
| dealer | the Shades second-hand counter |
| desk | the Watch House duty desk |
| drum | the Mended Drum |
| in-apothecary | the apothecary, Body Street |
| in-artmuseum | the Royal Art Museum |
| in-bearhugger | Bearhugger’s Distillery |
| in-boffo | Boffo’s Novelty and Joke Emporium |
| in-bucket | the Bucket |
| in-coaching | the coaching inn, Edgeway Road |
| in-counting | the counting-house, Street of Bookkeepers |
| in-engraver | the engraver, Holofernes Street |
| in-goldsmith | the goldsmith, Filigree Street |
| in-hall | the Great Hall, Unseen University |
| in-harga | Harga’s House of Ribs |
| in-hobson | Hobson’s Livery Stable |
| in-hospital | the Lady Sybil Free Hospital |
| in-inquirer | the Inquirer office |
| in-io | the Temple of Blind Io |
| in-locksmith | the locksmith, Three Lamps Lane |
| in-milliner | the milliner’s |
| in-museum | the Dwarf Bread Museum |
| in-pawn | the pawnbroker, Cheapside |
| in-pork | the Pork Futures Warehouse |
| in-ragbone | the rag-and-bone store, the Shades |
| in-ramkin | Ramkin House |
| in-relics | the relic shop, Street of Small Gods |
| in-sanctuary | the Sunshine Sanctuary for Sick Dragons |
| in-stationer | the stationer, Upper Broad Way |
| in-tanty | the Tanty |
| in-times | the Times office |
| lantern | Lantern Row |
| lawyers | the Lawyers’ Guild |
| market | the Market Hall approach |
| musicians | the Musicians’ Guild banquet stores |
| netshack | Netmender’s Shack |
| opera | the gutter outside the Opera House |
| outpost | the corner by the Watch Outpost |
| post | the Post Office steps |
| quay | the quay by the Dock Warehouse |
| shades | the Shades tenement |
| temple | the Temple of Small Gods |

### E. Map source keys

27 technical area keys, not canonical districts: `watch-square`, `centre`, `hidepark`, `shades`, `south`, `northwest`, `east`, `d01`, `d02`, `d03`, `d04`, `d05`, `d06`, `d07`, `d08`, `d09`, `d10`, `d11`, `d12`, `d13`, `d14`, `d15`, `d16`, `d17`, `d18`, `d19`, `d20`. [PC map index][city-index]

Cast registrations include 143 street sprite records and 25 combat sprite records; these are asset definitions, not a count of unique people on the streets. [PC cast registry][cast]

## 12. Sources and maintenance

### How to update this file

- Record the **fact**, **authority** (BOOK / COMPANION / PC / PROJECT / LEAD / HOLD), **source and exact location**, and **date last checked**. For a game place, add its exact door or case key where known.
- Keep original production suggestions separate from sourced traits. An idea becoming approved does not mean it is shipped. A shipped image does not prove an actor, usable door or movement path.
- When a clue, shop or landmark moves, check the street registry, Atlas labels at both relevant scales, case destinations, room identity and character name before changing the entry. Put a conflict in §10 rather than silently selecting the more vivid story.
- Preserve provenance without carrying over old production instructions. The Google Drive references below were used for lore, not as a build roster, assignment queue or source of current geometry.
- This file is a project reference based on documented lore, not a reproduction of the novels or their official maps. It deliberately does not assign passage/page numbers that weren't checked. For exact quotation, dates or a book-specific scene, consult the relevant edition.

### Source sets

**Book and official references:** [Discworld reading guide][reading], [official character profiles][characters-official], [The Compleat Ankh-Morpork City Guide][guide] and the linked novel/extract pages throughout, including the [licensed *Snuff* preview][snuff-preview] and [Doubleday-edition page references for the legal passages][snuff-law]. The reading guide establishes the sequence; novel/guide pages establish relevant setting and character anchors. The Drive registers sometimes use specialist fan references; those remain secondary leads unless checked against the books or guide.

**Project lore sources read in Google Drive:** Quill recurring characters (project research), civic life (project research), whole-city route and landmark research (project research), bridge art and lore (project research), dwarf lore (project research), Palace (project research), Post Office and Bank (project research), clacks (project research), Unseen University (project research), Atlas notes (project research) Hide Park (project research) and the late-city era crosswalk (project research). The Quill research log (project research) is provenance, not a current release history.

**PC references:** [tagged source baseline][pc], [project role and Atlas rules][agents], [main menu/recruit scripts][main], [city script][city], [street-life script][street-life-pc], [partner data][partners], [landmarks][landmarks], [rooms][rooms], [street labels][streets], [areas][city-index], [cast][cast], [cases][cases], [case extras][case-extras] and [editorial][editorial]. PR links elsewhere are evidence of art submissions only, not a test of the PC build.

[reading]: https://www.terrypratchettbooks.com/discworld-reading-order/
[characters-official]: https://www.terrypratchettbooks.com/discworld-characters/
[guide]: https://www.terrypratchettbooks.com/books/the-compleat-ankh-morpork-city-guide/
[mapp]: https://www.terrypratchettbooks.com/books/the-discworld-mapp/
[guards]: https://www.terrypratchettbooks.com/books/guards-guards/
[men]: https://www.terrypratchettbooks.com/books/men-at-arms/
[feet]: https://www.terrypratchettbooks.com/books/feet-of-clay/
[jingo]: https://www.terrypratchettbooks.com/books/jingo/
[fifth]: https://www.terrypratchettbooks.com/books/the-fifth-elephant/
[night]: https://www.terrypratchettbooks.com/books/night-watch/
[thud]: https://www.terrypratchettbooks.com/books/thud/
[snuff]: https://www.terrypratchettbooks.com/books/snuff/
[truth]: https://www.terrypratchettbooks.com/books/the-truth/
[postal]: https://www.terrypratchettbooks.com/books/going-postal/
[money]: https://www.terrypratchettbooks.com/books/making-money/
[moving]: https://www.terrypratchettbooks.com/books/moving-pictures/
[poo]: https://www.terrypratchettbooks.com/books/the-world-of-poo/
[mask]: https://www.terrypratchettbooks.com/books/maskerade/
[ua-extract]: https://www.terrypratchettbooks.com/read-an-extract-from-unseen-academicals/
[pc]: https://github.com/markmarley82-cpu/City-watch/tree/1b941ded1aadc37c97d2f717caa64d4692328842/godot
[agents]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/AGENTS.md
[main]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/scripts/main.gd
[city]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/scripts/city.gd
[street-life-pc]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/scripts/street_life.gd
[partners]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/scripts/partners.gd
[landmarks]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/data/landmarks.json
[rooms]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/data/rooms.json
[streets]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/data/streets.json
[city-index]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/data/city-index.json
[cast]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/data/cast.json
[cases]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/data/city-cases.json
[case-extras]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/data/case-extras.json
[editorial]: https://github.com/markmarley82-cpu/City-watch/blob/1b941ded1aadc37c97d2f717caa64d4692328842/godot/data/editorial.json
[papers-art]: https://github.com/markmarley82-cpu/City-watch/issues/264
[atlas-pr]: https://github.com/markmarley82-cpu/City-watch/pull/263
[street-pr]: https://github.com/markmarley82-cpu/City-watch/pull/265
[paper-pr]: https://github.com/markmarley82-cpu/City-watch/pull/267
[fighters-pr]: https://github.com/markmarley82-cpu/City-watch/pull/268
[snuff-preview]: https://www.everand.com/book/163639535/Snuff-A-Discworld-Novel
[snuff-colin]: https://colinsmythe.co.uk/terry-pratchett/discworld/discworld-novels/snuff/
[snuff-law]: https://theologyoflaw.org/wp-content/uploads/2024/04/Pratchett-Wrestling-with-the-gods-in-Discworld.pdf#page=7
[pratchett-snuff-interview]: https://www.writers-online.co.uk/how-to-write/meet-the-author/terry-pratchett-interviewed
[city-map-history]: https://www.discworldemporium.com/product/the-mappa-discworld/
[raising-steam]: https://www.terrypratchettbooks.com/books/raising-steam/
[academicals]: https://www.terrypratchettbooks.com/books/unseen-academicals/
[archives-one]: https://www.discworldemporium.com/product/the-ankh-morpork-archives-volume-one/
[archives-two]: https://www.discworldemporium.com/product/the-ankh-morpork-archives-volume-two/
[watch-houses]: https://www.discworldemporium.com/category/emporium-retropective/
[pyramids]: https://www.terrypratchettbooks.com/books/pyramids/
[small-gods]: https://www.terrypratchettbooks.com/books/small-gods/
[folklore]: https://www.terrypratchettbooks.com/books/the-folklore-of-discworld/
[cow]: https://www.terrypratchettbooks.com/books/wheres-my-cow/
[disc-cats]: https://terrypratchett.com/explore-discworld/notable-cats-of-the-disc/
[maurice]: https://terrypratchett.com/books/the-amazing-maurice-and-his-educated-rodents/
[hogfather]: https://www.terrypratchettbooks.com/books/the-hogfather/
[night-penguin]: https://www.penguin.co.uk/books/327063/night-watch-by-pratchett-terry/9781807844981
[rights]: https://discworld.com/intellectual-property-guidelines/
[streets-authored]: https://terrypratchett.com/books/the-streets-of-ankh-morpork/
[feet-extract]: https://www.terrypratchettbooks.com/read-an-extract-from-feet-of-clay/
[feet-apple]: https://books.apple.com/us/book/feet-of-clay/id1531560310
[truth-edition]: https://img1.labirint.ru/books98/970189/demo.pdf#page=20
[modern-city]: https://terrypratchett.com/explore-discworld/the-modernisation-of-the-discworld/
[drum-official]: https://www.discworldemporium.com/product/the-mended-drum-t-shirt/
[pork-passage]: https://helda.helsinki.fi/server/api/core/bitstreams/c34302e0-ed57-42a7-b5a4-dab1dac39eae/content#page=73
[pork-lead]: https://wiki.lspace.org/Pork_Futures_Warehouse
[gimlet-lead]: https://wiki.lspace.org/Gimlet%27s_Hole_Food_Delicatessen
[hobson-lead]: https://wiki.lspace.org/Hobson%27s_Livery_Stable
[harga-lead]: https://wiki.lspace.org/Harga%27s_House_of_Ribs
[sanctuary-tabletop]: https://modiphius.net/products/discworld-quickstart-guide-pdf
[tabletop-estate]: https://terrypratchett.com/discworld/discworld-ttrpg-modiphius-announced/
[mask-extract]: https://www.terrypratchettbooks.com/read-an-extract-from-maskerade/
[diaries]: https://colinsmythe.co.uk/terry-pratchett/discworld/diaries-almanak/
[reaper]: https://terrypratchett.com/books/reaper-man/
[dibbler-official]: https://terrypratchett.com/book-categories/cmot-dibbler/
[tanty-extract]: https://cdn.penguin.co.uk/dam-assets/books/9781804990476/9781804990476-sample.pdf#page=19
[tanty-fan]: https://wiki.lspace.org/Tanty
[biers-quotes]: https://www.lspace.org/books/pqf/hogfather.html
[biers-thread]: https://www.reddit.com/r/discworld/comments/r4wgfz/a_cheers_reference_in_feet_of_clay/
[biers-igor]: https://pratchatpodcast.com/category/episode-notes/page/2/
[cockbill-thread]: https://www.reddit.com/r/discworld/comments/obz1gv/poverty_feet_of_clay/
[cockbill-wiki]: https://wiki.lspace.org/Cockbill_Street
[vimes-boots]: https://terrypratchett.com/explore-discworld/sam-vimes-boots-theory-of-socio-economic-unfairness/
[teemer-halfpenny]: https://www.discworldemporium.com/product/the-halfpenny-post-office-2/
[sybil-stamp]: https://www.discworldemporium.com/product/the-lady-sybil-free-hospital-sixpence/
[teemer-wiki]: https://wiki.lspace.org/Teemer_and_Spools
[io-stamp]: https://www.discworldemporium.com/product/the-blind-io-5p/
[wintersmith-preview]: https://www.perlego.com/book/585592/wintersmith-pdf
[boffo-fan]: https://wiki.lspace.org/Boffo_Novelty_and_Joke_Shop
[boffo-forum]: https://forum.nationstates.net/viewtopic.php?f=20&start=125&t=240365
[bearhugger-wiki]: https://wiki.lspace.org/Jimkin_Bearhugger%27s_Whiskey
[patrician-usenet]: https://www.lspace.org/books/apf/the-colour-of-magic.html
[watch-badge-ref]: https://www.discworldemporium.com/product/the-city-watch-special-constable-s-badge/
[treacle-fan]: https://wiki.lspace.org/Treacle_Mine_Road
[seam-thimble]: https://www.discworldemporium.com/product/seamstresses-guild-thimble/
[yard-pubs]: https://wiki.lspace.org/Pseudopolis_Yard
[cake-fan]: https://wiki.lspace.org/Mrs_Cake
[uu-model]: https://www.discworldemporium.com/building-the-unseen-university/
[uu-guide]: https://www.discworldemporium.com/product/the-unreal-guide-to-unseen-university/
[artificers-fan]: https://wiki.lspace.org/Street_of_Cunning_Artificers
[leonard-fan]: https://wiki.lspace.org/Leonard_of_Quirm
[troll-head-fan]: https://wiki.lspace.org/The_Troll%27s_Head
[sourcery-fan]: https://wiki.lspace.org/Book%3ASourcery
[eagle-fan]: https://wiki.lspace.org/Butcher%27s_Eagle
[sybil-fan]: https://wiki.lspace.org/Sybil_Ramkin
[harry-fan]: https://wiki.lspace.org/Harry_King
[shatta-fan]: https://wiki.lspace.org/Shatta
[curry-fan]: https://wiki.lspace.org/God_Street
[offler-fan]: https://wiki.lspace.org/Offler
[crumley-fan]: https://wiki.lspace.org/Crumley%27s
[law-fan]: https://wiki.lspace.org/Morecombe%2C_Slant_and_Honeyplace
[burleigh-fan]: https://wiki.lspace.org/Burleigh_%26_Stronginthearm
[watch-stations]: https://wiki.lspace.org/City_Watch
[hide-fan]: https://wiki.lspace.org/Hide_Park
[guild-reference]: https://wiki.lspace.org/Guilds
[carrot-estate]: https://terrypratchett.com/book-categories/carrot/
[angua-estate]: https://terrypratchett.com/book-categories/angua-von-uberwald/
[librarian-estate]: https://terrypratchett.com/book-categories/the-librarian/
[yard-passage]: https://wiki.lspace.org/Book:Guards!_Guards!/Annotations
[dolly-fan]: https://wiki.lspace.org/Dolly_Sisters
[dolly-nw-lead]: https://www.lspace.org/books/deathlists/night-watch.html
[chittling-lead]: https://wiki.lspace.org/Ankh-Morpork_City_Watch
[nw-estate]: https://terrypratchett.com/books/night-watch/
[cable-fan]: https://wiki.lspace.org/Cable_Street
[football-extract]: https://cdn.penguin.co.uk/dam-assets/books/9781804990292/9781804990292-sample.pdf
[football-smythe]: https://colinsmythe.co.uk/terry-pratchett/discworld/discworld-novels/unseen-academicals/
[hog-extract]: https://www.terrypratchettbooks.com/hogfather-extract/
[nw-25]: https://www.discworldemporium.com/product/night-watch-collector-s-library-edition/
[nw-egg]: https://www.discworldemporium.com/product/a-hard-boiled-egg/
[thieves-diary-lead]: https://wiki.lspace.org/Thieves%27_Guild
[city-stamp]: https://www.discworldemporium.com/product/the-ankh-morpork-coat-of-arms-2p-2/
[broad-way-fan]: https://wiki.lspace.org/Broad_Way
[salis-fan]: https://wiki.lspace.org/Salis_Street
[gate-index]: https://wiki.lspace.org/Category%3AGates_of_Ankh-Morpork
[rim-gate]: https://wiki.lspace.org/Rimwards_Gate
[map-catalogue]: https://d303mpzt4ljo2z.cloudfront.net/uploads/2024/10/DCRB_FictionalMaps.pdf#page=108
[cattle-fan]: https://wiki.lspace.org/Cattle_Market
