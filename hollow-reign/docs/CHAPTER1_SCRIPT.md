# Hollow Reign: Chapter I script (revised)

Version 2, 2026-11-30 (story revision 2), for the owner's review. Nothing here is in the game yet, and nothing has
been recorded. The text before this revision is kept in `docs/archive/CHAPTER1_SCRIPT_v2.md`. Canon: `STORY_BIBLE.md`,
`TIMELINE.md`, `CHARACTER_BIBLE.md`.

**[Revised (owner decisions, 2026-11-30)]** Changed to apply the owner's decisions: Lyra is not identified as Taren's
sister (or as the voice) in Generation I; the father's sword keeps a record that the Engine copies into the heir's
chosen blade, and the sword stays in the block; the first time jump shows the child growing up and the heir's own
child. Every changed scene starts with the same mark, and every changed line says "text revised 2026-11-30" and what
it was. The owner will review the full dialogue before any replacement line is recorded; the list of changed line ids
is in `docs/STORY_REVISION_2_SUMMARY.md`.

From pressing **New Legacy** to the sanctuary after the Ashen Sentinel, in the order the player experiences it. The
existing structure is kept: the five Generation I beats, the years, the arrival, the awakening chamber, the seven
Courtyard stops, the Sentinel, his record, the sanctuary and Orren. Two short scenes are added (the door and the cradle;
the waystation behind the Sentinel) and the hero choice moves from the cradle to before the arrival.

## How to read the lines
- Every spoken line: **Speaker:** "line" *[delivery]* · TAG
  - `KEEP id`: the existing recorded line, words unchanged (it may be moved). No new recording.
  - `REVISE id`: an existing line with new words. Needs a new take. `(TRIM)` means the new words are the old take with
    words removed; it can probably be cut from the existing take without recording (to be checked by ear).
  - `NEW id`: a new line (proposed id). Needs a take.
  - `TEXT id`: words shown on screen, not spoken (revision 2: the letter).
- **Heir** lines are spoken by the player's knight and need two takes (male: designed voice D, recorded; female: voice
  undecided). A KEEP heir line has both takes today, but the female takes are the old placeholder voice and are
  re-recorded once the female knight is cast.
- **Lyra** is shown in subtitles as **Voice** until the Cathedral of Ash (Generation II). Her voice has the stronger
  machine edge except where the direction says "no machine".
- **Archive** is the automated record system (the former Archivist), existing voice.
- (optional) marks lines the player may never hear.
- Shots and staging are in plain text. UI text is in `CAPITALS` or quotes and is not voiced.

---

## 0. The title screen
The title, "HOLLOW REIGN", over the menu. The player presses NEW LEGACY. Nothing is asked. The family theme begins on its
first bar as the screen goes to black (existing).

---

## 1. Generation I, beat 1: the road (src/cine/prologue.gd, high_road.gd)
*Dawn on the headland above the sea. Far off, small on the worn road, a knight in weathered silver with a round shield:
Taren Marrek. Ahead, the Ring-Gate: forty standing stones in a ring a hundred metres high, whole, with the citadel's
spires inside it. A pale gas giant hangs low in the day sky; high up, a faint cluster of stars that does not fade with
the dawn (the Still Stars; nobody remarks on them).*

Card: "VAELORA · THE FIRST OATH".

*Six designed shots of the climb, one shot to a line or so of the narration (existing staging).*

- **Narrator:** "Once, men begged the gods to spare them from death." *[slow, grave]* · KEEP opening_01
- **Narrator:** "Then men became gods." *[quiet awe]* · KEEP opening_02
- **Narrator:** "They built bodies that could not grow old. Thrones that could not be inherited. Kingdoms that could not escape them." *[measured]* · KEEP opening_03
- **Narrator:** "Eternity did not save them from the people they ruled." *[harder, level; no rise at the end]* · KEEP opening_04
- **Narrator:** "Their crowns fell. For three hundred years, we believed ourselves free." *[elegiac; a breath after 'fell', almost warm on 'free']* · KEEP opening_05
- **Narrator:** "We were wrong." *[near whisper]* · KEEP opening_06

*Shot 6, the court between the ring's feet. Banners up, fires in braziers, two living guards at the gate in the
Steward's blue. Petitioners wait on benches. Taren walks past them.*

- **Narrator:** "A steward was left to keep their machines running." *[slow, grave]* · REVISE gen1_open_01 (was "For centuries the bells of Vaelora rang beneath the same sovereign.")
- **Narrator:** "Harvests failed and were mended. Villages fell silent and were forgotten. Upon the throne, nothing changed." *[measured]* · KEEP gen1_open_02
- **Narrator:** "One warden of the low road dared to ask what such permanence had cost." *[quieter]* · KEEP gen1_open_03

**[Revised (owner decisions, 2026-11-30)]** *At the gate Taren stops. He takes a folded letter from a case at his belt.
It has been folded and unfolded many times. Insert, close: a woman's quick, slanted hand, legible for as long as it
takes to read twice. He reads it again, though he knows it.*

