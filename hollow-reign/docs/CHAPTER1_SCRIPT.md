# Hollow Reign: Chapter I script

Version 3, 2026-11-30 (story revision 3). **Canon for Phone Test 04.** Phone Test 03 keeps the chapter that is in the
build (`data/dialogue.json` is unchanged). Nothing in this version has been recorded, and nothing is to be recorded until
the owner has listened to the voice picks (`docs/VOICE_SELECTION.md`). The text before this revision is in
`docs/archive/CHAPTER1_SCRIPT_v3.md`; what changed is in `docs/STORY_REVISION_3_SUMMARY.md`. Canon: `STORY_BIBLE.md`,
`TIMELINE.md`, `CHARACTER_BIBLE.md`.

From pressing **New Legacy** to the Lamphouse after the Ashen Sentinel, in the order the player experiences it. The
structure is kept: the five Generation I beats, the years, the choice, the arrival, the door and the cradle, the
awakening, the seven Courtyard stops, the Sentinel and his record, the waystation, the Lamphouse and Orren.

**The standard this script is held to.** People sound like people: they joke, disagree, are afraid and angry, and
sometimes say nothing. Every scene has a purpose, stated at its head. Every major cinematic carries a meaning, stated
too. The player needs no dictionary (section 15).

## How to read the lines
- Every spoken line: **Speaker:** "line" *[delivery]* · TAG id. The tag compares the words with `data/dialogue.json` (what
  Phone Test 03 plays and what has been recorded):
  - `KEEP`: the line is in `data/dialogue.json` with these exact words.
  - `CHANGED`: the line is in `data/dialogue.json` with different words.
  - `NEW`: the line is not in `data/dialogue.json`.
  - `TEXT`: words shown on screen, not spoken.
- Whether a line needs a new recording is a separate question (a voice can change while the words do not); it is
  answered line by line in **Lines to record** at the end.
- **Heir** lines are spoken by the player's knight: **Corran** (male voice E) or **Elin** (female voice D). Every heir
  line needs a take in each voice.
- **Taren** is always male, voice D, in every playthrough.
- **Lyra** is subtitled **Voice** until the Cathedral of Ash (Generation II). Her voice has the stronger machine edge
  throughout Chapter I.
- **Archive** is the automated record system. (optional) marks lines the player may never hear.

---

## 0. The title screen
The title, "HOLLOW REIGN", over the menu. The player presses NEW LEGACY. Nothing is asked. The family theme begins on
its first bar as the screen goes to black.

---

## 1. Generation I, beat 1: the road
*Purpose: the world in six lines (immortal kings, their fall, a steward, villages going silent), and why this man is
walking: a letter.*

*Dawn on the headland above the sea. Far off, small on the worn switchback road, a knight in weathered silver with a
round shield: Taren Marrek. Ahead, the Ring-Gate: forty standing stones a hundred metres high in a ring on the clifftop,
whole, the pale citadel rising inside it; below, the outer fortress stacked down the cliff, its bronze-beamed bridges
over the gorge. A banded gas giant hangs low in the day sky, the thin straight line of the orbital ring across it; high
up, a faint cluster of stars that does not fade with the dawn. Nobody remarks on them.*

Card: "VAELORA · THE FIRST OATH".

*Six designed shots of the climb, one to a line or so of the narration.*

- **Narrator:** "Once, men begged the gods to spare them from death." *[slow, grave]* · KEEP opening_01
- **Narrator:** "Then men became gods." *[quiet awe]* · KEEP opening_02
- **Narrator:** "They built bodies that could not grow old. Thrones that could not be inherited. Kingdoms that could not escape them." *[measured]* · KEEP opening_03
- **Narrator:** "Eternity did not save them from the people they ruled." *[harder, level; no rise at the end]* · KEEP opening_04
- **Narrator:** "Their crowns fell. For three hundred years, we believed ourselves free." *[elegiac; a breath after 'fell', almost warm on 'free']* · KEEP opening_05
- **Narrator:** "We were wrong." *[near whisper]* · KEEP opening_06

*Shot 6, the court between the ring's feet. Banners up, fires in braziers, two living guards in the Steward's blue.
Petitioners wait on benches: a farmer with a hat in his hands, a woman with a sleeping child. Taren walks past them.*

- **Narrator:** "A steward was left to keep their machines running." *[slow, grave]* · CHANGED gen1_open_01
- **Narrator:** "Harvests failed and were mended. Villages fell silent and were forgotten. Upon the throne, nothing changed." *[measured]* · KEEP gen1_open_02
- **Narrator:** "One warden of the low road dared to ask what such permanence had cost." *[quieter]* · KEEP gen1_open_03

*At the gate Taren stops. He takes a folded letter from a case at his belt. It has been folded and unfolded many times;
the creases are soft. Insert, close: a woman's quick, slanted hand, legible for as long as it takes to read twice.*

- **Letter (insert, not spoken):** "Taren. They aren't moving the villages. They're taking them. Don't come here. Kiss the little one for me. L." · TEXT gen1_letter_01

*He reads it again, though he knows it. He folds it, puts it away, and looks up at the gate. Fade.*

---

## 2. Generation I, beat 2: before the throne (the Gate Hall)
*Purpose: show what the Monarch was (a ruler who remembers a petitioner's father and built him a bridge) and what he
is; establish Lyra as the reason Taren came, without saying who she is to him.*

*The Gate Hall at its height: pale stone, clerestory daylight, tall ink-blue hangings, the throne before an opening to
the sky with the planet in it. The Monarch sits, still: gaunt, bare-faced, a thin gold circlet. Taren walks the length
of the hall. Halfway, he takes off his helm and carries it under his arm (fallback: visor raised, face in shadow). The
Monarch's music, low.*

- **Monarch:** "Warden of the low road. Your father stood where you are standing, once, about a bridge. I had it built." *[courteous, unhurried; he remembers, and wants Taren to know that he remembers]* · NEW gen1_monarch_01

*Taren does not answer that. A beat.*

- **Taren:** "Three villages have fallen silent. Their names are struck from your records." *[level, not afraid]* · KEEP gen1_throne_01
- **Monarch:** "Their silence has bought another winter for thousands." *[regal, unhurried]* · KEEP gen1_throne_02
- **Taren:** "You speak of people as though they were coin." *[hard]* · KEEP gen1_throne_03
- **Monarch:** "A ruler must count what others refuse to count." *[patient]* · KEEP gen1_throne_04
- **Taren:** "And Lyra. One of your engineers. Your record says she died in your lower works." *[lower; this is why he came; her name costs him something]* · NEW gen1_sister_01

*The Monarch looks at him for a long moment. It is the first time anything crosses his face.*

- **Monarch:** "She was clever. Clever people find the edges of things." *[almost regret; then nothing]* · NEW gen1_sister_02
- **Taren:** "Where is she?" *[quiet, very hard]* · NEW gen1_sister_03

*Silence. The Monarch does not look away, and does not answer.*

- **Monarch:** "Show the warden to the gate." *[bored, final]* · KEEP gen1_guard_01

*The guardian leaves the wall, walks out and turns to face Taren. Taren puts his helm back on.*

---

## 3. Generation I, beat 3: the Royal Gatekeeper (playable)
*Purpose: the first lesson in the sword, and the moment Taren chooses not to be put out.*

A real duel in the hall. The two teaching prompts (UI): "HOLD YOUR SHIELD UP · OR SWIPE INTO THE BLOW TO TURN IT" and
"HE IS OPEN · SWIPE ACROSS HIM TO CUT". A loss fades and the duel restarts (not part of the story). No lines.

---

## 4. Generation I, beat 4: the records, the clash, the wound (playable, then cutscene)
*Purpose: the man cannot be killed by a blade; the records say Lyra is "integrated", not dead; the family's mark is on
the Monarch's door, and opens to Taren's blood.*

*Taren walks to the sealed records, a lit panel in the hall wall. Beside it is a narrow door. Insert as he passes it:
on its lintel, worn almost smooth, the mark of House Marrek, the same emblem as his shield's boss. He sees it. He does
not understand it.*

- **Taren:** "The count is behind that seal. I did not climb this far to be told the sum." *[moving already]* · KEEP gen1_records_01
- **Monarch:** "Then you climbed for nothing." *[rising]* · KEEP gen1_records_02

*The Monarch rises and comes down himself. A real duel. The story takes it on a cut the player lands, once a few have.
That cut is the cutscene's first frame:*

*Taren's blade goes in under the Monarch's guard. The Monarch drops to one knee. Silence; the music stops. Behind him
the throne's ring brightens; light runs from it along the floor and into the seams of his armour, and along the fine
seams at his jaw and the backs of his hands. The wound closes. He stands, slowly, as a tired man stands.*

*Meaning: the problem is not the man. Everything the family does later follows from this.*

- **Monarch:** "You see the difficulty. I am not the thing that is keeping me." *[rising, almost apologetic]* · KEEP monarch_restored_01

*One thrust, unhurried, through the gap under Taren's raised arm. (Remember the angle: in Generation III the same thrust
stops a finger short.) Close: Taren's gauntlet comes away from his side, dark and wet. He staggers back against the
records panel; the panel cracks and opens. Insert, the panel's text, legible for three seconds:*

`WENMERE · CALLOW · STAYNE — CONSIGNED`
`LYRA, CROWNWRIGHT 3RD GRADE — INTEGRATED`

*Taren's breath. He does not know what "integrated" means. He knows it is not "dead". He drags off his right gauntlet,
presses the bare, bloody hand to the narrow door's mark, a line of light runs round the hand, and the door gives. He
throws himself through.*

- **Monarch:** "Enough. Seal the hall." *[cold; to someone unseen]* · KEEP gen1_seal_01

