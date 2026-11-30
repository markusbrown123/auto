#!/usr/bin/env python3
"""Concept round 1 (owner-approved 2026-11-30; hard ceiling 80 Higgsfield credits for the round).

Every prompt below is the exact text sent; docs/CONCEPTS_ROUND1.md is written from this file (--md).
    tools/concepts_r1.py --md            print the markdown table of prompts
    tools/concepts_r1.py --price [ids]   price each exact prompt with `higgsfield generate cost` (free)
    tools/concepts_r1.py --run ids...    create, record the job id, wait, download (never re-creates a recorded job)
Job ids and charges: marketing/concepts_r1/jobs.json. PNG masters: $R1_MASTERS (default: a scratch folder; not in
git); review JPEGs (<= ~400 KB): marketing/concepts_r1/img/. A failed download is recovered from the recorded id.
Higgsfield's CLI blocks on standard input when scripted: stdin=DEVNULL everywhere."""
import json, os, re, subprocess, sys, threading, concurrent.futures as cf

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEDGER = os.path.join(ROOT, "marketing/concepts_r1/jobs.json")
IMG = os.path.join(ROOT, "marketing/concepts_r1/img")
MASTERS = os.environ.get("R1_MASTERS", "/tmp/hr_concepts_r1_masters")
CEILING = 80.0
MODEL = "gpt_image_2_6"

# ---------------------------------------------------------------- shared wording
CHAR = (" Original character design for an original realistic science-fantasy game; not based on any existing game, film,"
        " comic or real person. Photorealistic concept-art rendering: natural skin with pores and real hair, believable"
        " anatomy and realistic proportions (the head about one-eighth of the body's height), physically real materials"
        " (brushed and worn steel, aged brass, leather, wool, linen), no plastic look, no glowing neon. Plain flat light-grey"
        " studio background, soft even daylight, every full-body figure entirely in frame from the top of the head to the"
        " soles of the boots with clear space around it, the figures not overlapping. No text, no labels, no numbers, no"
        " logos, no watermark.")
SHEET3 = (" Character design sheet, three views side by side on one plain background, from left to right: a full-body front"
          " view standing relaxed with the arms slightly away from the body; a full-body side view facing left; a large"
          " head-and-shoulders portrait in three-quarter view showing the face in detail.")
KNIGHT_TECH = (" Far-future knight armour at a restrained level of technology: realistic fitted plate, made and maintained by"
               " hand, with only subtle technology (a flush seam where the helm seals to the collar, a small coin-sized dark"
               " lens at the temple of the helm, etched maker's marks); no glowing lines, no crests, horns, fins or spikes.")
ENV = (" Original environment for an original realistic science-fantasy game; not based on any existing game or real"
       " place. Photorealistic matte painting, physically real materials (weathered stone, aged bronze, wood, cloth,"
       " foliage), natural light. No text, no logos, no watermark.")

MONARCH = ("Aldous Meridan, the Steward of a far-future kingdom, called the Forgotten Monarch: a ruler whose body has been"
           " held at sixty-two for three hundred years by ancient technology. He must look like a real older human ruler, a"
           " statesman in armour, not a monster: no mask, no glowing eyes, no skull features, no spikes, no tattered robes."
           " Tall (about 1.93 m), heavy-shouldered, upright, narrow and still. Ceremonial armour: ivory-enamelled plates"
           " edged in worn pale gold over dark grey articulated plate, a high collar, long unbroken surfaces with a single"
           " fine engraved line on each plate; a long deep ink-blue mantle falling straight from the shoulders to the floor;"
           " a fine dark mesh under-layer with small regular nodes visible at the neck and the inner elbow; a long straight"
           " sword in a plain scabbard at the left hip. Subtle reconstruction kept off the face: a thin seam line from behind"
           " the left ear down the side of the neck into the gorget; the left hand a shade too even in colour with faint"
           " seam lines across the back.")
