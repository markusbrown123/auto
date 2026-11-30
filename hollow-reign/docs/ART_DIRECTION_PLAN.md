# Hollow Reign: character and environment art-direction plan

2026-11-30. Deliverable 7 of `docs/CREATIVE_DIRECTION.md` (section 22). A plan only: nothing in the game was changed,
nothing was generated, nothing was bought, no model was commissioned. Every proposed spend below is a proposal with an
estimate, waiting for the owner.

**Revised 2026-11-30 (story revision 3)** after the owner settled every open story and art decision
(`docs/OWNER_DECISIONS_2026-11-30.md`, A1 to A8) and the voices were picked (`docs/VOICE_SELECTION.md`). Changed: the
fortress (1.8), the characters (2.1 to 2.4, 2.7, 2.8, 2.10), the Engine chamber, the waystation and the Lamphouse (3.3,
3.5, 3.6), the starter blades (4.3) and section 8, now a record of settled decisions. The canon (`STORY_BIBLE.md`,
`CHARACTER_BIBLE.md`, `TIMELINE.md`) has landed, so limit 1 below no longer applies: where this plan and the canon
differ, the canon wins on story and age, this plan on costume and look. The text before this revision is
`docs/archive/ART_DIRECTION_PLAN_v3.md`.

**What this was written from.** The owner's direction (`CREATIVE_DIRECTION.md`, sections 1, 4, 6-8, 10-12, 19), the
four-panel board and the two targets in `docs/art_reference/`, the current captures (`marketing/pt03/`,
`armory_v2/`, `helm_reshape/`, `generations_pass/`, `road_pass/`, `knight_v4/`), the concepts in `art/concept/`, the
world code in `src/world/`, `GRAPHICS_BIBLE.md`, `MODULAR_ARMOR.md`, `EQUIPMENT_DESIGN_BIBLE.md`,
`UNREAL_MIGRATION.md`, `SPENDING_LOG.md`, and the graphics audit (`GRAPHICS_AUDIT.md`, present but with unfilled
placeholders in places; its measured findings are used, its summary is not yet written).

**Three honest limits.**
1. **The new `CHARACTER_BIBLE.md` had not landed when this was written.** The file in `docs/` is still byte-identical
   to the archived v1 (the "Unbound" story the owner has replaced). The character sections here are therefore written
   from the direction itself. Where I had to assume something the direction does not state (ages, who voices the
   father, what "transfer station" means), it is marked **ASSUMED** and listed in section 8 for the narrative bible to
   confirm or overrule. The bible wins where it disagrees.
2. **I have not heard the voices.** "Fits the approved voice" below means fits the voice as described in the brief
   (Monarch designed B, Rook designed C, Lyra designed B with a stronger machine edge, male knight designed D, female
   knight candidate D, Orren a hearty Scottish brogue). The match can only be judged by the owner with the recording
   playing beside the face, which is how section 6 proposes to show the concepts.
3. **Nothing here is an iPhone measurement.** Section 7 is reasoning from settings and from the audit's arithmetic.

---

## 1. Visual pillars

### 1.1 What each reference contributes

| Reference | What is in it | What Hollow Reign takes | What it does not take |
|---|---|---|---|
| Board, top left: **celestial scale** | A banded giant planet filling a third of the sky, lit from one side; apricot and dusty-violet cloud at golden hour; a haze-filled valley with points of light; one small figure in the foreground with their back to us | The sky as the largest thing in every exterior frame. Warm low sun, cool shadow. The figure small against the view. Distance shown by haze layers, not by fog colour alone | The armour, the ship, the city |
| Board, top right: **elegant architecture** | A pale jade-white citadel of stacked tiers and finials with formal terraces; crimson coral-like vegetation framing it | The "sacred, preserved, beautiful" register. Pale stone with fine vertical rhythm. Vegetation that is not Earth's in colour or habit (crimson, rust, bone-white) used as a framing mass against pale building | The specific tiered spire shapes |
| Board, bottom left: **grounded traversal** | A sandstone canyon with building fronts carved into the rock, colossal rusted beams crossing the gap, golden trees on ledges, mist below, a figure a few pixels tall on a path | Vertical, layered places where the route is visible before it is walked. Old infrastructure at giant scale built into the rock. Ochre stone, oxidised metal, yellow foliage | The specific arcade fronts |
| Board, bottom right: **realistic materials** | A grey stone castle on a forested cliff under plain daylight; walls that follow the rock; nothing glows | Construction that could stand up. Stone coursing, wall walks, towers where a mason would put them. Natural light. The baseline for every playable space | Nothing to avoid; this is the floor everything stands on |
| `target_ruins.webp`: **detail level** | Brick and stone arches swallowed by ivy and grass, ground mist, dead trees, an armoured body grown over | Layered depth (dark foreground frame, lit middle, hazy far). Growth breaking every line where stone meets ground. Broken wall-top silhouettes. One small story in each view | Its uniform gloom: this is the Courtyard's and the Blackwood's key, not the whole game's |
| `target_equipment_screen.jpg`: **UI** | Item large on the left, knight large on the right, compact card, categories along the bottom | Already followed by Armory v2 (`marketing/armory_v2/`). The knight on that screen is the closest the player ever looks at armour, so armour materials are judged there first | The art, names and icons |

### 1.2 The rule that joins them

**Playable ground is physical; the distance is celestial.** Within about 40 m of the camera everything is stone,
metal, cloth, wood, water and growth with believable construction (panels 3 and 4, the ruins target). Beyond it the
world opens: a planet, a moon, a broken orbital ring, one monumental structure on the skyline (panels 1 and 2).
A frame that has only the first is a medieval game. A frame that has only the second is a space game. Every exterior
key view has both.

### 1.3 Palettes

Region palettes are in section 3. These are the constants.

| Use | Colour | Notes |
|---|---|---|
| Sunlit warm stone | `#C9B79A` to `#A8957A` | Limestone and sandstone; the Courtyard's sunlit faces are currently a cold `#8E9196` grey |
| Shaded stone | `#5E6470` | Cool, but lit by bounce: never a flat fill |
| Pale sacred stone | `#E4E2D6`, jade cast `#CFE0D2` | The white citadels (panel 2). Not ceramic, not plastic: honed stone with staining in the joints |
| Canyon ochre | `#B9783E`, rust `#7A3B22` | Wyrm's Roost, oxidised old infrastructure |
| Golden-hour sky | zenith `#4B5E8C`, mid `#D9A679`, horizon `#F4D7A8` | Panel 1 |
| Planet | bands `#C7B7A6` / `#8E7F8C`, terminator to sky colour | Lit from the sun's side; already how `highland_planet.gdshader` behaves |
| Foliage, ordinary | `#5D6B3A`, dry grass `#A79A5A` | Desaturated; the high road's greens are currently too saturated (`road_pass/pair_vista_gen1.jpg`) |
| Foliage, Vaeloran | crimson `#8E2F2A`, amber `#C9952E`, bone `#D8D2C0` | One unusual species per region, used in masses, never sprinkled |
| House Marrek | oxblood `#6B1F1F` cloth, aged brass `#8C7440` | The family's colour across three generations |
| The Crown and the Monarch | pale gold `#C8B37A`, ivory `#E9E4D4`, ink blue `#1E2A44` | Ceremonial. No crimson: crimson belongs to the Marreks and to the Widow |
| Old technology, live | warm white `#FFE9C4` lenses, pale teal `#9AD6CF` for the Engine only | See 1.6 |

### 1.4 Light

- **Two keys, used on purpose.** *Celestial*: low sun (6 to 20 degrees), warm key against cool sky fill, long
  shadows, haze that catches the light. Used for arrivals, vistas, the Gen I approach, the Throne. *Grounded*: plain
  daylight or overcast, soft shadows, colour in the bounce. Used for travel, fights, workshops.