*A three-note chime answers from somewhere in the hall (Rook's chime; the player hears it again when he wakes). The slab
comes down.*

---

## 5. Generation I, beat 5: the fall (the Engine chamber)
*Purpose: the inheritance is made, on screen and in plain terms; a voice that knows his child; his death.*
*Meaning: a man who cannot win chooses what his death will leave, and leaves it for a child he will not see again.*

*Inside: a chapel of stone ribs and old bronze: the cradle under its cage, the block on its plinth, two stasis pods in
the bays, a grille in the wall. Taren comes through with the hall's light behind him; the slab drops at his heels and
the bars run across it; red alarm light. He is holding his side.*

- **Monarch:** "You have done nothing but leave this burden to another." *[through the door; almost pity]* · KEEP gen1_seal_02

*Taren crosses the room, leaving a dark trail on the deck, to the block. He turns back to the door, sword up.*

- **Taren:** "Then another will come better prepared." *[failing, certain]* · KEEP gen1_seal_03

*Silence. Then the grille crackles. A light behind it, weak.*

- **Lyra (Voice):** "Warden. Here." *[the machine edge heavy and broken, as if through water; barely a voice; afraid of being overheard]* · NEW gen1_engine_01

*He turns his head toward the grille.*

- **Taren:** "Who's there?" *[weak; wary even now]* · NEW gen1_engine_02
- **Lyra (Voice):** "Quietly. He's at the door. Put your sword in the block." *[urgent, low; holding herself together]* · NEW gen1_engine_03
- **Taren:** "Why?" *[barely; the old stubbornness, even now]* · NEW gen1_engine_05
- **Lyra (Voice):** "It will keep what you know. Keep your hand on it. For your child." *[fast, then steady; breaking on 'child']* · NEW gen1_engine_04

*Close on his face: something crosses it at the break in her voice, and he looks at the grille a moment too long. The
player cannot tell whether it is recognition. He looks at the door, at the block, at his blade. Raised in both hands,
driven point down into the block at half speed. Sparks; the block's light flares; a scorched ring on the steel; the
blade stays. He closes his bare right hand on the grip. He kneels on one knee before the sword, the hand still on it,
head bowed, seen low from the side. Insert: light from the block climbs the blade and gathers in the pommel's dark
glass.*

- **Narrator:** "He could not end the Monarch. So he chose what his death would leave behind." *[grave, plain; no rise]* · CHANGED gen1_kneel_01
- **Narrator:** "He knelt, and sealed all he had learned inside the machine, to wait for an heir." *[quieter; a breath after 'knelt']* · KEEP gen1_kneel_02

*Wider: the cradle's lamps wake in answer to the block. The room goes dark round the two lights. Close on him, helm off
(fallback: visor up, face in shadow). He is very pale. Almost a smile.*

- **Taren:** "Tell them I'll be late home." *[the last breath; gentle, to the voice and to no one]* · NEW gen1_last_01

*His hand slips from the hilt. His head goes down. He stays kneeling, his shoulder against the block. The grille's
light gutters and goes out. No music. Hold for three seconds.*

*Black. The family emblem.*

- **Narrator:** "His name disappeared from the royal histories." *[elegiac]* · KEEP gen1_close_m_01
- **Narrator:** "But not from those of his house." *[near whisper]* · KEEP gen1_close_m_02

---

## 6. The years
*Purpose: why twenty-two years, stated as a rule a child can follow (the machine gives nothing to anyone under thirty);
the family went on; the heir has a child of their own and leaves them.*
*Meaning: every generation leaves a child at a door.*

*The one view of the Ring-Gate as Taren left it.*

- **Narrator:** "He left a child. For twenty-two years that child was hidden, and trained, and told the truth." *[measured; each 'and' a step]* · KEEP gen1_years_01

Card: "TWENTY-TWO YEARS".

*Three wordless shots, a few seconds each, dissolving through the same weather (`TIMELINE.md` 10.4):*
1. *Cairnmouth, autumn dusk. A child of eight at the forge door, looking up the headland road. Behind, through the
   door, a table with a place laid and nobody in it. A woman's hand (Orren's mother) on the child's shoulder.*
2. *The beach below the town, ten years on. The same child at eighteen in the road watch's plain surcoat, at drill with
   a practice blade, square-footed: their father's stance. A big young smith (Orren) watching from the slipway, arms
   folded.*
3. *The forge door at dawn, twelve years on. The heir at thirty, in Orren's plain plate. Their partner (back to camera)
   holds a child of five on their hip. The heir lays a hand on the child's head, holds it there a moment too long, and
   turns to the road.*

*Weather crosses; the view of the Ring-Gate dissolves into the aged fortress: an arc of the ring lying broken on the
landward slope, the road grown over, fires dead, banners gone, autumn dusk. A slow push toward the gate.*

- **Narrator:** "The machine would give what he left to no one under thirty. Now the child is thirty, and climbs the same road." *[measured; a small weight on 'thirty'; near whisper on 'the same road']* · CHANGED gen1_years_02

---

## 7. Who returns
*Purpose: the player chooses who climbs, so the arrival shows them.*

*Over the held view of the aged fortress, three quiet choices (UI, not voiced):*
- "WHO RETURNS": the male or female knight.
- "THEIR NAME": typed; defaults Corran / Elin.
- "THE BLADE ORREN MADE YOU": one of four, each shown turning, each pommel holding a pale, unlit core. Under each, its
  name, its role and Orren's word on it (`STORY_BIBLE.md` 3.3):
  - **Hearthsteel.** Balanced. Satin grey, temper colours at the shoulders, oxblood grip. "The one I'd carry myself."
  - **Tidewater.** Light and quick. Watered steel like tide-lines on sand. "Quick in the hand. Don't trust it to stop a
    big man."
  - **Forge-Black.** Heavy; breaks guards. Black from the fire, edges ground bright. "It'll break a guard. It'll break
    your back too, if you swing it all day."
  - **Long Watch.** Precise; punishes a staggered foe. Long, narrow, a tally etched down the fuller. "For someone
    patient. Wait for the gap, then go through it."

---

## 8. The arrival
*Purpose: who has come, and why: revenge, said plainly.*

*The dusk road. The heir, in Orren's plain plate, the chosen blade at the hip, no shield, small on the road and seen
from behind. They stop where the road bends toward the fallen arc.*

Card: "THE BROKEN CROWN".

- **Heir:** "I know where you died, Father. I would know why." *[low, to the gate]* · KEEP gen2_arrive_m_01 (Corran) / CHANGED gen2_arrive_f_01 (Elin)

*The game's name, "HOLLOW REIGN", rises over the road as the heir sets off. Three more shots from behind up the road.*

---

## 9. The buried door, the father, the cradle
*Purpose: the heir enters the machine of their own will; the player sees the father is dead; a night and a day pass.*
*Meaning: the child of the man in the pod lies down in the machine that took what he knew, knowing what it cost.*

*Past the fallen arc: the great stones lie across the old approach like felled trees. Between two of them, under a
roof of fallen stone, the turf cut back by someone's spade, a low door of dark metal. On it, the family mark. The heir
pulls off a gauntlet and lays a bare hand on the plate. A pause long enough to doubt. Then a lamp above the door wakes,
a line of light runs round the hand, and the door draws back into the hill. Dust and cold air.*

*Inside, down a short passage: the chamber, dark but for the cradle's lamps, which come up one by one as if someone were
lighting the way. The heir walks in. They stop at the block: their father's sword standing in it as he left it. Dust on
the crossguard; two deep notches near the hilt; dried blood dark along the fuller; a scorched ring where it entered the
block; the core in the pommel, dark; on the grip wrap, the brown print of a bare right hand. The heir lays their own
bare hand over the print. It is a little smaller.*

*The first stasis pod. Frost on the window, inside and out. The pod's lamp is dark. The heir wipes the frost with the
side of their hand. Through the glass, grey and still, frost on the lashes: Taren, his hands folded on his chest, the
right one bare, the wound's dark stain under the arm. The camera stays on the heir. Their breath fogs the glass; nothing
behind it breathes. They lay a hand flat on the glass, and lower their forehead to it, for one breath. Then they
straighten, because there is a thing to do.*