ORREN = ("Orren Calder, smith and armourer of a fishing town, shown at two ages on one character sheet; the two must clearly"
         " be the same man. A big, hearty, gruff man who laughs easily: a broad mobile face, a wide mouth, eyes that crease;"
         " a face that suits a big warm Scottish voice. Never armoured. Clothing: a scorched leather apron over a"
         " rolled-sleeve linen shirt, a quilted waistcoat, heavy wool trousers and boots, a leather cap; the tools of two"
         " crafts on the apron and belt: hammer and tongs, and fine drivers, a jeweller's loupe and a coil of bronze wire;"
         " a small old glass lens on a cord at his neck. From left to right: full-body front view of Orren at 40; large"
         " head-and-shoulders portrait of Orren at 40; full-body front view of Orren at 64; large head-and-shoulders"
         " portrait of Orren at 64.")
O40 = (" At 40: big and barrel-chested, heavy-armed, a russet-red beard shot with grey and cropped short so it will not catch"
       " fire, thinning hair under the cap, burn freckles on thick forearms, the tip of the left little finger missing;"
       " standing with his feet planted.")
O64 = (" At 64, twenty-four years later: the beard white, the shoulders still big but the back bowed, heavier on his feet, a"
       " walking stick tucked under his arm that he refuses to lean on, spectacles of ground crystal pushed up on his"
       " forehead, %s, the same apron patched and darker, the same creased eyes, a gentler smile.")
FAMILY = ("Two men of House Marrek, a family of road-watch knights, side by side on one character sheet: a father and his"
          " grown son with an unmistakable family resemblance (the same level brow, the same long straight nose, the same"
          " grey eyes, the same square stance)." + KNIGHT_TECH +
          " Both stand square with their weight even, each holding his helmet under the left arm so the face is bare."
          " From left to right: full-body front view of the father; large head-and-shoulders portrait of the father;"
          " full-body front view of the son; large head-and-shoulders portrait of the son.")
TAREN = (" The father, Taren Marrek, 42: tall, broad and square, settled and a little heavy in the shoulders; %s; a patient,"
         " steady, dry face that would suit a warm low baritone voice. His armour: weathered dark-silver plate (cuirass,"
         " greaves, gauntlets), visibly maintained rather than new, brass buckles, a dark grey quilted gambeson showing at"
         " the elbows and neck with mail at the joints; one larger pauldron on the left shoulder only; an oxblood-red wool"
         " half-cloak from the left shoulder to the knee, frayed at the hem; a dented round shield on his back; a small"
         " leather letter case on his belt; his helm a plain rounded sallet with one visor slit and a low comb.")
CORRAN = (" The son, Corran Marrek, 30: the same height, leaner and straighter; %s; controlled, watchful and guarded, he looks"
          " older than 30 when still. His armour: compact fitted dark brushed-steel plate over a dark blue-grey woven"
          " undersuit with quilted and ribbed zones visible at the neck, armpit, inner elbow and back of the knee; flat"
          " boots; a belt with real buckles and a sword scabbard on the left hip; his helm compact and closed, one clean"
          " curve from brow to nape with a narrow visor slit.")
ELIN = ("Elin Marrek, 30, heir of House Marrek, a family of road-watch knights; the playable heroine of a premium"
        " sword-fighting game, a credible elite warrior and not a fantasy pin-up. Tall (about 1.78 m) and strongly built:"
        " a swordswoman's broad shoulders, strong arms, a solid core and the legs of a real athlete; realistic female"
        " anatomy and natural proportions; standing square and flat-footed. %s; a forge burn scar across the back of the"
        " right hand; composed, watchful, regal through stillness rather than ornament; she looks older than 30 when still,"
        " a face that suits a mature, low, composed voice." + KNIGHT_TECH +
        " Her armour has the same construction as the male knights': compact fitted dark brushed-steel plate over a dark"
        " blue-grey woven undersuit with quilted and ribbed zones visible at the neck, armpit, inner elbow and back of the"
        " knee; a flat-fronted cuirass with no breast cups; tassets over a mail skirt covering the thighs; flat-soled"
        " armoured boots with no heel at all; a belt with real buckles and a sword scabbard on the left hip; %s."
        " No high heels, no wedge soles, no bare skin at the midriff or thighs, no thigh gap, no wasp waist, no loose"
        " flowing hair, no fashion or pin-up pose. From left to right: a full-body front view wearing her closed helm (one"
        " clean curve from brow to nape, a narrow visor slit); a full-body side view facing left, helm on; a large"
        " head-and-shoulders portrait with the helmet off, three-quarter view.")
