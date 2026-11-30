# Hollow Reign: character development plan

Version 1, 2026-11-30, for the owner's review. **Planning only: nothing has been generated, bought or commissioned for
this document, and nothing in it starts without the owner's approval at the gate named.**

Characters: the Forgotten Monarch (Aldous Meridan), Lyra, Orren Calder (three ages), the two playable knights (the
second heir, male Corran and female Elin), and Rook. Canon and ages come from `CHARACTER_BIBLE.md` (v3),
`STORY_BIBLE.md` (v3), `TIMELINE.md` (v2) and `STORY_REVISION_2_SUMMARY.md`. Round 1 concepts and silhouettes:
`marketing/concepts_r1/` and `CONCEPTS_ROUND1.md`. Earlier route estimates: `ART_DIRECTION_PLAN.md` sections 2 and 5.

**Limits of this plan.** Nobody writing it has heard the voices, so the faces are matched to the voices as they are
described in writing. Vendor pages for MetaHuman and CGChannel were blocked by this session's network policy
(`www.metahuman.com`, `www.cgchannel.com`), so prices and licences in section 2 come from search-result extracts
dated 2026-11-30 and are cited to the pages those extracts came from. **Each one must be read on the live page before
any purchase.** Freelance figures are published ranges, not quotes.

---

## 0. Summary

| Character | Needed for Phone Test 04? | Recommended route | First paid step, and its cost |
|---|---|---|---|
| The Monarch | **Yes**: face to camera in the Generation I hall; the duel; the restoration | Round 2 face decision → body and armour from Tripo multiview + cleanup → head from a free human base (section 2.2), with about 20 blend shapes | Round 2 sheets, 6 credits (about $0.25); Tripo body, about $1.35 |
| Orren at 40 | **Yes**: the reunion is Chapter I's main conversation | The same route. The head is the first proof (Gate 3) | Round 2 sheets, 8 credits (about $0.33); Tripo body, about $1.35 |
| Orren at 64 and at 18 | No (Generation III; a memory or a time-jump shot at most) | Variants of the 40-year-old head and body (age shapes, texture, beard, posture). No new model unless a scene needs one | none until Generation III |
| Male knight (Corran; Taren shares the body) | Body yes (exists). Face optional (the visor-raised fallback stands) | Keep `knight_m_v4` and its parts. Add a head under the helm, from the same base; Taren is a variant of it | Round 2 sheets, 4 credits (about $0.16); the head, $0 on the free route |
| Female knight (Elin) | Body yes, if PT04 is played as Elin. Face optional (the same fallback) | Replace `knight_f_v3` with a body from the shared human base (flat feet, real legs), then re-fit the ten female suits. Tripo is the fallback | Round 2 sheets, 10 credits (about $0.41); the body, $0 (or $1.35 by Tripo) |
| Lyra | No (only a voice and a light in Chapter I) | Round 2b concepts only. Built with the Cathedral of Ash | Round 2b, 10 credits (about $0.41) |
| Rook | No (the mote exists and is approved) | Round 2b concepts only. The human figure is a projection, so a secondary-tier model | Round 2b, 10 credits (about $0.41) |

**Round 2 concepts:** **48 credits, about $2.00**, split into 2a (the Phone Test 04 four, 28 credits, about $1.15)
and 2b (Lyra and Rook, 20 credits, about $0.80). A 20% ceiling for corrections would make it 58 credits, about
$2.40. All of it is Higgsfield GPT Image 2.6 at 2k, at the round 1 prices.

**Money position** (`SPENDING_LOG.md`, last entries 2026-11-30):
- The original $100 cap stands at about **$86.35**, leaving about **$13.65**.
- Two allocations the owner authorised since then:
  - the Tripo graphics allocation: $35.55 spent, **$58.30** in the wallet, $5 of it kept for corrections;
  - the Higgsfield top-up: **554.80 credits** left after round 1.
- This brief states "a combined cap of $100 covers everything spent so far". Read literally, that is already passed
  if the two allocations count towards it. Open question 1 asks which pool pays.
- Every purchase and commission in section 2 is outside all three pools and needs a separate budget from the owner.

---

## 1. Characters

### 1.0 What every character must fit (from the code, skimmed)

- **Skeleton.** `SkinDriver.attach` (`src/chars/skin_driver.gd`) maps bones by Mixamo name (it strips the `mixamorig`
  prefix) and rejects a model that lacks any of these: Hips, Spine, Spine1, Spine2, Neck, Head, Left/Right Arm,
  ForeArm, Hand, UpLeg, Leg, Foot.
  - It also uses the Shoulder and ToeBase bones and the finger bones HandIndex1, HandMiddle1 and HandPinky1 for the
    grip.
  - All 38 existing humanoids share Tripo's 65-joint Mixamo-named skeleton, with 4 weights a vertex
    (`UNREAL_MIGRATION.md` 1.2).
  - Extra bones (Jaw, LeftEye, RightEye) are ignored by the driver, so a head can carry its own.
- **Animation.** The bodies are driven by the procedural rig (`fighter_rig.gd`) plus clips baked to
  `assets/anim/humanoid.res` (Game Dev Hero, Mixamo, Quaternius), layered on the bones listed in `CLIP_BONES`.
  `CineActor` (`src/cine/cine_actor.gd`) holds whole-body clips for the story scenes. A new character needs only the
  bone names and a sane rest pose: the feet are squared, and the facing is read from the hips at load.
- **Height.** `SkinDriver.HEIGHT = 1.95` scales every skin to 1.95 m. The bible's heights (the Monarch 1.93 m, Elin
  1.78 m) need a per-skin height. That is a small code change in a file other agents are editing; it is not made
  here, and is noted as a risk.