- **Letter (insert, not spoken):** "Taren. They aren't moving the villages. They're taking them. Don't come here. Kiss the little one for me. L." · TEXT gen1_letter_01 (text revised 2026-11-30; was a NEW voiced line, "Taren. They aren't moving the villages. They're taking them. Don't come here.", in Lyra's own voice. Unvoiced so that her voice is first heard in the Cathedral: open decision 29. If the owner prefers it voiced, it is NEW with these words.)

*He folds it, puts it away, looks up at the gate. Fade.*

---

## 2. Generation I, beat 2: before the throne (the Gate Hall)
**[Revised (owner decisions, 2026-11-30)]** gen1_sister_01 no longer says "my sister"; the player learns only that Lyra
is a Crownwright he came to find.
*The Gate Hall at its height: a long vault of alloy ribs with light in each, warm and bright, the throne set into a
standing ring of the makers' ceramic. The Monarch sits, still. Taren walks the length of the hall. Halfway, he takes
off his helm and carries it under his arm (face shown; fallback: visor raised). The Monarch's music, low.*

*Cutting between Taren (from the Monarch's side) and the Monarch (from below), as now.*

- **Taren:** "Three villages have fallen silent. Their names are struck from your records." *[level, not afraid]* · KEEP gen1_throne_01
- **Monarch:** "Their silence has bought another winter for thousands." *[regal, unhurried]* · KEEP gen1_throne_02
- **Taren:** "You speak of people as though they were coin." *[hard]* · KEEP gen1_throne_03
- **Monarch:** "A ruler must count what others refuse to count." *[patient]* · KEEP gen1_throne_04
- **Taren:** "And Lyra. A Crownwright. Your record says she died in your lower works." *[lower; this is why he came; her name costs him something]* · NEW gen1_sister_01 (text revised 2026-11-30; was "And my sister. Lyra Marrek. Your record says she died in your lower works.")

*The Monarch looks at him for a long moment. It is the first time anything crosses his face.*

- **Monarch:** "She was clever. Clever people find the edges of things." *[almost regret; then nothing]* · NEW gen1_sister_02
- **Taren:** "Where is she?" *[quiet, very hard]* · NEW gen1_sister_03
- **Monarch:** "Show the warden to the gate." *[bored, final]* · KEEP gen1_guard_01

*The guardian leaves the wall, walks out and turns to face Taren. Taren puts his helm back on.*

---

## 3. Generation I, beat 3: the Royal Gatekeeper (playable)
A real duel in the hall (existing). The two teaching prompts (UI, existing): "HOLD YOUR SHIELD UP · OR SWIPE INTO THE BLOW
TO TURN IT" and "HE IS OPEN · SWIPE ACROSS HIM TO CUT". A loss fades and the duel restarts (not part of the story).
No lines.

---

## 4. Generation I, beat 4: the records, the clash, the wound (playable, then cutscene)
*Taren walks to the sealed records, a lit panel in the hall wall. Beside it is a narrow door. Insert as he passes it: on
its lintel, worn almost smooth, the mark of House Marrek, the same emblem as his shield's boss. He sees it. He does not
understand it.*

- **Taren:** "The count is behind that seal. I did not climb this far to be told the sum." *[moving already]* · KEEP gen1_records_01
- **Monarch:** "Then you climbed for nothing." *[rising]* · KEEP gen1_records_02

*The Monarch rises and comes down himself. A real duel (existing rules). The story takes it on a cut the player lands,
once a few have (existing timing). That cut is the cutscene's first frame:*

*Taren's blade goes in under the Monarch's guard. The Monarch drops to one knee. Silence; the music stops. Behind him the
throne's ring brightens; light runs from it along conduits in the floor and into the seams of his armour, and across the
seams of his face and hands. The wound closes. He stands, slowly, as a tired man stands.*

- **Monarch:** "You see the difficulty. I am not the thing that is keeping me." *[rising, almost apologetic]* · KEEP monarch_restored_01 (moved here from Generation II)

*One thrust, unhurried, through the gap under Taren's raised arm. Close: Taren's gauntlet comes away from his side, dark
and wet. He staggers back against the records panel; the panel cracks and opens. Light. Insert, the panel's text,
legible for two seconds:*

`WENMERE · CALLOW · STAYNE — CONSIGNED`
`LYRA, CROWNWRIGHT 3RD GRADE — INTEGRATED`

**[Revised (owner decisions, 2026-11-30)]** *(The panel was "MARREK, LYRA"; Crownwrights are recorded without house
names.) Taren's breath. He does not know what "integrated" means. He knows it is not "dead". He drags off his right
gauntlet, presses the bare, bloody hand to the narrow door's mark (his family's), a line of light runs round the hand,
and the door gives. He throws himself through.*

- **Monarch:** "Enough. Seal the hall." *[cold; to someone unseen]* · KEEP gen1_seal_01

*A three-note chime answers from somewhere in the hall (this is Rook's chime; the player will hear it again when he
wakes in the awakening chamber, sound design only). The slab comes down.*

---

## 5. Generation I, beat 5: the fall (the Engine chamber)
**[Revised (owner decisions, 2026-11-30)]** The voice names neither herself nor him: the Monarch is at the door. The
block reads Taren through his bare hand on the grip, and the light is seen running into the sword's pommel. In
Generation I, Lyra's lines are subtitled "Voice".
*Inside: the chamber, as the heir will find it, but newer: the cradle under its cage, the block on its plinth, two
stasis pods in the bays, a grille in the wall. Taren comes through the doorway with the hall's light behind him; the
slab drops at his heels and the bars run across it; the red alarm light (existing staging). He is holding his side.*

- **Monarch:** "You have done nothing but leave this burden to another." *[through the door; almost pity]* · KEEP gen1_seal_02

*Taren crosses the room, leaving a dark trail on the deck, to the block. He turns back to the door, sword up.*

- **Taren:** "Then another will come better prepared." *[failing, certain]* · KEEP gen1_seal_03

*Silence. Then the grille crackles. A light behind it, weak.*

- **Lyra (Voice):** "Warden. Here." *[the machine edge heavy and broken, as if through water; barely a voice; low, afraid of being overheard]* · NEW gen1_engine_01 (text revised 2026-11-30; was "Taren.")

*He turns his head toward the grille.*

- **Taren:** "Who's there?" *[weak; wary even now]* · NEW gen1_engine_02 (text revised 2026-11-30; was "...You're alive.")
- **Lyra (Voice):** "Quietly. He's at the door. Put your sword in the block." *[urgent, low; holding herself together]* · NEW gen1_engine_03 (text revised 2026-11-30; was "Not the way you mean. The sword. Put it in the block.")

*He looks at the door, at the block, at his blade. Raised in both hands (one-handed with the shield, existing), driven
point down into the block at half speed (existing). Sparks; the block's light flares; a scorched ring on the steel; the
blade stays. He closes his bare right hand (its gauntlet left at the door) on the grip.*

- **Lyra (Voice):** "Keep your hand on it. It will keep what you know. For your child." *[the first sentence steady, an instruction; breaking on 'child']* · NEW gen1_engine_04 (text revised 2026-11-30; was "It will keep what you know. For your child.")

*Close on his face: something crosses it at the break in her voice, and he looks at the grille a moment too long. The
player cannot tell whether it is recognition. He kneels on one knee before the sword, the bare hand still on the grip,
head bowed, seen low from the side (existing). Insert: light from the block climbs the blade and gathers in the
pommel's dark glass.*

- **Narrator:** "He could not end the Monarch. So he chose what his death would leave behind." *[grave, plain; no rise]* · REVISE gen1_kneel_01 (was "He could not defeat the Monarch. So he chose what his defeat would leave behind.")
- **Narrator:** "He knelt, and sealed all he had learned inside the machine, to wait for an heir." *[quieter; a breath after 'knelt']* · KEEP gen1_kneel_02

*Wider: the cradle's lamps wake in answer to the block (existing staging; revised meaning: the Engine is ready to give
what the sword now holds). The
room goes dark round the two lights. Close on him, helm off now (fallback: visor up, face in shadow). He is very pale.
Almost a smile.*