SENTINEL = ("Hal Brannock, the Ashen Sentinel: a gate sergeant who volunteered to hold a fortress gate for one winter three"
            " hundred years ago and was never relieved; his body has been kept going by old machinery ever since. A huge"
            " armoured figure about 2.6 m tall, broad and heavy, built on the realistic garrison plate of the fortress's"
            " soldiers (brushed steel, brass fittings, a sallet-style helm with a low comb and a narrow visor slit) scaled up"
            " by reconstruction: plates that no longer meet, dark mesh and bronze actuators showing in the gaps, plates"
            " bolted through. Ash-grey and soot-blackened, scorched and split; no lava, no magma cracks, no glowing veins."
            " One dim warm lens light behind the visor slit and nothing else glows. A rotten winter cloak still on one"
            " shoulder; a tally of scratched marks on the left vambrace, one per winter. A heavy plain straight greatsword."
            " He must read as a soldier at his post, not a monster; no face is ever visible. %s"
            " Character design sheet on one plain background, from left to right: a full-body front view; a full-body side"
            " view facing left; a large close-up of the helm and the scratched tally on the left forearm.")
HELMS = ("A design sheet of three original knight helmets for an original realistic science-fantasy game, in three columns;"
         " each column shows one helmet three times on a plain neutral neck stand: from the front (top), from the side"
         " (middle) and from the back (bottom). Every helmet is one clean closed curve from brow to nape; no crests, horns,"
         " fins, wings or spikes (a low comb is the most allowed); a flush seam where the helm seals to its collar; a small"
         " coin-sized dark lens at the temple; etched maker's marks; realistic worn metal, not plastic, no glowing lines."
         " Not based on any existing game. Plain flat light-grey background, soft even light. No text, no labels, no"
         " numbers, no logos. The three helmets, left to right: %s")
STATION = ("Interior of a processing waystation under the keep of an ancient stone fortress: like a railway platform after"
           " the last train has gone. A long vaulted hall of pale dressed stone with worn bronze fittings, seen from the"
           " doorway at eye level; %s; along one wall a tally wall of thousands of small bronze name-plates in blocks by"
           " village, three blocks newer and brighter than the rest; a registrar's desk with a heavy brass ledger machine"
           " and one warm lamp; a wall map inlaid in metal with one line picked out leading away to a forest; small human"
           " evidence: stacked luggage with paper tags, a row of children's shoes set neatly side by side, a coat left on a"
           " bench. Clean, orderly, bureaucratic, quiet, dust in the light, worse than a dungeon for being tidy. No people,"
           " no gore, no cells, no chains, no neon, no glowing strips; the technology inlaid in the stone and mostly dark."
           " Cinematic wide shot, 35 mm." + ENV)