*Interaction:* `LAY DOWN YOUR BLADE` *(the heir sets their own sword into the holder's clamps, in front of the
father's; the clamps close; its pale, blank core faces the block).*

*The heir takes off the helm (fallback: keep it on), looks at the cradle a long moment, and lies down in it. Their hand
is not quite steady on the rail.*

- **Heir:** "Orren said it would be cold." *[to themself; a breath of humour against fear]* · NEW entry_01

*The cage swings over. The seal clamps close; their lamps come on. The oculus lamp above; a time-lapse from the same
angle: the light through the oculus goes from dusk to night to day to night again. A night and a day. Inside it: through
the night a slow band of light passes over the body in the cradle, again and again (the cradle mapping the heir). Through
the day, light leaves the father's pommel, runs along the block to the clamps and into the blank core of the heir's
blade, which darkens and begins to glow, while a second thread of light runs into the cradle. At the end of the day the
father's core dims back to rest. It stays where it is.*

---

## 10. The awakening
*Purpose: what was inherited, and what was not; the voice was with him at the end, and will not yet say who she is; a
friend found in a box; the way out.*
*Meaning: the father's last words reach the child twenty-two years late.*

*Dark; the clamp lamps; the oculus lamp comes up on the figure in the cradle. A thud: the seal lets go; the cage swings
back; dust. Close: the first breaths, fingers curling, the head lifting toward the voice.*

- **Lyra (Voice):** "Can you hear me?" *[tentative, through old machinery]* · KEEP awakening_01
- **Heir:** "Who are you?" *[hoarse, just woken]* · KEEP awakening_02
- **Lyra (Voice):** "Someone who has been waiting a very long time." *[relief held back]* · KEEP awakening_03

*The heir gets up slowly, the way a body does after a night and a day under a machine.*

- **Heir:** "What happened here?" *[wary; looking at the block]* · KEEP awakening_04
- **Lyra (Voice):** "That depends. What do you remember?" *[careful]* · KEEP awakening_05
- **Heir:** "I remember dying here. But it wasn't me." *[low, unsettled, not dramatic; a pause before 'But']* · KEEP awakening_06

*In the pause before "But": a white flash and under a second of Taren kneeling at the block in red light. Back to the
face.*

- **Lyra (Voice):** "Then it worked." *[quiet wonder]* · KEEP awakening_07
- **Heir:** "What worked?" *[sharp; they do not like being worked on]* · NEW awakening_08
- **Lyra (Voice):** "He left you what he knew, and how he fought. Pieces of what he saw. Not him." *[careful, kind; she has thought about how to say this]* · NEW awakening_09

*The heir looks across at the pod.*

- **Heir:** "He was here. All this time." *[quiet]* · NEW awakening_10
- **Lyra (Voice):** "I laid him there. There was no one to bury him, and the cold was all I had." *[plain; she is not asking to be forgiven]* · NEW awakening_11

*A pause. When she speaks again it is slower.*

- **Lyra (Voice):** "He asked me to tell you something. 'Tell them I'll be late home.'" *[she has carried it twenty-two years; she gets through it]* · NEW awakening_12

*The heir does not move. A long silence: the oculus, the dust, the pod.*

- **Heir:** "He said a fortnight." *[almost nothing; the child of eight, for one line]* · NEW awakening_13

*Another silence. The heir wipes their face with the back of a bare hand and is a grown knight again.*

- **Heir:** "Why are you helping me?" *[still wary; harder now]* · NEW awakening_14
- **Lyra (Voice):** "Because I couldn't help him." *[the truth; it costs her]* · NEW awakening_15
- **Heir:** "That isn't a name." *[flat]* · NEW awakening_16
- **Lyra (Voice):** "No. You'll have it from me face to face. Not through a grille." *[firm; she has decided this long ago]* · NEW awakening_17
- **Heir:** "Twenty-two years of people deciding what I'm ready for." *[the anger, finally; quiet and bitter]* · NEW awakening_18

*She does not answer. The chamber's music. The holder lights. Close on the heir's own blade standing in the clamps: in
its pommel, where the core was pale and blank, dark glass, glowing. Behind it, the father's sword, its own core resting.*

- **Lyra (Voice):** "What his sword kept, yours carries now." *[gentle; letting the anger stand]* · NEW awakening_19

*Interaction:* `TAKE UP YOUR SWORD` *(the heir walks to the holder, closes the hand on the grip and draws it up out of
the clamps).*

*To the door, past a maintenance housing whose lamp catches as the heir passes. The door does not open: the lamp over it
stays red; the heir hauls at the lower bar twice; the bars knock in their brackets; the housing's light flickers
harder.*

- **Lyra (Voice):** "The door won't open. That device beside it... it isn't on any of my plans." *[puzzled, then wary; slower after the pause, eyes on the device]* · KEEP witness_call_01

*Interaction:* `WAKE IT` *(a hand on the housing's lid; it slides up). The three-note chime from Generation I's hall,
now close.*

- **Rook:** "Ah. At last. I had begun to suspect the dead were better company." *[dry, unhurried, from the dark]* · KEEP witness_discovery_02
- **Heir:** "What are you?" *[guarded]* · KEEP witness_discovery_03
- **Rook:** "A witness to rather more than I would care to remember." *[wry]* · KEEP witness_discovery_04
- **Rook:** "And rather less than I ought. They cut a good deal out of me before they shut me away." *[lighter than it should be; the smile goes on 'shut me away']* · KEEP witness_discovery_05
- **Heir:** "Who did?" *[direct]* · KEEP witness_discovery_06
- **Rook:** "If I knew, I should be a happier ornament. Lift me out. I weigh very little, and I know this road." *[brisk; 'Lift me out' a request, never an order]* · KEEP witness_discovery_07

*The heir's hand to the prongs; they open; the mote rises out of the cup.*

- **Lyra (Voice):** "I do not know what that is. I do not like not knowing." *[low, to the player]* · KEEP witness_discovery_08
- **Rook:** "The voice in the walls disapproves of me. Good. We shall get on." *[amused]* · KEEP witness_discovery_09
- **Heir:** "Have you a name?" *[a little thrown]* · NEW witness_name_01
- **Rook:** "Rook. That much they left me." *[light, with something under it]* · NEW witness_name_02
- **Heir:** "At least one of you has one." *[dry; a glance at the grille]* · NEW witness_name_03
- **Rook:** "Coy, is she? I had her down as rude." *[delighted]* · NEW witness_name_04
- **Rook:** "They set me here to watch that cradle. You are what it kept. Let me see you safely out." *[quiet, curious; 'what it kept' plain, not ominous]* · KEEP witness_chamber_01
- **Rook:** "This door answers to the old seals. So, as it happens, do I." *[brisk]* · KEEP witness_chamber_02

*Rook flies to the lock; his light sweeps it; the bars draw back; the slab rises; daylight. On the stand by the door
hangs a round shield, dented, its boss the family mark.*

- **Lyra (Voice):** "That was his, too." *[quiet]* · NEW awakening_20

*Interaction:* `TAKE THE SHIELD`.

*The passage, first from ahead, then from behind.*

- **Lyra (Voice):** "The doors above you open onto what was a fortress. Walk. Your body remembers how, even if you don't." *[gentle]* · KEEP first_road_01
- **Lyra (Voice):** "Tap where you want to go. If something stands in the way, it has been standing there a long time." *[dry]* · KEEP first_road_02
- **Heir:** "There's a keep out there. He saw people taken into it." *[slowly; the memory surfacing as they speak]* · NEW first_road_03
- **Lyra (Voice):** "The station under it. That's where he was going. It's the only way out, too." *[plain]* · NEW first_road_04

*At the outer doorway the picture dissolves onto the door in the hillside. Objective (UI): "REACH THE KEEP".*

---

## 11. The walk out: the Fallen Courtyard
*Purpose: the guardians were people; a memory that is not the heir's own; the Sentinel and what he guards.*

*Out of the hillside door: the causeway along the sea cliff, the ravine bridge and its falls, the terrace before the
breach. The region card "The Fallen Courtyard". Far below, Cairnmouth's roofs on the shore, smoke rising: home.*

*(optional) At the causeway's high point, if the player stops: Rook drifts up and turns his ring to the sky, where the
Still Stars hang over the sea.*
- **Rook:** "Still the same sky. I'd hoped someone would have done something about that." *[dry; then he looks up a moment too long]* · NEW w_courtyard_sky_01 (optional)

Remarks follow the existing companion rules (at most two per stop, once per save; chatter setting).

### Stop 0: The Breach (checkpoint)
Prompt (UI): "The outer wall has fallen in on itself. Something in garrison plate still walks its rounds."
- **Lyra (Voice):** "Those statues were kings once. People prayed to them. Some of them answered." *[low]* · KEEP courtyard_0_01
- **Rook:** "So this is what became of the outer court. It had a grander name when it stood. I forget it. Mercifully." *[surveying]* · KEEP w_courtyard_approach_01

Record found (UI): "Defaced King".

*Fight: a Hollow Soldier turns off its round. The first fight is the lesson (UI only). Then the real fight. Over the
first body the road leaves lying: the camera holds while a slow light comes up inside its chest; Rook goes over to it.*
- **Lyra (Voice):** "Look beneath the armour. There's still light. Something was keeping it alive." *[uneasy, precise; slows on 'still light']* · KEEP courtyard_1_01

*The heir crouches; a gauntleted hand moves the soldier's broken visor aside, looks, and puts it back. No line.*

(optional, legacy journeys only) Secret "The Cycle Count":
- **Lyra (Voice):** "That mark was not there the first time. Or you could not see it. I cannot tell which is worse." *[unsteady; the second sentence slower]* · KEEP sx_cy_cycle_count_01 (optional)

### Stop 1: the path divides
Prompt (UI): "Beyond the rubble the path divides." Choose "The Guardhouse" (chest) or "The Rampart Stair" (fight).
- **Rook:** "Garrison issue. Somebody counted every piece out. I have a terrible feeling it was me." *[dry, peering in; the last clause rueful, not comic]* · KEEP w_courtyard_chest_01

Record "Garrison Roll".

### Stop 2: The Barbican
Prompt (UI): "A banner still flies on the barbican. Someone is standing under it, at attention."
- **Lyra (Voice):** "It salutes before it strikes. Somebody drilled it. The drill is all that is left." *[precise, unsettled; flat and slow on the last sentence]* · KEEP courtyard_2_01

*Fight: the Banneret, who salutes and steps forward.*

(optional) Secret "The Relief Order" (the tilted flagstone). Record text: the order relieves "Sergeant Hal Brannock of
the outer gate, his term of one winter being served". Nobody carried it the last hundred paces.
- **Lyra (Voice):** "That one has been lifted before. Often, and carefully." *[quiet]* · KEEP sx_cy_loose_stone_01 (optional)

Record "The Standing Banner".

### Stop 3: the winch-house (checkpoint)
Prompt (UI): "A winch-house stands beside the inner gate. Its chain is rusted but whole."
- **Lyra (Voice):** "The winch should hold. Strange how much of their work still does." *[matter of fact, then quieter; curious, uneasy]* · KEEP courtyard_3_01
- **Rook:** "That gate once bore the banners of thirteen kings. Now look at it. Eternity has a peculiar sense of humour." *[dry]* · KEEP w_courtyard_gate_01

*As the heir passes behind the winch drum: a memory, not a flashback reel. Two seconds, red-black night, from low behind
the same drum: a line of people in plain village clothes walking between hollow soldiers toward the inner gate. Nobody
struggles. A child at the end of the line looks back. A silver gauntlet on the stone in the foreground: Taren's. Back to
day. The heir has a hand on the drum where his was.*
- **Lyra (Voice):** "You remembered something this time, didn't you?" *[close, intimate]* · KEEP rebirth_2_01
- **Heir:** "He hid here. They walked them past in a line. Nobody fought." *[quiet, shaken]* · NEW courtyard_3_02

Choose "Turn the Winch" and, with it open, "The Well" (chest). Record "Winch Housing".

### Stop 4: The Gate Passage
Prompt (UI): "The gate passage. It is narrow, and it is occupied."
- **Lyra (Voice):** "That one was built to break gates. When it swings, move aside." *[quick, low; plain advice]* · KEEP courtyard_4_01
- **Rook:** "They built the passage narrow so that one man could hold it. Nobody asked which man." *[flat]* · KEEP w_courtyard_passage_01

Choose the fight (the Rampart Breaker or the Gate Colossus) or "The Murder Hole" (chest).

(optional) Secret "A Charcoal Sketch" (a spring under a hanging tree; it unlocks a Blackwood secret).
- **Lyra (Voice):** "Not of here. Somebody wanted that place found again. Keep it." *[curious, quick; 'Keep it' firm]* · KEEP sx_cy_charcoal_sketch_01 (optional)

Record "Breaker's Harness".

### Stop 5: the chapel alcove (checkpoint)
Prompt (UI): "A chapel alcove survives against the keep wall. A single candle burns."
- **Lyra (Voice):** "Rest. That candle is not a candle, but it will not hurt you." *[soft]* · KEEP courtyard_5_01
- **Rook:** "A candle three hundred years alight. In my day we called that a miracle. We were paid to." *[dry]* · KEEP w_courtyard_candle_01

*Interaction:* `KNEEL` *("Rest a moment. Wounds close."). Record "The Candle That Is Not".*

(optional, after the Sentinel, returning) Secret "The Second Candle":
- **Lyra (Voice):** "I did not light that one. I want that understood." *[uneasy]* · KEEP sx_cy_second_candle_01 (optional)

### Stop 6: The Inner Ward and the Ashen Sentinel
*Meaning: the first boss is a man who kept a promise nobody kept to him.*

Prompt (UI): "The inner ward. He is standing exactly where he was posted."

*Across the ward, under the keep, the inner gate: shut, a heavy iron leaf with a lock-plate lit faintly blue. Before it,
at attention, the Ashen Sentinel: a garrison soldier grown huge with repair, ash-grey and burnt iron, one shoulder raw
bronze, a rotten cloak on the other. Embers drift from the gatehouse.*
- **Lyra (Voice):** "He is still at his post. Nobody ever told him the war was over." *[sad]* · CHANGED courtyard_6_01
- **Heir:** "The station's behind him. He was standing there then, too." *[low; the father's memory]* · NEW courtyard_6_02

*A bell.*
- **Rook:** "He does not speak any more. Whatever he guards, he guards it with the blade." *[quiet]* · KEEP w_sentinel_approach_01

*The reveal: the camera shows him; he roars, a guardian's effort sound, no words; his name: "THE ASHEN SENTINEL". He
salutes, fist to chest, before he lifts the blade.*

*The duel: three phases. Phase subtitles (UI):*
- *at 50%:* "The Sentinel's armour splits. Embers pour from the seams."
- *at 22%:* "He plants the blade and stands to attention one last time."

*A later attempt after a defeat: the intro card ("The Ashen Sentinel / Warden of the Fallen Courtyard / A gate
sergeant. They told him the post was for one winter.") and, the first time only:*
- **Rook:** "Again, then. Take your time. Watch his blade." *[low, steady; encouragement, not mockery]* · KEEP sentinel_retry_01

*Victory. No last words. He goes down on one knee, plants the blade, and lays his right fist on his chest: the gate
salute. The light behind his visor goes out. A small brass recorder at his collar clicks and speaks.*
- **Archive:** "Record incomplete. Observer lost. Memory retained." *[calm, broken cadence; equal weight on each pair]* · KEEP sentinel_memory_01
- **Archive:** "Subject: gate sergeant. Forty-one years in service. Volunteered. Term promised: one winter." *[even, a clerk reading; a small gap before 'one winter']* · KEEP sentinel_memory_02
- **Lyra (Voice):** "They were people. All of them." *[quiet, not a lecture; then silence]* · KEEP sentinel_memory_03

*2.6 seconds of silence. His elegy begins.*
- **Rook:** "One winter, they told him. I believe I wrote that order down. I hope I argued." *[troubled, a memory returning]* · KEEP w_sentinel_victory_01

*(optional, only if the Relief Order was found) Interaction:* `RELIEVE HIM`. *The heir kneels and puts the oilcloth
packet under his gauntlet.*
- **Heir:** "Sergeant. You're relieved." *[plain; no ceremony in the voice]* · NEW sentinel_relief_01 (optional)

*The victory screen (experience, gold, shards, loot such as "Sentinel's Burden").*

---

## 12. The waystation
*Purpose: proof that the villages are still being taken, and where they go; a name the heir knows; the first crack in
Rook; the objective.*
*Meaning: the quietest room in the chapter is the worst one.*

*The lock-plate on the inner gate goes dark with him; the iron leaf swings in. Stairs down under the keep. Below: a long
pale hall, clean and old, light falling in bars from a clerestory. Benches in rows. Numbered collars on hooks. Couches
with padded straps and a ring of fine needles at the head. A rail-cart line running into a tunnel; over its mouth, cut
in the stone, "BLACKWOOD HOLDING". In the dust between the benches: footprints, many, fresh. Luggage stacked with tags.
Rook drifts ahead, his light working over everything, and stops at a terminal of dark glass.*
- **Rook:** "A waystation. People came in at that end, and went on by cart." *[quiet; for once nothing clever]* · NEW station_01

*Interaction:* `READ THE RECORD` *(Rook settles against the terminal; his ring turns; the glass lights).*
- **Archive:** "Consignment record. Wenmere, Callow, Stayne. Three hundred and twelve persons. Forwarded: Blackwood Holding." *[the same clerk; no weight on anything]* · NEW station_02
- **Heir:** "The villages he asked about." *[barely aloud]* · NEW station_03
- **Archive:** "Latest consignment: Harrowby. Thirty-eight persons. Forwarded eleven days ago." *[the same]* · NEW station_04
- **Heir:** "Harrowby. I know people in Harrowby." *[it lands; quiet]* · NEW station_05
- **Lyra (Voice):** "Eleven days. They're still doing it." *[shaken; the steadiness goes out of her]* · NEW station_06

*Rook has not moved from the terminal. His light has gone dim.*
- **Rook:** "I know how this ledger is ruled. I'd rather not know why." *[low; the wit gone]* · NEW station_07
- **Heir:** "Then some of them could still be alive." *[a decision, not a hope]* · NEW station_08
- **Lyra (Voice):** "If they are, they're in the Blackwood." *[recovering; precise again]* · NEW station_09
- **Rook:** "The old royal forest. I know the road, and I've never liked it." *[dry, low; himself again, nearly]* · NEW station_10
- **Heir:** "And whoever sends them?" *[cold]* · NEW station_11
- **Lyra (Voice):** "Every road in this kingdom ends at him. Start with the forest." *[firm; she means both halves]* · NEW station_12

*On the end of a bench, a child's shoe. The heir picks it up, turns it over, and sets it down again, square, as if
someone will come back for it. Nobody speaks. Then, more gently:*
- **Lyra (Voice):** "There's a stair at the back. Someone's been waiting at the bottom of it." *[warm, a smile in it]* · NEW station_13
- **Heir:** "Orren." *[relief cracking through]* · NEW station_14

*The stair down, narrow, cut in the cliff; candle smoke and the sound of a hammer below.*

---

## 13. The Lamphouse: Orren (end of Chapter I)
*Purpose: home; the man who raised them; a promise from the voice, with a reason; the means to go on; the objective.*
*Meaning: the first place in the game where somebody is glad to see you.*

*Region card (UI): "The Fallen Courtyard / Its guardian is ended. / The road to The Blackwood is open." / [Rest].*

*The Lamphouse: a vaulted chamber in the cliff, the sea through a slot of window, the undying lamp in its niche, the
Crown-fed furnace, anvils, racks of blades with their cores laid out on cloth, armour on stands, a waterwheel lathe,
benches of governors and valves, a kettle on the furnace lip, a cot in the corner, a small cup on the bench that is
exactly the size of Rook. Orren at the anvil with his back to the stair. He hears the step, and stops hammering, and
does not turn round for a moment. Then he does. A long look. He puts the hammer down.*
- **Orren:** "Look at you. Still in one piece." *[gruff; the relief gets out anyway, half a laugh]* · NEW orren_meet_01
- **Heir:** "Mostly." *[the first easy word in the chapter]* · NEW orren_meet_02
- **Orren:** "Come here. Let's see what you've brought me." *[a craftsman sizing up a job, to hide everything else]* · CHANGED orren_intro_01

*He takes the sword in both hands, turns it to the light, and stops at the pommel.*
- **Orren:** "I set that core in blank. Look at it now." *[quiet; the joke gone]* · NEW orren_meet_03
- **Orren:** "That core's older than my whole line. Mind you don't drop it." *[dry; 'Mind you' a plain warning, not a joke]* · CHANGED orren_intro_02
- **Orren:** "Twenty-two years mending that thing for her. You'd better have come out right." *[back to gruff; 'for her' slips out]* · NEW orren_meet_04
- **Heir:** "Her. The voice. Who is she?" *[sharp]* · NEW orren_meet_05
- **Orren:** "Someone who asked to tell you herself. I gave my word." *[steady, not unkind; he does not like it]* · NEW orren_meet_06

*The heir turns to the lamp in its niche.*
- **Heir:** "Then you tell me." *[hard; to the lamp]* · NEW orren_meet_07

*The lamp brightens a little.*
- **Lyra (Voice):** "Not here. He listens on these old lines for names, and mine is one he knows." *[low and quick; not an excuse, a fact]* · NEW orren_meet_08
- **Lyra (Voice):** "There's a room on your road he can't hear. I'll tell you there. All of it." *[a promise; she means it]* · NEW orren_meet_09
- **Orren:** "Aye. And don't you leave it too long." *[to the lamp, gruff; an old argument]* · NEW orren_meet_10

*The heir looks from the lamp to Orren and lets it go, for now.*
- **Heir:** "Harrowby's people were sent to the Blackwood." *[flat, already moving on]* · NEW orren_meet_11
- **Orren:** "Then you'll not go in that plate. My grandad burned charcoal on the edge of that wood. Nothing in there fights fair." *[practical, worried, hiding it]* · NEW orren_meet_12
- **Orren:** "Bring me shards and coin. Your armour remembers its shape. I just remind it of its shape." *[matter of fact]* · KEEP orren_intro_03

*The forge and the shop open (existing UI).*

*When the player first leaves the forge for the road map: at the sea door, the heir stops and looks back up the stair.*
- **Heir:** "Harrowby first. Then him." *[low, certain]* · NEW chapter1_close_01
- **Lyra (Voice):** "Those memories aren't orders. You don't owe the dead your future." *[close, intimate]* · KEEP rebirth_5_01

*The heir does not answer. Rook settles at their shoulder.*
- **Rook:** "She's right, I'm afraid. I find that very trying." *[dry; on the heir's side and hers]* · NEW chapter1_close_02

*Objective (UI): "THE BLACKWOOD · FIND THE HOLDING". End of Chapter I.*

### Optional at the Lamphouse in Chapter I
Later visits, at most once per two fights:
- **Orren:** "A fine blade's no use if you don't know how to care for it." *[to the work, not the knight; plain]* · KEEP orren_idle_01 (optional)

Orren conversation "The Warden" (Lamphouse menu, once):
- **Heir:** "What was he like? Not the stories." *[quiet]* · NEW orren_talk_warden_01 (optional)
- **Orren:** "Late for everything but a fight. He'd bring me broken things and say they'd do better with me." *[fond]* · NEW orren_talk_warden_02 (optional)
- **Heir:** "He left me with your da for a fortnight." *[not a complaint; a fact they have carried]* · NEW orren_talk_warden_03 (optional)
- **Orren:** "Aye. My ma kept your place at the table for a year." *[gently; then back to the work]* · NEW orren_talk_warden_04 (optional)

Orren conversation "The Luck of the House" (after "The Warden"):
- **Heir:** "His sword. The one in the block. You knew it?" *[curious]* · NEW orren_talk_luck_01 (optional)
- **Orren:** "Knew it? My da sharpened it every spring, and his da before him. Your folk called it the luck of the house." *[warm; a story he likes]* · NEW orren_talk_luck_02 (optional)
- **Heir:** "Why did yours keep it?" *[direct]* · NEW orren_talk_luck_03 (optional)
- **Orren:** "Nobody remembered. Calders keep Marrek steel. That's all I was ever told." *[a shrug in it; he has wondered too]* · NEW orren_talk_luck_04 (optional)

Rook's sanctuary conversations (existing system; available from now):
- "On Old Weapons":
  - **Heir:** "This sword. They say it is enchanted." *[doubtful]* · KEEP w_talk_sword_01 (optional)
  - **Rook:** "It is a tool nobody remembers how to make. That is all an enchantment has ever been." *[dry]* · KEEP w_talk_sword_02 (optional)
  - **Rook:** "Keep it clean. It will outlast us both, and it knows it." *[wry]* · KEEP w_talk_sword_03 (optional)
- "The Voice in the Walls":
  - **Rook:** "Our voice in the walls says she has waited a very long time. Ask her how she knows how long." *[needling]* · CHANGED w_talk_lyra_01 (optional)
  - **Lyra (Voice):** "I counted." *[cool]* · KEEP w_talk_lyra_02 (optional)
  - **Rook:** "From inside? One cannot count from inside. I tried." *[dry]* · KEEP w_talk_lyra_03 (optional)
  - **Lyra (Voice):** "Then we counted differently. I had something to wait for." *[quiet, firm]* · KEEP w_talk_lyra_04 (optional)
- "The Smith":
  - **Heir:** "Orren does not trust you." *[even]* · KEEP w_talk_smith_01 (optional)
  - **Rook:** "Sensible. His line kept the old craft alive by trusting nothing they couldn't take apart." *[approving]* · CHANGED w_talk_smith_02 (optional)
  - **Rook:** "I should like him, if he would stop looking at my seam." *[dry]* · CHANGED w_talk_smith_03 (optional)
- "Thirteen Kings" (after the Courtyard):
  - **Heir:** "Thirteen kings. Did you know them?" *[curious]* · KEEP w_talk_kings_01 (optional)
  - **Rook:** "I knew eleven. One died too early to matter. One I have been made to forget." *[dry]* · KEEP w_talk_kings_02 (optional)
  - **Heir:** "Which one?" *[direct]* · KEEP w_talk_kings_03 (optional)
  - **Rook:** "If I could tell you that, they would have done poor work." *[wry]* · KEEP w_talk_kings_04 (optional)
- "They Were People" (after the Courtyard):
  - **Lyra (Voice):** "They were people. Every one you have cut down." *[quiet]* · KEEP w_talk_people_01 (optional)
  - **Rook:** "They were volunteers. That is worse, and she knows it." *[flat]* · KEEP w_talk_people_02 (optional)
  - **Lyra (Voice):** "They were lied to." *[sharp]* · KEEP w_talk_people_03 (optional)
  - **Rook:** "They were. By persons like me, in rooms like this. I merely wrote it down neatly." *[unsparing]* · KEEP w_talk_people_04 (optional)

Journal (UI text):
- "The Relief of the Gate" (the Voice): "The Sentinel was promised one winter and kept three hundred years. Gather what the
  Courtyard still records of his posting, so that someone can finally say he is relieved." Done text: ""Sergeant. You
  are relieved." Nobody answers. The Voice is quiet for a while afterward."
- "What the Courtyard Hid" (the Voice): unchanged.

### Defeat anywhere in Chapter I (not part of the story)
The knight's fall, fade, "YOU HAVE FALLEN" / "Your journey is not yet over." / "RETRY FROM CHECKPOINT" or "RETURN TO
MAIN MENU". No line is spoken.

### Lines in `data/dialogue.json` not used in the revised Chapter I
| Id | Line | Why |
|---|---|---|
| sanctuary_return_01 | "You came back by the door this time. I prefer it." | "this time" has nothing to refer to; replaced by the reunion |
| sanctuary_return_02 | "There is a smith here. He does not trust you..." | the heir has known Orren all their life |
| gen1_close_f_01, _02 | "Her name disappeared..." | the father is always a man |
| witness_discovery_01 | "Wait. Under the fallen plinth..." | fallback for old saves only |
| rebirth_0_01, _1_01, _3_01, _4_01 | the death greetings | ordinary deaths are not canon |
| w_talk_return_01 to _03 | "I die, and I wake here..." | same |
The female takes of Taren's four recorded lines (gen1_throne_01/_03, gen1_records_01, gen1_seal_03 `_f`) are retired:
the father is always male.

---

## 14. The nineteen points of direction section 16, and where each is answered
| # | Point | Where it is answered |
|---|---|---|
| 1 | Humanity's ancient pursuit of immortality | Section 1: opening_01 to _04 |
| 2 | The history of Vaelora without every secret | Section 1: opening_05/_06, gen1_open_01 to _03. The fleet, the shield and the safeguards are not mentioned |
| 3 | The father's personal motivation | Sections 1 and 2: the letter, the villages, "And Lyra. One of your engineers." and "Where is she?"; section 11 stop 3: he followed the taken to the Courtyard |
| 4 | His connection to Lyra, not every detail | A letter carried for a year, written to "Taren", signed "L.", warning him off and asking after his child; at the throne she is the question he ends on; the panel says "integrated", not dead. Not said: that she is his sister, the heir's aunt, or the voice in the machine |
| 5 | Why he confronts the Monarch | Section 2 (the villages, Lyra) and section 4 ("The count is behind that seal") |
| 6 | Why he cannot defeat the Monarch permanently | Section 4: he beats him; the throne's light closes the wound; "I am not the thing that is keeping me"; then "He could not end the Monarch" |
| 7 | What physically causes his death | Section 4: the thrust under the arm, the bloodied gauntlet, the trail on the deck; section 5: he kneels and dies of the wound |
| 8 | What he leaves behind | Section 5: his sword in the block, his bare hand on the grip, the light gathering in the pommel; section 9: the sword with every mark, the handprint; the time-lapse shows the record copied into the heir's blank core; section 10: "What his sword kept, yours carries now.", the shield, his last words delivered, the memory flashes; section 13: "I set that core in blank. Look at it now." |
| 9 | Why twenty-two years pass | Section 6: "The machine would give what he left to no one under thirty. Now the child is thirty": eight plus twenty-two; the three shots (eight, eighteen, thirty with their own child of five); section 13: "Twenty-two years mending that thing for her" |
| 10 | How his child enters the Inheritance Engine | Section 9: the buried door opens to the heir's bare hand; they see their father in the pod; they lay their blade in the clamps and lie down themselves ("Orren said it would be cold."); a night (mapping) and a day (the record copied) pass on screen |
| 11 | Why the inherited memories matter | Section 10: "I remember dying here", "He left you what he knew, and how he fought. Pieces of what he saw. Not him."; first_road_01; first_road_03; section 11 stop 3 (the winch-house) and stop 6 ("He was standing there then, too") |
| 12 | Why Lyra helps | Section 10: she was with him at the end and gives his last words; "Because I couldn't help him." Who she is waits for a room the Monarch cannot hear (section 13), and the player is told why |
| 13 | Why Rook is found in the chamber | Section 10: "They set me here to watch that cradle" and "This door answers to the old seals. So, as it happens, do I." Who set him there is his secret, and the voice's (she does not know) |
| 14 | Why the player leaves the chamber | Section 10: the way in is sealed behind them; "It's the only way out, too"; the father's memory of the keep; objective "REACH THE KEEP" |
| 15 | What the player is searching for in the Courtyard | The station under the keep, where the taken were led (first_road_03/_04, courtyard_3_02, courtyard_6_02); along the way, that the guardians were people |
| 16 | What the Ashen Sentinel protects | Section 11 stop 6: the inner gate to the station ("The station's behind him."); his record: a volunteer for one winter, never relieved |
| 17 | What defeating him accomplishes | The gate opens; section 12: the waystation and its records (the three villages; Harrowby eleven days ago; "Forwarded: Blackwood Holding"); the stair to Orren; and he is relieved |
| 18 | Why the player visits Orren | Section 12: "Someone's been waiting at the bottom of it." / "Orren."; section 13: he raised them, made their blade, mended the machine, knows the Blackwood and can arm them for it |
| 19 | What motivates the journey into the Blackwood | Sections 12 and 13: thirty-eight people taken eleven days ago, some known to the heir, possibly still alive; "Every road in this kingdom ends at him. Start with the forest."; "Harrowby first. Then him."; objective "THE BLACKWOOD · FIND THE HOLDING" |

Not revealed in Chapter I, on purpose: that Lyra is Taren's sister and the heir's aunt; that the voice is Lyra; what
the Crown is and why it takes people; the fleet and the shield; House Marrek's office and the safeguards; Rook's part in
the lockdown; why the Monarch fears the family and needs it alive.

---

## 15. Terms in Chapter I (no dictionary)
Every word a player meets in Chapter I is either plain English or tied to something on screen at that moment. Counted
from the spoken lines and the on-screen text above.

| Word | First met | Grounded by |
|---|---|---|
| Vaelora | the card | a place name, with the land and sky in shot |
| steward, the throne, the Monarch | gen1_open_01; the hall; the boss card | the man on the throne |
| warden of the low road | gen1_open_03 | Taren, walking the road |
| engineers, the lower works | gen1_sister_01 | plain words |
| Crownwright, consigned, integrated | the records panel (text only) | read as a rank and two record words; "integrated" is meant to be wondered at |
| the block, the cradle, the core | sections 5, 9, 10 | each is on screen when it is named; "core" is the glass in the pommel |
| the machine | gen1_kneel_02, gen1_years_02 | the chamber; never "the Inheritance Engine" |
| the station, the waystation, ledger, consignment | first_road_04; section 12 | the room itself |
| the Blackwood, Blackwood Holding | station_02 | carved over the tunnel mouth; then the objective |
| Wenmere, Callow, Stayne, Harrowby | the panel; station_02 and _04 | the three villages Taren asked about; a village the heir knows |
| the old seals, Observer lost, Memory retained | KEEP lines | the door opening; the Sentinel's recorder (heard, not explained) |
| Rook, Orren, Lyra, Taren | as introduced | people; "Taren" appears only in the letter |
| the Fallen Courtyard, the Lamphouse | region cards | places on screen |

**Cut or deferred from Chapter I in this revision:** "Crownwright" from Taren's line (now "one of your engineers"); "a
grown heir" (now "no one under thirty", a rule instead of a hint). **Never spoken in Chapter I:** the Reach, the
Compact, the Cordon, the Still Stars (seen, not named), the Firmament, the Winter Reserve, the Sealwrights, the Seal,
the Partition, the Inheritance Engine, the Crown, keeper, capture, Cairnmouth (seen from the causeway, named in
Generation II), Ring-Gate.

---

## Lines to record

Every Chapter I line, compared with `data/dialogue.json` as Phone Test 03 has it, with what needs recording for Phone
Test 04. **Nothing is recorded now.** Nothing is recorded until the owner has listened to the voice picks
(`docs/VOICE_SELECTION.md`).

- **Text:** `NEW` (not in `data/dialogue.json`), `CHANGED` (in it, with different words), `KEEP` (in it, same words).
- **Record:** whether a take is needed, and in which voices. A KEEP line can still need a take because of a voice pick:
  - **Corran** moves from male voice D to **male voice E**: every heir line needs a new Corran take, KEEP lines
    included.
  - **Elin** is **female voice D**; the present female takes are the Phone Test 03 placeholder, so every heir line
    needs a new Elin take.
  - **Taren** keeps male voice D: his four recorded KEEP lines need nothing; his female takes are retired.
- **Chars** are the spoken words (what the voice service bills), counted once per take: heir lines count twice (Corran
  and Elin).

| # | Id | Speaker | Line | Text | Record | Chars to record |
|---|---|---|---|---|---|---|
| 1 | opening_01 | Narrator | Once, men begged the gods to spare them from death. | KEEP | no (existing take) |  |
| 2 | opening_02 | Narrator | Then men became gods. | KEEP | no (existing take) |  |
| 3 | opening_03 | Narrator | They built bodies that could not grow old. Thrones that could not be inherited. Kingdoms that could not escape them. | KEEP | no (existing take) |  |
| 4 | opening_04 | Narrator | Eternity did not save them from the people they ruled. | KEEP | no (existing take) |  |
| 5 | opening_05 | Narrator | Their crowns fell. For three hundred years, we believed ourselves free. | KEEP | no (existing take) |  |
| 6 | opening_06 | Narrator | We were wrong. | KEEP | no (existing take) |  |
| 7 | gen1_open_01 | Narrator | A steward was left to keep their machines running. | CHANGED | yes | 50 |
| 8 | gen1_open_02 | Narrator | Harvests failed and were mended. Villages fell silent and were forgotten. Upon the throne, nothing changed. | KEEP | no (existing take) |  |
| 9 | gen1_open_03 | Narrator | One warden of the low road dared to ask what such permanence had cost. | KEEP | no (existing take) |  |
| 10 | gen1_monarch_01 | Monarch | Warden of the low road. Your father stood where you are standing, once, about a bridge. I had it built. | NEW | yes | 103 |
| 11 | gen1_throne_01 | Taren | Three villages have fallen silent. Their names are struck from your records. | KEEP | no (existing male D take; female take retired) |  |
| 12 | gen1_throne_02 | Monarch | Their silence has bought another winter for thousands. | KEEP | no (existing take) |  |
| 13 | gen1_throne_03 | Taren | You speak of people as though they were coin. | KEEP | no (existing male D take; female take retired) |  |
| 14 | gen1_throne_04 | Monarch | A ruler must count what others refuse to count. | KEEP | no (existing take) |  |
| 15 | gen1_sister_01 | Taren | And Lyra. One of your engineers. Your record says she died in your lower works. | NEW | yes | 79 |
| 16 | gen1_sister_02 | Monarch | She was clever. Clever people find the edges of things. | NEW | yes | 55 |
| 17 | gen1_sister_03 | Taren | Where is she? | NEW | yes | 13 |
| 18 | gen1_guard_01 | Monarch | Show the warden to the gate. | KEEP | no (existing take) |  |
| 19 | gen1_records_01 | Taren | The count is behind that seal. I did not climb this far to be told the sum. | KEEP | no (existing male D take; female take retired) |  |
| 20 | gen1_records_02 | Monarch | Then you climbed for nothing. | KEEP | no (existing take) |  |
| 21 | monarch_restored_01 | Monarch | You see the difficulty. I am not the thing that is keeping me. | KEEP | no (existing take) |  |
| 22 | gen1_seal_01 | Monarch | Enough. Seal the hall. | KEEP | no (existing take) |  |
| 23 | gen1_seal_02 | Monarch | You have done nothing but leave this burden to another. | KEEP | no (existing take) |  |
| 24 | gen1_seal_03 | Taren | Then another will come better prepared. | KEEP | no (existing male D take; female take retired) |  |
| 25 | gen1_engine_01 | Lyra (Voice) | Warden. Here. | NEW | yes | 13 |
| 26 | gen1_engine_02 | Taren | Who's there? | NEW | yes | 12 |
| 27 | gen1_engine_03 | Lyra (Voice) | Quietly. He's at the door. Put your sword in the block. | NEW | yes | 55 |
| 28 | gen1_engine_05 | Taren | Why? | NEW | yes | 4 |
| 29 | gen1_engine_04 | Lyra (Voice) | It will keep what you know. Keep your hand on it. For your child. | NEW | yes | 65 |
| 30 | gen1_kneel_01 | Narrator | He could not end the Monarch. So he chose what his death would leave behind. | CHANGED | yes | 76 |
| 31 | gen1_kneel_02 | Narrator | He knelt, and sealed all he had learned inside the machine, to wait for an heir. | KEEP | no (existing take) |  |
| 32 | gen1_last_01 | Taren | Tell them I'll be late home. | NEW | yes | 28 |
| 33 | gen1_close_m_01 | Narrator | His name disappeared from the royal histories. | KEEP | no (existing take) |  |
| 34 | gen1_close_m_02 | Narrator | But not from those of his house. | KEEP | no (existing take) |  |
| 35 | gen1_years_01 | Narrator | He left a child. For twenty-two years that child was hidden, and trained, and told the truth. | KEEP | no (existing take) |  |
| 36 | gen1_years_02 | Narrator | The machine would give what he left to no one under thirty. Now the child is thirty, and climbs the same road. | CHANGED | yes | 110 |
| 37 | gen2_arrive_m_01 | Heir (Corran) | I know where you died, Father. I would know why. | KEEP | Corran (E): words kept; new voice | 48 |
| 38 | gen2_arrive_f_01 | Heir (Elin) | I know where you died, Father. I would know why. | CHANGED | Elin (female D): "Mother" becomes "Father"; new voice | 48 |
| 39 | entry_01 | Heir | Orren said it would be cold. | NEW | Corran (E) + Elin (female D) | 56 |
| 40 | awakening_01 | Lyra (Voice) | Can you hear me? | KEEP | no (existing take) |  |
| 41 | awakening_02 | Heir | Who are you? | KEEP | Corran (E) + Elin (female D): words kept; new voices | 24 |
| 42 | awakening_03 | Lyra (Voice) | Someone who has been waiting a very long time. | KEEP | no (existing take) |  |
| 43 | awakening_04 | Heir | What happened here? | KEEP | Corran (E) + Elin (female D): words kept; new voices | 38 |
| 44 | awakening_05 | Lyra (Voice) | That depends. What do you remember? | KEEP | no (existing take) |  |
| 45 | awakening_06 | Heir | I remember dying here. But it wasn't me. | KEEP | Corran (E) + Elin (female D): words kept; new voices | 80 |
| 46 | awakening_07 | Lyra (Voice) | Then it worked. | KEEP | no (existing take) |  |
| 47 | awakening_08 | Heir | What worked? | NEW | Corran (E) + Elin (female D) | 24 |
| 48 | awakening_09 | Lyra (Voice) | He left you what he knew, and how he fought. Pieces of what he saw. Not him. | NEW | yes | 76 |
| 49 | awakening_10 | Heir | He was here. All this time. | NEW | Corran (E) + Elin (female D) | 54 |
| 50 | awakening_11 | Lyra (Voice) | I laid him there. There was no one to bury him, and the cold was all I had. | NEW | yes | 75 |
| 51 | awakening_12 | Lyra (Voice) | He asked me to tell you something. 'Tell them I'll be late home.' | NEW | yes | 65 |
| 52 | awakening_13 | Heir | He said a fortnight. | NEW | Corran (E) + Elin (female D) | 40 |
| 53 | awakening_14 | Heir | Why are you helping me? | NEW | Corran (E) + Elin (female D) | 46 |
| 54 | awakening_15 | Lyra (Voice) | Because I couldn't help him. | NEW | yes | 28 |
| 55 | awakening_16 | Heir | That isn't a name. | NEW | Corran (E) + Elin (female D) | 36 |
| 56 | awakening_17 | Lyra (Voice) | No. You'll have it from me face to face. Not through a grille. | NEW | yes | 62 |
| 57 | awakening_18 | Heir | Twenty-two years of people deciding what I'm ready for. | NEW | Corran (E) + Elin (female D) | 110 |
| 58 | awakening_19 | Lyra (Voice) | What his sword kept, yours carries now. | NEW | yes | 39 |
| 59 | witness_call_01 | Lyra (Voice) | The door won't open. That device beside it... it isn't on any of my plans. | KEEP | no (existing take) |  |
| 60 | witness_discovery_02 | Rook | Ah. At last. I had begun to suspect the dead were better company. | KEEP | no (existing take) |  |
| 61 | witness_discovery_03 | Heir | What are you? | KEEP | Corran (E) + Elin (female D): words kept; new voices | 26 |
| 62 | witness_discovery_04 | Rook | A witness to rather more than I would care to remember. | KEEP | no (existing take) |  |
| 63 | witness_discovery_05 | Rook | And rather less than I ought. They cut a good deal out of me before they shut me away. | KEEP | no (existing take) |  |
| 64 | witness_discovery_06 | Heir | Who did? | KEEP | Corran (E) + Elin (female D): words kept; new voices | 16 |
| 65 | witness_discovery_07 | Rook | If I knew, I should be a happier ornament. Lift me out. I weigh very little, and I know this road. | KEEP | no (existing take) |  |
| 66 | witness_discovery_08 | Lyra (Voice) | I do not know what that is. I do not like not knowing. | KEEP | no (existing take) |  |
| 67 | witness_discovery_09 | Rook | The voice in the walls disapproves of me. Good. We shall get on. | KEEP | no (existing take) |  |
| 68 | witness_name_01 | Heir | Have you a name? | NEW | Corran (E) + Elin (female D) | 32 |
| 69 | witness_name_02 | Rook | Rook. That much they left me. | NEW | yes | 29 |
| 70 | witness_name_03 | Heir | At least one of you has one. | NEW | Corran (E) + Elin (female D) | 56 |
| 71 | witness_name_04 | Rook | Coy, is she? I had her down as rude. | NEW | yes | 36 |
| 72 | witness_chamber_01 | Rook | They set me here to watch that cradle. You are what it kept. Let me see you safely out. | KEEP | no (existing take) |  |
| 73 | witness_chamber_02 | Rook | This door answers to the old seals. So, as it happens, do I. | KEEP | no (existing take) |  |
| 74 | awakening_20 | Lyra (Voice) | That was his, too. | NEW | yes | 18 |
| 75 | first_road_01 | Lyra (Voice) | The doors above you open onto what was a fortress. Walk. Your body remembers how, even if you don't. | KEEP | no (existing take) |  |
| 76 | first_road_02 | Lyra (Voice) | Tap where you want to go. If something stands in the way, it has been standing there a long time. | KEEP | no (existing take) |  |
| 77 | first_road_03 | Heir | There's a keep out there. He saw people taken into it. | NEW | Corran (E) + Elin (female D) | 108 |
| 78 | first_road_04 | Lyra (Voice) | The station under it. That's where he was going. It's the only way out, too. | NEW | yes | 76 |
| 79 | w_courtyard_sky_01 (optional) | Rook | Still the same sky. I'd hoped someone would have done something about that. | NEW | yes | 75 |
| 80 | courtyard_0_01 | Lyra (Voice) | Those statues were kings once. People prayed to them. Some of them answered. | KEEP | no (existing take) |  |
| 81 | w_courtyard_approach_01 | Rook | So this is what became of the outer court. It had a grander name when it stood. I forget it. Mercifully. | KEEP | no (existing take) |  |
| 82 | courtyard_1_01 | Lyra (Voice) | Look beneath the armour. There's still light. Something was keeping it alive. | KEEP | no (existing take) |  |
| 83 | sx_cy_cycle_count_01 (optional) | Lyra (Voice) | That mark was not there the first time. Or you could not see it. I cannot tell which is worse. | KEEP | no (existing take) |  |
| 84 | w_courtyard_chest_01 | Rook | Garrison issue. Somebody counted every piece out. I have a terrible feeling it was me. | KEEP | no (existing take) |  |
| 85 | courtyard_2_01 | Lyra (Voice) | It salutes before it strikes. Somebody drilled it. The drill is all that is left. | KEEP | no (existing take) |  |
| 86 | sx_cy_loose_stone_01 (optional) | Lyra (Voice) | That one has been lifted before. Often, and carefully. | KEEP | no (existing take) |  |
| 87 | courtyard_3_01 | Lyra (Voice) | The winch should hold. Strange how much of their work still does. | KEEP | no (existing take) |  |
| 88 | w_courtyard_gate_01 | Rook | That gate once bore the banners of thirteen kings. Now look at it. Eternity has a peculiar sense of humour. | KEEP | no (existing take) |  |
| 89 | rebirth_2_01 | Lyra (Voice) | You remembered something this time, didn't you? | KEEP | no (existing take) |  |
| 90 | courtyard_3_02 | Heir | He hid here. They walked them past in a line. Nobody fought. | NEW | Corran (E) + Elin (female D) | 120 |
| 91 | courtyard_4_01 | Lyra (Voice) | That one was built to break gates. When it swings, move aside. | KEEP | no (existing take) |  |
| 92 | w_courtyard_passage_01 | Rook | They built the passage narrow so that one man could hold it. Nobody asked which man. | KEEP | no (existing take) |  |
| 93 | sx_cy_charcoal_sketch_01 (optional) | Lyra (Voice) | Not of here. Somebody wanted that place found again. Keep it. | KEEP | no (existing take) |  |
| 94 | courtyard_5_01 | Lyra (Voice) | Rest. That candle is not a candle, but it will not hurt you. | KEEP | no (existing take) |  |
| 95 | w_courtyard_candle_01 | Rook | A candle three hundred years alight. In my day we called that a miracle. We were paid to. | KEEP | no (existing take) |  |
| 96 | sx_cy_second_candle_01 (optional) | Lyra (Voice) | I did not light that one. I want that understood. | KEEP | no (existing take) |  |
| 97 | courtyard_6_01 | Lyra (Voice) | He is still at his post. Nobody ever told him the war was over. | CHANGED | yes | 63 |
| 98 | courtyard_6_02 | Heir | The station's behind him. He was standing there then, too. | NEW | Corran (E) + Elin (female D) | 116 |
| 99 | w_sentinel_approach_01 | Rook | He does not speak any more. Whatever he guards, he guards it with the blade. | KEEP | no (existing take) |  |
| 100 | sentinel_retry_01 | Rook | Again, then. Take your time. Watch his blade. | KEEP | no (existing take) |  |
| 101 | sentinel_memory_01 | Archive | Record incomplete. Observer lost. Memory retained. | KEEP | no (existing take) |  |
| 102 | sentinel_memory_02 | Archive | Subject: gate sergeant. Forty-one years in service. Volunteered. Term promised: one winter. | KEEP | no (existing take) |  |
| 103 | sentinel_memory_03 | Lyra (Voice) | They were people. All of them. | KEEP | no (existing take) |  |
| 104 | w_sentinel_victory_01 | Rook | One winter, they told him. I believe I wrote that order down. I hope I argued. | KEEP | no (existing take) |  |
| 105 | sentinel_relief_01 (optional) | Heir | Sergeant. You're relieved. | NEW | Corran (E) + Elin (female D) | 52 |
| 106 | station_01 | Rook | A waystation. People came in at that end, and went on by cart. | NEW | yes | 62 |
| 107 | station_02 | Archive | Consignment record. Wenmere, Callow, Stayne. Three hundred and twelve persons. Forwarded: Blackwood Holding. | NEW | yes | 108 |
| 108 | station_03 | Heir | The villages he asked about. | NEW | Corran (E) + Elin (female D) | 56 |
| 109 | station_04 | Archive | Latest consignment: Harrowby. Thirty-eight persons. Forwarded eleven days ago. | NEW | yes | 78 |
| 110 | station_05 | Heir | Harrowby. I know people in Harrowby. | NEW | Corran (E) + Elin (female D) | 72 |
| 111 | station_06 | Lyra (Voice) | Eleven days. They're still doing it. | NEW | yes | 36 |
| 112 | station_07 | Rook | I know how this ledger is ruled. I'd rather not know why. | NEW | yes | 57 |
| 113 | station_08 | Heir | Then some of them could still be alive. | NEW | Corran (E) + Elin (female D) | 78 |
| 114 | station_09 | Lyra (Voice) | If they are, they're in the Blackwood. | NEW | yes | 38 |
| 115 | station_10 | Rook | The old royal forest. I know the road, and I've never liked it. | NEW | yes | 63 |
| 116 | station_11 | Heir | And whoever sends them? | NEW | Corran (E) + Elin (female D) | 46 |
| 117 | station_12 | Lyra (Voice) | Every road in this kingdom ends at him. Start with the forest. | NEW | yes | 62 |
| 118 | station_13 | Lyra (Voice) | There's a stair at the back. Someone's been waiting at the bottom of it. | NEW | yes | 72 |
| 119 | station_14 | Heir | Orren. | NEW | Corran (E) + Elin (female D) | 12 |
| 120 | orren_meet_01 | Orren | Look at you. Still in one piece. | NEW | yes | 32 |
| 121 | orren_meet_02 | Heir | Mostly. | NEW | Corran (E) + Elin (female D) | 14 |
| 122 | orren_intro_01 | Orren | Come here. Let's see what you've brought me. | CHANGED | yes | 44 |
| 123 | orren_meet_03 | Orren | I set that core in blank. Look at it now. | NEW | yes | 41 |
| 124 | orren_intro_02 | Orren | That core's older than my whole line. Mind you don't drop it. | CHANGED | yes | 61 |
| 125 | orren_meet_04 | Orren | Twenty-two years mending that thing for her. You'd better have come out right. | NEW | yes | 78 |
| 126 | orren_meet_05 | Heir | Her. The voice. Who is she? | NEW | Corran (E) + Elin (female D) | 54 |
| 127 | orren_meet_06 | Orren | Someone who asked to tell you herself. I gave my word. | NEW | yes | 54 |
| 128 | orren_meet_07 | Heir | Then you tell me. | NEW | Corran (E) + Elin (female D) | 34 |
| 129 | orren_meet_08 | Lyra (Voice) | Not here. He listens on these old lines for names, and mine is one he knows. | NEW | yes | 76 |
| 130 | orren_meet_09 | Lyra (Voice) | There's a room on your road he can't hear. I'll tell you there. All of it. | NEW | yes | 74 |
| 131 | orren_meet_10 | Orren | Aye. And don't you leave it too long. | NEW | yes | 37 |
| 132 | orren_meet_11 | Heir | Harrowby's people were sent to the Blackwood. | NEW | Corran (E) + Elin (female D) | 90 |
| 133 | orren_meet_12 | Orren | Then you'll not go in that plate. My grandad burned charcoal on the edge of that wood. Nothing in there fights fair. | NEW | yes | 116 |
| 134 | orren_intro_03 | Orren | Bring me shards and coin. Your armour remembers its shape. I just remind it of its shape. | KEEP | no (existing take) |  |
| 135 | chapter1_close_01 | Heir | Harrowby first. Then him. | NEW | Corran (E) + Elin (female D) | 50 |
| 136 | rebirth_5_01 | Lyra (Voice) | Those memories aren't orders. You don't owe the dead your future. | KEEP | no (existing take) |  |
| 137 | chapter1_close_02 | Rook | She's right, I'm afraid. I find that very trying. | NEW | yes | 49 |
| 138 | orren_idle_01 (optional) | Orren | A fine blade's no use if you don't know how to care for it. | KEEP | no (existing take) |  |
| 139 | orren_talk_warden_01 (optional) | Heir | What was he like? Not the stories. | NEW | Corran (E) + Elin (female D) | 68 |
| 140 | orren_talk_warden_02 (optional) | Orren | Late for everything but a fight. He'd bring me broken things and say they'd do better with me. | NEW | yes | 94 |
| 141 | orren_talk_warden_03 (optional) | Heir | He left me with your da for a fortnight. | NEW | Corran (E) + Elin (female D) | 80 |
| 142 | orren_talk_warden_04 (optional) | Orren | Aye. My ma kept your place at the table for a year. | NEW | yes | 51 |
| 143 | orren_talk_luck_01 (optional) | Heir | His sword. The one in the block. You knew it? | NEW | Corran (E) + Elin (female D) | 90 |
| 144 | orren_talk_luck_02 (optional) | Orren | Knew it? My da sharpened it every spring, and his da before him. Your folk called it the luck of the house. | NEW | yes | 107 |
| 145 | orren_talk_luck_03 (optional) | Heir | Why did yours keep it? | NEW | Corran (E) + Elin (female D) | 44 |
| 146 | orren_talk_luck_04 (optional) | Orren | Nobody remembered. Calders keep Marrek steel. That's all I was ever told. | NEW | yes | 73 |
| 147 | w_talk_sword_01 (optional) | Heir | This sword. They say it is enchanted. | KEEP | Corran (E) + Elin (female D): words kept; new voices | 74 |
| 148 | w_talk_sword_02 (optional) | Rook | It is a tool nobody remembers how to make. That is all an enchantment has ever been. | KEEP | no (existing take) |  |
| 149 | w_talk_sword_03 (optional) | Rook | Keep it clean. It will outlast us both, and it knows it. | KEEP | no (existing take) |  |
| 150 | w_talk_lyra_01 (optional) | Rook | Our voice in the walls says she has waited a very long time. Ask her how she knows how long. | CHANGED | yes | 92 |
| 151 | w_talk_lyra_02 (optional) | Lyra (Voice) | I counted. | KEEP | no (existing take) |  |
| 152 | w_talk_lyra_03 (optional) | Rook | From inside? One cannot count from inside. I tried. | KEEP | no (existing take) |  |
| 153 | w_talk_lyra_04 (optional) | Lyra (Voice) | Then we counted differently. I had something to wait for. | KEEP | no (existing take) |  |
| 154 | w_talk_smith_01 (optional) | Heir | Orren does not trust you. | KEEP | Corran (E) + Elin (female D): words kept; new voices | 50 |
| 155 | w_talk_smith_02 (optional) | Rook | Sensible. His line kept the old craft alive by trusting nothing they couldn't take apart. | CHANGED | yes | 89 |
| 156 | w_talk_smith_03 (optional) | Rook | I should like him, if he would stop looking at my seam. | CHANGED | yes | 55 |
| 157 | w_talk_kings_01 (optional) | Heir | Thirteen kings. Did you know them? | KEEP | Corran (E) + Elin (female D): words kept; new voices | 68 |
| 158 | w_talk_kings_02 (optional) | Rook | I knew eleven. One died too early to matter. One I have been made to forget. | KEEP | no (existing take) |  |
| 159 | w_talk_kings_03 (optional) | Heir | Which one? | KEEP | Corran (E) + Elin (female D): words kept; new voices | 20 |
| 160 | w_talk_kings_04 (optional) | Rook | If I could tell you that, they would have done poor work. | KEEP | no (existing take) |  |
| 161 | w_talk_people_01 (optional) | Lyra (Voice) | They were people. Every one you have cut down. | KEEP | no (existing take) |  |
| 162 | w_talk_people_02 (optional) | Rook | They were volunteers. That is worse, and she knows it. | KEEP | no (existing take) |  |
| 163 | w_talk_people_03 (optional) | Lyra (Voice) | They were lied to. | KEEP | no (existing take) |  |
| 164 | w_talk_people_04 (optional) | Rook | They were. By persons like me, in rooms like this. I merely wrote it down neatly. | KEEP | no (existing take) |  |

**Line counts** (each script line once; the arrival line is counted under KEEP for its Corran id, and its Elin id gen2_arrive_f_01 is CHANGED): NEW 70, CHANGED 9, KEEP 84; total 163 spoken lines, plus 1 on-screen text (the letter).

**Characters to record, by voice** (heir lines once per voice):

| Voice | Takes | Characters | of which optional |
|---|---|---|---|
| Narrator | 3 | 236 | 0 |
| Monarch | 2 | 158 | 0 |
| Taren | 5 | 136 | 0 |
| Heir, Corran (male E) | 37 | 1,065 | 273 |
| Heir, Elin (female D) | 37 | 1,065 | 273 |
| Lyra | 18 | 993 | 0 |
| Rook | 10 | 607 | 311 |
| Archive | 2 | 186 | 0 |
| Orren | 12 | 788 | 325 |
| **All voices** | **126** | **5,234** | **1,182** |

Notes:
- Phone Test 03 has recorded takes for every KEEP line; they stay in the build for Phone Test 03 and are untouched.
- Taren's five new lines are recorded in male voice D, the same voice as his four kept takes.
- Lyra's Generation I lines (gen1_engine_01, _03, _04) take the heavier, broken machine edge; all her other lines the
  approved stronger edge. The letter (gen1_letter_01) is on-screen text and is not recorded.
- Orren: check each brogue take by transcript for doubled readings (two earlier takes said the line twice).
- Ansel and Neve are not in Chapter I.