- **Taren:** "Tell them I'll be late home." *[the last breath; gentle, to the voice and to no one]* · NEW gen1_last_01

*His hand slips from the hilt. His head goes down. He stays kneeling, his shoulder against the block. The grille's light
gutters and goes out. No music. Hold for three seconds.*

*Black. The family emblem.*

- **Narrator:** "His name disappeared from the royal histories." *[elegiac]* · KEEP gen1_close_m_01
- **Narrator:** "But not from those of his house." *[near whisper]* · KEEP gen1_close_m_02

---

## 6. The years (src/cine/time_jump.gd)
*The one view of the Ring-Gate as Taren left it.*

- **Narrator:** "He left a child. For twenty-two years that child was hidden, and trained, and told the truth." *[measured; each 'and' a step]* · KEEP gen1_years_01

Card: "TWENTY-TWO YEARS".

**[Revised (owner decisions, 2026-11-30)]** *Three wordless shots, a few seconds each, dissolving through the same
weather (PROPOSAL, open decision 34; staging only, no lines):*
1. *Cairnmouth, autumn dusk. A child of eight at the forge door, looking up the headland road. Behind, through the
   door, a table with a place laid and nobody in it.*
2. *The beach below the town, ten years on. The same child at eighteen in the road watch's plain surcoat, at drill
   with a practice blade, square-footed: their father's stance.*
3. *The forge door at dawn, late summer, twelve years on. The heir at thirty, in Orren's plain plate. Their partner
   (back to camera) holds a child of three. The heir lays a hand on the child's head, and turns to the road.*

*Weather crosses; the one view of the Ring-Gate dissolves into the aged fortress: an arc of the ring lying on the
slope, the road grown over, fires dead, banners gone, autumn dusk. A slow push toward the gate.*

- **Narrator:** "The machine would give what he left only to a grown heir. Now the child is grown, and climbs the same road." *[measured; near whisper on 'the same road']* · REVISE gen1_years_02 (was "Now the child is grown, and climbs the same road, to take up the sword he left.")

---

## 7. Who returns (new placement of the existing choices)
*Over the held view of the aged fortress, three quiet choices (UI, not voiced):*
- "WHO RETURNS": the male or female knight (the body choice that was in the cradle).
- "THEIR NAME": typed; defaults Corran / Elin (PROPOSAL).
- "THE BLADE ORREN MADE YOU": one of four starting blades, each shown turning (the blade choice that was at the holder;
  new names, see `STORY_COMPARISON.md`). **[Revised (owner decisions, 2026-11-30)]** Each pommel holds a pale, unlit
  core: blank.

---

## 8. The arrival (src/cine/arrival.gd)
*The dusk road. The heir, in Orren's plain plate, the chosen blade at the hip, no shield, small on the road and seen
from behind. They stop where the road bends toward the fallen arc.*

- **Heir:** "I know where you died, Father. I would know why." *[low, to the gate]* · KEEP gen2_arrive_m_01 (male) / REVISE gen2_arrive_f_01 (female: "Mother" becomes "Father")

*The game's name, "HOLLOW REIGN", rises over the road as the heir sets off (existing). Three more shots from behind up
the road (existing).*

---

## 9. The buried door (new scene)
*Past the fallen arc: the great stones lie across the old approach like felled trees. Between two of them, half under
turf, a low door of dark metal. On it, the family mark. The heir pulls off a gauntlet and lays a bare hand on the
plate. A pause long enough to doubt. Then a lamp above the door wakes, a line of light runs round the hand, and the door
draws back into the hill. Dust and cold air.*

**[Revised (owner decisions, 2026-11-30)]** *Inside, down a short passage: the chamber, dark but for the cradle's
lamps, which come up one by one as if someone were lighting the way. The heir walks in. They stop at the block: their
father's sword standing in it as he left it. Dust on the crossguard; two deep notches near the hilt; dried blood dark
along the fuller; a scorched ring where it entered the block; the core still in the pommel, dark; on the grip wrap, the
dark print of a bare right hand. The heir, gauntlet still off from the door, lays their own hand over the print. Then at the first stasis pod: frost on the window, a shape inside, a silver
gauntlet. (PROPOSAL: Taren's body. The camera stays on the heir's face, not the pod.) The heir lays a hand flat on the
glass. Silence. A long breath.*

*Interaction:* `LAY DOWN YOUR BLADE` *(the heir sets their own sword into the holder's clamps, in front of the father's;
the clamps close; its pale, blank core faces the block).*

*The heir takes off the helm (face shown; fallback: keep it on), looks at the cradle, and lies down in it.*

- **Heir:** "Orren said it would be cold." *[to themself, a breath of humour against fear]* · NEW entry_01

*The cage swings over. The seal clamps close; their lamps come on. The oculus lamp above; a time-lapse from the same
angle: the light through the oculus goes from dusk to night to day to night again. A night and a day. (No card.)*
**[Revised (owner decisions, 2026-11-30)]** *Inside the time-lapse, so that the transfer is seen and not only said:
through the night, a slow band of light passes over the body in the cradle again and again (the cradle mapping the
heir; nothing moves between the blades). Through the day, light leaves the father's pommel, runs along the block to the
clamps and into the blank core of the heir's blade, which darkens and begins to glow, while a second thread of light
runs into the cradle. At the end of the day the father's core dims back to rest. It stays where it is.*

---

## 10. The awakening (src/cine/awakening.gd)
*As now, without the body choice: dark; the clamp lamps; the oculus lamp comes up on the figure in the cradle. A thud:
the seal lets go; the cage swings back; dust. Close: the first breaths, fingers curling, the head lifting toward the
voice.*

- **Lyra:** "Can you hear me?" *[tentative, through old machinery]* · KEEP awakening_01
- **Heir:** "Who are you?" *[hoarse, just woken]* · KEEP awakening_02
- **Lyra:** "Someone who has been waiting a very long time." *[relief held back]* · KEEP awakening_03

*The heir gets up slowly, the way a body does after a night and a day under a machine (existing get-up, a little less
slowed).*

- **Heir:** "What happened here?" *[wary; looking at the block]* · KEEP awakening_04
- **Lyra:** "That depends. What do you remember?" *[careful]* · KEEP awakening_05
- **Heir:** "I remember dying here. But it wasn't me." *[low, unsettled, not dramatic; a pause before 'But']* · KEEP awakening_06

*In the pause before "But": a white flash and under a second of Taren kneeling at the block in red light (existing).
Back to the face.*

- **Lyra:** "Then it worked." *[quiet wonder]* · KEEP awakening_07