FORT = ("The Ring-Gate, the one fortress of the game, seen from the high road as it climbs a rocky landward approach to a"
        " great headland above the sea. Crowning the headland, a ring of forty colossal standing stones, each about a"
        " hundred metres high, of dressed pale stone with thin inlaid bronze seams, joined at their feet by a wall; inside"
        " the ring the Gate Hall and a pale citadel of honed white stone with a faint jade cast, slender stacked tiers and a"
        " fine vertical rhythm; on the seaward side below the ring an older outer fortress of weathered grey-gold limestone"
        " built onto the cliff and following the rock: towers where a mason would put them, wall walks, a barbican with twin"
        " towers and a gate, stone arches and a long stone bridge across a gorge; the road climbs on visible switchbacks"
        " toward the gate. Technology only inlaid and subtle: bronze-framed ports in the walls, coin-sized lenses, a"
        " mechanism behind the gate; no neon, no light strips, no spaceship shapes. In the sky a huge banded gas-giant planet"
        " low over the sea and the thin arc of an orbital ring. Grounded and physical near the camera, celestial and vast in"
        " the distance: a dark rocky foreground frame, the lit fortress in the middle distance, layered atmospheric haze,"
        " the sea and sky beyond. Natural vegetation: wind-combed dry grass, heather, lichen on rock, a few amber-leaved"
        " trees in the lee of rocks. Believable human scale: a tiny figure and a cart on the road. %s Cinematic wide"
        " shot, eye level, about 35 mm." + ENV)
GEN1 = (" Generation I, year 278, dawn: the kingdom whole and kept, the brightest and most serene moment; a low warm golden"
        " sun from the sea side, cool blue shadows, the ring of stones complete and unbroken, watch fires lit, long banners"
        " of ink blue and ivory on the towers, the road worn clear, a cart and a rider on it.")
SAME = ("Use the reference image: the exact same fortress, headland, ring of stones, citadel, outer fortress, bridges, road,"
        " viewpoint, framing and lens. Change only what the years would change. ")
GEN2 = (SAME + "Generation II, year 300, twenty-two years after the reference: autumn, late afternoon going to dusk. The"
        " eastern arc of the ring of standing stones (the landward side, nearest the road) has been deliberately brought"
        " down and lies broken in huge fallen pieces across the landward slope, burying the approach; the remaining stones"
        " still stand. The road is grown over with grass and bramble; no fires, no banners, no people, no cart; moss and ivy"
        " on the north faces, saplings in the gutters, the amber trees bare with their leaves on the ground; the outer"
        " fortress more ruined, with broken wall tops. Warm low sun from the side, long shadows, the planet larger and"
        " brighter in a dusky sky, one segment of the orbital ring now missing. Melancholy and beautiful, not grim." + ENV)
GEN3 = (SAME + "Generation III, year 325, twenty-five years after the reference: late winter. Snow on the ground, on the"
        " fallen stones and on the walls; overcast cold light with one pale break in the cloud; a thin line of pale"
        " teal-white light glowing along the seam round the feet of the standing stones, because the old machines have"
        " woken; the orbital ring faintly lit along its seam; the road deep in snow with a single line of footprints"
        " climbing it. Otherwise the same ruin as in the reference, a little more overgrown." + ENV)
LAMPHOUSE = ("The Lamphouse, a sanctuary: an old maintenance station of a forgotten kingdom cut into a sea cliff under a ruined"
             " fortress, now a smith's refuge; the first beautiful, sacred, preserved place the player reaches.")

J = []          # (id, group, subject, decision, prompt, aspect, quality, ref)
def add(i, g, s, d, p, ar="16:9", q="high", ref=None):
    J.append(dict(id=i, group=g, subject=s, decision=d, prompt=p, ar=ar, q=q, ref=ref))

D_C1 = "Replace the masked design; which face goes with the Monarch's voice (designed B)"
add("c1_monarch_a", "C1", "The Monarch, bearded, bare-headed", D_C1, MONARCH +
    " A plain closed crown: a simple pale-gold band with one low arc, no points. Face: a lean, deeply lined face with a"
    " high forehead, deep-set pale grey eyes, close-cut white hair and a short white beard trimmed like a statesman's; a"
    " mouth that rarely moves more than it must; tired eyes that do not look away. Expression: courteous, patient, utterly"
    " certain, a faint smile that does not reach the eyes." + SHEET3 + CHAR)