- **Armour.** The knights wear swappable parts fitted offline to a host body by `tools/armor_split.gd`
  (`ArmorParts.host_path`). A new female body means re-fitting the ten female suits to it.
- **Faces.** There is no facial animation, blend-shape code or lip sync in the Godot build. The dragons' jaw bone is
  the only mouth that moves. Godot imports glTF morph targets, so faces are an asset task plus a small playback
  layer.

### 1.1 Phone budgets (from `GRAPHICS_AUDIT.md` 7, 16 and 17)

Today's figures:
- Knights and foes carry 30k to 34k triangles, which the audit calls the right range for a phone hero.
- A 2048 texture set (colour and ORM in ASTC 4x4, normal in ETC2 RG11) is **16 MB with mipmaps**, against 2.7 MB for
  the old 1024 copy.
- The owner's limit for texture memory added by 2048 sets was **about 60 MB**. A duel adds 32 MB; the Courtyard road
  adds 48 MB.

| Tier | Who | Triangles, LOD0 | Head | Textures on the phone | Face rig in Godot |
|---|---|---|---|---|---|
| Playable hero | both knights (Taren, the Kept and the Last Heir are variants) | 30k to 40k for body and worn parts, as today | 6k to 8k, a separate mesh hidden under the helm; loaded only in helm-off scenes | body and armour: one 2048 set (16 MB). Head: one 1024 set (about 4 MB) | about 20 shapes |
| Conversation hero | Orren at 40, the Monarch | 35k to 50k | 8k to 12k, plus hair and beard cards 3k to 6k (alpha-tested; watch overdraw) | body: one 2048 set. Head: one 2048 set. About 32 MB a character | about 20 shapes, plus Jaw and eye bones |
| Secondary speaking | Lyra in her recordings, Rook as a man, Orren at 64 and at 18 | 20k to 35k | 8k | body: 1024 set. Head: 2048 for Lyra's close-ups, 1024 for the others | about 20 shapes (Rook's projection: jaw and blink only) |
| Non-speaking | guards, villagers | 10k to 20k | part of the body | one 1024 set | none |

- **Worst scene.** In the Lamphouse, the knight (16 MB) and Orren (32 MB) add about **+42 MB** over 1024 copies:
  inside the 60 MB limit. No foe is loaded there. The Generation I hall (Taren and the Monarch) is the same.
- **Sources stay large.** Texture sources are kept at 4096 in `art/` (outside the app) for Unreal and for later
  re-bakes. Only the phone copies are 2048 or 1024.
- **Blend shapes.** Keep a full 52-shape ARKit set in the source files (for Unreal and for capture), and import about
  20 into Godot:
  - blinks, left and right;
  - jaw open;
  - the nine Rhubarb mouth shapes (A to H and X);
  - brows up and down, the inner brow;
  - smile and frown, left and right;
  - squint.

  Each shape costs memory in proportion to the head's vertex count. **Estimate** about 0.3 MB a shape on a
  10k-vertex head (about 6 MB for 20), and measure it on the first head.
- **LODs.** Godot's automatic LODs, as now. The head drops its blend shapes beyond dialogue distance (a LOD with the
  shapes removed).

### 1.2 The Forgotten Monarch (Aldous Meridan)

| | |
|---|---|
| **Age** | Born S.-58. Body held at **62** since S.4; actual age 336 in Generation I, 358 in II, 383 in III. Looks 60 to 65 |
| **Role** | Chapter I (Generation I hall): four recorded lines face to camera, plus gen1_sister_02, the duel, the kneel and the restoration ("I am not the thing that is keeping me"), and the thrust that kills Taren. Generation II: recognises the family and makes his real argument; kills the heir at the second fall. Generation III: fights to keep the heir, not to kill them; ends for good |
| **Personality** | Intelligent, dignified, exhausted, courteous, utterly certain. Humour so dry it is almost cruelty. Counts people as numbers |
| **Voice** | Designed voice B: powerful, ancient, controlled, educated plain British. Never shouts. Recorded directions: "regal, unhurried", "patient", "almost regret; then nothing", "bored, final", "almost pity" |
| **Face** | A face that does its work with very little movement: a long, lean, lined face; a high forehead; deep-set pale grey eyes under heavy brows; a mouth that rarely moves more than it must; close-cut white hair. The bible gives a short white statesman's beard. Fatigue around the eyes, not cruelty |
| **Skin** | Real 62-year-old skin (pores, sun damage at the temples, thin skin over the cheekbones), but **too even**: no new blemish in three centuries. The left hand a shade too uniform, with fine seams across the back; a seam from behind the left ear down into the gorget; a ceramic plate under the skin at the left collarbone; dark mesh with nodes at the neck and inner elbow. Nothing on the face |
| **Body and posture** | 1.93 m, heavy-shouldered, upright, narrow and still. Weight centred; sits as if the throne were a chair at work; never wastes a step |
| **Costume** | Ivory-enamelled ceramic plates edged in worn pale gold over dark grey articulated plate; a deep ink-blue wool mantle falling straight; a plain closed circlet; a long straight sword in a plain scabbard. Conduit sockets at the spine stay hidden by the mantle until Generation III |
| **Silhouette** | A tall cone (the mantle) with a small head and a thin vertical crown line: the statesman across the hall. The concept silhouettes (`sil_monarch.png`) replace the old spiked, masked shape well |

**Round 1 (picks 01 or 02).**
- *Right in both:*
  - a believable older ruler, not a monster;
  - the armour palette and the long unbroken plates;
  - the ink-blue mantle;
  - the plain circlet;
  - the neck seam and the mesh at the collar.
