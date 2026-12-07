"""Prompt frames that produced the game's assets (copied verbatim from tools/concepts.py and tools/armor_sets.py).
A concept prompt is STYLE + SUBJECT + FRAME for its kind. The frame is what makes image-to-3D work: one object or
figure, plain light grey background, even light, the whole thing in shot, nothing held, no text. Change the subject
line and the style line per project; keep the frames."""

# kind -> (style line, frame, aspect ratio, resolution, notes)
KINDS = {
    "character": (
        "Original character design for a sci-fantasy action game, sleek sculpted armour with smooth surfaces and clean flowing panel lines. ",
        " Full body, standing in a neutral A-pose facing the camera, arms held away from the body, legs apart, empty hands, no weapon, no cloak or cape. "
        "Even soft studio lighting, plain light grey background, whole figure in frame from head to toe, realistic materials, high detail. No text, no logos.",
        "3:4", "2k", "A-pose with legs apart and empty hands is what the auto-rigger needs; a cape or a held weapon fuses into the body."),
    "weapon": (
        "Original weapon design for a sci-fantasy action game, sleek futuristic-medieval style with smooth sculpted metal surfaces and clean flowing panel lines. ",
        " A single object only, shown upright and vertical, perfectly centred, straight-on front view, isolated on a plain light grey background, "
        "no hands, no character, no stand, no scabbard, even soft studio lighting, realistic materials, high detail. No text, no logos.",
        "9:16", "1k", "Start the subject with the object and its orientation: 'A one-handed sword, blade pointing up, hilt at the bottom: ...'."),
    "shield": (
        "Original weapon design for a sci-fantasy action game, sleek futuristic-medieval style with smooth sculpted metal surfaces and clean flowing panel lines. ",
        " A single object only, shown upright and vertical, perfectly centred, straight-on front view, isolated on a plain light grey background, "
        "no hands, no character, no stand, no scabbard, even soft studio lighting, realistic materials, high detail. No text, no logos.",
        "1:1", "1k", "Start the subject with: 'A knight's shield seen from the front: ...'."),
    "environment": (
        "Environment set piece for a sci-fantasy action game: an ancient mountain fortress in ruin, pale weathered limestone, moss and ivy, subtle hints of forgotten advanced technology. ",
        " A single isolated object, complete and fully visible, three-quarter front view, standing on nothing, plain light grey background, "
        "soft even daylight, realistic weathered materials, high detail, game environment asset. No people, no text, no logos.",
        "1:1", "1k", "One set piece per image; replace the style line per region (the game has 7 region styles in tools/concepts.py KITS)."),
    "creature": (
        "Original creature design for a sci-fantasy action game: an engineered war dragon, sleek and powerful, part living animal and part ancient machine. ",
        " The whole creature standing square on all four legs in a neutral pose, seen from the side and slightly in front, head level and looking forward, mouth closed, "
        "neck stretched forward, tail held straight out behind, wings half folded and swept back above the body so the legs are clearly separate. "
        "Even soft studio lighting, plain light grey background, entire creature in frame, realistic materials, high detail. No text, no logos, no rider.",
        "16:9", "1k", "Four feet down and wings clear of the legs are what the quadruped rig needs."),
}

# Variation of an approved design (same person, new armour): pass the approved image as --image-references and use this frame.
VARIANT_FRAME = (" Keep exactly the same person, body proportions, height, build and pose as the reference image: full body, standing in a neutral A-pose facing the camera, "
                 "arms held away from the body, legs apart, empty hands, no weapon, no shield, no cloak or cape. Change only the armour. Even soft studio lighting, plain light grey background, "
                 "whole figure in frame from head to toe, realistic materials, sharp high detail. No text, no logos.")

def build(kind, subject, style=None):
    s, frame, aspect, res, _ = KINDS[kind]
    return (style or s) + subject + frame, aspect, res