add("c1_monarch_b", "C1", "The Monarch, clean-shaven, bare-headed", D_C1, MONARCH +
    " A plain circlet of pale gold, thin and closed, no points. Face: clean-shaven, hollow-cheeked and strong-jawed, a"
    " high forehead, heavy brows over deep-set pale grey eyes, close-cropped white hair receding at the temples, deep lines"
    " from nose to mouth; the stillness of a judge. Expression: weary, cold, almost pitying." + SHEET3 + CHAR)
add("c1_monarch_c", "C1", "The Monarch armed: closing ceremonial helm", D_C1 + "; whether a closed helm for the fight (cheaper to animate)", MONARCH +
    " Shown armed for a fight. Character design sheet, three views side by side on one plain background, from left to"
    " right: a full-body front view with a smooth ceremonial helm closed over the face (ivory and pale gold, one clean"
    " rounded curve from brow to nape, a single vertical line down the faceplate, no openings, no crest, no spikes), the"
    " mantle pinned back off the sword arm, the long straight sword drawn and held low; a full-body side view facing left"
    " with the same closed helm; a large portrait of the head with the helm's faceplate parted open into two halves,"
    " revealing his face inside: lean and lined, deep-set pale grey eyes, close-cut white hair and a short white beard." + CHAR)

D_C6 = "Whether Generation II Orren is a new model; which face fits the approved brogue"
for i, (face, eye, mood) in enumerate([
        ("a wide ruddy face, a short broad nose, bushy brows", "a milky clouded left eye", "laughing"),
        ("a square heavy face, a nose broken long ago, deep laugh lines", "a worn leather patch over the left eye", "grinning"),
        ("a long-jawed weathered face with high cheekbones, a hooked nose and heavy brows", "a milky clouded left eye", "with a sly sideways smile")]):
    add("c6_orren_" + "abc"[i], "C6", "Orren at 40 and at 64, variant " + "ABC"[i], D_C6,
        ORREN + " His face: %s, %s." % (face, mood) + O40 + (O64 % eye) + CHAR)

D_C3 = "The family resemblance; the father's look; which face fits voice D (Taren and the male heir)"
for i, (tf, cf_) in enumerate([
        ("close-cut dark brown hair going grey at the temples, a short practical beard, a nose broken once, deep lines at the"
         " eyes from squinting into road weather, a pale scar through the left eyebrow",
         "dark hair worn longer and tied back, short dark stubble, his father's nose without the break, a burn scar across the back of his right hand"),
        ("a long craggy face with high cheekbones and hollow cheeks, close-cut dark brown hair grey at the temples, a short"
         " beard dark with grey at the chin, a nose broken once, a pale scar through the left eyebrow",
         "the same long craggy face, younger and smoother, dark hair worn longer and tied back, clean-shaven, a burn scar across the back of his right hand"),
        ("a broad square face with a heavy jaw and thick brows, close-cut dark brown hair going grey at the temples, a short"
         " practical beard, a flattened broken nose, a pale scar through the left eyebrow",
         "the same broad square face, lighter and leaner, dark hair worn longer and tied back, short stubble, a burn scar across the back of his right hand")]):
    add("c3_family_" + "abc"[i], "C3", "Taren (42) and Corran (30), variant " + "ABC"[i], D_C3,
        FAMILY + (TAREN % tf) + (CORRAN % cf_) + CHAR)