*The heir looks at the block, the sword, the pod.*

- **Heir:** "He was here. All this time." *[quiet]* · NEW awakening_08
- **Lyra:** "What he knew, and how he fought. Pieces of what he saw. Not him." *[careful, kind; she has thought about how to say this]* · NEW awakening_09
- **Heir:** "Why are you helping me?" *[still wary]* · NEW awakening_10
- **Lyra:** "He asked me to." *[a beat before; the truth, not all of it]* · NEW awakening_11

**[Revised (owner decisions, 2026-11-30)]** *The chamber's music. The holder lights. Close on the heir's own blade
standing in the clamps: in its pommel, where the core was pale and blank, dark glass, glowing. Behind it, the father's
sword, its own core still in place, resting.*

- **Lyra:** "What his sword kept, yours carries now." *[gentle]* · NEW awakening_12 (text revised 2026-11-30; was "His blade gave yours its core.")

*Interaction:* `TAKE UP YOUR SWORD` *(existing: the heir walks to the holder, closes the hand on the grip and draws it up
out of the clamps).*

*To the door, past a maintenance housing whose lamp catches as the heir passes (existing). The door does not open: the
lamp over it stays red; the heir hauls at the lower bar twice; the bars knock in their brackets; the housing's light
flickers harder (existing).*

- **Lyra:** "The door won't open. That device beside it... it isn't on any of my plans." *[puzzled, then wary; slower after the pause, eyes on the device]* · KEEP witness_call_01