- *01:* matches the bible (short white beard). But the face is warm and smiling: it reads as a kind grandfather,
  and the voice's "cold when he must be" is missing.
- *02:* clean-shaven, hollow-cheeked and stern. It fits "a mouth that rarely moves" and the voice better, but
  contradicts the bible's beard.
- *Wrong in both:*
  - the left-hand seams cannot be seen;
  - the long front plate between the legs, like a tabard, will clip in every stride and lunge;
  - the floor-length mantle hides the arms, which would make his duel unreadable, and our build has no cloth
    simulation (art plan 7.1).

**Round 2 must show.**
1. Two expression sheets, one on 01's face and one on 02's bone structure **with 01's trimmed beard**. Each has six
   heads: neutral; courteous half-smile; cold; tired; the strain of the restoration; fear (Generation III).
2. One turnaround of the chosen armour (front, side, back, three-quarter), with:
   - the left-hand seam visible;
   - a fight state: mantle thrown back off the sword arm or unclasped, the front plate split into two tassets;
   - the ceremonial closing helm from concept 03 shown open beside him, so the owner can decide whether he fights
     helmed.

**Family resemblance.** None: he is not related. He should look deliberately *unlike* the Marrek: a narrower,
higher-boned face, and pale eyes against their grey.

### 1.3 Lyra (Lyra Marrek, "Lyra, Crownwright")

| | |
|---|---|
| **Age** | Born S.245. Body held at **32** since S.277; her mind is 33 in Generation I, 55 in Chapter II, 80 in Generation III. In recordings she looks as she saw herself: a little younger, the hair neater |
| **Role** | Chapter I: a voice behind a grille and in the Lamphouse lamp, a handwritten letter (recommended unvoiced), and "LYRA, CROWNWRIGHT 3RD GRADE — INTEGRATED" on the records panel. **No figure.** Generation II: her face is first seen in her recorded logs in the Cathedral of Ash, then in projections. Generation III: makes the design work. Unbroken Dawn: in person, standing in a doorway |
| **Personality** | Compassionate, clever, stubborn; funny in a dry, tired way; impatient with people who will not look at evidence; carries guilt as a duty |
| **Voice** | Her designed voice B: plain British, quick, intelligent, warm under the restraint. A machine edge through machinery; none in the Cathedral recordings, which is how the heir knows her |
| **Face** | A long face; the strong Marrek nose; a wide mouth that sets in a stubborn line; dark, tired, intent eyes. Brows that pull together when she thinks; a quick lopsided smile she suppresses; she looks away rather than cry |
| **Skin** | Indoor pale; ink on the fingers; a healed lattice burn across the left palm and wrist |
| **Hair** | Dark brown, pinned up badly with a stylus through it (neater in the recordings) |
| **Body and posture** | Medium height, slight. Restless; talks with her hands; leans on whatever is nearest. In the late projections she stands very straight, as if afraid of fading. In the cradle: very still, very small |
| **Costume** | The Crownwrights' grey working coat with a high collar and three sleeve bands of rank; an ivory sash of rank pushed out of the way (art plan); a leather tool roll at the hip; plain boots. Never armoured |
| **Silhouette** | A slight figure in a long coat, hands always moving |

**Round 1.** Not concepted (the art plan put her in round 2).

**Round 2 must show.** Three face-and-figure variants, each a design sheet:
- a front full figure in the coat;
- a three-quarter portrait;
- a small projection treatment of the same face.

After the pick:
- a turnaround;
- an expression sheet: thinking; the suppressed smile; looking away; set jaw; the recording's younger self.

**Family resemblance.** Taren's sister, nine years younger: the same nose and brow line in a narrower face; dark eyes
where Taren and the heirs have grey. She must sit believably beside concept 08's Taren, and beside whichever face
Elin gets: Lyra is Elin's aunt.

### 1.4 Orren Calder (three ages)

**Assumed ages (open question 2):**
- **18**: S.278, an apprentice in his father's forge. Seen at most in a memory or a time-jump shot; the bible says
  "not shown" today.
- **40**: Chapter I, the Lamphouse forge.
- **64**: Generation III; half-blind since S.320.

| | |
|---|---|
| **Role** | Chapter I: the end-of-chapter reunion, the representative conversation that the direction wants made excellent first (orren_meet_01 to _10, orren_intro_01 to _03). Mostly three-quarter shots at the forge. Later: the Lamphouse hub in every chapter. In Generation III, the Last Heir's guardian; his governors make the Unbroken Dawn possible |
| **Personality** | Rugged, practical, humorous, protective. A teacher who needles; gentle with children and broken things; hides worry under jokes; when moved, he finds something to hammer |
| **Voice** | The approved hearty Scottish brogue (Barrett, re-recorded 2026-11-29): big, warm, gruff, laughing a little. The face must look like that voice: a large chest, a wide mouth, eyes that crease |
| **Face, all ages** | A broad, mobile, ruddy face; a short broad nose; bushy brows; a wide mouth; deep laugh lines from the 40-year-old on |
| **At 18** | Already big, heavy-armed, still soft in the face; the beard a young man's russet scruff; a full head of russet hair; no finger missing yet (PROPOSAL: the fingertip goes later) |
| **At 40** | Barrel-chested. A russet beard shot with only a little grey, cropped short so it will not catch fire. Thinning hair under a leather cap. Burn-freckled forearms; the tip of the left little finger missing. He stands with his feet planted |
| **At 64** | A white beard. The shoulders still big but the back bowed. A milky left eye or a leather patch. Ground-crystal spectacles pushed up on the cap. Heavier on his feet; carries a stick he refuses to use |
| **Costume** | A scorched leather apron over a rolled-sleeve linen shirt, a quilted waistcoat, heavy wool trousers and boots, a leather cap. The tools of two crafts (hammer and tongs; drivers, a loupe, bronze wire), and an old glass lens on a cord. Never armoured. At 64 the apron is patched; at 18, a plain apprentice's apron |
| **Silhouette** | Broad, low, square; an apron and big gloves; a hammer within reach |