D_C4 = "Replace the female knight body (no heels, no moulded chest); her face against candidate voice D"
for i, (face, kit) in enumerate([
        ("Dark hair in a single tight braid; a strong jaw, level dark brows, a long straight nose, grey eyes",
         "a dented round shield on her back"),
        ("Dark brown hair in a tight braid pinned up at the back for the helm; a broad face with high cheekbones, a slightly"
         " crooked nose, level dark brows, grey eyes",
         "her father's oxblood-red wool half-cloak from the left shoulder, re-hemmed short; a dented round shield on her back"),
        ("Near-black hair in a single tight braid; a long lean face, hollow cheeks, a small scar on the chin, level dark brows,"
         " grey eyes",
         "heavier plate: a gorget, a larger pauldron on each shoulder, plate over the thighs on top of the mail")]):
    add("c4_elin_" + "abc"[i], "C4", "Elin, the female heir (30), variant " + "ABC"[i], D_C4, (ELIN % (face, kit)) + CHAR)

D_C8 = "How far to move from the magma design: shader fix only, or a new model later"
add("c8_sentinel_a", "C8", "The Ashen Sentinel as a rebuilt garrison soldier, A", D_C8, (SENTINEL %
    "Standing at attention, the greatsword planted point-down before him with both hands on the pommel.") + CHAR, q="medium")
add("c8_sentinel_b", "C8", "The Ashen Sentinel as a rebuilt garrison soldier, B", D_C8, (SENTINEL %
    "Older and more broken: the head slightly bowed, weight on one leg, one shoulder rebuilt in raw unpainted bronze much"
    " larger than the other, the greatsword held across the body at rest.") + CHAR, q="medium")

D_C7 = "Which helms replace the reshaped and spiked ones"
add("c7_helms_a", "C7", "Helm sheet A: Wayfarer, road-watch sallet, garrison", D_C7, HELMS %
    "(1) the starter helm: a round closed helm of dark brushed steel with a defined narrow horizontal visor slit and a neck"
    " seal; (2) the old road watch's helm: a rounded sallet of weathered dark silver with a low comb, one visor slit, the"
    " tail sweeping a little over the nape; (3) the fortress garrison's helm: a sallet with a low comb joined to a"
    " plated gorget, brushed steel with brass rivets.", q="medium")
add("c7_helms_b", "C7", "Helm sheet B: ash, sovereign, frost", D_C7, HELMS %
    "(1) a soot-grey helm with blued edges, a T-shaped visor and layered lames over the back of the neck; (2) a sovereign's"
    " helm of ivory enamel and pale gold with the longest unbroken surfaces, one engraved line and a split visor;"
    " (3) a white-enamel and silver helm with a high collar and a fine grille visor.", q="medium")

D_E1 = "Its register (a platform, not a dungeon) and what 'transfer' looks like"
add("e1_station_a", "E1", "The waystation under the keep, A: clerestory daylight", D_E1, STATION %
    "daylight falls in bars from a high clerestory onto rows of empty wooden benches; at the far end a dark tunnel mouth"
    " with a single track and a carriage cradle of old bronze machinery", q="medium")
add("e1_station_b", "E1", "The waystation under the keep, B: light-wells and a waiting carriage", D_E1, STATION %
    "the hall is cut into living rock and lit by tall light-wells; down the middle a sunken track where an empty enclosed"
    " carriage of bronze and dark wood waits at a platform edge, its doors open, in front of a dark tunnel", q="medium")

D_E4 = "Decision 1: one fortress across the three generations"
for k, extra in [("a", ""),
                 ("b", "In this version the outer fortress is carved into and stacked up the cliff face in many levels"
                       " like a canyon city, colossal old bronze beams span the gorge, and the ring of stones crowns the"
                       " clifftop above it."),
                 ("c", "In this version the pale citadel is the most prominent element, its white tiers rising high"
                       " inside the ring like a sacred city, masses of crimson-leaved trees frame the foreground and fill"
                       " the terraces, and the outer fortress is lower and squat.")]:
    v = k.upper()
    add("e4_fort_%s1" % k, "E4", "Fortress design %s, Generation I (S.278, dawn)" % v, D_E4, FORT % extra + GEN1, q="medium")
    add("e4_fort_%s2" % k, "E4", "Fortress design %s, Generation II (S.300, autumn dusk)" % v, D_E4, GEN2, q="medium", ref="e4_fort_%s1" % k)
    add("e4_fort_%s3" % k, "E4", "Fortress design %s, Generation III (S.325, winter)" % v, D_E4, GEN3, q="medium", ref="e4_fort_%s2" % k)