*Interaction:* `WAKE IT` *(existing: a hand on the housing's lid; it slides up). The three-note chime from Generation I's
hall, now close.*

- **Rook:** "Ah. At last. I had begun to suspect the dead were better company." *[dry, unhurried, from the dark]* · KEEP witness_discovery_02
- **Heir:** "What are you?" *[guarded]* · KEEP witness_discovery_03
- **Rook:** "A witness to rather more than I would care to remember." *[wry]* · KEEP witness_discovery_04
- **Rook:** "And rather less than I ought. They cut a good deal out of me before they shut me away." *[lighter than it should be; the smile goes on 'shut me away']* · KEEP witness_discovery_05
- **Heir:** "Who did?" *[direct]* · KEEP witness_discovery_06
- **Rook:** "If I knew, I should be a happier ornament. Lift me out. I weigh very little, and I know this road." *[brisk; 'Lift me out' a request, never an order]* · KEEP witness_discovery_07

*The heir's hand to the prongs; they open; it rises out of the cup (existing).*

- **Lyra:** "I do not know what that is. I do not like not knowing." *[low, to the player]* · KEEP witness_discovery_08
- **Rook:** "The voice in the walls disapproves of me. Good. We shall get on." *[amused]* · KEEP witness_discovery_09
- **Heir:** "Have you a name?" *[a little thrown]* · NEW witness_name_01
- **Rook:** "Rook. That much they left me." *[light, with something under it]* · NEW witness_name_02
- **Rook:** "They set me here to watch that cradle. You are what it kept. Let me see you safely out." *[quiet, curious; 'what it kept' plain, not ominous]* · KEEP witness_chamber_01
- **Rook:** "This door answers to the old seals. So, as it happens, do I." *[brisk]* · KEEP witness_chamber_02

*Rook flies to the lock; his light sweeps it; the bars draw back; the slab rises; daylight (existing). On the stand by
the door hangs a round shield, dented, its boss the family mark: the shield from Generation I.*

- **Lyra:** "That was his, too." *[quiet]* · NEW awakening_13

*Interaction:* `TAKE THE SHIELD` *(existing hook, now the father's shield).*

*The passage, first from ahead, then from behind (existing).*

- **Lyra:** "The doors above you open onto what was a fortress. Walk. Your body remembers how, even if you don't." *[gentle]* · KEEP first_road_01
- **Lyra:** "Tap where you want to go. If something stands in the way, it has been standing there a long time." *[dry]* · KEEP first_road_02
- **Heir:** "There's a keep out there. He saw people taken into it." *[slowly; the memory surfacing as they speak]* · NEW first_road_03
- **Lyra:** "The station under it. That's where he was going. It's the only way out, too." *[plain]* · NEW first_road_04

*At the outer doorway the picture dissolves onto the door in the hillside (existing). Objective (UI): "REACH THE KEEP".*

---

## 11. The walk out (src/ui/explore.gd, src/world/court_route.gd)
*Out of the hillside door: the causeway along the sea cliff, the ravine bridge and its falls, the terrace before the
breach (existing). The region name "The Fallen Courtyard" and the stop marks (existing). Far below, Cairnmouth's
roofs on the shore, smoke rising: home.*

*(optional) At the causeway's high point, if the player stops: Rook drifts up and turns his ring to the sky, where the
Still Stars hang over the sea.*
- **Rook:** "Still the same sky. I'd hoped someone would have done something about that." *[dry; then he looks up a moment too long]* · NEW w_courtyard_sky_01 (optional)

Remarks follow the existing companion rules (at most two per stop, once per save; chatter setting).

### Stop 0: The Breach (checkpoint)
Prompt (UI, existing): "The outer wall has fallen in on itself. Something in garrison plate still walks its rounds."
- **Lyra:** "Those statues were kings once. People prayed to them. Some of them answered." *[low]* · KEEP courtyard_0_01
- **Rook:** "So this is what became of the outer court. It had a grander name when it stood. I forget it. Mercifully." *[surveying]* · KEEP w_courtyard_approach_01

Record found (UI): "Defaced King" (existing text).

*Fight: a Hollow Soldier turns off its round. The first fight is the lesson (existing ten steps, UI only). Then the real
fight. Over the first body the road leaves lying: the camera holds while a slow light comes up inside its chest;
Rook goes over to it (existing).*
- **Lyra:** "Look beneath the armour. There's still light. Something was keeping it alive." *[uneasy, precise; slows on 'still light']* · KEEP courtyard_1_01

*The heir crouches; a gauntleted hand moves the soldier's broken visor aside, looks, and puts it back. No line.*

(optional, legacy journeys only) Secret "The Cycle Count":
- **Lyra:** "That mark was not there the first time. Or you could not see it. I cannot tell which is worse." *[unsteady; the second sentence slower]* · KEEP sx_cy_cycle_count_01 (optional)

### Stop 1: the path divides
Prompt (UI, existing): "Beyond the rubble the path divides." Choose "The Guardhouse" (chest) or "The Rampart Stair"
(fight) (existing).
- **Rook:** "Garrison issue. Somebody counted every piece out. I have a terrible feeling it was me." *[dry, peering in; the last clause rueful, not comic]* · KEEP w_courtyard_chest_01 (first chest)

Record "Garrison Roll" (existing text).

### Stop 2: The Barbican
Prompt (UI, existing): "A banner still flies on the barbican. Someone is standing under it, at attention."
- **Lyra:** "It salutes before it strikes. Somebody drilled it. The drill is all that is left." *[precise, unsettled; flat and slow on the last sentence]* · KEEP courtyard_2_01

*Fight: the Banneret, who salutes and steps forward (existing).*

(optional) Secret "The Relief Order" (the tilted flagstone). Record text revised: the order relieves "Sergeant Hal
Brannock of the outer gate, his term of one winter being served". Nobody carried it the last hundred paces.
- **Lyra:** "That one has been lifted before. Often, and carefully." *[quiet]* · KEEP sx_cy_loose_stone_01 (optional)

Record "The Standing Banner" (existing).

### Stop 3: the winch-house (checkpoint)
Prompt (UI, existing): "A winch-house stands beside the inner gate. Its chain is rusted but whole."
- **Lyra:** "The winch should hold. Strange how much of their work still does." *[matter of fact, then quieter; curious, uneasy]* · KEEP courtyard_3_01
- **Rook:** "That gate once bore the banners of thirteen kings. Now look at it. Eternity has a peculiar sense of humour." *[dry]* · KEEP w_courtyard_gate_01

*As the heir passes behind the winch drum: a memory, not a flashback reel. Two seconds, red-black night, from low behind
the same drum: a line of people in plain village clothes walking between hollow soldiers toward the inner gate. Nobody
struggles. A child at the end of the line looks back. A silver gauntlet on the stone in the foreground: Taren's. Back
to day. The heir has a hand on the drum where his was.*
- **Lyra:** "You remembered something this time, didn't you?" *[close, intimate]* · KEEP rebirth_2_01 (moved here from the death greetings)
- **Heir:** "He hid here. They walked them past in a line. Nobody fought." *[quiet, shaken]* · NEW courtyard_3_02

Choose "Turn the Winch" (the gate stays open behind) and, with it open, "The Well" (chest) (existing). Record "Winch
Housing" (existing).

### Stop 4: The Gate Passage
Prompt (UI, existing): "The gate passage. It is narrow, and it is occupied."
- **Lyra:** "That one was built to break gates. When it swings, move aside." *[quick, low; plain advice]* · KEEP courtyard_4_01
- **Rook:** "They built the passage narrow so that one man could hold it. Nobody asked which man." *[flat]* · KEEP w_courtyard_passage_01

Choose the fight (the Rampart Breaker or the Gate Colossus) or "The Murder Hole" (chest) (existing).

(optional) Secret "A Charcoal Sketch" (a spring under a hanging tree; it unlocks a Blackwood secret).
- **Lyra:** "Not of here. Somebody wanted that place found again. Keep it." *[curious, quick; 'Keep it' firm]* · KEEP sx_cy_charcoal_sketch_01 (optional)

Record "Breaker's Harness" (existing).

### Stop 5: the chapel alcove (checkpoint)
Prompt (UI, existing): "A chapel alcove survives against the keep wall. A single candle burns."
- **Lyra:** "Rest. That candle is not a candle, but it will not hurt you." *[soft]* · KEEP courtyard_5_01
- **Rook:** "A candle three hundred years alight. In my day we called that a miracle. We were paid to." *[dry]* · KEEP w_courtyard_candle_01

*Interaction (existing):* `KNEEL` *("Rest a moment. Wounds close."). Record "The Candle That Is Not" (existing).*

(optional, after the Sentinel, returning) Secret "The Second Candle":
- **Lyra:** "I did not light that one. I want that understood." *[uneasy]* · KEEP sx_cy_second_candle_01 (optional)

### Stop 6: The Inner Ward and the Ashen Sentinel
Prompt (UI, existing): "The inner ward. He is standing exactly where he was posted."

*Across the ward, under the keep, the inner gate: shut, a heavy iron leaf with a lock-plate lit faintly blue. Before it,
at attention, the Ashen Sentinel. Embers drift from the gatehouse.*
- **Lyra:** "He is still at his post. Nobody ever told him the war was over." *[sad]* · REVISE courtyard_6_01 (was "...He has not been told that there is nothing left behind him.")
- **Heir:** "The station's behind him. He was standing there then, too." *[low; the father's memory]* · NEW courtyard_6_02

*A bell (existing).*
- **Rook:** "He does not speak any more. Whatever he guards, he guards it with the blade." *[quiet]* · KEEP w_sentinel_approach_01

*The reveal (existing): the camera shows him; he roars, a guardian's effort sound, no words; his name: "THE ASHEN
SENTINEL". He salutes, fist to chest, before he lifts the blade.*

*The duel: three phases (existing rules). Phase subtitles (UI):*
- *at 50%:* "The Sentinel's armour splits. Embers pour from the seams." (existing)
- *at 22%:* "He plants the blade and stands to attention one last time." (revised; was "...and speaks the oath of the gate
  one last time.")

*A later attempt after a defeat: the intro card (existing, "The Ashen Sentinel / Warden of the Fallen Courtyard / A gate
sergeant. They told him the post was for one winter.") and, the first time only:*
- **Rook:** "Again, then. Take your time. Watch his blade." *[low, steady; encouragement, not mockery]* · KEEP sentinel_retry_01

*Victory. No last words. He goes down on one knee, plants the blade, and lays his right fist on his chest: the gate
salute. The light under his plate goes out. A small brass recorder at his collar clicks and speaks.*
- **Archive:** "Record incomplete. Observer lost. Memory retained." *[calm, broken cadence; equal weight on each pair]* · KEEP sentinel_memory_01
- **Archive:** "Subject: gate sergeant. Forty-one years in service. Volunteered. Term promised: one winter." *[even, a clerk reading; a small gap before 'one winter']* · KEEP sentinel_memory_02
- **Lyra:** "They were people. All of them." *[quiet, not a lecture; then silence]* · KEEP sentinel_memory_03

*2.6 seconds of silence (existing). His elegy begins.*
- **Rook:** "One winter, they told him. I believe I wrote that order down. I hope I argued." *[troubled, a memory returning]* · KEEP w_sentinel_victory_01

*(optional, only if the Relief Order was found) Interaction:* `RELIEVE HIM`. *The heir kneels and puts the oilcloth
packet under his gauntlet.*
- **Heir:** "Sergeant. You're relieved." *[plain; no ceremony in the voice]* · NEW sentinel_relief_01 (optional)

*The victory screen (existing: experience, gold, shards, loot such as "Sentinel's Burden").*

---

## 12. The waystation (new scene)
*The lock-plate on the inner gate goes dark with him; the iron leaf swings in. Stairs down under the keep. Below: a
long white hall, clean and old, lit by lamps that never went out. Benches in rows. Numbered collars on hooks. Couches
with padded straps and a ring of fine needles at the head ("quieting couches"). A rail-cart line running into a
tunnel; over its mouth, cut in the stone, "BLACKWOOD HOLDING". In the dust between the benches: footprints, many, fresh.
A child's shoe. Rook drifts ahead, his light working over everything, and stops at a terminal of dark glass.*
- **Rook:** "A waystation. People came in at that end, and went on by cart." *[quiet; for once nothing clever]* · NEW station_01

*Interaction:* `READ THE RECORD` *(Rook settles against the terminal; his ring turns; the glass lights).*
- **Archive:** "Consignment record. Wenmere, Callow, Stayne. Three hundred and twelve persons. Forwarded: Blackwood Holding." *[the same clerk; no weight on anything]* · NEW station_02
- **Heir:** "The villages he asked about." *[barely aloud]* · NEW station_03
- **Archive:** "Latest consignment: Harrowby. Thirty-eight persons. Forwarded eleven days ago." *[the same]* · NEW station_04
- **Lyra:** "Eleven days. They're still doing it." *[shaken; the steadiness goes out of her]* · NEW station_05
- **Heir:** "Then some of them could still be alive." *[a decision, not a hope]* · NEW station_06
- **Lyra:** "If they are, they're in the Blackwood." *[recovering; precise again]* · NEW station_07
- **Rook:** "The old royal forest. I know the road, and I've never liked it." *[dry, low]* · NEW station_08
- **Heir:** "And whoever sends them?" *[cold]* · NEW station_09
- **Lyra:** "Every road in this kingdom ends at him. Start with the forest." *[firm; she means both halves]* · NEW station_10

*A beat. Then, more gently:*
- **Lyra:** "There's a stair at the back. Someone's been waiting at the bottom of it." *[warm, a smile in it]* · NEW station_11
- **Heir:** "Orren." *[relief cracking through]* · NEW station_12

*The stair down, narrow, cut in the cliff; candle smoke and the sound of a hammer below.*

---

## 13. The Lamphouse: Orren (end of Chapter I)
*Region card (UI, existing): "The Fallen Courtyard / Its guardian is ended. / The road to The Blackwood is open." /
[Rest].*

*The Lamphouse: a vaulted chamber in the cliff, the sea through a slot of window, the undying lamp in a niche, the
Crown-fed furnace, anvils, racks of blades with their cores laid out on cloth, armour on stands, a waterwheel lathe,
benches of governors and valves (art plan). The walk-in (existing: the room wide, then over the heir's shoulder to
Orren). Orren at the anvil with his back to the stair. He hears the step, and stops hammering, and does not turn round
for a moment. Then he does. A long look. He puts the hammer down.*
- **Orren:** "Look at you. Still in one piece." *[gruff; the relief gets out anyway, half a laugh]* · NEW orren_meet_01
- **Heir:** "Mostly." *[the first easy word in the chapter]* · NEW orren_meet_02
- **Orren:** "Come here. Let's see what you've brought me." *[a craftsman sizing up a job, to hide everything else]* · REVISE orren_intro_01 (TRIM: "So you're the one she woke." removed)

*He takes the sword in both hands, turns it to the light, and stops at the pommel.*
- **Orren:** "I set that core in blank. Look at it now." *[quiet; the joke gone]* · NEW orren_meet_03 (text revised 2026-11-30; was "That's his core. In the blade I made you."; the father's core never left his sword)
- **Orren:** "That core's older than my whole line. Mind you don't drop it." *[dry; 'Mind you' a plain warning, not a joke]* · REVISE orren_intro_02 (was "That sword's older than my whole line...")
- **Orren:** "Twenty-two years mending that thing for her. You'd better have come out right." *[back to gruff; 'for her' slips out]* · NEW orren_meet_04
- **Heir:** "Her. The voice. Who is she?" *[sharp]* · NEW orren_meet_05
- **Orren:** "Someone who asked to tell you herself. I gave my word." *[steady, not unkind; he does not like it]* · NEW orren_meet_06

*The lamp in its niche brightens a little.*
- **Lyra:** "Thank you, Orren." *[soft; from the lamp, not the air]* · NEW orren_meet_07
- **Orren:** "Aye. Don't leave it too long." *[to the lamp, gruff; an old argument]* · NEW orren_meet_08
- **Heir:** "Harrowby's people were sent to the Blackwood." *[flat, already moving on]* · NEW orren_meet_09
- **Orren:** "Then you'll not go in that plate. My grandad burned charcoal on the edge of that wood. Nothing in there fights fair." *[practical, worried, hiding it]* · NEW orren_meet_10
- **Orren:** "Bring me shards and coin. Your armour remembers its shape. I just remind it of its shape." *[matter of fact]* · KEEP orren_intro_03

*The forge and the shop open (existing UI).*

*When the player first leaves the forge for the road map: at the sea door, the heir stops and looks back up the stair.*
- **Heir:** "Harrowby first. Then him." *[low, certain]* · NEW chapter1_close_01
- **Lyra:** "Those memories aren't orders. You don't owe the dead your future." *[close, intimate]* · KEEP rebirth_5_01 (moved here from the death greetings)

*Objective (UI): "THE BLACKWOOD · FIND THE HOLDING". End of Chapter I.*

### Optional at the Lamphouse in Chapter I
Later visits, at most once per two fights (existing rule):
- **Orren:** "A fine blade's no use if you don't know how to care for it." *[to the work, not the knight; plain]* · KEEP orren_idle_01 (optional)

New optional conversation with Orren, "The Warden" (Lamphouse menu, once):
- **Heir:** "What was he like? Not the stories." *[quiet]* · NEW orren_talk_warden_01 (optional)
- **Orren:** "Late for everything but a fight. He'd bring me broken things and say they'd do better with me." *[fond]* · NEW orren_talk_warden_02 (optional)
- **Heir:** "He left me with your da for a fortnight." *[not a complaint; a fact they have carried]* · NEW orren_talk_warden_03 (optional)
- **Orren:** "Aye. My ma kept your place at the table for a year." *[gently; then back to the work]* · NEW orren_talk_warden_04 (optional)

Rook's sanctuary conversations (existing system; available from now):
- "On Old Weapons":
  - **Heir:** "This sword. They say it is enchanted." *[doubtful]* · KEEP w_talk_sword_01 (optional)
  - **Rook:** "It is a tool nobody remembers how to make. That is all an enchantment has ever been." *[dry]* · KEEP w_talk_sword_02 (optional)
  - **Rook:** "Keep it clean. It will outlast us both, and it knows it." *[wry]* · KEEP w_talk_sword_03 (optional)
- "The Voice in the Walls":
  - **Rook:** "Our voice in the walls says she has waited a very long time. Ask her how she knows how long." *[needling]* · REVISE w_talk_lyra_01 (was "Your Lyra says..."; her name is not known yet) (optional)
  - **Lyra:** "I counted." *[cool]* · KEEP w_talk_lyra_02 (optional)
  - **Rook:** "From inside? One cannot count from inside. I tried." *[dry]* · KEEP w_talk_lyra_03 (optional)
  - **Lyra:** "Then we counted differently. I had something to wait for." *[quiet, firm]* · KEEP w_talk_lyra_04 (optional)
- "The Smith":
  - **Heir:** "Orren does not trust you." *[even]* · KEEP w_talk_smith_01 (optional)
  - **Rook:** "Sensible. His line kept the old craft alive by trusting nothing they couldn't take apart." *[approving]* · REVISE w_talk_smith_02 (was "...by trusting nobody in a mask.") (optional)
  - **Rook:** "I should like him, if he would stop looking at my seam." *[dry]* · REVISE w_talk_smith_03 (was "...at my rivets.") (optional)
- "Thirteen Kings" (after the Courtyard):
  - **Heir:** "Thirteen kings. Did you know them?" *[curious]* · KEEP w_talk_kings_01 (optional)
  - **Rook:** "I knew eleven. One died too early to matter. One I have been made to forget." *[dry]* · KEEP w_talk_kings_02 (optional)
  - **Heir:** "Which one?" *[direct]* · KEEP w_talk_kings_03 (optional)
  - **Rook:** "If I could tell you that, they would have done poor work." *[wry]* · KEEP w_talk_kings_04 (optional)
- "They Were People" (after the Courtyard):
  - **Lyra:** "They were people. Every one you have cut down." *[quiet]* · KEEP w_talk_people_01 (optional)
  - **Rook:** "They were volunteers. That is worse, and she knows it." *[flat]* · KEEP w_talk_people_02 (optional)
  - **Lyra:** "They were lied to." *[sharp]* · KEEP w_talk_people_03 (optional)
  - **Rook:** "They were. By persons like me, in rooms like this. I merely wrote it down neatly." *[unsparing]* · KEEP w_talk_people_04 (optional)
- "Coming Back" (w_talk_return_01 to _03): **cut** ("I die, and I wake here" makes ordinary deaths part of the story).

Journal (UI, text revised; see `STORY_COMPARISON.md`):
- "The Relief of the Gate" (Lyra): "The Sentinel was promised one winter and kept three hundred years. Gather what the
  Courtyard still records of his posting, so that someone can finally say he is relieved." Done text: ""Sergeant. You
  are relieved." Nobody answers. Lyra is quiet for a while afterward."
- "What the Courtyard Hid" (Lyra): unchanged.

### Defeat anywhere in Chapter I (not part of the story)
The knight's fall, fade, "YOU HAVE FALLEN" / "Your journey is not yet over." / "RETRY FROM CHECKPOINT" or "RETURN TO
MAIN MENU" (existing UI). No line is spoken. The old greetings after a death (rebirth_0_01, _1_01, _3_01, _4_01) are
no longer played; rebirth_2_01 and rebirth_5_01 are kept and moved (above).

### Lines removed from Chapter I
| Id | Line | Why |
|---|---|---|
| sanctuary_return_01 | "You came back by the door this time. I prefer it." | "this time" has nothing to refer to; replaced by the reunion |
| sanctuary_return_02 | "There is a smith here. He does not trust you..." | the heir has known Orren all their life |
| gen1_close_f_01, _02 | "Her name disappeared..." | the father is always a man |
| witness_discovery_01 | "Wait. Under the fallen plinth..." | fallback for old saves only; not in a new journey |
| rebirth_0_01, _1_01, _3_01, _4_01 | the death greetings | ordinary deaths are not canon |
| w_talk_return_01 to _03 | "I die, and I wake here..." | same |

---

## 14. The nineteen points of section 16, and where each is answered
**[Revised (owner decisions, 2026-11-30)]** Points 3, 4, 8, 9, 10, 11 and 12 updated.
| # | Point | Where it is answered |
|---|---|---|
| 1 | Humanity's ancient pursuit of immortality | Section 1: opening_01 to _04 ("Then men became gods"; "bodies that could not grow old") |
| 2 | The history of Vaelora without every secret | Section 1: opening_05/_06, gen1_open_01 to _03 (the fall, three hundred years, a steward left with the machines, villages silent). The fleet, the shield and the safeguards are not mentioned. |
| 3 | The father's personal motivation | Sections 1 and 2: the letter (gen1_letter_01, unvoiced), the villages (gen1_throne_01), "And Lyra. A Crownwright." and "Where is she?" (gen1_sister_01, _03); Section 11 stop 3: he followed the taken to the Courtyard |
| 4 | His connection to Lyra, not every detail | Sections 1, 2, 4: a letter carried for a year, written to "Taren", signed "L.", warning him off and asking after his child ("Kiss the little one for me"): she knows him and his child well and fears for him; at the throne she is the question he ends on; the panel "LYRA, CROWNWRIGHT 3RD GRADE — INTEGRATED": not dead. That is why he cares, shown. Not said (owner): that she is his sister, that she is the heir's aunt, that the voice in the Engine is hers (Section 5: the voice names neither of them), where she is, what "integrated" means. All of it lands in the Cathedral of Ash. |
| 5 | Why he confronts the Monarch | Section 2 (the villages, his sister) and section 4 (the records: "The count is behind that seal") |
| 6 | Why he cannot defeat the Monarch permanently | Section 4: he beats him; the throne's light runs into the Monarch and closes the wound; monarch_restored_01 "I am not the thing that is keeping me." Then gen1_kneel_01 "He could not end the Monarch." |
| 7 | What physically causes his death | Section 4: the Monarch's thrust under the arm, the bloodied gauntlet, the trail on the deck; Section 5: he kneels and dies of the wound, the hand slipping from the hilt |
| 8 | What he leaves behind | Section 5: his sword in the block, his bare hand on the grip, the light gathering in its pommel ("Keep your hand on it. It will keep what you know. For your child."; gen1_kneel_02); Section 9: the sword as he left it, every mark kept; the time-lapse shows the record copied into the heir's blank core; Section 10: "What his sword kept, yours carries now." (awakening_12), the shield ("That was his, too."), the memory flashes; Section 13: "I set that core in blank. Look at it now." |
| 9 | Why twenty-two years pass | Section 6: hidden and trained (gen1_years_01); three wordless shots: the child at the forge door, the youth in the road watch, the heir leaving their own child; "The machine would give what he left only to a grown heir" (gen1_years_02); Section 13: "Twenty-two years mending that thing for her" (orren_meet_04); optional "The Warden" talk (the fortnight; the place kept at the table). Full account: `TIMELINE.md` 10.4 |
| 10 | How his child enters the Inheritance Engine | Section 9: the buried door opens to the heir's bare hand (as the Gate Hall's door opened to Taren's); they lay their own blade, with its blank core, in the clamps and lie in the cradle themselves ("Orren said it would be cold."); a night (the cradle maps them) and a day (the record runs from the father's pommel into the heir's blade and into the cradle) pass on screen |
| 11 | Why the inherited memories matter | Section 10: "I remember dying here", "What he knew, and how he fought. Pieces of what he saw. Not him." (what the block could read through his hand, and nothing more); first_road_01 (the body remembers how to fight); first_road_03 (he saw people taken into the keep); Section 11 stop 3 (the memory at the winch-house) and stop 6 ("He was standing there then, too") |
| 12 | Why Lyra helps | Section 10: "He asked me to." (awakening_11), backed by Section 5, where the player saw a voice help him and heard his last words to it ("Tell them I'll be late home."); her own reasons, and who she is, stay hidden |
| 13 | Why Rook is found in the chamber | Section 10: "They set me here to watch that cradle" and "This door answers to the old seals. So, as it happens, do I.": he is there because he opens the lockdown. Who set him there and why the door is locked are kept for later (his secret). The chime links him to the sealing for the attentive player. |
| 14 | Why the player leaves the chamber | Section 10: the way in is sealed; "It's the only way out, too" (first_road_04); and the father's memory of the keep (first_road_03); objective "REACH THE KEEP" |
| 15 | What the player is searching for throughout the Courtyard | The station under the keep, where the taken were led (first_road_03/_04, courtyard_3_02, courtyard_6_02). Along the way: that the guardians were people (courtyard_1_01, courtyard_2_01, the records, the Relief Order) |
| 16 | What the Ashen Sentinel protects | Section 11 stop 6: the inner gate to the station under the keep (the visible gate and lock-plate; "The station's behind him."); his record: a volunteer for one winter, never relieved |
| 17 | What defeating him accomplishes | Section 11: the gate opens (the lock-plate goes dark with him); section 12: the waystation and its records (the three villages, Harrowby eleven days ago, "Forwarded: Blackwood Holding"); the stair to Orren; and he is relieved |
| 18 | Why the player visits Orren | Section 12: "Someone's been waiting at the bottom of it." / "Orren."; Section 13: he raised them, he made their blade and mended the Engine, he knows the Blackwood and can arm them for it |
| 19 | What motivates the journey into the Blackwood | Sections 12 and 13: thirty-eight people taken eleven days ago, possibly still alive, "If they are, they're in the Blackwood"; "Every road in this kingdom ends at him. Start with the forest."; "Harrowby first. Then him."; objective "THE BLACKWOOD · FIND THE HOLDING" |

Not revealed in Chapter I, on purpose: that Lyra is Taren's sister; that the voice is Lyra and is the heir's aunt; what the Crown is and why it takes
people; the fleet and the shield; House Marrek's office and the safeguards; Rook's part in the lockdown; why the Monarch
fears the family.

---

## 15. Line counts and recording (Chapter I)
**[Revised (owner decisions, 2026-11-30)]** Recounted after revision 2: the letter is now an unvoiced insert (TEXT), so
there is one NEW line fewer; Lyra and Taren have slightly fewer characters. Nothing is to be recorded until the owner
has reviewed the full dialogue.

Counted by script from this document (every spoken line above, optional ones included). Characters are the spoken
words only, which is what the recording service bills; a knight line is counted once per body.

| Tag | Script lines |
|---|---|
| KEEP | 83 |
| REVISE | 9 (one of them, orren_intro_01, is a trim that may be cut from the existing take) |
| NEW | 50 |
| Split | 1 (the arrival line: male KEEP gen2_arrive_m_01, female REVISE gen2_arrive_f_01) |
| TEXT | 1 (the letter, shown, not spoken; NEW again if the owner wants it voiced: +1 Lyra line, 108 characters) |
| Total | 144 (143 spoken) |

Characters to record, by voice:

| Voice | NEW lines | NEW chars | REVISE lines | REVISE chars | Total | of which optional |
|---|---|---|---|---|---|---|
| Narrator (designed C) | 0 | 0 | 3 | 233 | 233 | 0 |
| Forgotten Monarch (designed B) | 1 | 55 | 0 | 0 | 55 | 0 |
| Taren, the father (male knight D) | 4 | 124 | 0 | 0 | 124 | 0 |
| Heir, male (designed D) | 18 | 566 | 0 | 0 | 566 | 100 |
| Heir, female (undecided) | 18 | 566 | 1 | 48 | 614 | 100 |
| Lyra (designed B; machine edge) | 13 | 570 | 1 | 63 | 633 | 0 |
| Rook (designed C) | 4 | 229 | 3 | 236 | 465 | 311 |
| Archive (Knox) | 2 | 186 | 0 | 0 | 186 | 0 |
| Orren (Barrett, Scottish brogue) | 8 | 495 | 2 | 105 | 600 | 145 |
| **All voices** | **68 takes** | **2,791** | **10 takes** | **685** | **3,476** | **656** |

- If orren_intro_01 can be cut from its existing take, Orren's total falls by 44 characters.
- The female knight's KEEP lines (9 lines, 198 characters) must also be recorded once she is cast, because her present
  takes are the placeholder voice. Her Chapter I total is then 812 characters.
- On the owner's ElevenLabs plan this is well inside the monthly allowance (`docs/SPENDING_LOG.md`: 51,710 characters a
  month); retakes at a natural pace have run at about 2 percent of a batch. Nothing is to be recorded until the
  owner approves this script.
- Per-line counts are in `CHAPTER1_IMPLEMENTATION_PLAN.md`, section 3 (written before revision 2: the eight changed lines listed in `STORY_REVISION_2_SUMMARY.md` need their counts refreshed there).