- **Interiors are lit by openings.** An oculus, a clerestory, a door left open, a forge. Not by strips in the walls.
- **Shade has colour.** Sunlit stone warms the shade beside it. Today ambient is one flat blue-grey from every
  direction (`GRAPHICS_AUDIT.md` section 5), which is the main reason the Courtyard reads grey and flat.
- **Not every place is dark.** Of the thirteen places in section 3, five are bright (Gen I approach, Gen I hall,
  sanctuary, Frozen Citadel, Hollow Throne), four are mid-key (Courtyard, transfer station, Cathedral, Roost) and
  four are dim (Engine chamber, Blackwood, Crypt, Deep). Only the Deep is oppressive.

### 1.5 Scale and composition rules

1. **Three depths in every key view**: a dark foreground frame (arch, trunk, broken wall), a lit middle where the
   player will go, a hazy far layer with the monument or the planet.
2. **One monument per vista**, placed off-centre, and the route bends toward it. Nothing else competes.
3. **The figure is small in vistas and large in fights**, never in between. A vista shot holds the knight under a
   sixth of frame height.
4. **Human scale is always present**: a door, a stair, a rail, a bench. Monumental structures are monumental because
   something 2 m tall stands beside them.
5. **Walls end in broken or stepped silhouettes**, never a ruled line against the sky.
6. **Props are placed where someone left them.** One small story per view (the ruins target's overgrown knight).
7. **The planet does not move between shots of one place.** Fix its bearing per region and keep it.

### 1.6 How technology sits in the architecture (Infinity Blade's level)

The stone carries the building. The technology is *in* it, old, and mostly dark.

- **Inlaid, not applied.** Conduits run in channels cut into masonry and covered with bronze plates. Mechanisms sit
  behind doors, in floors, inside plinths. A wall is a wall with one bronze-framed port in it, not a bulkhead.
- **Metals**: aged bronze, dark alloy, a little brass. No white ceramic panelling on playable-scale surfaces.
- **Light from technology is small and local**: lenses the size of a coin, a gauge, a seam on one mechanism. Warm
  white by default. As a working rule, emissive surfaces stay under about 2% of a frame, and no emissive line is
  longer than the thing it belongs to.
- **One impossible thing per place**: the orbital ring, a stone span that should not hold, a door that opens by
  itself. The rest obeys gravity.
- **Projections are events, not decoration.** Light in the air appears when Lyra speaks, when a record plays, when
  the Engine works. It is not ambient wallpaper.
- **Swords.** The relic blades are the most advanced objects most people own. Their technology shows as precision
  (perfect edges, a seam in the fuller, a mechanism in the guard), not as glow.

### 1.7 What to avoid, with where we do it today

| Avoid | Where it is in the build now |
|---|---|
| Neon and light strips | The Gen I command hall: cyan strips in the floor and walls (`marketing/pt03/material/f_throne_rows_old-A-C.jpg`); cyan seams on the `env_fu_*` kit and the duel arena bulkheads (`knight_v4/courtyard_duel_06.0.jpg`) |
| Spaceship corridors | The Engine chamber's panelled walls and ribbed vault; `future.gd`'s leaning ceramic bulkheads |
| Plastic surfaces | Knight plate at 72% metal with nothing to reflect (audit section 4); the Sentinel's maps are a glossy non-metal; pod and cradle shells in the chamber |
| Procedural-looking terrain | The high road's hills and grass cards (`road_pass/pair_vista_gen1.jpg`); the Courtyard's green slope behind the inner ward |
| Repeated block geometry | The Courtyard walls: flat planes with a drawn block pattern (audit section 8); the command hall's wall |
| The AI-video look | Soft, blotchy generated textures with no authored fine detail; melted edges; fused fingers; no ambient occlusion; no depth of field (audit sections 2, 7, 9) |
| Generic medieval | Crenellated grey curtain walls, red heraldic banners, braziers on tripods in the Courtyard |
| Generic fantasy monster | The Monarch as a masked, spiked, gaunt robed figure (`art/concept/monarch_v2.png`, `forgotten_monarch.glb`) |
| Spikes as design | Helm crests and pauldron fins on five of the ten suits (`helm_reshape/garrison_mesh_before_f_top_m_bottom.png`) |

### 1.8 The fortress: one place across three generations (settled, owner A8)

The build showed three different fortresses (the Gen I approach's silver spires, the Courtyard's grey crenellated
castle, the duel arena's ceramic bulkheads). Settled: one fortress, the Ring-Gate, combined from round 1's three
designs (`marketing/concepts_r1/img/19` to `27`):
- **B's walls and climb**: the outer fortress carved into and stacked up the cliff in many levels like a canyon city,
  old bronze-beamed bridges across the gorge, the road climbing on visible switchbacks to a twin-towered barbican.
- **A's orbital ring**: one thin, clean, straight arc across the sky and the planet; whole in Generation I, two
  segments down in II, lit along its seam in III.
- **C's citadel**: the pale white citadel of stacked tiers rising high inside the ring like a sacred city, the most
  prominent building on the skyline.
- **The standing stones kept**: forty, a hundred metres high, dressed pale stone with thin bronze seams, joined at their
  feet by a wall; the eastern arc fallen across the landward slope from S.279.
- **Combat spaces inside the walked environment**: every Courtyard fight happens in the yard, ward or passage the player
  walks through; no separate arena.
- **Realistic authored architecture**: real coursing, real blocks at corners and edges, broken and stepped wall tops,
  depth in every wall face. No flat walls with painted blocks.
- **The same place across the generations**, changing with age, destruction, vegetation and weather (`TIMELINE.md` 8):
  dawn and whole (S.278); autumn dusk, the arc fallen, overgrown (S.300); late winter, snow, the seam alight (S.325).

---

## 2. Characters

Format per character: silhouette and proportions; face and age; armour and clothing layers; materials and colour;
helmet; fit to the voice; and, for scenes they share, how Lyra and Rook appear with them.

### 2.0 How Lyra and Rook are shown, everywhere

**Rook (the Witness).** In the field he is the existing **mote**: an 8.4 cm ivory shell with a warm core and one
ring, which the owner arrived at after rejecting two larger designs. Keep it. He shows attention by turning the ring,
speech by the core's pulse. He is a person, so twice in the campaign the player should *see* the man: (1) in an old
court recording, life-size, monochrome warm light, grain and dropouts, where he is a lean man of about fifty in a
historian's long coat with ink-stained cuffs, quick eyes and an amused mouth; (2) at the confession, where the mote
projects the same figure unprompted and it cannot hold his face steady. Machine edge in the picture matches the
"light machine edge" in the voice: a faint shimmer on the projection, nothing more. He interacts with machinery by
docking: every old mechanism has a small cup he sits in (the chamber's maintenance housing already has one).

**Lyra.** Three stages, matching "initially through machinery, later revealed":
1. *Voice in the machinery* (Chapter I). A bronze speaking grille and a single lens that brightens with her voice.
   Each place she can reach has one, of the same design, so the player learns to look for it. No face, no figure.
2. *Recordings* (from the Cathedral of Ash). Engineer's logs: a real woman at a workbench, shot from a fixed lens,
   warm light. Early thirties, sleeves rolled, hair tied back, tired, quick hands. This is where the player first
   sees her and where the family resemblance to the father is visible before anyone says it.
3. *Projection* (late). A full-height figure of pale light when she chooses to face the heir. Slightly desaturated,
   edges breaking into fine vertical lines where the signal is weak: this is the "stronger machine edge" of her
   voice made visible, and it gets worse as the Crown degrades.

Projections and recordings are one shared look: warm white for the past (recordings), pale teal for the Engine
(Lyra live). Never blue hologram grids.

### 2.1 The father, Taren Marrek (Generation I, the First Oath)

- **Canon:** 42 at his death (S.278); his child is eight. Always male, in every playthrough. Concept 08 (the father).
- **Silhouette**: broad, settled, a little heavy in the shoulders; the oldest and plainest armour in the family. One
  asymmetric element: a single large left pauldron and an oxblood half-cloak from the left shoulder to the knee.
- **Face**: a long craggy face, high cheekbones, hollow cheeks, close-cut dark brown hair grey at the temples, a short
  beard dark with grey at the chin, a nose broken once, a pale scar through the left eyebrow.
- **Armour**: dark brushed steel, visibly maintained rather than new; brass buckles; a quilted dark-grey gambeson at
  the elbows and neck; the Marrek mark stamped small on the breastplate; the round shield, its boss the family mark.
  His sword is the only relic he owns.
- **Helmet**: the old road watch's rounded sallet with a low comb and one visor slit (helm sheet 15). Owner A2: on
  until a convincing head exists; then off before the Monarch and at his death.
- **Voice**: male voice D, as recorded. His son Corran is male voice E: two members of one family, not one man.
- **With Lyra and Rook**: Lyra is only the grille and lens in the Engine chamber, urgent and close, and names neither of
  them. Rook is not a companion yet: a three-note chime when the hall is sealed.

### 2.2 The heir, male: Corran (Generation II; male voice E)

- **Canon:** 30. Concept 08 (the son).
- **Silhouette**: the father's height, leaner and straighter. The existing `knight_m_v4` proportions (1.85 m,
  athletic, soldierly) are right and are kept.
- **Face**: the father's long face, younger and smoother; dark hair worn longer and tied back; clean-shaven; grey
  eyes; a forge burn on the back of the right hand.
- **Armour**: the Wayfarer starter set: compact fitted plate over a dark blue-grey woven undersuit with visible
  quilting at the joints, flat boots, a belt with real fittings, scabbard on the left hip. He inherits the father's
  round shield; the oxblood half-cloak comes later, re-hemmed.
- **Helmet**: compact, visored, closed at the neck ring (helm sheet 15, the starter helm).
- **Helmet off**: entering the Engine, first meeting Orren, Rook's confession, the second fall. On for the Courtyard
  and every fight. Fallback per A2.
- **With Lyra and Rook**: Lyra's lens in the chamber; Rook's mote at his shoulder, left side, at head height.

### 2.3 The heir, female: Elin (Generation II; female voice D)

- **Canon:** 30. Concepts 10 to 12 on the corrected body.
- **Body (owner A3)**: replaced after Phone Test 03 with realistic athletic anatomy, practical proportions and flat
  combat boots; **no heels, no moulded chest plate, no bare midriff line**; the existing armour refitted properly,
  without losing quality or animation compatibility.
- **Face**: the Marrek brow and strong jaw; dark hair in a single tight braid; grey eyes; composed, level gaze; reads
  older than 30 when still. "Regal" comes from stillness and posture, not ornament.
- **Armour, helmet, helmet-off scenes, Lyra and Rook**: as Corran. Same cuirass construction with a different cut.

### 2.4 The Last Heir: Ansel or Neve (Generation III)

- **Canon:** 30 in S.325; the second heir's child; raised by their other parent and Orren; no child of their own.
  Chosen on the hero screen after the second time jump, independently of the second heir's body.
- **Silhouette**: the same two bodies. Distinguished by equipment: armour that visibly combines three generations,
  the grandfather's left pauldron, the parent's half-cloak, new plate between; a winter cloak.
- **Face**: the family brow, younger, hazel eyes, sandy-brown hair, coast freckles; less hard than the parent.
- **Voice**: placeholders until Generation III is cast.
- **Helmet off**: facing the Kept (both helms come off); the ending.
- **Budget note**: a second face per body. In Godot this is the parent's head with a texture and hair change.

### 2.5 Lyra

Covered in 2.0. Design notes for the concept: early thirties, the father's younger sister, so the same brow and nose
in a narrower face; engineer's working clothes of the Crown service (dark fitted jacket with a high collar, tool
loops, an ivory sash of rank she has pushed out of the way); hands that are always doing something. Compassionate
and stubborn should both be readable with the sound off: soft eyes, set jaw. She is never armoured.

### 2.6 Rook

Covered in 2.0. The mote needs no new model. The recorded man needs one concept and, later, one figure seen only as
a degraded projection, which is forgiving of model quality.

### 2.7 Orren (voice: hearty Scottish brogue)

- **Canon (settled):** born spring S.260; **18** in Generation I (young apprentice), **40** in Generation II
  (experienced craftsman), **64** in Generation III (elderly mentor). Concept 05.
- **The current model** (`merchant_v1`, a lean grey-haired man of 65 to 70) becomes Generation III's Orren. Generation
  II needs a new 40-year-old Orren; he speaks unhelmeted in Chapter I, so he is the first character to need a real face.
- **Generation II**: big and barrel-chested, heavy-armed; a square heavy face, a nose broken long ago, deep laugh
  lines; a russet-red beard shot with grey, cropped short; thinning hair under a leather cap; burn freckles on thick
  forearms; the tip of the left little finger missing.
- **Generation III**: the same man 24 years on: the beard white, the back bowed, a leather patch over the left eye
  (half-blind since S.320), spectacles of ground crystal pushed up on the forehead, a stick under his arm he refuses to
  lean on, the same creased eyes.
- **Clothing**: a scorched leather apron over a rolled-sleeve linen shirt, a quilted waistcoat, heavy wool trousers and
  boots; the tools of two crafts (hammer and tongs; fine drivers, a loupe, a coil of bronze wire); an old glass lens on
  a cord.
- **Never armoured, never helmeted.**
- **With Lyra and Rook**: Rook docks in a cup on Orren's bench that Orren clearly made for him. Lyra speaks from the
  undying lamp in its niche, which Orren has repaired more than once, and it shows.

### 2.8 The Forgotten Monarch (voice designed B: powerful, ancient, controlled)

- **Settled (owner 24, A5): concept 02** (`marketing/concepts_r1/img/02_c1_monarch_b.jpg`). The masked, spiked
  `forgotten_monarch.glb` is replaced; the bought `monarch_v2` stays unwired.
- **Silhouette**: tall (about 1.93 m), gaunt, upright, narrow and still. A long ink-blue mantle that falls straight to
  the floor. A thin, closed circlet of pale gold, no points. A statesman in armour from across a hall, and a man who
  once inspired real loyalty.
- **Face**: bare, clean-shaven; hollow-cheeked and strong-jawed; a high forehead; heavy brows over deep-set pale grey
  eyes; close-cropped white hair receding at the temples; deep lines from nose to mouth; the stillness of a judge.
  About sixty (his body is held at 62).
- **Reconstruction, subtle**: fine seams along the left jaw under the ear, down the side of the throat into the gorget,
  and across the backs of the hands; the left hand a shade too even in colour; when the seat restores him, light runs in
  the seams for a moment. Nothing else on the face.
- **Armour**: ceremonial science-fantasy plate, the cleanest in the game: ivory enamel edged in worn pale gold over
  dark grey articulated plate, a high collar, long unbroken surfaces with one engraved line each; a fine dark mesh
  underlayer with small regular nodes at the neck and inner elbow; a long straight sword in a plain scabbard at the
  left hip.
- **Helmet**: none in conversation. A ceremonial helm for the fight is an option (helm sheet 16, the sovereign's helm).
- **With Lyra and Rook**: he hears Lyra and answers her without looking at the grille. He looks at the mote exactly
  once per meeting, and Rook stops talking when he does.

### 2.9 The Kept

- The Generation II heir, rebuilt as a royal guardian, wearing **the player's actual equipment** (the modular parts
  system makes this literal, and it already works: `generations_pass/kept_turn_28.0.png`).
- **What marks them as Kept**, without hiding the player's gear: the parent's cloak is gone and an ivory royal
  tabard hangs in its place; pale-gold restraint bands at neck, wrists and waist (the Monarch's colours laid over
  the family's); the undersuit replaced by the Monarch's dark mesh; armour scars left unrepaired.
- **Face**: the parent's, aged not at all, grey at the skin's edge. Seen when the helm comes off after the fight.
- **Fix needed**: the capture shows the Kept in bright mirror chrome in a cartoon-bright ruin. Both the material and
  the place need the section 4 and section 3 treatment before this scene can carry its weight.

### 2.10 The Ashen Sentinel

- A soldier who volunteered for one winter. **Silent.** He reads as an ancient human soldier transformed by centuries
  of preservation, not a magma monster.
- **Settled (owner A4): concept 14, made bulkier and more imposing**, keeping the burnt-iron materials: the garrison
  plate of the fortress scaled up by reconstruction, plates that no longer meet, dark mesh and bronze actuators in the
  gaps, plates bolted through; ash-grey, soot and burnt iron; one shoulder rebuilt in raw bronze, much larger than the
  other; a rotten winter cloak on the other shoulder; the head slightly bowed; a heavy plain greatsword. One warm light
  only: a dim lens behind the visor slit, which goes out when he falls. A tally of scratches on his left vambrace, one
  per winter.
- **What exists** (`ashen_sentinel.glb`): the mass and stillness are right; the magma veins and the wet-plastic finish
  are wrong. Now: a shader re-read (grey, rough, veins off, one visor lens). Later: a new model from concept 14.
- **Helmet**: never off. After the fight the visor is open and empty of light.
- **With Rook**: Rook goes quiet in his presence and says nothing glib afterwards.

### 2.11 The other bosses, in brief

Humans speak and have faces; monsters do not. Existing models are all first-generation Tripo figures (2026-11-25).

| Boss | Kind | Silhouette and identity | Place it belongs to |
|---|---|---|---|
| Hollow Executioner (blind obedience) | Human, rebuilt | Broad, hooded in a judge's cowl of office over plate; a single-edged sword of office; badge of a court that no longer exists | Fallen Courtyard's outer works or the Blackwood road |
| Pale Huntsman (distrust of technology) | Mortal human | Lean, **no old technology on him at all**: hide, wood, hand-forged iron, bone charms. The only boss with nothing glowing. Bare, weathered face | Blackwood |
| Crimson Widow (failed rebellion) | Human, kept alive by a system | Slender duelist in fitted dark plate; a crimson veil; a visible life-support collar and line she resents. Face seen | Cathedral approach |
| Cathedral Beast (experimentation) | Monster | Quadrupedal bulk in the remains of a ceremonial harness; pale hide grown over bronze fittings | Cathedral of Ash, lower facility |
| Gravewarden (forgotten identities) | Human, old | Stooped, robed keeper with a lamp-staff and hundreds of name-plates sewn to his mantle | Sunken Crypt |
| Frostbound King (regret) | Everbound human | The Monarch's opposite: once-fine white-and-silver armour gone matt with rime; an **open** crown; face seen through ice | Frozen Citadel |
| Devourer of Names (suffering) | Monster | A mass of mismatched artificial bodies and faces; the one true horror in the game | Hollow Deep |
| Veyrath, Skeldra, Azhurion | Engineered creatures | War animals with visible manufacture: harness points, plated spines, serial marks. Azhurion is half machine | Wyrm's Roost |

---

## 3. Environments

### 3.1 Generation I approach (the high road)

- **Identity**: the kingdom whole and kept. The brightest, most serene place in the game. Dawn gold from the sea.
- **Key view**: the road climbing to the fortress on its cliff, the pale citadel behind, the orbital ring whole
  overhead, the planet low in the north-west. (The planet, ring and aurora already exist in `highland.gd`.)
- **Change of direction**: the fortress on the hill becomes the stone fortress of 1.8 rather than silver spires.
  The lit guide strip down the road goes; milestone posts with a coin-sized lens replace it.
- **Vegetation**: wind-combed dry grass, low heather, one species of amber-leaved tree in the lee of rocks.
- **Materials**: dressed limestone road slabs with worn wheel ruts; turf; lichen-spotted rock.
- **Differs from the others by**: being intact, sunlit and inhabited (a cart, a watch fire, pennants that are whole).

### 3.2 Generation I hall (the Monarch's audience hall)

- **Identity**: sacred and preserved. A stone hall of state at its height. Awe, not menace.
- **Key view**: down the nave to the throne, which sits before a tall opening to the sky with the planet in it. The
  Monarch is backlit by the sky, not by a lamp.
- **Landmarks**: the Crown's housing above and behind the seat (a bronze ring set into the stone apse); a floor of
  inlaid metal lines that are a map of Vaelora's defences, unlit; tall ink-blue hangings.
- **Change of direction**: today it is a dark block-pattern wall with cyan light strips. The strips, the cyan and
  the block pattern all go. Pale stone, clerestory daylight, warm bounce.
- **The same hall in Generation III** is the Hollow Throne: the hangings rotted, the opening wider where the wall
  has gone, the floor's lines now lit because the defences are straining.

### 3.3 The Inheritance Engine chamber

- **Identity**: a machine room built like a chapel. The one place where technology dominates, and it is old, bronze
  and quiet. Lyra's place.
- **Key view**: the bed under the oculus's single shaft of light, with the sword holder beyond it.
- **What exists is close**: twelve-bay vault, oculus, cradle, sword holder, Rook's housing, Lyra's grille, no light
  strips (`chamber.gd`). The owner's process has already converged here.
- **Improve**: stone ribs and vault instead of plated panels (one material change); the cradle and pods lose their
  smooth white capsule shells (they read as plastic) for bronze-framed glass and worn enamel; evidence of the
  father's last hours left in the room (dried blood on the step, his sword standing in the block with the print of his
  bare hand on the grip, and his body in the first pod behind frosted glass, the pod's lamp dark).
- **Light**: the oculus and two caged lamps, as now. Pale teal only on the Engine when it runs.

### 3.4 The Fallen Courtyard, its gate and barbican

- **Identity**: the detail target (`target_ruins.webp`) made playable. A garrison yard three centuries abandoned,
  taken back by growth. Melancholy, not grim: late-afternoon sun, long shadows, birds.
- **Key views**: (a) from the hillside door, the yard falling away to the barbican with the citadel and planet above
  it (this view exists and is the best composition in the build: `pt03/castle/after/stop0_11.0.png`); (b) the
  portcullis and winch house; (c) the inner ward with the Sentinel at his post and the kneeling colossus.
- **Landmarks**: the kneeling Gate Colossus; the barbican's twin towers; the winch; the Sentinel's post, worn into
  the paving.
- **Vegetation**: ivy and bramble on the north faces, grass in every joint, saplings in the gutters, one mature tree
  that has split a wall. The Vaeloran species here is the amber-leaved tree, dead or bare: its leaves are on the
  ground.
- **Improve**: warm the stone (it is cold grey); break the wall tops (they are ruled lines with perfect
  crenellations); real blocks at corners and edges (walls are flat planes with a drawn pattern); replace the smooth
  green slope behind the inner ward with rock and scree; replace the red heraldic banners and tripod braziers with
  the fortress's own fittings; remove snow patches unless the season is decided (they read as white blotches); and
  make the duel arena the same place as the yard the player walked through.
- **Technology**: the portcullis is iron and the winch is a winch, but the counterweight housing has a bronze
  mechanism; the colossus is the one large machine; a row of dead lenses along the wall walk.

### 3.5 The transfer station behind the Sentinel (new)

- **Settled by the canon.** A processing waystation: where the taken were registered, quieted and sent on by cart to
  the Blackwood Holding. No transfer of minds happens here; that is done in the Cathedral's works.
- **Identity**: a railway platform after the last train. Clean, orderly, bureaucratic and therefore worse than a
  dungeon. The quietest place in Chapter I. **No gore, no cells, no chains.**
- **Key view**: from the door the Sentinel guarded, down a long vaulted stone hall to a dark tunnel mouth, daylight
  falling in bars from a clerestory onto rows of empty benches.
- **Landmarks**: the tally wall (bronze name-plates in thousands, by village; three villages' plates are new); a
  registrar's desk with a ledger machine Rook can dock in; the carriage cradle and its track into the tunnel; a
  wall map inlaid in metal with one line picked out toward the Blackwood, which gives the player the next objective
  in the picture as well as in the text.
- **Evidence, small and human**: stacked luggage with tags, children's shoes in a neat row, a coat left on a bench.
- **Materials**: pale dressed stone, worn bronze, dust. Light: cool daylight from above, one warm lamp at the desk
  that Lyra switches on.
- **Scope**: one room, walked through, no fight. It can be built from the Courtyard's stone kit and existing props.

### 3.6 Orren's workshop and the sanctuary

- **Location (settled, owner 6): the Lamphouse**, an old Crown maintenance station cut into the cliff under the
  Courtyard's keep, reached by the stair behind the waystation and from the shore by the sea stair. It must feel like a
  real place where people live and work, not a menu.
- **Identity**: the first *beautiful, sacred, preserved* place the player reaches, on purpose, straight after the
  Courtyard and the station. Home. Warm, lived-in, mortal.
- **Sanctuary**: a vaulted cliff room with the undying lamp in a niche (Lyra's voice), the sea through a slot of
  window; at the foot of the sea stair a small walled terrace with one crimson-leaved tree (the first Vaeloran colour
  the player sees close) and a basin fed by a spring. A kettle on the furnace lip, Orren's cot; in Generation II the
  Harrowby survivors' bedding along one wall.
- **Workshop**: off the cloister. Forge and anvil; a long bench with a disassembled relic blade laid out in order; a
  bronze lathe driven by a belt from an old engine that still turns; armour on stands (the player's sets, which the
  Armory already shows); racks of tools for two crafts; drawings pinned to the wall; a kettle. Working machinery is
  the direction's explicit request.
- **What exists**: a dark timber smithy backdrop behind the shop UI (`pt03/presentation/07_shop_first_sight.png`):
  warm and in the right spirit, but generic medieval, with no machinery and no garden.
- **Ages with Orren**: tidier and fuller in Generation II; in Generation III the tree is larger, there is a second
  stool nobody uses, and half the tools are hung up for good.

### 3.7 Skies

| Element | Rule |
|---|---|
| The planet | One banded giant, always in the same part of the sky for a given region; large (15 to 30 degrees across at the horizon). Day: pale, half-dissolved in the sky. Dusk: the brightest thing after the sun |
| The moon | One small, close, cratered moon, used sparingly (night scenes, the Citadel) |
| The orbital ring | A thin broken arc. Whole in Generation I, two segments down in II, lit along its seam in III (already built) |
| The fleet | Not seen until the Throne. Before that: an occasional slow point of light that is not a star. At the Throne: a line of them |
| Time of day | Each region has one, and keeps it (section 3.8) |
| Cloud | High, lit from below at dusk. The audit's clips show current clouds as soft smears: they need shape and a lit edge |

### 3.8 Later regions, in brief

| Region | Identity | Panel it draws on | Time and palette | Landmark on the skyline | Vaeloran growth |
|---|---|---|---|---|---|
| Blackwood | A forest that has swallowed a transit line; where the missing were taken | Ruins target | Overcast, green-black and rust, shafts of light | A dead relay tower above the canopy, re-lit | Colossal dark trunks with crimson undersides to the leaves |
| Cathedral of Ash | The research college where immortality was made; burned; still beautiful | Panel 2 | White stone, grey ash, low gold sun through a broken rose opening | The cathedral's own spire, half fallen | Bone-white creeper over white stone |
| Sunken Crypt | A flooded vault of stored minds; reverent, still | Panel 2, interior | Dim teal water-light, warm lamp points | Seen from inside: a shaft to the sky | Pale floating blooms on the water |
| Wyrm's Roost | A canyon fortress and its engineered-creature pens | Panel 3 | Sunset ochre and rust, mist below | Colossal beams across the canyon; a volcano's glow behind | Golden trees on the ledges |
| Frozen Citadel | The intact white citadel, preserved under ice; the most beautiful region | Panels 2 and 1 | Hard bright blue day, white and silver; the moon in daylight | The citadel itself, whole | Frost-flowers; evergreens of deep blue-green |
| Hollow Deep | Under everything; failed transfers | None: the deliberate exception | Near dark, sick amber | None: no sky | Fungal growth on old conduit |
| Hollow Throne | The hall of 3.2 three centuries on, open to the sky | Panel 1 | Golden hour, planet huge, the fleet visible | The orbital defences and the fleet | None: stone and sky |

---

## 4. Armour and weapons

### 4.1 The language: elite far-future knights

Three visible layers on every figure, each a different material:

1. **Undersuit**: dark woven technical cloth with quilted and ribbed zones at the joints, non-metal, roughness 0.85
   and up. Visible at neck, armpit, inner elbow, waist, back of knee. This is where "futuristic" shows most.
2. **Soft armour and fittings**: leather straps with real buckles, a belt, a scabbard frog, a half-cloak or tabard.
3. **Plate**: fitted, overlapping, made by someone: rolled edges, visible rivets or flush fasteners, an articulation
   line where a joint needs one. Nothing stands more than about 3 cm off the body except the pauldron and the cloak.

**Technology, subtle**: a flush seam where a helm seals to its collar; a small lens at the temple; a mechanism in a
gauntlet; etched maker's marks. No light lines on armour (the owner's "don't do the neon glow" of 2026-11-27 stands).

**Helmets**: one clean closed curve from brow to nape. A single visor shape per family (slit, T, split, grille).
No crests, horns, fins or spikes. A low comb is the limit. The shape must read from behind, which is where the
player sees it.

**Proportions**: realistic. Head about one-seventh to one-eighth of height. Flat boots on both bodies.

### 4.2 Distinct silhouettes per set

Ten suits exist as parts. Each family needs one identifying shape that survives mix-and-match (the shape lives in
helm and shoulders, which is what the camera sees):

| Family | Identifying shape | Finish |
|---|---|---|
| Wayfarer (starter) | Round helm, small symmetric shoulders, half-cloak | Dark brushed steel |
| Crownless (garrison) | Sallet with a low comb, linked pauldron-and-gorget | Brushed steel, brass |
| Ashbound | Layered shoulder lames (not feathers) | Soot-grey, blued edges |
| Widow | Slim, asymmetric: one plated arm, one bare sleeve | Black satin, matt cloth |
| Gravekeeper | The one hooded family (deliberate): cowl over a faceplate | Bone-grey, cloth-heavy |
| Frostwarden | High collar and a short shoulder cape | White enamel, silver |
| Sovereign | Longest unbroken surfaces; one engraved line per plate | Ivory and pale gold |
| Dragonforged | Overlapping scale on shoulder and skirt only, plain elsewhere | Oxidised bronze |
| Architect | Faceted flat planes; the most "manufactured" | Gunmetal, matt |
| Marrek heirloom (Gen III) | The grandfather's single large left pauldron | Mixed, repaired |

### 4.3 The sword as the primary weapon

- Every sword is a made object with a believable cross-section (already true of the hybrid swords: our blade in a
  generated hilt, `EQUIPMENT_DESIGN_BIBLE.md`).
- A relic blade is told from a plain one by **precision and construction**, not by glow: a seam along the fuller, a
  mechanism in the guard, a pommel that is clearly a housing. Light appears only on a strike.
- Distinct silhouettes by guard and blade profile: the ten swords already vary. Check them as black shapes at
  gameplay size, and fix any two that read the same.
- Scabbard on the left hip, shield on the back when walking; grips exact (the direction's section 12).
- **The four starter blades (settled, owner 27; `STORY_BIBLE.md` 3.3).** Orren's work, on the four existing models,
  each with a pommel built as a housing for a pale blank core. Distinct by profile, weight and finish:
  | Blade | Model | Profile | Finish | Role |
  |---|---|---|---|---|
  | Hearthsteel | Wayfarer | straight arming sword, plain cross, round pommel | satin grey, temper colours (straw to blue) at the shoulders, oxblood leather grip | balanced |
  | Tidewater | Silver Vow | slim, hollow-ground, a longer grip, teardrop pommel | watered steel like tide-lines on sand, bright polish, brass gone faintly green | light |
  | Forge-Black | Ashbrand | broad hand-and-a-half, ring guard, squared pommel | fire-black, only the edges ground bright, iron fittings | heavy |
  | Long Watch | Veilcutter | long, narrow, stiff, diamond section, ricasso | matt grey steel (not the reward's glass), a line of etched tally marks down the fuller | precision |
  The later rewards on the same models (Ashbrand, Silver Vow, Veilcutter) keep their names and get their own finish.
  What the core holds (a keyed copy of the house core: records and authorization) is the same in all four, and it never
  glows except on a strike and in the awakening.

### 4.4 Fixes to what exists

| Problem | Evidence | Fix, cheapest first |
|---|---|---|
| **Glossy, plasticky plate** | Audit section 4: 72% metal, nothing to reflect, no occlusion, patchwork maps; `armory_v2/m_helm.png`, `f_chamber_rows_old-A-C.jpg` | (1) Plate fully metal with authored roughness 0.45 to 0.6 and the undersuit fully non-metal. (2) One reflection probe per place. (3) A tiling detail normal (brushed steel, weave) over the generated maps. (4) Flag the 28 unflagged normal maps. All free; (2) is Godot-specific but small |
| **Spiky helms** | `helm_reshape/garrison_mesh_before_f_top_m_bottom.png`: female fin, male row of spikes | The reshape tool rounded both female helms. The male Garrison helm "does not collapse cleanly" (`MODULAR_ARMOR.md`): replace that one part with a newly generated compact helm ($0.30 as a static prop fitted to the head bone) rather than keep fighting the mesh |
| **Reshaped helms** | `helm_reshape/f_starter_after.png` | Acceptable as a stop-gap at gameplay distance. In the Armory at full size the lapped seam and stretched texture show. Treat reshaped helms as placeholders until a helm sheet is approved (section 6, C7) |
| **Wayfarer helm reads as a visor-less dome with a round ear disc** | `armory_v2/m_helm.png` | It is close to the brief. Needs a defined visor line and a neck seal; a texture and detail-normal job, not a new model |
| **Female body: heels, moulded chest, mannequin legs** | `heir_exit_after.png` | Not fixable by material. Replace the female host body (section 5) |
| **Spikes on five suit families** | `MODULAR_ARMOR.md` verdicts | Keep its recommendation: Frostwarden and Dragonforged replaced; Widow, Ashbound, Architect (male) de-spiked now and replaced later |
| **No undersuit detail** | The undersuit is a flat dark body | The detail-normal weave plus quilting lines in the shader mask: free |
| **Kept and Gen III scenes in mirror chrome** | `generations_pass/kept_turn_28.0.png` | Same material fix; those scenes predate the finish pass |

---

## 5. Gap analysis

**Verdicts**: KEEP (as is), IMPROVE (materials, dressing, lighting, composition; no new purchase), REPLACE (new
asset). Routes for replacements, cheapest credible first.

**Prices used** (from `SPENDING_LOG.md`, not new quotes): concept image at 2k, 1.25 to 1.75 Higgsfield credits (about
$0.05 to $0.07); Tripo rigged character $1.35; Tripo static prop $0.30. Balances at the log's last entry: Higgsfield
610.30 credits, Tripo $58.30. Freelance figures are my estimates of typical 2026 rates for mobile-quality work, not
quotes, and would need real quotes before any decision.

**Free libraries.** Poly Haven (textures, HDRIs, some models) and ambientCG (materials) are CC0: usable commercially
without attribution; confirm on each asset's page at download and record it in `docs/licenses/`. Scanned rock,
stone wall, moss, bark and ground materials from these two cover most of the environment material needs at no cost.
Fab/Quixel scans are not assumed free: check the licence and price per asset. MetaHuman faces are the obvious free
route for the Unreal prototype; whether they may be used in the Godot build must be checked against the current
licence before relying on it.

**One limit that shapes everything below: no character has a head.** The knights are generated suits over an
undersuit body with the helm as part of the mesh. Orren's head is a generated mesh with no facial shapes. Every
"helmet comes off" and every speaking face in the direction needs a head that does not exist yet, and Tripo does not
produce faces that hold up in close-up or that can speak. This is the largest single art gap.

### 5.1 Characters

| Character | Exists now | Verdict | How, and the cheapest credible route |
|---|---|---|---|
| Male heir, body and armour | `knight_m_v4` + 10 suits of parts | **IMPROVE** | Material fixes of 4.4 (free). Proportions are right |
| Male heir, face | Nothing | **NEW** | Concept first (C3). PT03: helm stays on, no cost. Later: authored head with facial shapes (freelance about $400 to $1,200), or MetaHuman in Unreal (free) |
| Female heir, body | `knight_f_v3`: heels, moulded chest | **REPLACE** | Concept (C4), then one Tripo model + rig, $1.35, then re-fit the ten female suits with `armor_split.gd` (free, hours of work and review). Not inside PT03 unless the owner asks |
| Female heir, face | Nothing | **NEW** | As male; wait for the voice decision |
| Father | Nothing of his own: the player's body plays him | **NEW (cheap)** | Male v4 body + Crownless/Wayfarer parts + cloak and one pauldron as a kit-bash (free). Face: as above; in PT03 his helm can come off only if a head exists, so either the helm stays on with the visor raised in shadow, or one head is bought. Decision 4 |
| Last Heir | Nothing of their own | **NEW (cheap)** | Kit-bash of existing parts (free). Face is a variant of the parent's |
| Lyra, voice in machinery | Grille in the chamber | **IMPROVE** | One bronze grille-and-lens design reused everywhere; built in code or one $0.30 prop |
| Lyra, recordings and projection | Nothing | **NEW** | Concept (C2). Chapter I does not need her figure. Later: one figure; the projection shader forgives a modest model ($1.35 Tripo may be enough for the projection; recordings in close-up need a real head) |
| Rook, mote | Built, owner-approved | **KEEP** | |
| Rook, the recorded man | Nothing | **NEW (later)** | Concept (C5). Not in Chapter I |
| Orren, Generation II | `merchant_v1` looks 65 to 70 | **REPLACE for Gen II / KEEP for Gen III** | Concept pair (C6) first. Then Tripo $1.35 for a 40-year-old Orren, or re-texture hair and skin on the existing mesh (free, limited: the build is lean and aged). He is unhelmeted and speaks, so he is the first character to need a real face |
| Forgotten Monarch | `forgotten_monarch.glb` (masked, spiked); `monarch_v2.glb` bought, unwired | **REPLACE** | Concept round (C1) is the most important in this plan. Then Tripo $1.35 for the armoured body with a closed ceremonial helm (works in Godot for the fight), and a real head for the conversation: freelance head about $400 to $1,200, whole hero character about $1,500 to $4,000, or MetaHuman in the Unreal prototype |
| The Kept | Works from parts | **IMPROVE** | Material fix; tabard and restraint bands as three small added parts (code or $0.30 each) |
| Ashen Sentinel | `ashen_sentinel.glb`, magma veins, wet finish | **IMPROVE now, REPLACE later** | Now: shader re-read of its maps (grey, rough, veins off, one visor lens): free and inside the PT03 rules. Later: concept (C8), then Tripo $1.35 |
| Other bosses (7) | First-day Tripo figures | **REPLACE, per region, later** | Concept two variants each when its region is in production; $1.35 each. About $10 for all seven |
| Dragons (3) | Rigged, in game | **IMPROVE** | Add manufacture details in texture and props; revisit at the Roost |
| Enemy classes (7) | `cls_*` | **IMPROVE** | Re-dress as garrison soldiers using the knight parts system where the skeleton allows |

### 5.2 Environments

| Environment | Exists now | Verdict | How, and the cheapest credible route |
|---|---|---|---|
| Gen I approach | `highland.gd`: land, sky, planet, ring, sci-fi citadel | **IMPROVE** | Keep the land, sky and route. Desaturate greens; re-skin the citadel to stone (decision 1); remove the lit road strip. Poly Haven/ambientCG rock and ground (free) |
| Gen I hall | `Arena` theme `command`: dark block wall, cyan strips | **REPLACE the dressing, keep the layout** | Pale stone, clerestory light, sky opening behind the throne; no strips. Built in code from the stone kit; CC0 stone materials. Concept first (E2) |
| Engine chamber | `chamber.gd`, rebuilt in Stage 1 | **KEEP layout, IMPROVE surfaces** | Stone ribs, bronze; cradle and pod shells; the father's traces. Free |
| Fallen Courtyard, gate, barbican | `court_route.gd`, `court_dress.gd`; strong composition, flat walls, cold grey | **IMPROVE** | 3.4's list. Real edge blocks and broken tops in code; CC0 stone, moss and ground scans replacing the procedural pattern; one reflection probe; warm bounce. Free. This is the PT03 candidate |
| Courtyard duel arena | `future.gd` ceramic bulkheads | **REPLACE the dressing** | Fight in the inner ward the player just walked into, or dress the arena from the same stone kit. Free |
| Transfer station | Nothing | **NEW** | One vaulted room from the Courtyard's stone kit plus four or five props (benches, desk, name-plate wall as a texture, luggage, carriage cradle): code plus about $1.50 of Tripo props, or free with CC0 models. Concept first (E1) |
| Orren's workshop | Timber smithy backdrop | **IMPROVE, then extend** | Add the bench, lathe, belt engine and armour stands (some exist as gear models). About $1.20 of props, or free kit-bash |
| Sanctuary | Not rebuilt in the new direction | **REPLACE the dressing** | Cloister, garden, tree, basin. Concept first (E3), since it sets the "beautiful place" bar |
| Skies | Planet, ring, aurora, clouds in shaders | **IMPROVE** | Bigger planet at dusk, cloud shape, fixed bearings. CC0 HDRIs can supply cloud detail and reflection content. Free |
| Vegetation | Grass cards, flat ivy cards, one dead tree | **REPLACE gradually** | CC0 scanned plants and ivy where licences allow; one generated Vaeloran tree per region ($0.30 each) |
| Region kits (42 props) and later regions | First-generation Tripo props, 42 to 65 px/m when scaled to building size | **REPLACE per region, later** | Do not rebuy now. The Courtyard's improved stone kit is the template; each region gets a concept pair (E6) when it enters production |
| A commissioned modular stone kit | n/a | Option, not recommended yet | Freelance about $1,500 to $4,000 for 20 to 30 pieces; a marketplace castle kit about $30 to $200 (licence must allow the engine used). Only worth it if the free route fails to reach the target in the Unreal prototype |

### 5.3 What this adds up to

- **Free and inside Phone Test 03's rules**: armour material fixes; Courtyard warmth, edges and growth; the Sentinel
  re-read; the hall's strips removed; the chamber's surfaces. None of it needs a purchase.
- **Small generation spend after concepts are approved**: about **$8 to $12 of Tripo** (female body, Orren Gen II,
  Monarch body, Sentinel, a helm or two, station and workshop props), inside the $58.30 wallet.
- **The one thing small money cannot buy**: believable speaking faces. Realistic options are (a) helmets on and
  faces off-screen for PT03; (b) MetaHuman in the Unreal prototype, free; (c) commissioned heads at about $400 to
  $1,200 each (Monarch, Orren, the two heirs, the father, Lyra: six heads, about $2,400 to $7,200). This is decision 3.

---

## 6. Concept-comparison plan

Nothing here has been generated. All of it needs the owner's approval first.

**How they are shown.** One review page per round. Each character row shows the variants side by side, and
**beside them a player with that character's approved recording**, so the face is judged against the voice (the
direction's section 10). Each image carries a number; the owner picks one or asks for a mix.

**Cost basis.** GPT Image 2.6 at 2k: 1.25 credits (low quality) to 1.75 (medium), as billed before. Faces and
character sheets at medium, environments at medium, variant thumbnails at low. Price each exact prompt with
`generate cost` before running (the lesson logged on 2026-11-29). About $0.041 a credit.

### Round 1: what Chapter I needs decided (make first)

| # | Subject | Variants | Credits | The decision it serves |
|---|---|---|---|---|
| C1 | The Monarch: face and ceremonial armour, full figure plus head close-up | 4 (bearded / clean-shaven; open face / with closing helm) | 7.0 | Whether to replace the masked design, and which face goes with voice B |
| C6 | Orren at about 40 and at about 64, same man | 3 pairs (6 images) | 10.5 | Whether Gen II Orren is a new model; which face fits the brogue |
| C3 | Male heir and the father, bare-headed, as a family pair | 3 pairs (6) | 10.5 | The family resemblance; which face fits voice D; the father's look |
| C4 | Female heir: body and armour without heels or moulded chest, plus face | 3 figures + 3 faces (6) | 10.5 | Whether to replace the female body; face against each candidate voice |
| C8 | Ashen Sentinel as a garrison soldier, rebuilt | 3 | 5.25 | How far to move from the magma design; shader fix only, or a new model |
| C7 | Helm sheet: six clean helm silhouettes, front, side and back | 2 sheets | 3.5 | Which helms replace the reshaped and spiked ones |
| E1 | Transfer station, the key view | 3 | 5.25 | Its register (platform, not dungeon), and what "transfer" looks like |
| E4 | The fortress as one place: cliffside stone, pale citadel, ring and planet, at dawn (Gen I) and late afternoon (Gen II) | 3 pairs (6) | 10.5 | Decision 1: one fortress design across generations |
| E3 | Sanctuary cloister and Orren's workshop | 2 + 2 | 7.0 | The "beautiful, preserved" bar; what the workshop contains |
| | **Round 1 total** | **40 images** | **70.0** | **about $2.90** |

### Round 2: after round 1 is answered

| # | Subject | Variants | Credits | The decision it serves |
|---|---|---|---|---|
| C2 | Lyra: the woman in the recordings, and the projection | 3 + 2 | 8.75 | Her face against voice B; the projection look |
| C5 | Rook as the recorded man | 3 | 5.25 | His face against voice C |
| C9 | The Kept: restraint bands and tabard over the player's gear | 2 | 3.5 | How the Kept is marked |
| C10 | Armour language: undersuit, Wayfarer, and three weight classes on the approved bodies | 4 | 7.0 | The suit regeneration spec, before any suit is rebought |
| E2 | Gen I hall and the same hall as the Hollow Throne | 2 pairs (4) | 7.0 | The hall without strips; the sky opening |
| E5 | Engine chamber in stone and bronze | 2 | 3.5 | How far to move from the panelled room |
| | **Round 2 total** | **20 images** | **35.0** | **about $1.45** |

### Round 3: later regions, only when each enters production

| # | Subject | Variants | Credits |
|---|---|---|---|
| E6 | Seven later regions, key view each | 2 each (14) | 24.5 |
| C11 | Seven other bosses | 2 each (14) | 24.5 |
| | **Round 3 total** | **28 images** | **49.0 (about $2.00)** |

**Proposed concept spend.** Round 1 now: **70 credits, with a ceiling of 80** to cover one corrected prompt per row
if a filter refuses or a result is unusable (about $3.30). Rounds 1 and 2 together: 105 credits, ceiling 120 (about
$4.90). All three: 154 credits (about $6.30). The Higgsfield balance at the log's last entry was 610.30 credits. No
round starts without the owner's go-ahead, and none of this buys a model.

**Caution about concepts.** Generated concept images are good at mood, face and silhouette and unreliable on
construction (straps that go nowhere, plates that could not articulate). They are a way to *choose*, not a spec.
After a choice, the chosen image is turned into a written spec (layers, seam rings, materials) before anything is
modelled. Faces that look right as paintings will not survive a Tripo conversion: see 5.3.

---

## 7. What Godot Mobile on an iPhone can show, and what waits for Unreal

No device measurement exists. This is reasoning from the renderer's features and the audit's arithmetic.

### 7.1 Realistic in Godot (Mobile renderer) for Phone Test 03 and after

| Goal | Achievable? | How | Cost, as far as known |
|---|---|---|---|
| Metal that reads as metal | Yes | Material fix + one `ReflectionProbe` per place | One probe per place; small. Probes are Godot-specific work, kept minimal |
| Warm, coloured shade | Partly | Gradient or sky-based ambient per place instead of one flat colour; warm fill lights placed by hand | Free at runtime. True bounce needs baked lightmaps (possible, but Godot-only work the engine rule discourages) |
| Crisper picture | Yes | Balanced preset as the phone default, 2x MSAA, mip bias back to 0; ASTC and 2048 for hero textures | Audit: 3.8 megapixels with 2x MSAA is a normal load for the chip, **to be measured**; hero textures at 2048 are affordable in 12 GB |
| Depth of field in close-ups and dialogue | Yes | `CameraAttributes`; supported on Mobile | Some fill cost in close-ups; measure |
| Composition, layering, haze by distance | Yes | Layout, fog and dressing: the Courtyard's first view already does it | Free |
| Real stone edges, broken wall tops | Yes | Geometry; 240k to 550k primitives a frame leaves room for several times more | Draw calls under 200 today; keep merged by material |
| Scanned stone, moss and ground textures | Yes | CC0 materials at 1024 to 2048 with a detail layer | Memory: no texture streaming in Godot, so a scene holds every set it references. Limit the number of 2048 sets per place |
| The planet, ring, moon, golden-hour sky | Yes | Already built as shader cards | 3 to 5 draws |
| Overgrowth | Partly | Alpha-cut cards with alpha-to-coverage; density limited by overdraw | The ruins target's grass density is not a phone density |
| Ground mist | Partly | Mist cards and depth fog (in place). No volumetric fog on Mobile | Shafts are faked with cards (in place) |
| Cloth movement | Partly | Bone-driven cloaks and tabards with simple spring motion; no cloth simulation | Small |
| Faces that speak | Only with real heads | Godot supports facial blend shapes; nobody has authored any. Jaw-only motion on a generated head will look wrong in close-up | Asset cost, not engine cost |
| Contact shadows, ambient occlusion | Weakly | Baked occlusion in textures; blob shadows under feet. No SSAO on Mobile | Free but approximate |

### 7.2 Waits for the Unreal prototype

- **Real bounce light and occlusion** (Lumen is not a 60 fps phone feature at full resolution either, but Unreal's
  mobile path has baked lighting workflows, a second shadow cascade and ambient occlusion that Godot Mobile lacks).
- **Temporal anti-aliasing and upscaling**, which is what removes shimmer on foliage and specular highlights.
- **Dense scanned foliage and rock** to the ruins target's level; volumetric fog and light shafts.
- **Believable faces**: MetaHuman heads with facial animation and lip-sync for the Monarch, Orren, Lyra's
  recordings and the helmet-off scenes.
- **Cloth simulation** on cloaks and mantles.
- **The seven later regions** at the Courtyard's standard: built once, in whichever engine wins the comparison.

### 7.3 What neither engine fixes

The generated source assets: soft textures with no authored detail, even triangle spread with no edge loops, fused
fingers, no occlusion maps. Unreal will light them better and show their softness more clearly. The route to "a real
premium game" for the hero characters runs through better source assets (an authored or MetaHuman head, a clean
female body, detail layers), whichever engine draws them.

---

## 8. Settled decisions (owner, 2026-11-30)

The eight decisions this section used to ask for, and the assumptions it listed, are settled
(`docs/OWNER_DECISIONS_2026-11-30.md`):
| Was | Settled |
|---|---|
| 1. One fortress | A8: B's walls and climb, A's orbital ring, C's citadel, the standing stones kept; combat inside the walked environment; authored architecture; one place across the generations (1.8) |
| 2. Replace the Monarch's design | Yes: concept 02, bare-faced, gaunt, about sixty, ivory and gold, seams at jaw, throat and hands (2.8) |
| 3. How faces are obtained | A1: professional, properly rigged human heads with good facial topology; licensed and suitable free resources first; no final hero face from a generated mesh; works in Godot and migrates to Unreal where practical |
| 4. The father's helm | A2: on until a convincing head exists; then off in personal and emotional scenes |
| 5. Replace the female knight body | A3: after Phone Test 03; athletic, practical proportions, flat boots; existing armour refitted (2.3) |
| 6. Orren at 40 in Generation II | Yes: 18 / 40 / 64; concept 05; the current model becomes Generation III's (2.7) |
| 7. The Sentinel | A4: the rebuilt garrison soldier of concept 14, bulkier, burnt iron, silent (2.10) |
| 8. Concept round 1 | Done (`marketing/concepts_r1/`). A5 approves Orren 05, family 08, the corrected female body, helms 15 and 16; the Monarch from 01/02 (02 chosen) |
Assumptions, against the canon: the father is 42 with a child of eight; the heirs are 30; the Last Heir is 30 (the
Engine's age rule, not 24 to 28 as assumed); Orren 18 / 40 / 64; Lyra 32; the Monarch's body 62. The father is always
male and keeps male voice D; Corran is male voice E, Elin female voice D (`docs/VOICE_SELECTION.md`). The Last Heir's
body is chosen after the second time jump. The transfer station is a processing waystation. The sanctuary is the
Lamphouse. The helmet-off scenes are as listed, plus Rook's confession; the Sentinel's never.

### Not done, and why

- No concept image was generated: concepts cost credits and need approval.
- No capture was rendered for this document: it uses existing captures only.
- The voices were not listened to (limit 2 above).
- Licences of specific Poly Haven, ambientCG, Fab or MetaHuman assets were not checked asset by asset; the rules in
  section 5 say what to check at download.
- Freelance prices are estimates, not quotes.