D_E3 = "The 'beautiful, preserved' bar; what the workshop contains"
add("e3_lamphouse", "E3", "The Lamphouse sanctuary, outside", D_E3, LAMPHOUSE +
    " A sheltered terrace of pale dressed stone with a short arcaded cloister cut into the cliff; a small walled garden with"
    " one crimson-leaved tree; a stone basin of clear water; a carved shrine niche holding a bronze speaking grille with a"
    " single small lens; a small warm lamp in a niche above the door that has never gone out; a sea stair winding down the"
    " cliff to a tiny harbour; the sea below in late warm sun; through the open door the glow of a forge. Warm, lived-in,"
    " mortal: a bench, a kettle, drying cloth, tools. Cinematic wide shot, eye level, 35 mm." + ENV, q="medium")
WORK = (" Orren's workshop inside the Lamphouse: a vaulted chamber cut into the cliff; the undying lamp in a stone niche; a"
        " furnace fed by an old heat line in a bronze housing; anvils; racks of disassembled relic swords with their small"
        " dark glass cores laid out in order on cloth; knight armour on stands; a lathe driven by a belt from a waterwheel"
        " outside; benches of mechanical governors and valves; old wiring diagrams pinned to the wall like prayers; a"
        " kettle and two stools. Working machinery, warm forge light and daylight from %s. Tidy, full, cared for. No"
        " people. Cinematic wide shot, eye level, 28 mm." + ENV)
add("e3_workshop_a", "E3", "Orren's workshop, A", D_E3, LAMPHOUSE + WORK % "a tall window over the sea", q="medium")
add("e3_workshop_b", "E3", "Orren's workshop, B", D_E3, LAMPHOUSE + WORK %
    "a round opening high in the vault; the waterwheel's turning shaft runs across the room overhead", q="medium")

BY = {j["id"]: j for j in J}
for n, j in enumerate(J, 1):
    j["num"] = n

def price(j):
    cmd = ["higgsfield", "generate", "cost", MODEL, "--prompt", j["prompt"], "--aspect_ratio", j["ar"],
           "--resolution", "2k", "--quality", j["q"]]
    r = subprocess.run(cmd, capture_output=True, text=True, stdin=subprocess.DEVNULL)
    m = re.search(r"([\d.]+)\s*credits", r.stdout + r.stderr)
    return float(m.group(1)) if m else None

def ledger():
    return json.load(open(LEDGER)) if os.path.exists(LEDGER) else {}

_LOCK = threading.Lock()
def save(L):
    with _LOCK:
        os.makedirs(os.path.dirname(LEDGER), exist_ok=True)
        json.dump(L, open(LEDGER, "w"), indent=1, sort_keys=True)

def master(i):
    return os.path.join(MASTERS, i + ".png")