**Round 1 (pick 05).**
- *Right:*
  - exactly the brogue's face: a broad laughing face, creased eyes, a big chest;
  - the costume list is complete;
  - the two ages are clearly one man;
  - spectacles and patch at 64.
- *Wrong:*
  - at "40" he reads nearer 50 (heavy grey, deep lines) and should be younger;
  - at "64" he reads 75 or more and leans on the stick, where the bible says he refuses to use it (carry it, don't
    lean);
  - the back is not visibly bowed;
  - the missing fingertip is not shown;
  - he and the existing `merchant_v1` (lean, 65 to 70) are different builds: `merchant_v1` is retired, not reused,
    for Generation III.

**Round 2 must show.**
1. An **age-progression sheet**: three heads at 18, 40 and 64, front and three-quarter, the same skull. It is shown
   beside the approved recording.
2. A turnaround at 40 (front, side, back, three-quarter), the fingertip visible, with the 40-year-old's grey reduced.
3. A turnaround at 64: bowed back, carried stick, patch, spectacles.
4. An expression sheet at 40: the roar of a laugh; a long silent look over a blade; squinting at fine work; a
   scowl; turning away to hide his face; "the joke gone".

**Family resemblance.** None by blood. He shares the Calder household's look only in costume: the heir's forge burn
comes from his forge.

### 1.5 The second heir, male: Corran Marrek (Taren shares the body)

| | |
|---|---|
| **Age** | Born summer S.270; **30** in Chapter I and at the second fall. Taren, the father, is 42 in Generation I |
| **Role** | The player's knight in Chapter I's Generation II. The same body plays Taren in Generation I, and the Kept in Generation III. Helm off: entering the Engine, meeting Orren, Rook's confession, the second fall (fallback: visor raised, face in shadow) |
| **Personality** | Controlled, watchful, quick to act, slow to trust. A dry Calder-table humour; anger banked like a fire |
| **Voice** | **Phone Test 04: designed voice E (male)**, the helmet effect with the helm on, chosen from the existing auditions so that he is distinct from his father, who keeps voice D (owner decision 17; `VOICE_SELECTION.md`). Same design brief as D: mature, grounded, warm low-mid, plain neutral British. Not yet recorded (Phone Test 03 plays D) and not yet heard. Recorded directions: "low, wary, plain; never melodrama" |
| **Face** | Taren's level brow and long straight nose, without the break; grey eyes; clean-shaven or short stubble. A face that reads older than 30 when still and younger when it smiles, which is rare. The jaw works when he holds something back |
| **Skin** | Weathered by road-watch service; a burn scar across the back of the right hand from the Calder forge |
| **Hair** | Dark, longer, tied back for the helm |
| **Body and posture** | His father's height (rig 1.95 m), leaner. Upright and economical; his father's square stance, copied as a child. Touches the hilt's core when uncertain; the occasional half-second stillness of someone hearing a memory |
| **Costume** | Orren's plain plate in the road watch's pattern over a dark blue-grey gambeson; the father's dented round shield; then whatever the modular kit dresses |
| **Silhouette** | The player's modular kit: square, plain, nothing that flares |

**Round 1 (pick 08).**
- *Right:*
  - the father-and-son resemblance (brow, nose, grey eyes, stance);
  - Taren is excellent: craggy, broken nose, grey at the temples, oxblood half-cloak, round shield;
  - the plate is believable road-watch work.
- *Wrong:*
  - the son reads gaunt and "catalogue model" rather than weathered;
  - his hair is loose rather than tied tight for a helm;
  - the forge burn is not shown;
  - his face is narrower than his father's, losing some of the inheritance (keep the jaw).

**Round 2 must show.**
1. A head turnaround (front, side, back, three-quarter) for Corran beside the same views of Taren, so one head base
   can make both.
2. An expression sheet for Corran: guarded; the jaw working; the memory flinch; the softening with Orren; the
   father's short exhale of a laugh.

No new body sheet: `knight_m_v4` is kept (the art plan: "proportions are right").

**Family resemblance.** Taren to Corran is the anchor. The Last Heir (Generation III) is a variant: the other
parent's sandy hair, hazel eyes, coast freckles, the Marrek brows.

### 1.6 The second heir, female: Elin Marrek

| | |
|---|---|
| **Age** | Born summer S.270; **30** in Chapter I |
| **Role** | As Corran, if the player chooses her. She is also the Kept if chosen, and the parent of the female Last Heir line |
| **Personality** | As Corran: controlled, watchful, slow to trust, dry. "Regal" through stillness, not ornament |
| **Voice** | **Phone Test 04: designed voice D (female)**, chosen from the existing auditions (owner decision A6; `VOICE_SELECTION.md`): mature, grounded, low-mid, composed, regal. Not yet recorded (Phone Test 03 plays Victoria) and not yet heard. Her face should be finalised against this voice (open question 6) |
| **Face** | Taren's level brows, strong jaw and long straight nose, in her own proportions; grey eyes. Composed; reads older than 30 when still |
| **Skin** | Weathered; the same right-hand forge burn |
| **Hair** | Dark, in a single tight braid (pinned up under the helm) |
| **Body and posture** | Tall (bible 1.78 m) and strongly built: a swordswoman's shoulders, strong arms, a solid core, an athlete's legs; flat-footed and square. **No heels, no moulded chest, no mannequin legs** (the owner) |
| **Costume** | The same construction as the male knights: compact fitted plate over the dark blue-grey undersuit, the father's round shield |
| **Silhouette** | Helmeted, close to the male at gameplay distance, by design. Proportion (a slightly narrower shoulder line, a longer leg) carries the difference, not anatomy sculpted into the plate |