def run(i, L):
    j = BY[i]
    os.makedirs(MASTERS, exist_ok=True)
    rec = L.get(i)
    if rec is None:
        cmd = ["higgsfield", "generate", "create", MODEL, "--prompt", j["prompt"], "--aspect_ratio", j["ar"],
               "--resolution", "2k", "--quality", j["q"], "--json"]
        if j["ref"]:
            cmd += ["--image", master(j["ref"])]
        r = subprocess.run(cmd, capture_output=True, text=True, stdin=subprocess.DEVNULL)
        out = r.stdout.strip()
        m = re.search(r'"id"\s*:\s*"([0-9a-f-]{36})"', out) or re.search(r"([0-9a-f]{8}-[0-9a-f-]{27})", out)
        if not m:
            return i, "CREATE FAILED (check `higgsfield generate list` before anything else): " + (out + r.stderr)[-400:]
        rec = {"job": m.group(1), "price": j.get("price")}
        L[i] = rec
        save(L)
    w = subprocess.run(["higgsfield", "generate", "wait", rec["job"], "--json"], capture_output=True, text=True,
                       stdin=subprocess.DEVNULL, timeout=1200)
    g = subprocess.run(["higgsfield", "generate", "get", rec["job"], "--json"], capture_output=True, text=True,
                       stdin=subprocess.DEVNULL)
    try:
        info = json.loads(g.stdout)
    except ValueError:
        info = {}
    url = info.get("result_url") or ""      # full resolution; min_result_url is a small webp preview
    if info.get("status") != "completed" or not url:
        return i, "NO RESULT for job %s (status %s): %s" % (rec["job"], info.get("status"), (w.stdout + w.stderr)[-300:])
    subprocess.run(["curl", "-sS", "-m", "300", "-o", master(i), url], check=True)
    rec["url"] = url
    save(L)
    return i, "ok"

def md():
    out = []
    for j in J:
        ref = ("; reference image: #%02d `%s` (the same fortress, earlier)" % (BY[j["ref"]]["num"], j["ref"])) if j["ref"] else ""
        out += ["### %02d `%s`: %s" % (j["num"], j["id"], j["subject"]), "",
                "- Decision it serves: %s." % j["decision"],
                "- Settings: GPT Image 2.6 (`%s`), 2k, %s, quality %s%s." % (MODEL, j["ar"], j["q"], ref),
                "- Credit price (`higgsfield generate cost` on this exact prompt): **%s**." % j.get("price", "?"), "",
                "> " + j["prompt"], ""]
    return "\n".join(out)

if __name__ == "__main__":
    a = sys.argv[1:]
    L = ledger()
    for j in J:
        if j["id"] in L and L[j["id"]].get("price") is not None:
            j["price"] = L[j["id"]]["price"]
    if a[:1] == ["--price"]:
        ids = a[1:] or [j["id"] for j in J]
        with cf.ThreadPoolExecutor(6) as ex:
            ps = dict(zip(ids, ex.map(lambda i: price(BY[i]), ids)))
        for i in ids:
            print("%-16s %s" % (i, ps[i]))
        print("total", sum(p for p in ps.values() if p))
        os.makedirs(MASTERS, exist_ok=True)
        old = json.load(open(os.path.join(MASTERS, "r1_prices.json"))) if os.path.exists(os.path.join(MASTERS, "r1_prices.json")) else {}
        old.update(ps)
        json.dump(old, open(os.path.join(MASTERS, "r1_prices.json"), "w"))
    elif a[:1] == ["--md"]:
        prices = os.path.join(MASTERS, "r1_prices.json")
        if os.path.exists(prices):
            for k, v in json.load(open(prices)).items():
                BY[k].setdefault("price", v)
        print(md())
    elif a[:1] == ["--run"]:
        ids = a[1:]
        spent = sum(float(r.get("price") or 0) for r in L.values())
        new = [i for i in ids if i not in L]
        prices = os.path.join(MASTERS, "r1_prices.json")
        pm = json.load(open(prices)) if os.path.exists(prices) else {}
        for i in new:
            BY[i]["price"] = pm.get(i)
            if BY[i]["price"] is None:
                sys.exit("not priced: " + i)
        add_ = sum(BY[i]["price"] for i in new)
        if spent + add_ > CEILING:
            sys.exit("would exceed the %.0f-credit ceiling: %.2f + %.2f" % (CEILING, spent, add_))
        print("spent so far %.2f, this batch %.2f" % (spent, add_), flush=True)
        with cf.ThreadPoolExecutor(4) as ex:
            for i, s in ex.map(lambda i: run(i, L), ids):
                print(i, s, flush=True)
    else:
        print(__doc__)