**Round 1 (10 to 12).** The owner approved the body; the face needs a second pass.
- *Right:*
  - flat boots and realistic proportions;
  - the same plate construction as the men;
  - the braid;
  - she reads as a credible elite fighter.
- *Wrong:*
  - all three variants produced **the same face** (the generator's default, despite three different face prompts);
  - that face reads about 40 and gaunt;
  - it carries no visible inheritance from concept 08's Taren.

**Round 2 must show.**
1. Three new face variants, **each generated with concept 08's Taren portrait as a reference image** so the brow,
   nose and eyes are inherited. Variant notes: one broad-cheeked; one long-faced; one with a crooked nose from
   training. Each sheet has a three-quarter portrait and a profile, with the burn on the hand.
2. One body turnaround (front, side, back, three-quarter) of the approved body:
   - in the **undersuit only** (that is what gets modelled);
   - plus one view in the starter plate;
   - with a height bar against the male at 1.78 m and 1.95 m.
3. After the face pick, one expression sheet, the same set as Corran's.

**Family resemblance.** Taren's daughter, Lyra's niece. She must look related to 08's Taren first, then to Lyra.

### 1.7 Rook (the Witness)

| | |
|---|---|
| **Age** | Born S.-410. Human until **45**; in the archival instrument since S.-365 |
| **Role** | Chapter I and most of the game: the mote, an 8.4 cm ivory ball with an off-level seam and one floating ring (**exists, owner-approved, keep**). As a man, only in memories and recordings: the Generation II Throne (the confession) and Generation III, mostly as a degraded projection |
| **Personality** | Witty, charming, curious, occasionally sarcastic, good company. Under the charm, a man who has always sided with whoever held the pen. Dry before grave |
| **Voice** | Designed voice C: warm, intelligent, conversational, subtly mysterious, a very light machine effect; plain British, unhurried, precise |
| **Face** | Long-faced, clean-shaven; amused, guarded eyes under heavy lids; a mouth that is about to say something clever. Shame shows as looking down, as the mote dims and drops |
| **Skin** | A scholar's indoor skin; ink-stained fingers |
| **Hair** | Grey-flecked dark hair, worn long and tied |
| **Body and posture** | Slight; a talker's posture, leaning in |
| **Costume** | **PROPOSAL** (the bible gives none): the Witness of the courts before the Stewardship. A long dark scholar's coat with a high collar; a recorder's seal at the breast whose ring echoes the mote's ring (the visual link the player can read) |
| **Silhouette** | Narrow and long; the ring motif |

**Round 1.** Not concepted (the art plan put him in round 2).

**Round 2 must show.**
- Three face-and-figure variants, each with a projection treatment.
- After the pick: one turnaround and one expression sheet (amused; guarded; ashamed; fond; the confession).

**Family resemblance.** None.

---

## 2. Production routes

### 2.1 The options, compared

| Route | What it gives us | Cost, as of 2026-11-30 | Licence for a commercial iOS game made in Godot | Faces that talk? | Carries to Unreal? | Verdict |
|---|---|---|---|---|---|---|
| **A. Tripo image-to-3D + cleanup** (in use: `tools/tripo.py`) | A textured body and costume with an automatic Mixamo-named rig (P mode, then the rig) | **$1.35 a rigged character** (110 + 25 credits; `SPENDING_LOG.md`). Multiview input from a front/side/back turnaround exists in Tripo's API ([Tripo developer docs](https://developers.tripo3d.com/en/docs/generation-multiview-to-model/standard)); its price must be read before use | Already in use under our account terms | **No.** Even triangles, no edge loops, mitten hands, soft silhouettes (`GRAPHICS_AUDIT.md` 7); no blend shapes | Yes (GLB), with the same softness | **Bodies and costumes only**, and only from a multiview turnaround, then cleanup in Blender (hands, joints, a separate mantle or cloak) |
| **B. Free human base: MPFB 2 (MakeHuman for Blender)** | Realistic adjustable bodies and heads on **one shared topology**; game rigs in Blender | **$0** | Bundled assets are **CC0**, the add-on GPLv3 ([MakeHuman licence](https://static.makehumancommunity.org/about/license.html), [MPFB 2 on GitHub](https://github.com/makehumancommunity/mpfb2)). User-contributed assets may be CC-BY or other: use only the bundled ones | Yes, once we author the shapes (ARKit 52, or our 20) in Blender | Yes (FBX or GLB) | **Recommended first proof.** Realism depends on our sculpting and skin textures: the most labour, the least money |
| **C1. Purchase: MetaHuman (Epic)** | The most realistic heads and bodies; a full facial rig; mobile LODs | **$0** under $1M revenue | Since UE 5.6 (June 2025), usable in other engines, including Godot, as non-engine products, with no Unreal royalty ([Epic FAQ](https://gateway.unrealengine.com/en-US/faq); [Digital Production, 2025-06-05](https://digitalproduction.com/2025/06/05/metahumans-graduate-ready-for-unity-godot-and-the-fab-cash-register/)). **The licence page itself could not be opened here** | Rich, but joint- and RigLogic-driven: for Godot the expressions must be baked to morph targets (labour, done once per head) | **Native** | **Recommended second proof**, on the owner's Mac, because it is free and is exactly what the Unreal prototype needs. LOD0 is far over phone budget: use its mobile LODs |
| **C2. Purchase: Reallusion Character Creator 5** | One base, sliders, a Headshot photo-to-head option, auto-rig, expression morphs | **$299** perpetual at launch (Aug 2025); **$499** Deluxe bundle ([CGChannel, 2025-08-28](https://www.cgchannel.com/2025/08/reallusion-releases-character-creator-5/); [Reallusion plans](https://www.reallusion.com/plan-and-pricing/individual/perpetual?product=cc)) | Standard Licence now includes export of characters to other software ([Reallusion content policy](https://www.reallusion.com/license/content.html); [25th anniversary page](https://www.reallusion.com/25-anniversary/default.html)) | Yes: export with "Convert skinned expressions to morphs"; users report eye and teeth problems ([Reallusion forum](https://discussions.reallusion.com/t/exporting-cc4-model-from-blender-as-glb-shape-key-doesnt-work/14100)). Godot via GLB works ([Reallusion forum](https://discussions.reallusion.com/t/godot-import-recommendations/14175)) | Yes (Unreal auto-setup) | **Paid fallback** if B and C1 fail. Three times the whole remaining cap |
| **C3. Purchase: a marketplace realistic character** | A finished rigged human with ARKit shapes, but someone else's face | e.g. CGTrader "Realistic Game Ready Male Character with Facial Motion Capture", **$25**, royalty-free, 52 ARKit + 75 shapes ([listing](https://cgtrader.com/3d-models/character/man/realistic-game-ready-male-character-with-facial-motion-capture)); Renderpeople-style rigged scans about **$99** ([CGTrader example](https://www.cgtrader.com/3d-models/character/woman/liz-rigged-2)) | CGTrader royalty-free allows games, but read each listing. Renderpeople's game terms not found. ActorCore scans may not be modified beyond materials ([Reallusion spec](https://cdn-www.reallusion.com/content/characterspec/)): **reject** for our faces | Yes (ARKit) | Yes | Only as a *base* to re-sculpt. The face is not ours, and buying several breaks the shared topology. Not recommended |
| **C4. Purchase: Daz Genesis 9** | A base figure and morph library | The base is free; **an Interactive Licence is required for each product used in a game**; price not confirmed (forum figures about $50 each, older) ([Daz interactive licence](https://www.daz3d.com/interactive-license-info)) | Yes, with an Interactive Licence per item | Yes | Partly | **Not recommended**: licence bookkeeping per morph and outfit |
| **D. Freelance commission** | A head (or a whole character) sculpted to our concept, with ARKit shapes and a game rig | Gigs advertise from **$80 to $100** for a "low poly realistic game ready character" ([Upwork](https://www.upwork.com/en-gb/services/character-modeling)), **$60 to $400** ([Fiverr example](https://fiverr.com/ttomljeno/make-a-3d-game-character)); 52-shape ARKit sets about **$50 to $200** ([Fiverr](https://fiverr.com/sheikenimation/create-52-blendshapes-for-apple-arkit)); character modelling **$47 to $80 an hour** ([Fiverr cost guide](https://fiverr.com/resources/guides/costs/3d-artist)); a studio guide gives **$1,000 to $5,000** for a basic freelance 3D character ([RocketBrush](https://rocketbrush.com/blog/3d-character-art-prices-guide)). Our art plan's estimate: **$400 to $1,200 a head, $1,500 to $4,000 a whole hero** | Work for hire: the contract must assign copyright and forbid reuse | Yes, if specified | Yes | **Best quality per head, outside every budget pool.** Only for Orren and the Monarch, only after a free proof fails |
| **E. Adapt owned models** | `knight_m_v4` and its parts; `knight_f_v3`; `merchant_v1`; `forgotten_monarch.glb` and `monarch_v2.glb`; the Rook mote | $0 | Owned | No | Yes (GLB) | Keep `knight_m_v4` and its parts, and the mote. Retire `knight_f_v3` (heels), `merchant_v1` (wrong build for both ages) and both Monarch models (masked, spiked) |

### 2.2 Recommended route per character

The principle is one human base for every face. Every head (Monarch, Orren at three ages, Corran and Taren, Elin,
Lyra, Rook, and later the Last Heir and the Kept) shares one topology and one set of shape names. Age, family
resemblance and the Last Heir then become shape and texture variants, not new purchases, and one facial animation
layer serves all of them.

| Character | Body and costume | Head | Fit to our rig |
|---|---|---|---|
| Monarch | Tripo multiview from the round 2 turnaround (about $1.35), then cleanup: the mantle as a separate bone-driven mesh (two to four spring bones, the art plan's "simple spring motion"); the front plate split into tassets; hands rebuilt from the base's hands | Base head sculpted to the picked face, conversation tier. Optional: the closing helm as a separate part, which lets him fight helmed | Mixamo-named armature in Blender; Jaw and eye bones added; per-skin height 1.93 m |
| Orren at 40 | Tripo multiview (about $1.35); cleanup of the hands (the missing fingertip modelled), the apron as its own mesh | Base head, conversation tier. **The first proof of the whole route (Gate 3)** | As above |
| Orren at 64 / 18 | The 40 body with a posture rest-edit (bowed back), texture and costume changes; a second Tripo body ($1.35) only if the edit fails | Age shapes and texture on the 40 head; white beard and hair cards; patch or milky eye | Same rig |
| Corran and Taren | `knight_m_v4` and its parts, unchanged | A base head under the helm, hero tier; Taren is a variant (beard, broken nose, scar, grey) | The head is weighted to Neck and Head only, so it follows the existing rig |
| Elin | **The body from the shared base** (flat feet, real legs), shaped to the approved concept, with the undersuit texture, then the ten female suits re-fitted with `tools/armor_split.gd` (free, hours plus review). **Fallback:** Tripo from an undersuit A-pose sheet ($1.35 + 1.75 credits), with the risk of the same mannequin legs | Base head, hero tier | New host body for `ArmorParts`; per-skin height 1.78 m |
| Lyra | Base body plus the Crownwright coat (Tripo costume or modelled), built with the Cathedral of Ash | Base head; 2048 for the recording close-ups | Same rig |
| Rook | The mote: keep. The man: base body plus coat; the projection shader forgives the build | Base head, secondary tier | Same rig |

**Rigging, in every case.**
- Each character is rigged in Blender to a Mixamo-named armature with our bone list, plus Jaw, LeftEye and RightEye,
  then exported to GLB with its shape keys.
- Do **not** route faces through Mixamo's auto-rigger: it is not relied on to keep blend shapes.
- Acceptance check for each character:
  - `SkinDriver.attach` accepts it;
  - the `--screen=animtest` and `--screen=cinewalk` captures play every clip without warnings;
  - its parts (knights) pass the clipping review.

**Facial animation for conversations, in three tiers.**

| Tier | What | Tools and cost | Carries to Unreal? | When |
|---|---|---|---|---|
| 0 | No mouth movement. Eye look-at (exists: `_look`), blinks, a breathing idle, brow accents on key lines; framing as in `CHAPTER1_IMPLEMENTATION_PLAN.md` 4.1 | $0 | Yes (data) | Phone Test 04 fallback, and any placeholder head |
| 1 | Lip sync from the recorded audio and transcript: **Rhubarb Lip Sync** (MIT; nine mouth shapes A to H and X) baked offline to a timing file per line, played on the head's blend shapes; blinks and brows from the same file | $0 ([Rhubarb, mirror of the MIT repository](https://github.com/meshonline/rhubarb-lip-sync)); a small Godot playback layer (new code, later task) | The timing files are engine-neutral | **Phone Test 04 target**, for Orren and the Monarch once real heads exist |
| 2 | Performance capture: the owner's iPhone with Epic's free **Live Link Face** app (ARKit tracking, TrueDepth camera) ([App Store](https://apps.apple.com/us/app/-/id1495370836)), recorded to the ARKit-named shapes, or MetaHuman Animator in Unreal | $0 | Native | Generation II's big scenes (Lyra's recordings, Rook's confession), or in Unreal |

---

## 3. The gated sequence

Each gate produces something the owner looks at. Nothing after a gate starts until the owner approves it. Credits are
Higgsfield at about $0.041 each. Every exact prompt is priced with `higgsfield generate cost` before it runs (the
2026-11-29 lesson); failed jobs are recovered by id, never re-paid.

| Gate | Produces for review | Cost estimate | Owner approves, before the next gate |
|---|---|---|---|
| **0** | This plan | $0 | The answers to section 5; round 2a (and 2b, now or later); which pool pays |
| **1a. Round 2a concepts** (Phone Test 04 characters). Round 1 picks are the reference images, which keeps the same man the same man | Monarch: 2 expression sheets and 1 armour turnaround with the fight state (3 sheets). Orren: age progression, turnarounds at 40 and at 64, and an expression sheet at 40 (4). Corran and Taren: head turnaround and expression sheet (2). Elin: 3 face variants from 08's Taren, 1 undersuit body turnaround, 1 expression sheet after the pick (5). Silhouette strips from the sheets (free) | 14 sheets at 2.0 = **28 credits, about $1.15** (ceiling 34, about $1.40) | One face per character; the Monarch's fight state (helm or none; mantle off or not); Orren's ages; Elin's face, heard against her cast voice |
| **1b. Round 2b concepts** (later chapters) | Lyra: 3 variants, then a turnaround and an expression sheet (5). Rook: the same (5) | 10 sheets = **20 credits, about $0.80** (ceiling 24, about $1.00) | Lyra's and Rook's faces; may wait until the Generation II work starts |
| **2. Written specs** | One page per picked character: heights, layers, materials, seams, face notes, which tier, the triangle and texture budget (section 1.1) | $0 | The specs |
| **3. Proof of route, on one head** (Orren at 40) | The same head made two free ways: MPFB 2 (CC0) sculpted to the concept, and a MetaHuman on the owner's Mac. Each delivers a turntable, the head on Orren's body in the Lamphouse at phone resolution, and 10 seconds of orren_meet_01 lip-synced at tier 1. Measured: triangles, texture MB, blend-shape MB | $0 money; about one to two working days | **The face route for every character.** If neither convinces: a paid route (CC5 $299, or a commissioned head $400 to $1,200) as a **new budget decision** |
| **4. Bodies for Phone Test 04** | Elin's new body (base route) plus ten re-fitted suits: captures at gameplay distance, both bodies side by side. Orren at 40 and the Monarch: one A-pose or multiview sheet each (1.75 credits), then Tripo, then cleanup; turntables | Sheets 3.5 credits (about $0.15); Tripo 2 × about $1.35 (multiview price to be read first); an Elin fallback at $1.35 + 1.75 credits only if the base route fails | Each body before its suits or head are fitted to it |
| **5. Heads for Phone Test 04** | The Monarch's and Orren's conversation heads; Corran's, Taren's and Elin's hero heads; tier 1 lip sync for every Phone Test 04 line that shows a face; the Phone Test 04 scenes captured (the hall, the death, the reunion) | $0 on the free route | Each face, in the scene, with the voice playing |
| **6. Device check** | Phone Test 04 on the iPhone: frame time and memory in the hall and the Lamphouse | $0 | Moving on to the Generation II characters (Lyra, Rook, Orren at 64) |

**Total new money for Phone Test 04 on the recommended route:** about **31.5 credits and about $2.70 of Tripo**,
roughly **$4** in all, plus a $1.35 fallback. Everything else is labour. Any purchase or commission is a separate
decision.

---

## 4. Phone Test 04 (the revised Chapter I): who matters

| Character | Phone Test 04 scenes | Matters now? | Minimum for Phone Test 04 | What can wait |
|---|---|---|---|---|
| Monarch | The Generation I hall (the throne exchange, gen1_sister_02, gen1_records_02), the duel, the kneel and restoration, the thrust, "Seal the hall" | **Yes, most visible** | New body and armour, and a real head (tier 1 lip sync) or tier 0 with framing | Generation III's opening armour; the fear expression |
| Orren at 40 | The reunion (ten lines) | **Yes, the representative conversation** | New body and a real head at tier 1 | Hub idles; tier 2 capture |
| Male knight | Taren (the walk, helm off before the throne, the death); Corran (awakening, road, reunion) | **Yes (body exists)** | Nothing new; heads if Gate 3 succeeds, otherwise visor raised | The Last Heir and Kept variants |
| Female knight | The same scenes as Elin | **Yes, if PT04 includes a female playthrough** (open question 7) | The new body and re-fitted suits | Her face until her voice is cast |
| Orren at 18 | At most a figure in the first time-jump shot | No | Nothing (the shot can frame the child alone) | Everything |
| Orren at 64 | Generation III | No | Nothing | Everything |
| Lyra | A voice, a lamp and a grille; the letter as handwriting | No | Nothing new | Round 2b; her model with the Cathedral |
| Rook | The mote | No (exists) | Nothing | Round 2b; the man with the Throne confession |

---

## 5. Open questions for the owner

1. **Money.** Do round 2 (about $2.00) and the Tripo bodies (about $2.70) come from the Higgsfield top-up and the
   Tripo allocation, as the log has done since 2026-11-26? Or must everything fit in the $13.65 left under the
   original cap?
2. **Orren's three ages.** We read them as 18 (Generation I, memories), 40 (Chapter I) and 64 (Generation III).
   Correct?
3. **The Monarch's face.** 01 (bearded, as the bible says) or 02 (clean-shaven, colder)? Or let round 2 test 02's
   face with 01's beard? Does he fight with the helm closed, and with the mantle off?
4. **The female body.** Which of 10, 11 or 12 did you approve? They share construction but differ in cloak and
   pauldrons.
5. **The face route.** May Gate 3 test both free routes (MPFB 2 here, MetaHuman on your Mac)? Is any budget
   available later for a paid route ($299 software, or $400 to $1,200 a commissioned head) if neither convinces?
6. **Elin's voice before her face.** Cast her voice first, so the face is chosen against it?
7. **Phone Test 04 scope.** Is a female playthrough required? Is the visor-raised fallback acceptable for Taren and
   the heir if heads are not ready?

---

## Sources

As of 2026-11-30. Search-result extracts: the vendor pages marked * could not be opened from this session (network
policy) and must be read before any purchase.

- Epic, MetaHuman licence FAQ*: https://gateway.unrealengine.com/en-US/faq. Coverage of the June 2025 change:
  https://digitalproduction.com/2025/06/05/metahumans-graduate-ready-for-unity-godot-and-the-fab-cash-register/ and
  https://www.cgchannel.com/2025/06/you-can-now-sell-metahumans-or-use-them-in-unity-or-godot/*
- Reallusion Character Creator 5 price*: https://www.cgchannel.com/2025/08/reallusion-releases-character-creator-5/,
  https://www.reallusion.com/plan-and-pricing/individual/perpetual?product=cc. Licence:
  https://www.reallusion.com/license/content.html, https://www.reallusion.com/25-anniversary/default.html. Godot and
  morph export threads: https://discussions.reallusion.com/t/godot-import-recommendations/14175,
  https://discussions.reallusion.com/t/exporting-cc4-model-from-blender-as-glb-shape-key-doesnt-work/14100. ActorCore
  editing limits: https://cdn-www.reallusion.com/content/characterspec/
- MakeHuman and MPFB 2 licence: https://static.makehumancommunity.org/about/license.html,
  https://github.com/makehumancommunity/mpfb2
- Daz Interactive Licence: https://www.daz3d.com/interactive-license-info
- Fab Standard Licence, use in any engine: https://dev.epicgames.com/documentation/en-us/fab/licenses-and-pricing-in-fab
- Marketplace characters: https://cgtrader.com/3d-models/character/man/realistic-game-ready-male-character-with-facial-motion-capture,
  https://www.cgtrader.com/3d-models/character/woman/liz-rigged-2
- Freelance rates: https://www.upwork.com/en-gb/services/character-modeling,
  https://fiverr.com/resources/guides/costs/3d-artist, https://fiverr.com/ttomljeno/make-a-3d-game-character,
  https://fiverr.com/sheikenimation/create-52-blendshapes-for-apple-arkit,
  https://rocketbrush.com/blog/3d-character-art-prices-guide
- Tripo multiview-to-model: https://developers.tripo3d.com/en/docs/generation-multiview-to-model/standard
- Rhubarb Lip Sync (MIT): https://github.com/meshonline/rhubarb-lip-sync (a mirror; upstream danielswolf/rhubarb-lip-sync)
- Live Link Face: https://apps.apple.com/us/app/-/id1495370836
- Our own prices and balances: `docs/SPENDING_LOG.md`; concept prices: `docs/CONCEPTS_ROUND1.md`
