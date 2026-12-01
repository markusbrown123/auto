#!/usr/bin/env python3
"""Authoring script for data/dialogue.json: every spoken line, its speaker and
direction, and the scenes that string lines together. Player lines are voiced
twice (male and female); the game picks by the chosen knight."""
import json
L = {}; S = {}
def scene(sid, *lines, once=True, new=False, title="", kind="", essential=False):
    """new=True marks every line as not recorded: the game shows the subtitle and plays no file,
    even if an older take with the same id is still on disk."""
    ids = []
    for i, (who, text, *rest) in enumerate(lines):
        lid = "%s_%02d" % (sid, i + 1)
        L[lid] = {"speaker": who, "text": text, "dir": rest[0] if rest else ""}
        if who == "forebear":
            # the first of the house speaks with the body of the lineage, exactly as the knight does: the game picks
            # <line>_m / <line>_f for speaker "player". "cast" tells tools/voices.py whose voice records it.
            L[lid].update(speaker="player", cast="forebear")
        elif who == "player" and sid in HEIR_SCENES:
            L[lid]["cast"] = "heir"
        if who == "player" and sid in ONE_BODY:
            L[lid]["body"] = ONE_BODY[sid]      # only ever said by this body: one take, not two
        if who == "kept":
            L[lid]["by_body"] = True            # takes exist as <line>_m / <line>_f; <line>.ogg is the male one (see VOICE_BIBLE)
        if new:
            L[lid]["recorded"] = False
        ids.append(lid)
    S[sid] = {"lines": ids, "once": once}
    if title:
        S[sid]["title"] = title
    if kind:
        S[sid]["kind"] = kind
    if essential:
        S[sid]["essential"] = True
N, LY, P, OR, AR, W = "narrator", "lyra", "player", "orren", "archivist", "witness"
# Generation III's own scenes: the knight's lines in them are the Last Heir's (cast heir_m / heir_f), not the second generation's.
HEIR_SCENES = ["gen3_arrive", "kept_approach", "kept_intro", "kept_beat", "monarch_g3_intro", "monarch_g3_death", "facility",
               "ending_silence", "ending_steward", "ending_cities"]
ONE_BODY = {"gen2_arrive_m": "m", "gen2_arrive_f": "f"}

# ---------------------------------------------------------------- opening
scene("opening",
 (N, "Once, men begged the gods to spare them from death.", "slow, grave"),
 (N, "Then men became gods.", "quiet awe"),
 (N, "They built bodies that could not grow old. Thrones that could not be inherited. Kingdoms that could not escape them.", "measured"),
 (N, "Eternity did not save them from the people they ruled.", "harder, level; no rise at the end"),
 (N, "Their crowns fell. For three hundred years, we believed ourselves free.", "elegiac; a breath after 'fell', almost warm on 'free'"),
 (N, "We were wrong.", "near whisper"))
scene("awakening",
 (LY, "Can you hear me?", "tentative, through old machinery"),
 (P, "Who are you?", "hoarse, just woken"),
 (LY, "Someone who has been waiting a very long time.", "relief held back"),
 (P, "What happened here?", "wary"),
 (LY, "That depends. What do you remember?", "careful"),
 (P, "I remember dying here. But it wasn't me.", "low, unsettled, not dramatic; a pause before 'But'"),
 (LY, "Then it worked.", "quiet wonder"))
scene("first_road",
 (LY, "The doors above you open onto what was a fortress. Walk. Your body remembers how, even if you don't.", "gentle"),
 (LY, "Tap where you want to go. If something stands in the way, it has been standing there a long time.", "dry"))
# ---------------------------------------------------------------- chapter I: the courtyard
scene("courtyard_0", (LY, "Those statues were kings once. People prayed to them. Some of them answered.", "low"))
scene("courtyard_1", (LY, "Look beneath the armour. There's still light. Something was keeping it alive.", "uneasy, precise; slows on 'still light'"))
scene("courtyard_2", (LY, "It salutes before it strikes. Somebody drilled it. The drill is all that is left.", "precise, unsettled; flat and slow on the last sentence"))
scene("courtyard_3", (LY, "The winch should hold. Strange how much of their work still does.", "matter of fact, then quieter; curious, uneasy"))
scene("courtyard_4", (LY, "That one was built to break gates. When it swings, move aside.", "quick, low; plain advice"))
scene("courtyard_5", (LY, "Rest. That candle is not a candle, but it will not hurt you.", "soft"))
scene("courtyard_6", (LY, "He is still at his post. He has not been told that there is nothing left behind him.", "sad"))
# The Ashen Sentinel says nothing (owner, 2026-11-30: "ashen sentinel shouldnt talk"). His challenge and last words
# ("State your allegiance." / "Then you have no passage." and "Is the war... over?" / "Then why did no one return for
# me?", with the knight's answers) are cut; their takes stay on disk. The record after the fight tells who he was.
# ---------------------------------------------------------------- the generations (docs/GENERATIONAL_CAMPAIGN_BRIEF.md)
# Generation I (src/cine/prologue.gd) and the second generation's arrival (src/cine/arrival.gd). Text only: nothing here is
# recorded. "forebear" is the first of the house (the Father, or the Mother in a woman's lineage): the same words either way.
FB = "forebear"
scene("gen1_open",
 (N, "For centuries the bells of Vaelora rang beneath the same sovereign.", "slow, grave"),
 (N, "Harvests failed and were mended. Villages fell silent and were forgotten. Upon the throne, nothing changed.", "measured"),
 (N, "One warden of the low road dared to ask what such permanence had cost.", "quieter"), once=False, new=True)
scene("gen1_throne",
 (FB, "Three villages have fallen silent. Their names are struck from your records.", "level, not afraid"),
 ("monarch", "Their silence has bought another winter for thousands.", "regal, unhurried"),
 (FB, "You speak of people as though they were coin.", "hard"),
 ("monarch", "A ruler must count what others refuse to count.", "patient"), once=False, new=True)
scene("gen1_guard", ("monarch", "Show the warden to the gate.", "bored, final"), once=False, new=True)
scene("gen1_records",
 (FB, "The count is behind that seal. I did not climb this far to be told the sum.", "moving already"),
 ("monarch", "Then you climbed for nothing.", "rising"), once=False, new=True)
scene("gen1_seal",
 ("monarch", "Enough. Seal the hall.", "cold"),
 ("monarch", "You have done nothing but leave this burden to another.", "almost pity"),
 (FB, "Then another will come better prepared.", "failing, certain"), once=False, new=True)
# PT03 (owner's review, section 4: "doesn't make sense why she just sits down there ... why is it 20 years in future"): the
# narrator says what the kneeling is, and what the years were for. Text only until recorded in the narrator's voice.
# The first of the house is one fixed knight now (a man: Generations.FIRST_BODY), so these say "he"; the heir is not yet
# chosen when they are heard, so the child is "that child".
scene("gen1_kneel",
 (N, "He could not defeat the Monarch. So he chose what his defeat would leave behind.", "grave, plain; no rise"),
 (N, "He knelt, and sealed all he had learned inside the machine, to wait for an heir.", "quieter; a breath after 'knelt'"), once=False, new=True)
scene("gen1_years",
 (N, "He left a child. For twenty-two years that child was hidden, and trained, and told the truth.", "measured; each 'and' a step"),
 (N, "Now the child is grown, and climbs the same road, to take up the sword he left.", "near whisper on 'the sword he left'"), once=False, new=True)
scene("gen1_close_m", (N, "His name disappeared from the royal histories.", "elegiac"), (N, "But not from those of his house.", "near whisper"), once=False, new=True)
scene("gen1_close_f", (N, "Her name disappeared from the royal histories.", "elegiac"), (N, "But not from those of her house.", "near whisper"), once=False, new=True)
scene("gen2_arrive_m", (P, "I know where you died, Father. I would know why.", "low, to the gate"), once=False, new=True)
scene("gen2_arrive_f", (P, "I know where you died, Mother. I would know why.", "low, to the gate"), once=False, new=True)
# ---- the second meeting, the second fall, and the Last Heir (docs/CAMPAIGN_SCRIPT.md "Generation II: what changes", "Generation III").
# Text only. Staged by src/main.gd, src/cine/second_fall.gd, heir_return.gd, kept_scene.gd, aftermath.gd, facility.gd.
scene("monarch_blade", ("monarch", "That blade. I had wondered when I would see it again.", "quiet, to the sword, not to its bearer"), new=True)
scene("gen2_seal_burns", (LY, "The seal behind the throne is burning. What the first of your house could not carry out is still in it.", "urgent, held down"), once=False, new=True)
scene("monarch_restored", ("monarch", "You see the difficulty. I am not the thing that is keeping me.", "rising, almost apologetic"), once=False, new=True)
scene("gen2_seal",
 (P, "All these years I thought I had come for your life.", "at the seal, back to him"),
 ("monarch", "And what have you found instead?", "level"),
 (P, "The means to end your reign.", "certain"), once=False, new=True)
scene("gen2_close", (N, "The second of that house fell beneath the same throne.", "elegiac"),
 (N, "But where the first had left a question, this one left an answer.", "near whisper"), once=False, new=True)
scene("gen3_arrive",
 (LY, "Three of your house have stood before those gates.", "far off, through old machinery"),
 (P, "And how many returned?", "young, flat"),
 (LY, "Not enough.", "plain"),
 (P, "Then show me another way.", "quiet"), once=False, new=True)
scene("gen3_engine", (LY, "I kept all of it. I could not keep them.", "low"), once=False, new=True)
scene("kept_approach",
 (W, "Stop. Do not go in yet.", "sharp, for once"),
 (P, "It is one guardian.", "impatient"),
 (W, "It is the walk. I kept station at that shoulder for a year.", "very quiet"), new=True, title="The Walk", kind="guardian", essential=True)
scene("kept_intro",
 ("kept", "State your... no. That was his question.", "a closed helm; a voice the player knows, slowed"),
 (P, "Who were you?", "careful"),
 ("kept", "Late. I was late home.", "as if reading it off something"), new=True)
scene("kept_beat",
 ("kept", "You stand the way I stood.", "mid-fight, without heat"),
 (P, "Someone taught me how you stood.", "breathing hard"), new=True)
scene("kept_after",
 ("kept", "You kept the edge on it.", "looking at the heir's sword"),
 ("kept", "Go on. I have held this gate as long as I was able.", "tired, courteous"),
 (W, "I will set that down as it happened. All of it. Both times.", "barely audible"), once=False, new=True)
scene("monarch_g3_intro",
 ("monarch", "Your family has spent two lifetimes at my gates.", "regal, unhurried"),
 (P, "Three. You are keeping one of them.", "cold"),
 ("monarch", "I keep everything. It is the whole of my office.", "without shame"),
 (P, "And you have mistaken survival for the right to rule.", "steady"),
 ("monarch", "When these machines fall silent, they will remember whom to blame.", "a warning, not a threat"),
 (P, "Then let them remember a choice was made.", "final"), new=True)
scene("final_door", (W, "There is a door. Not from this side of the wall.", "remembering as it speaks"), once=False, new=True)
scene("facility",
 (LY, "This was never merely a kingdom.", "hushed"),
 (P, "Then what was it?", "low"),
 (LY, "A means of keeping one alive.", "plain"), once=False, new=True)
# The three endings, as directed scenes (src/cine/ending_scene.gd). Written for the campaign fix pass from the three
# epilogues the game already had as text; subtitles only, nothing recorded, nobody has reviewed them.
scene("ending_silence",
 (LY, "You know what this ends. I am asking you to do it anyway.", "steady; she has decided"),
 (P, "Three of us came to this door. I will not ask a fourth.", "low"),
 (LY, "Then thank you. It was a long time to be kept.", "almost light"),
 (W, "It is very quiet. I had forgotten that it could be.", "after a silence"),
 (N, "The bells of Vaelora rang that morning for no sovereign at all.", "elegiac"),
 (N, "Outside, the sun came up on people who would die one day, and knew it.", "plain"), once=False, new=True)
scene("ending_steward",
 (P, "Then it answers to me. And I answer to them.", "steady"),
 (LY, "I will be watching. Somebody has to.", "after a long time"),
 (W, "I have seen this seat taken before. Do it differently. I shall be writing it down.", "dry, not unkind"),
 (N, "The third of that house took the seat the first had come to question.", "elegiac"),
 (N, "The lights of the kingdom came on, one district at a time.", "plain"), once=False, new=True)
scene("ending_cities",
 (P, "No one rules it. Not him. Not me.", "steady"),
 (LY, "Then each of us must be asked. Some will stay. Some will ask, very politely, to stop.", "wondering"),
 (W, "A hundred small crowns, none of which can command the others. I did not think I would live to record it.", "moved, hiding it"),
 (N, "They did not break the Crown, and they did not wear it. They divided it.", "elegiac"),
 (LY, "So this is what standing feels like.", "from a doorway, not from the air"), once=False, new=True)
# Generation III's road: a line where the heir first sets foot on each road. Written for this pass, not from the brief;
# nobody has reviewed them. (`<region>_<stop>_g3` is what the companion looks for in the third generation.)
scene("courtyard_0_g3", (LY, "The plate on these is new. He has been replacing what your house broke.", "dry"), new=True)
scene("blackwood_0_g3", (W, "The lanterns were lit when I last came this way. I was at another shoulder.", "level"), new=True, title="Another Shoulder", kind="landmark")
scene("cathedral_0_g3", (LY, "The door under the crossing was on no plan I was given. Neither was I.", "uneasy"), new=True)
scene("citadel_0_g3", (W, "A king who gave up his crown, and the hall is still kept. Habit outlives everything.", "wry"), new=True, title="Habit", kind="landmark")
scene("throne_0_g3", (LY, "Twice this door has opened for your house. Nobody came back through it.", "quiet"), new=True)
scene("deep_0_g3", (LY, "Everything he kept is under here. So am I.", "very quiet"), new=True)
scene("sentinel_memory",
 (AR, "Record incomplete. Observer lost. Memory retained.", "calm, broken cadence; equal weight on each pair"),
 (AR, "Subject: gate sergeant. Forty-one years in service. Volunteered. Term promised: one winter.", "even, a clerk reading; a small gap before 'one winter'"),
 (LY, "They were people. All of them.", "quiet, not a lecture; then silence"))
scene("sanctuary_return",
 (LY, "You came back by the door this time. I prefer it.", "warm"),
 (LY, "There is a smith here. He does not trust you. He is very good. Let him look at that sword.", "amused"))
scene("orren_intro",
 (OR, "So you're the one she woke. Come here. Let's see what you've brought me.", "Scots, gravel, unhurried; a craftsman sizing up a job"),
 (OR, "That sword's older than my whole line. Mind you don't drop it.", "dry; 'Mind you' a plain warning, not a joke"),
 (OR, "Bring me shards and coin. Your armour remembers its shape. I just remind it of its shape.", "matter of fact"))
scene("orren_idle",
 (OR, "A fine blade's no use if you don't know how to care for it.", "to the work, not the knight; plain"), once=False)
# ---------------------------------------------------------------- resurrection (one at random)
for i, t in enumerate(["You returned sooner than I expected.", "Your body has recovered. Your memories are another matter.",
        "You remembered something this time, didn't you?", "The system is learning from you.", "You're becoming someone it cannot predict.",
        "Those memories aren't orders. You don't owe the dead your future."]):
    scene("rebirth_%d" % i, (LY, t, "close, intimate"), once=False)
# ---------------------------------------------------------------- later guardians
scene("executioner_intro", ("executioner", "Your identity is unregistered.", "toneless"), (P, "Your kingdom no longer exists.", "flat"),
      ("executioner", "The law does not require a kingdom.", "certain"))
scene("executioner_death", (LY, "That prison was switched back on from somewhere else. Someone is waking them. On purpose.", "alarmed, controlled"))
scene("huntsman_intro", ("huntsman", "I have hunted what the old kings bred. I know one of their things when I see it.", "cold"), (P, "I am not theirs.", "even"),
      ("huntsman", "They all said that.", "tired"))
# The Widow is mean, mocking and commanding (owner, 2026-11-27; voice Giselle at low stability). Rewritten harsher for that delivery.
scene("widow_intro", ("widow", "That stance! I buried the soldier who taught it. Did he teach you how to die as well?", "contemptuous, loud"), (P, "I've never met you.", "guarded"),
      ("widow", "No. But someone inside you has. Kneel, and I may let that one die quickly.", "mocking, a command"))
scene("widow_death", ("widow", "Enough! You fight like someone I buried. Do not dare pity me.", "breathless, furious"), (LY, "She is yielding. Let her.", "urgent, soft"))
scene("beast_intro", (LY, "That was grown, not born. Do not look for a man inside it.", "tight"))
scene("beast_death", (LY, "They didn't pray here.", "hushed"), (P, "Then what was this place?", "low"), (LY, "A laboratory.", "plain"))
scene("gravewarden_intro", ("gravewarden", "These are not tombs.", "old, patient"), (P, "What are they?", "quiet"),
      ("gravewarden", "People waiting for someone to remember their names.", "tender"))
scene("gravewarden_death", (AR, "You are not the first to enter this chamber. You are merely the first it has permitted to leave.", "calm"),
      (AR, "History has been rewritten seventeen times. Would you prefer the surviving version?", "almost wry"))
scene("frostking_intro", ("frostking", "I watched men become gods. Then I watched gods become machines.", "ancient, weary"),
      (P, "Why didn't you destroy the Crown?", "direct"), ("frostking", "Because there were still people inside it.", "simple"))
scene("frostking_retry", ("frostking", "Every resurrection makes the chains harder to break.", "warning"), once=False)
scene("frostking_death", ("frostking", "Go to the capital. Do better than we did. It will not be difficult.", "fading, dry"))
scene("wyrm_intro", (LY, "They built her to break sieges. She has had centuries to decide what else she is.", "awed"))
# the Devourer never makes a speech: layered fragments and whispers only (rewritten 2026-11-26, not recorded)
scene("devourer_intro", ("devourer", "...a daughter... I had...", "a man, lost, under other voices"), ("devourer", "...the sea... the sea...", "a woman, far away"),
      ("devourer", "...my name... what was... my name...", "a child, whispering"), new=True)
scene("devourer_death", ("devourer", "...someone... there...?", "a woman, very small"), (P, "Yes.", "quiet"),
      ("devourer", "...say us... any of us... once...", "many, fading"), (P, "I don't know them. I'm sorry.", "low"), new=True)
scene("monarch_intro", ("monarch", "Look upon what remains of our civilization.", "regal, controlled"),
      (P, "I see a kingdom that should have been allowed to die.", "hard"),
      ("monarch", "And I see children who will never wake if these machines fall silent.", "patient"),
      (P, "How many people have you sacrificed?", "cold"),
      ("monarch", "Enough to ensure there are still people left to ask that question.", "unflinching"))
scene("monarch_retry", ("monarch", "You still believe death cannot teach you surrender.", "almost fond"), once=False)
scene("monarch_death", ("monarch", "I have counted every life this machine has taken. Have you counted the lives it has saved?", "failing"),
      (LY, "I think I remember the rain.", "distant"), (P, "Tell me about it.", "soft"))
# ================================================================ the Witness (companion)
# Everything below is text only: no line has been recorded. src/core/companion.gd decides what plays and when,
# from the tables STAGE / BOSS / TOPICS written out under "companion".
STAGE = {}; BOSS = {}; TOPICS = []
def wstage(region, stage, slug, title, *lines, kind="landmark"):
    sid = "w_%s_%s" % (region, slug)
    scene(sid, *lines, once=False, new=True, title=title, kind=kind)
    STAGE.setdefault(region, {}).setdefault(str(stage), []).append(sid)
def wboss(foe, when, slug, title, *lines, essential=False):
    sid = "w_%s_%s" % (slug, when)
    scene(sid, *lines, once=False, new=True, title=title, kind="boss" if when == "approach" else "victory", essential=essential)
    BOSS.setdefault(foe, {"approach": [], "fallback": [], "victory": []})[when].append(sid)
def topic(slug, title, *lines, after=None):
    sid = "w_talk_" + slug
    scene(sid, *lines, once=False, new=True, title=title, kind="topic")
    TOPICS.append({"id": sid, "after": after} if after else {"id": sid})

# discovery: the Fallen Courtyard, stop 1, under the toppled monument of the thirteen kings
scene("witness_discovery",
 (LY, "Wait. Under the fallen plinth. There is a door there that is on no plan I hold.", "puzzled, wary"),
 (W, "Ah. At last. I had begun to suspect the dead were better company.", "dry, unhurried, from the dark"),
 (P, "What are you?", "guarded"),
 (W, "A witness to rather more than I would care to remember.", "wry"),
 (W, "And rather less than I ought. They cut a good deal out of me before they shut me away.", "lighter than it should be; the smile goes on 'shut me away'"),
 (P, "Who did?", "direct"),
 (W, "If I knew, I should be a happier ornament. Lift me out. I weigh very little, and I know this road.", "brisk; 'Lift me out' a request, never an order"),
 (LY, "I do not know what that is. I do not like not knowing.", "low, to the player"),
 (W, "The voice in the walls disapproves of me. Good. We shall get on.", "amused"),
 once=False, new=True, title="The Witness", kind="discovery", essential=True)

# Stage 1 (docs/AAA_STAGES.md): the Witness is found in the awakening chamber itself, dormant in the maintenance housing
# beside the door, which will not open without it. The recorded discovery lines are reused (02-09); Lyra's opening
# line (the old one names the fallen plinth) and the Witness's two lines on the cradle and the door are new and text
# only until they are recorded. The courtyard scene above stays as the fallback for a save that never saw the chamber.
scene("witness_call",
 (LY, "The door won't open. That device beside it... it isn't on any of my plans.", "puzzled, then wary; slower after the pause, eyes on the device"),
 once=False, new=True, title="The Witness", kind="discovery", essential=True)
scene("witness_chamber",
 (W, "They set me here to watch that cradle. You are what it kept. Let me see you safely out.", "quiet, curious; 'what it kept' plain, not ominous"),
 (W, "This door answers to the old seals. So, as it happens, do I.", "brisk"),
 once=False, new=True, title="The Witness", kind="discovery", essential=True)
_wc = S["witness_chamber"]["lines"]
S["witness_chamber"]["lines"] = S["witness_discovery"]["lines"][1:] + _wc

# The first chest opened in a region (Companion.on_chest; once, never at every chest). Text only until recorded.
CHEST = {}
def wchest(region, title, *lines):
    sid = "w_%s_chest" % region
    scene(sid, *lines, once=False, new=True, title=title, kind="landmark")
    CHEST[region] = sid
wchest("courtyard", "Garrison Issue",
 (W, "Garrison issue. Somebody counted every piece out. I have a terrible feeling it was me.", "dry, peering in; the last clause rueful, not comic"))
# A later attempt at the Sentinel after a fall (duel.gd plays "<voice key>_retry" over the intro card, once): the Witness
# steadies the knight. Not canon: it says nothing of dying. The Sentinel's four lines are all used (category B).
scene("sentinel_retry", (W, "Again, then. Take your time. Watch his blade.", "low, steady; encouragement, not mockery"), new=True)

# ---- the Fallen Courtyard (the Witness is found at stop 1, so its first words on the region come at stop 2)
wstage("courtyard", 0, "approach", "The Fallen Courtyard",
 (W, "So this is what became of the outer court. It had a grander name when it stood. I forget it. Mercifully.", "surveying"), kind="approach")
wstage("courtyard", 3, "gate", "Thirteen Banners",
 (W, "That gate once bore the banners of thirteen kings. Now look at it. Eternity has a peculiar sense of humour.", "dry"))
wstage("courtyard", 4, "passage", "The Narrow Way",
 (W, "They built the passage narrow so that one man could hold it. Nobody asked which man.", "flat"))
wstage("courtyard", 5, "candle", "The Candle",
 (W, "A candle three hundred years alight. In my day we called that a miracle. We were paid to.", "dry"))
wboss("ashen_sentinel", "approach", "sentinel", "Before the Sentinel",
 (W, "He does not speak any more. Whatever he guards, he guards it with the blade.", "quiet"))
wboss("ashen_sentinel", "victory", "sentinel", "One Winter",
 (W, "One winter, they told him. I believe I wrote that order down. I hope I argued.", "troubled, a memory returning"))

# ---- the Blackwood
wstage("blackwood", 0, "approach", "The Blackwood",
 (W, "The Blackwood. The lanterns are still lit. Somebody is paying the lamplighter, and I should like to know in what coin.", "dry"), kind="approach")
wstage("blackwood", 2, "briars", "A Kept Boundary",
 (W, "Woven. Thorn does not plait itself. Somebody here still keeps a boundary.", "noticing"))
wstage("blackwood", 3, "bridge", "The Toll Bridge",
 (W, "There was a toll on this crossing, and a clerk. He counted heads going in. He did not count them coming out.", "a memory, unwelcome"), kind="memory")
wstage("blackwood", 5, "gibbet", "Gallows and Spring",
 (W, "A gallows over the drinking water. There is the old kingdom entire, in one view.", "sour"))
wboss("pale_huntsman", "approach", "huntsman", "He Who Follows",
 (W, "Someone has kept pace with us these three trees. A mortal, by the breathing. Be civil. He has earned his opinions.", "low"))
wboss("pale_huntsman", "victory", "huntsman", "The Hunter's Fear",
 (W, "He was not wrong to fear what we were. Only late.", "tired"))
wboss("hollow_executioner", "approach", "executioner", "The Clearing of Stumps",
 (W, "Every stump a block. He has not stopped working. He has only run short of the condemned.", "grim"),
 (P, "And now?", "flat"),
 (W, "Now he has you. Do try to be a disappointment to him.", "dry"))
wboss("hollow_executioner", "victory", "executioner", "Nobody Told the Axe",
 (W, "The court that passed those sentences was dissolved before your grandmother's grandmother. Nobody told the axe.", "dry, sad"))

# ---- the Cathedral of Ash
wstage("cathedral", 0, "approach", "The Cathedral of Ash",
 (W, "I climbed these steps once, in a procession. I remember the incense. I do not remember what we were asking for.", "a memory, half there"), kind="approach")
wstage("cathedral", 1, "censer", "The Great Censer",
 (W, "A censer that size is not for perfume. It is for covering the smell of something else.", "dry"))
wboss("crimson_widow", "approach", "widow", "The Woman in Red",
 (W, "I know that bearing. Rebels stand straighter than kings. They have to.", "quiet"),
 (P, "She is waiting for me.", "wary"),
 (W, "She is waiting for someone. Find out whom before you draw.", "pointed"))
wboss("crimson_widow", "victory", "widow", "To Yield",
 (W, "She yielded. In my day that took more courage than dying. It still does.", "respect"))
wstage("cathedral", 3, "nave", "The Open Nave",
 (W, "The roof came down in the Rising. I was here. No. I was told I was here. The two are not the same, and I can no longer tell them apart.", "a memory, uncertain"), kind="memory")
wstage("cathedral", 4, "choir", "Forty Verses",
 (W, "Still singing. That hymn has forty verses. I should not stay for the last.", "uneasy"))
wboss("cathedral_beast", "approach", "beast", "Under the Bronze",
 (W, "Stop. Listen. What breathes under that bronze was built in a laboratory.", "low, certain"),
 (P, "What was it built for?", "quiet"),
 (W, "Nothing merciful.", "flat"), essential=True)
wboss("cathedral_beast", "victory", "beast", "The Altar and the Works",
 (W, "A workshop under an altar. I should like to say I am surprised. I think I signed for the candles.", "dry, shaken"))

# ---- the Sunken Crypt
wstage("crypt", 0, "approach", "The Sunken Crypt",
 (W, "Lamps under the water, and burning yet. Do you know, I helped consecrate this place. I cannot recall to whom.", "a memory, dry"), kind="approach")
wstage("crypt", 1, "ossuary", "The Ossuary",
 (W, "Those are for show. The dead that mattered are kept lower down, and a great deal more carefully.", "dry"))
wstage("crypt", 3, "sluice", "The Sluice",
 (W, "Drain it, by all means. But they flooded the lower halls on purpose. One ought always to wonder why.", "warning"))
wstage("crypt", 4, "door", "The Ledger",
 (W, "That door. I have stood before it with a ledger. Names down one column. I cannot see the heading of the other.", "a memory, troubled"), kind="memory")
wboss("gravewarden", "approach", "gravewarden", "The Keeper",
 (W, "The keeper. He is the gentlest thing down here, and he will end you for a careless word.", "low"),   # "kill you" was refused twice by the speech service's filter
 (P, "What does he keep?", "quiet"),
 (W, "Ask him. He has waited long enough to be asked.", "gentle"))
wboss("gravewarden", "victory", "gravewarden", "Every Name",
 (W, "He remembered their names. Every one. I was paid to remember, and I cannot manage my own.", "quiet"))

# ---- the Wyrm's Roost
wstage("roost", 0, "approach", "The Glass Road",
 (W, "Glazed stone. I have seen a wall run like wax before. Never from the outside.", "dry"), kind="approach")
wstage("roost", 1, "mews", "The Mews",
 (W, "They called this the Mews. One learns a great deal about a court from the things it calls small.", "wry"))
wstage("roost", 3, "chain", "The Feeding Lift",
 (W, "A feeding lift. The cage was for cattle. Mostly.", "flat"))
wstage("roost", 4, "shells", "The Tally",
 (W, "Numbered shells. Somebody kept a tally. Somebody always does. It was usually me.", "a memory, rueful"), kind="memory")
wboss("cinder_wyrm", "approach", "wyrm", "Veyrath",
 (W, "There she is. Veyrath. They made her to end sieges, and then they ran out of walls.", "hushed"),
 (P, "Can it be killed?", "level"),
 (W, "Everything can be killed. Convincing it of that is the difficult part.", "dry"), essential=True)
wboss("cinder_wyrm", "victory", "wyrm", "No Orders",
 (W, "She never once took an order. I envied her that. I believe I still do.", "quiet"))

# ---- the Frozen Citadel
wstage("citadel", 0, "approach", "The Frozen Rank",
 (W, "Dressed by the right, and frozen so. Weather has no sense of drill. Somebody gave a last command here.", "grim"), kind="approach")
wstage("citadel", 1, "wall", "The Shut Wall",
 (W, "This wall was never taken. It was closed, from within, and left.", "plain"))
wboss("rimewyrm", "approach", "rimewyrm", "The Thing on the Chain",
 (W, "Something on a chain, down there. A chained thing in a king's cellar is never a pet.", "low"),
 (P, "Then what is it?", "level"),
 (W, "A decision he could not bring himself to make.", "dry"), essential=True)
wboss("rimewyrm", "victory", "rimewyrm", "It Stayed",
 (W, "It could have left at any hour. So could most of us.", "quiet"))
wstage("citadel", 3, "lift", "Manufactured Winter",
 (W, "This cold is made, not fallen. Somewhere beneath us a great deal of effort is spent keeping one man from thawing.", "dry"))
wstage("citadel", 5, "solar", "The Queen's Window",
 (W, "A queen sat at that window. I struck her name from the rolls with my own hand. I was ordered to. I think that is where I began to refuse.", "a memory, hard-won"), kind="memory")
wboss("frostbound_king", "approach", "frostking", "The Winter Throne",
 (W, "I knew him. He is the only one of them who ever asked to stop.", "quiet"),
 (P, "Did they let him?", "direct"),
 (W, "Look at the door. He had to let himself.", "dry"))
wboss("frostbound_king", "victory", "frostking", "The Mark He Set",
 (W, "Do better than we did, he says. He always set the mark where a man might reach it.", "fond, tired"))

# ---- the Hollow Deep
wstage("deep", 0, "approach", "The Long Stair",
 (W, "No. I do not know this stair. I knew every stair they built. Either this was dug afterwards, or it was taken out of me.", "unsettled"), kind="approach")
wstage("deep", 1, "names", "The Gallery of Names",
 (W, "Names, floor to roof. I cut the first of these. That was my office: to set down who a person was, before.", "a memory, plain at last"), kind="memory")
wstage("deep", 3, "stair", "Beneath the Sanctuary",
 (W, "Candle smoke. So this lay under your sanctuary the whole while. Your voice in the walls might have mentioned it.", "pointed"),
 (LY, "I did not know.", "stung"),
 (W, "No. I do not suppose you were permitted to.", "gentler"))
wstage("deep", 4, "oaths", "The Oath Hall",
 (W, "They swore here to keep the stored safe. I administered the oath. It was a good oath. It deserved better men.", "a memory, bitter"), kind="memory")
wboss("devourer", "approach", "devourer", "The Bottom",
 (W, "Do not answer it, whatever it asks. It is not one voice, and not one of them is lying.", "low, urgent"),
 (P, "Who were they?", "quiet"),
 (W, "The ones we lost count of. I begin to think I kept the count.", "ashamed"))
wboss("devourer", "victory", "devourer", "The Rest of the Names",
 (W, "Say what names you have. I will hold the rest, now that I remember how.", "quiet"))

# ---- the Hollow Throne
wstage("throne", 0, "approach", "The Royal Mile",
 (W, "The royal mile. Every face struck off. I approve the sentiment and regret the workmanship.", "dry"), kind="approach")
wstage("throne", 1, "hooks", "Thirteen Hooks",
 (W, "Thirteen banners hung in this room also. Count the hooks, if you doubt me.", "dry"))
wstage("throne", 2, "crown", "What I Would Not Unwrite",
 (W, "There. Now I have it. They did not shut me away for what I knew. They shut me away because I would not unwrite it.", "a memory, whole"), kind="memory")
wstage("throne", 4, "guard", "Unrelieved",
 (W, "Unrelieved. Like the first one you met. It is the same order, you know. Only the handwriting differs.", "quiet"))
wboss("azhurion", "approach", "azhurion", "The Last Wing",
 (W, "That is the first of them. The Last Wing. Nobody wrote down how to stop it. I looked.", "hushed"),
 (P, "Then how?", "level"),
 (W, "The usual way. Slowly, and at great personal cost.", "dry"), essential=True)
wboss("azhurion", "victory", "azhurion", "A Moral Declined",
 (W, "The oldest thing they built, and it ends in a doorway. There is a moral in that. I decline to draw it.", "dry"))
wboss("forgotten_monarch", "approach", "monarch", "A Reasonable Man",
 (W, "He will be reasonable. That is the danger of him. I served reasonable men all my life.", "quiet"),
 (P, "And?", "flat"),
 (W, "And here I drift at your shoulder. What is decided in there is yours to decide. I shall only witness it.", "level"))
wboss("forgotten_monarch", "victory", "monarch", "As It Happened",
 (W, "Whatever you do next, I will set it down as it happened. That much I can still swear to.", "steady"))

# silent foes that already had a line of context from Lyra keep it as the fallback, for when the Witness cannot speak
BOSS["cathedral_beast"]["fallback"] = ["beast_intro"]
BOSS["cinder_wyrm"]["fallback"] = ["wyrm_intro"]
# what Lyra finds after the Beast is the chapter's turn: it plays with or without the Witness
BOSS["cathedral_beast"]["victory"].insert(0, "beast_death")
S["beast_death"]["essential"] = True

# ---- optional conversations in the sanctuary
# ("The Mask" was removed 2026-11-27: the Witness is a free-roaming drone, not a mask carried on the belt.)
topic("sword", "On Old Weapons",
 (P, "This sword. They say it is enchanted.", "doubtful"),
 (W, "It is a tool nobody remembers how to make. That is all an enchantment has ever been.", "dry"),
 (W, "Keep it clean. It will outlast us both, and it knows it.", "wry"))
topic("lyra", "The Voice in the Walls",
 (W, "Your Lyra says she has waited a very long time. Ask her how she knows how long.", "needling"),
 (LY, "I counted.", "cool"),
 (W, "From inside? One cannot count from inside. I tried.", "dry"),
 (LY, "Then we counted differently. I had something to wait for.", "quiet, firm"))
topic("return", "Coming Back",
 (P, "I die, and I wake here. What does that make me?", "low"),
 (W, "Persistent. I would not look for a grander word just yet.", "dry"),
 (W, "I watched men buy that trick with whole kingdoms. You seem to have it on loan. Mind the lender.", "serious"))
topic("smith", "The Smith",
 (P, "Orren does not trust you.", "even"),
 (W, "Sensible. His line kept the old craft alive by trusting nobody in a mask.", "approving"),
 (W, "I should like him, if he would stop looking at my rivets.", "dry"))
topic("kings", "Thirteen Kings", after="courtyard",
 *[(P, "Thirteen kings. Did you know them?", "curious"),
 (W, "I knew eleven. One died too early to matter. One I have been made to forget.", "dry"),
 (P, "Which one?", "direct"),
 (W, "If I could tell you that, they would have done poor work.", "wry")])
topic("people", "They Were People", after="courtyard",
 *[(LY, "They were people. Every one you have cut down.", "quiet"),
 (W, "They were volunteers. That is worse, and she knows it.", "flat"),
 (LY, "They were lied to.", "sharp"),
 (W, "They were. By persons like me, in rooms like this. I merely wrote it down neatly.", "unsparing")])
topic("silence", "The Great Silence", after="blackwood",
 *[(LY, "The Silence came without warning. One night the far towns simply stopped answering.", "remembering"),
 (W, "Nothing that size comes without warning. Somebody was warned. Somebody always is, and thanked, and filed.", "certain"),
 (LY, "There is no record of a warning.", "firm"),
 (W, "No. That is rather my point about records.", "dry")])
topic("prayer", "What We Prayed To", after="cathedral",
 *[(P, "You prayed in that cathedral.", "probing"),
 (W, "I attended. It is not the same. The gods sat in the front pew, taking note of who knelt.", "dry")])
topic("stored", "The Stored", after="crypt",
 *[(LY, "The stored can be saved. All of them. I have to believe that.", "raw"),
 (W, "Believe it, then. I have read the ledgers. Some of those minds were filed already broken.", "gentle, unyielding"),
 (LY, "Broken is not gone.", "fierce"),
 (W, "No. On that, at least, we agree.", "quiet")])
topic("refusal", "The Eighteenth Time", after="citadel",
 *[(W, "It has come back, a little. There was a list. Places, and what was done in them.", "slow"),
 (P, "And you were told to erase it.", "quiet"),
 (W, "Seventeen times they tidied the past, and I held the pen. The eighteenth I would not.", "plain")])
topic("choice", "The Choice Ahead", after="citadel",
 *[(P, "When we reach the capital. What would you do?", "direct"),
 (W, "I shall not tell you. I spent a lifetime telling the powerful that what they wished for was wise.", "level"),
 (W, "Choose. I will see it remembered correctly. It is the only gift I have left.", "quiet")])

# ================================================================ secrets (docs/SECRETS_AND_COMPLETION.md)
# One subtitle line for each secret, said as it is found. The text is authored in tools/gen_secrets.py and read from
# data/secrets.json. Text only: none of these lines has been recorded (new=True), so no file is ever played for them.
import os as _os
if _os.path.exists("data/secrets.json"):
    for _s in json.load(open("data/secrets.json"))["secrets"]:
        scene("sx_" + _s["id"], (_s["say"]["speaker"], _s["say"]["text"], _s["say"].get("dir", "")), once=False, new=True, title=_s["name"], kind="secret")

# ================================================================ who may speak
# A: creatures. No human speech at all; every foe not listed here is A.
# B: guardians that are barely people any more. A few short lines at most.
# C: directed dialogue.   D: the Devourer. Fragments and whispers only.
SPEECH = {"ashen_sentinel": "B",       # B with no lines of his own: silent; his voice key still finds the record after the fight
  "hollow_executioner": "B", "gravewarden": "B",
 "crimson_widow": "C", "pale_huntsman": "C", "frostbound_king": "C", "forgotten_monarch": "C", "devourer": "D",
 "cathedral_beast": "A", "cinder_wyrm": "A", "rimewyrm": "A", "azhurion": "A"}
FOE_VOICE = {"ashen_sentinel": "sentinel", "hollow_executioner": "executioner", "pale_huntsman": "huntsman", "crimson_widow": "widow",
 "gravewarden": "gravewarden", "frostbound_king": "frostking", "devourer": "devourer", "forgotten_monarch": "monarch"}
# the Kept (Generation III, built from the second generation's snapshot): very few words, in a voice the player knows
SPEECH["the_kept"] = "C"
FOE_VOICE["the_kept"] = "kept"
# the last meeting ends on the recorded lines: the same takes, under the third generation's key
# ...except the knight's answer, which is the Last Heir's own take.
L["monarch_g3_death_03"] = dict(L["monarch_death_03"], cast="heir", recorded=False)
S["monarch_g3_death"] = {"lines": S["monarch_death"]["lines"][:2] + ["monarch_g3_death_03"], "once": True}
for foe, cat in SPEECH.items():
    n = sum(1 for l in L.values() if l["speaker"] == FOE_VOICE.get(foe, foe))
    assert not (cat == "A" and n), foe + " is a creature and must not speak"
    assert not (cat == "B" and n > 4), foe + " has too many lines for category B"
COMPANION = {"discovery": {"scene": "witness_discovery", "region": "courtyard", "stage": 1}, "stage": STAGE, "boss": BOSS, "topics": TOPICS, "chest": CHEST,
             # Lyra on the first body the Courtyard leaves lying, said over it (not at the next stop, where it is out of sight)
             "fallen": {"courtyard": "courtyard_1"}}
# Cast. The owner's final casting is tools/cast_final.json (2026-11-27) on top of the voices approved earlier (Witness,
# narrator, the second generation's knight, the plain challenge of the Sentinel and Executioner). "inworld:<voice>" is the
# Inworld model (about 2 credits a take); a bare name is a preset on the second model (about half a credit).
# NOT chosen by the owner, provisional: devourer (Luna). The archivist is Knox (cast_final.json, owner 2026-11-29). The Kept is the second generation's own voice.
VOICES = {
 "witness": "inworld:Hamish (en)", "narrator": "inworld:Graham (en)",
 "player_m": "inworld:Malcolm (en)", "player_f": "inworld:Victoria (en)",
 "kept_m": "inworld:Malcolm (en)", "kept_f": "inworld:Victoria (en)",
 "sentinel": "inworld:Mortimer (en)", "executioner": "inworld:Mortimer (en)",
 "archivist": "Onyx", "devourer": "Luna"}
PITCH = {}        # semitones, applied after generation with tempo and formants kept (tools/voices.py)
STABILITY = {}    # second model only
TEMPO = {}        # rubberband tempo applied with the pitch (1.0 = none)
PREFIX = {}       # second model only: a delivery tag sent before the words (not shown, not part of the take's hash)
for _role, _c in json.load(open("tools/cast_final.json")).items():
    if isinstance(_c, dict):
        VOICES[_role] = ("inworld:" if _c.get("model", _c.get("provider")) == "inworld" else "") + _c["voice"]
        if _c.get("pitch"):
            PITCH[_role] = _c["pitch"]
        if "stability" in _c:
            STABILITY[_role] = _c["stability"]
        if _c.get("tempo"):
            TEMPO[_role] = _c["tempo"]
        if _c.get("text_prefix"):
            PREFIX[_role] = _c["text_prefix"]
# the male Kept is the male knight's voice (Sterling, same treatment; tools/voices.py adds the Kept's extra slowing)
VOICES["kept_m"] = VOICES["player_m"]
for _d in (PITCH, STABILITY, TEMPO):
    if "player_m" in _d:
        _d["kept_m"] = _d["player_m"]
# Chapter I rewrite (owner's decisions 2026-11-28, docs/SCRIPT_CH1_DECISIONS.md). Each of these had a take of its old
# words: it is text only until a take of the new words exists (the check below clears the mark when one does).
for _lid in ["opening_04", "opening_05", "awakening_06", "courtyard_1_01", "courtyard_2_01", "courtyard_3_01", "courtyard_4_01",
             "sentinel_memory_01", "sentinel_memory_02", "sentinel_memory_03", "orren_intro_01", "orren_intro_02", "orren_idle_01",
             "witness_discovery_05", "witness_discovery_07"]:
    L[_lid]["recorded"] = False
# A line written after its speaker was last recorded is text-only until tools/voices.py records it: that tool keeps
# assets/audio/vo/takes.json (file -> hash of the text it was recorded from). A new line counts as recorded when a
# take of exactly its current text exists (for the knight's lines, the male take).
import hashlib, os
_takes = json.load(open("assets/audio/vo/takes.json")) if os.path.exists("assets/audio/vo/takes.json") else {}
for _lid, _l in L.items():
    if _l.get("recorded") is False:
        _f = _lid + ("_" + _l.get("body", "m") if _l["speaker"] == "player" else "") + ".ogg"
        if _takes.get(_f) == hashlib.sha1(_l["text"].encode()).hexdigest()[:12]:
            del _l["recorded"]
NAMES = {"narrator": "", "lyra": "Lyra", "player": "", "orren": "Orren", "archivist": "The Archivist", "sentinel": "Ashen Sentinel", "executioner": "Hollow Executioner",
 "huntsman": "Pale Huntsman", "widow": "Crimson Widow", "gravewarden": "Gravewarden", "frostking": "Frostbound King", "monarch": "Forgotten Monarch", "devourer": "Devourer of Names", "witness": "The Witness", "forebear": ""}
NAMES["kept"] = "The Crownless Champion"
OUT = {"lines": L, "scenes": S, "voices": VOICES, "voice_pitch": PITCH, "voice_stability": STABILITY, "voice_tempo": TEMPO, "voice_prefix": PREFIX, "names": NAMES, "speech": SPEECH, "foe_voice": FOE_VOICE, "companion": COMPANION}
for path in ["data/dialogue.json", "docs/DIALOGUE_DATABASE.json"]:   # the docs copy is the same file, kept for readers
    json.dump(OUT, open(path, "w"), indent=1)
wl = [l for l in L.values() if l["speaker"] == "witness"]
print(len(L), "lines,", len(S), "scenes;", len(wl), "Witness lines,", sum(1 for l in L.values() if l.get("recorded") is False), "not recorded")

# ================================================================ Chapter I, script v3 (story_v2)
# docs/CHAPTER1_SCRIPT.md v3, the canon for Phone Test 04, behind the `story_v2` switch. Nothing above this line is
# touched by it: data/dialogue.json (Phone Test 03) is written first and stays byte for byte what it was. The revised
# chapter goes to data/dialogue_v2.json, which src/core/story.gd lays over dialogue.json only for a profile that carries
# the flag `story_v2`. It is a separate file on purpose: tools/voices.py and tools/vo_designed.py read dialogue.json,
# so nothing here can be recorded by accident (recording needs the owner's approval: docs/CHAPTER1_RECORDING_SHEET.md).
#
# Every line: id, speaker, voice, subtitle, status against dialogue.json (NEW / CHANGED / KEEP, or TEXT for words on
# screen), the voices that still need a take, and what plays now ("play", per body). A line plays a take only when the
# take was recorded from exactly these words (assets/audio/vo/takes.json): a new take under assets/audio/vo/ch1/, or the
# Phone Test 03 take where the words are unchanged. Otherwise it is a subtitle over silence, never a wrong take.
V2_WHO = {"narrator": "narrator", "monarch": "monarch", "taren": "taren", "lyra": "lyra", "heir": "player", "rook": "witness",
          "archive": "archivist", "orren": "orren", "text": "text"}
# The voices (docs/VOICE_SELECTION.md; tools/vo_designed_lines.json and tools/cast_final.json for the ids already in use).
V2_VOICES = {
 "narrator": {"who": "Narrator", "voice": "designed C (narrator)", "id": "wBCAfWwUsOSkOreXF8jI", "chain": "narrator (tools/vo_designed.py)"},
 "monarch": {"who": "The Monarch", "voice": "designed B (monarch)", "id": "F6tGPL5SpuKxRDMmTf3h", "chain": "monarch"},
 "taren_d": {"who": "Taren Marrek, the father", "voice": "designed D (male)", "id": "jxvOuoC4RVD9hCJPClXU", "chain": "knight helmet (forebear_m)"},
 "corran_e": {"who": "Corran, the heir (male)", "voice": "designed E (male)", "id": "zGUUde2VNAdYe3jwvhz4",
              "chain": "knight helmet (player_m)", "note": "a preview id: save the voice to the library before recording (VOICE_SELECTION.md)"},
 "elin_fd": {"who": "Elin, the heir (female)", "voice": "designed D (female)", "id": "Cftm1EJEZIbx8fg187B3", "chain": "female knight helmet (HELM_F)"},
 "lyra": {"who": "Lyra, shown as \"Voice\"", "voice": "designed B (Lyra)", "id": "Y3o5JdaFLXXh61P8GBzw", "chain": "lyra, the approved stronger machine edge"},
 "lyra_g1": {"who": "Lyra in Generation I", "voice": "designed B (Lyra)", "id": "Y3o5JdaFLXXh61P8GBzw",
             "chain": "a new, heavier and broken machine edge (a new preset in tools/vo_designed.py)"},
 "rook": {"who": "Rook", "voice": "designed C (witness)", "id": "Pz1IXpz14GiDa71kYNKC", "chain": "witness"},
 "archive": {"who": "Archive", "voice": "Knox (ElevenLabs preset)", "id": "Knox", "chain": "as sentinel_memory_01/_02"},
 "orren": {"who": "Orren Calder", "voice": "Barrett (ElevenLabs preset), brogue tag", "id": "Barrett",
           "chain": "orren; text_prefix from tools/cast_final.json; check each take by transcript for a doubled reading"},
}
V2_DEFAULT_VOICE = {"narrator": "narrator", "monarch": "monarch", "taren": "taren_d", "lyra": "lyra", "rook": "rook", "archive": "archive", "orren": "orren"}
V2L = {}; V2S = {}; V2_ORDER = []
_V2_OPTS = {"optional", "g1edge"}

def v2scene(sid, *lines, once=False, title="", kind="", essential=False, override=None):
    """Lines: (who, id, text, direction[, options...]). Options: "optional"; "g1edge" (Lyra's heavier Generation I
    edge); ("hold", secs) for words on screen; ("body", "m"|"f") for a line only one heir says; ("sets", flag)."""
    ids = []
    for who, lid, text, d, *opts in lines:
        assert lid not in V2L, "line used twice in the revised chapter: " + lid
        ln = {"speaker": V2_WHO[who], "text": text, "dir": d}
        flags = {o for o in opts if isinstance(o, str)}
        assert flags <= _V2_OPTS, (lid, flags)
        for o in opts:
            if isinstance(o, tuple):
                ln[o[0]] = o[1]
        if who == "heir":
            ln["voice"] = {"m": "corran_e", "f": "elin_fd"} if "body" not in ln else ("corran_e" if ln["body"] == "m" else "elin_fd")
        elif who != "text":
            ln["voice"] = "lyra_g1" if "g1edge" in flags else V2_DEFAULT_VOICE[who]
        ln["optional"] = "optional" in flags
        V2L[lid] = ln
        V2_ORDER.append(lid)
        ids.append(lid)
    # a Phone Test 03 scene with the very same lines is not written again: it keeps its own title, kind and once
    if override is None:
        override = not (sid in S and S[sid]["lines"] == ids)
    if override:
        sc = {"lines": ids, "once": once}
        for k, v in (("title", title), ("kind", kind)):
            if v:
                sc[k] = v
        if essential:
            sc["essential"] = True
        V2S[sid] = sc
    return sid

NR, MO, TA, LYR, HE, RK, AV, ORR, TX = "narrator", "monarch", "taren", "lyra", "heir", "rook", "archive", "orren", "text"
OPT = "optional"
# ---------------------------------------------------------------- 1. Generation I, beat 1: the road
v2scene("opening",
 (NR, "opening_01", "Once, men begged the gods to spare them from death.", "slow, grave"),
 (NR, "opening_02", "Then men became gods.", "quiet awe"),
 (NR, "opening_03", "They built bodies that could not grow old. Thrones that could not be inherited. Kingdoms that could not escape them.", "measured"),
 (NR, "opening_04", "Eternity did not save them from the people they ruled.", "harder, level; no rise at the end"),
 (NR, "opening_05", "Their crowns fell. For three hundred years, we believed ourselves free.", "elegiac; a breath after 'fell', almost warm on 'free'"),
 (NR, "opening_06", "We were wrong.", "near whisper"))
v2scene("gen1_open",
 (NR, "gen1_open_01", "A steward was left to keep their machines running.", "slow, grave"),
 (NR, "gen1_open_02", "Harvests failed and were mended. Villages fell silent and were forgotten. Upon the throne, nothing changed.", "measured"),
 (NR, "gen1_open_03", "One warden of the low road dared to ask what such permanence had cost.", "quieter"))
v2scene("gen1_letter",
 (TX, "gen1_letter_01", "Taren.\nThey aren't moving the villages. They're taking them.\nDon't come here. Kiss the little one for me.\nL.",
  "a woman's quick, slanted hand; unvoiced (owner decision 29)", ("hold", 7.0)))
# ---------------------------------------------------------------- 2. beat 2: before the throne
v2scene("gen1_monarch",
 (MO, "gen1_monarch_01", "Warden of the low road. Your father stood where you are standing, once, about a bridge. I had it built.",
  "courteous, unhurried; he remembers, and wants Taren to know that he remembers"))
v2scene("gen1_throne",
 (TA, "gen1_throne_01", "Three villages have fallen silent. Their names are struck from your records.", "level, not afraid"),
 (MO, "gen1_throne_02", "Their silence has bought another winter for thousands.", "regal, unhurried"),
 (TA, "gen1_throne_03", "You speak of people as though they were coin.", "hard"),
 (MO, "gen1_throne_04", "A ruler must count what others refuse to count.", "patient"), override=True)
v2scene("gen1_sister",
 (TA, "gen1_sister_01", "And Lyra. One of your engineers. Your record says she died in your lower works.", "lower; this is why he came; her name costs him something"),
 (MO, "gen1_sister_02", "She was clever. Clever people find the edges of things.", "almost regret; then nothing"),
 (TA, "gen1_sister_03", "Where is she?", "quiet, very hard"))
v2scene("gen1_guard", (MO, "gen1_guard_01", "Show the warden to the gate.", "bored, final"))
# ---------------------------------------------------------------- 4. beat 4: the records, the clash, the wound
v2scene("gen1_records",
 (TA, "gen1_records_01", "The count is behind that seal. I did not climb this far to be told the sum.", "moving already"),
 (MO, "gen1_records_02", "Then you climbed for nothing.", "rising"), override=True)
v2scene("gen1_restored", (MO, "monarch_restored_01", "You see the difficulty. I am not the thing that is keeping me.", "rising, almost apologetic"))
v2scene("gen1_panel",
 (TX, "gen1_panel_01", "WENMERE · CALLOW · STAYNE — CONSIGNED\nLYRA, CROWNWRIGHT 3RD GRADE — INTEGRATED",
  "the records panel, cracked open; legible for three seconds", ("hold", 3.2)))
# ---------------------------------------------------------------- 5. beat 5: the fall
v2scene("gen1_seal",
 (MO, "gen1_seal_01", "Enough. Seal the hall.", "cold; to someone unseen"),
 (MO, "gen1_seal_02", "You have done nothing but leave this burden to another.", "through the door; almost pity"),
 (TA, "gen1_seal_03", "Then another will come better prepared.", "failing, certain"), override=True)
v2scene("gen1_engine",
 (LYR, "gen1_engine_01", "Warden. Here.", "the machine edge heavy and broken, as if through water; barely a voice; afraid of being overheard", "g1edge"),
 (TA, "gen1_engine_02", "Who's there?", "weak; wary even now"),
 (LYR, "gen1_engine_03", "Quietly. He's at the door. Put your sword in the block.", "urgent, low; holding herself together", "g1edge"),
 (TA, "gen1_engine_05", "Why?", "barely; the old stubbornness, even now"),
 (LYR, "gen1_engine_04", "It will keep what you know. Keep your hand on it. For your child.", "fast, then steady; breaking on 'child'", "g1edge"))
v2scene("gen1_kneel",
 (NR, "gen1_kneel_01", "He could not end the Monarch. So he chose what his death would leave behind.", "grave, plain; no rise"),
 (NR, "gen1_kneel_02", "He knelt, and sealed all he had learned inside the machine, to wait for an heir.", "quieter; a breath after 'knelt'"))
v2scene("gen1_last", (TA, "gen1_last_01", "Tell them I'll be late home.", "the last breath; gentle, to the voice and to no one"))
v2scene("gen1_close_m",
 (NR, "gen1_close_m_01", "His name disappeared from the royal histories.", "elegiac"),
 (NR, "gen1_close_m_02", "But not from those of his house.", "near whisper"))
# ---------------------------------------------------------------- 6. the years (the first line over the old view, the second over the aged one)
v2scene("gen1_years", (NR, "gen1_years_01", "He left a child. For twenty-two years that child was hidden, and trained, and told the truth.", "measured; each 'and' a step"))
v2scene("gen1_years_after",
 (NR, "gen1_years_02", "The machine would give what he left to no one under thirty. Now the child is thirty, and climbs the same road.",
  "measured; a small weight on 'thirty'; near whisper on 'the same road'"))
# ---------------------------------------------------------------- 8. the arrival
v2scene("gen2_arrive_m", (HE, "gen2_arrive_m_01", "I know where you died, Father. I would know why.", "low, to the gate", ("body", "m")), override=True)
v2scene("gen2_arrive_f", (HE, "gen2_arrive_f_01", "I know where you died, Father. I would know why.", "low, to the gate", ("body", "f")), override=True)
# ---------------------------------------------------------------- 9. the buried door, the father, the cradle
v2scene("entry", (HE, "entry_01", "Orren said it would be cold.", "to themself; a breath of humour against fear"))
# ---------------------------------------------------------------- 10. the awakening
v2scene("awakening",
 (LYR, "awakening_01", "Can you hear me?", "tentative, through old machinery"),
 (HE, "awakening_02", "Who are you?", "hoarse, just woken"),
 (LYR, "awakening_03", "Someone who has been waiting a very long time.", "relief held back"),
 (HE, "awakening_04", "What happened here?", "wary; looking at the block"),
 (LYR, "awakening_05", "That depends. What do you remember?", "careful"),
 (HE, "awakening_06", "I remember dying here. But it wasn't me.", "low, unsettled, not dramatic; a pause before 'But'"),
 (LYR, "awakening_07", "Then it worked.", "quiet wonder"), override=True)
v2scene("awakening_inherit",
 (HE, "awakening_08", "What worked?", "sharp; they do not like being worked on"),
 (LYR, "awakening_09", "He left you what he knew, and how he fought. Pieces of what he saw. Not him.", "careful, kind; she has thought about how to say this"),
 (HE, "awakening_10", "He was here. All this time.", "quiet"),
 (LYR, "awakening_11", "I laid him there. There was no one to bury him, and the cold was all I had.", "plain; she is not asking to be forgiven"),
 (LYR, "awakening_12", "He asked me to tell you something. 'Tell them I'll be late home.'", "she has carried it twenty-two years; she gets through it"),
 (HE, "awakening_13", "He said a fortnight.", "almost nothing; the child of eight, for one line"),
 (HE, "awakening_14", "Why are you helping me?", "still wary; harder now"),
 (LYR, "awakening_15", "Because I couldn't help him.", "the truth; it costs her"),
 (HE, "awakening_16", "That isn't a name.", "flat"),
 (LYR, "awakening_17", "No. You'll have it from me face to face. Not through a grille.", "firm; she has decided this long ago"),
 (HE, "awakening_18", "Twenty-two years of people deciding what I'm ready for.", "the anger, finally; quiet and bitter"))
v2scene("awakening_carry", (LYR, "awakening_19", "What his sword kept, yours carries now.", "gentle; letting the anger stand"))
v2scene("witness_call", (LYR, "witness_call_01", "The door won't open. That device beside it... it isn't on any of my plans.",
                         "puzzled, then wary; slower after the pause, eyes on the device"))
v2scene("witness_chamber",
 (RK, "witness_discovery_02", "Ah. At last. I had begun to suspect the dead were better company.", "dry, unhurried, from the dark"),
 (HE, "witness_discovery_03", "What are you?", "guarded"),
 (RK, "witness_discovery_04", "A witness to rather more than I would care to remember.", "wry"),
 (RK, "witness_discovery_05", "And rather less than I ought. They cut a good deal out of me before they shut me away.", "lighter than it should be; the smile goes on 'shut me away'"),
 (HE, "witness_discovery_06", "Who did?", "direct"),
 (RK, "witness_discovery_07", "If I knew, I should be a happier ornament. Lift me out. I weigh very little, and I know this road.", "brisk; 'Lift me out' a request, never an order"),
 (LYR, "witness_discovery_08", "I do not know what that is. I do not like not knowing.", "low, to the player"),
 (RK, "witness_discovery_09", "The voice in the walls disapproves of me. Good. We shall get on.", "amused"),
 (HE, "witness_name_01", "Have you a name?", "a little thrown"),
 (RK, "witness_name_02", "Rook. That much they left me.", "light, with something under it", ("sets", "rook_named")),
 (HE, "witness_name_03", "At least one of you has one.", "dry; a glance at the grille"),
 (RK, "witness_name_04", "Coy, is she? I had her down as rude.", "delighted"),
 (RK, "witness_chamber_01", "They set me here to watch that cradle. You are what it kept. Let me see you safely out.", "quiet, curious; 'what it kept' plain, not ominous"),
 (RK, "witness_chamber_02", "This door answers to the old seals. So, as it happens, do I.", "brisk"),
 title="Rook", kind="discovery", essential=True)
v2scene("awakening_shield", (LYR, "awakening_20", "That was his, too.", "quiet"))
v2scene("first_road",
 (LYR, "first_road_01", "The doors above you open onto what was a fortress. Walk. Your body remembers how, even if you don't.", "gentle"),
 (LYR, "first_road_02", "Tap where you want to go. If something stands in the way, it has been standing there a long time.", "dry"),
 (HE, "first_road_03", "There's a keep out there. He saw people taken into it.", "slowly; the memory surfacing as they speak"),
 (LYR, "first_road_04", "The station under it. That's where he was going. It's the only way out, too.", "plain"))
# ---------------------------------------------------------------- 11. the Fallen Courtyard (scenes the road already plays; new ones on companion cues)
v2scene("w_courtyard_sky", (RK, "w_courtyard_sky_01", "Still the same sky. I'd hoped someone would have done something about that.", "dry; then he looks up a moment too long", OPT),
        title="Still the Same Sky", kind="landmark")
v2scene("courtyard_0", (LYR, "courtyard_0_01", "Those statues were kings once. People prayed to them. Some of them answered.", "low"))
v2scene("w_courtyard_approach", (RK, "w_courtyard_approach_01", "So this is what became of the outer court. It had a grander name when it stood. I forget it. Mercifully.", "surveying"))
v2scene("courtyard_1", (LYR, "courtyard_1_01", "Look beneath the armour. There's still light. Something was keeping it alive.", "uneasy, precise; slows on 'still light'"))
v2scene("sx_cy_cycle_count", (LYR, "sx_cy_cycle_count_01", "That mark was not there the first time. Or you could not see it. I cannot tell which is worse.", "unsteady; the second sentence slower", OPT))
v2scene("w_courtyard_chest", (RK, "w_courtyard_chest_01", "Garrison issue. Somebody counted every piece out. I have a terrible feeling it was me.", "dry, peering in; the last clause rueful, not comic"))
v2scene("courtyard_2", (LYR, "courtyard_2_01", "It salutes before it strikes. Somebody drilled it. The drill is all that is left.", "precise, unsettled; flat and slow on the last sentence"))
v2scene("sx_cy_loose_stone", (LYR, "sx_cy_loose_stone_01", "That one has been lifted before. Often, and carefully.", "quiet", OPT))
v2scene("courtyard_3", (LYR, "courtyard_3_01", "The winch should hold. Strange how much of their work still does.", "matter of fact, then quieter; curious, uneasy"))
v2scene("w_courtyard_gate", (RK, "w_courtyard_gate_01", "That gate once bore the banners of thirteen kings. Now look at it. Eternity has a peculiar sense of humour.", "dry"))
v2scene("ch1_winch_memory",
 (LYR, "rebirth_2_01", "You remembered something this time, didn't you?", "close, intimate"),
 (HE, "courtyard_3_02", "He hid here. They walked them past in a line. Nobody fought.", "quiet, shaken"),
 title="The Winch-House", kind="memory", essential=True)
v2scene("courtyard_4", (LYR, "courtyard_4_01", "That one was built to break gates. When it swings, move aside.", "quick, low; plain advice"))
v2scene("w_courtyard_passage", (RK, "w_courtyard_passage_01", "They built the passage narrow so that one man could hold it. Nobody asked which man.", "flat"))
v2scene("sx_cy_charcoal_sketch", (LYR, "sx_cy_charcoal_sketch_01", "Not of here. Somebody wanted that place found again. Keep it.", "curious, quick; 'Keep it' firm", OPT))
v2scene("courtyard_5", (LYR, "courtyard_5_01", "Rest. That candle is not a candle, but it will not hurt you.", "soft"))
v2scene("w_courtyard_candle", (RK, "w_courtyard_candle_01", "A candle three hundred years alight. In my day we called that a miracle. We were paid to.", "dry"))
v2scene("sx_cy_second_candle", (LYR, "sx_cy_second_candle_01", "I did not light that one. I want that understood.", "uneasy", OPT))
v2scene("courtyard_6",
 (LYR, "courtyard_6_01", "He is still at his post. Nobody ever told him the war was over.", "sad"),
 (HE, "courtyard_6_02", "The station's behind him. He was standing there then, too.", "low; the father's memory"), once=True)
v2scene("w_sentinel_approach", (RK, "w_sentinel_approach_01", "He does not speak any more. Whatever he guards, he guards it with the blade.", "quiet"))
v2scene("sentinel_retry", (RK, "sentinel_retry_01", "Again, then. Take your time. Watch his blade.", "low, steady; encouragement, not mockery"))
v2scene("sentinel_memory",
 (AV, "sentinel_memory_01", "Record incomplete. Observer lost. Memory retained.", "calm, broken cadence; equal weight on each pair"),
 (AV, "sentinel_memory_02", "Subject: gate sergeant. Forty-one years in service. Volunteered. Term promised: one winter.", "even, a clerk reading; a small gap before 'one winter'"),
 (LYR, "sentinel_memory_03", "They were people. All of them.", "quiet, not a lecture; then silence"))
v2scene("w_sentinel_victory", (RK, "w_sentinel_victory_01", "One winter, they told him. I believe I wrote that order down. I hope I argued.", "troubled, a memory returning"))
v2scene("sentinel_relief", (HE, "sentinel_relief_01", "Sergeant. You're relieved.", "plain; no ceremony in the voice", OPT, ("sets", "sentinel_relieved")),
        title="Relieved", kind="landmark")
# ---------------------------------------------------------------- 12. the waystation
v2scene("station_arrive", (RK, "station_01", "A waystation. People came in at that end, and went on by cart.", "quiet; for once nothing clever"))
v2scene("station_record",
 (AV, "station_02", "Consignment record. Wenmere, Callow, Stayne. Three hundred and twelve persons. Forwarded: Blackwood Holding.", "the same clerk; no weight on anything"),
 (HE, "station_03", "The villages he asked about.", "barely aloud"),
 (AV, "station_04", "Latest consignment: Harrowby. Thirty-eight persons. Forwarded eleven days ago.", "the same"),
 (HE, "station_05", "Harrowby. I know people in Harrowby.", "it lands; quiet"),
 (LYR, "station_06", "Eleven days. They're still doing it.", "shaken; the steadiness goes out of her"),
 (RK, "station_07", "I know how this ledger is ruled. I'd rather not know why.", "low; the wit gone"),
 (HE, "station_08", "Then some of them could still be alive.", "a decision, not a hope"),
 (LYR, "station_09", "If they are, they're in the Blackwood.", "recovering; precise again"),
 (RK, "station_10", "The old royal forest. I know the road, and I've never liked it.", "dry, low; himself again, nearly"),
 (HE, "station_11", "And whoever sends them?", "cold"),
 (LYR, "station_12", "Every road in this kingdom ends at him. Start with the forest.", "firm; she means both halves"))
v2scene("station_stair",
 (LYR, "station_13", "There's a stair at the back. Someone's been waiting at the bottom of it.", "warm, a smile in it"),
 (HE, "station_14", "Orren.", "relief cracking through"))
# ---------------------------------------------------------------- 13. the Lamphouse: Orren
v2scene("orren_meet",
 (ORR, "orren_meet_01", "Look at you. Still in one piece.", "gruff; the relief gets out anyway, half a laugh"),
 (HE, "orren_meet_02", "Mostly.", "the first easy word in the chapter"),
 (ORR, "orren_intro_01", "Come here. Let's see what you've brought me.", "a craftsman sizing up a job, to hide everything else"))
v2scene("orren_core",
 (ORR, "orren_meet_03", "I set that core in blank. Look at it now.", "quiet; the joke gone"),
 (ORR, "orren_intro_02", "That core's older than my whole line. Mind you don't drop it.", "dry; 'Mind you' a plain warning, not a joke"),
 (ORR, "orren_meet_04", "Twenty-two years mending that thing for her. You'd better have come out right.", "back to gruff; 'for her' slips out"),
 (HE, "orren_meet_05", "Her. The voice. Who is she?", "sharp"),
 (ORR, "orren_meet_06", "Someone who asked to tell you herself. I gave my word.", "steady, not unkind; he does not like it"))
v2scene("orren_lamp",
 (HE, "orren_meet_07", "Then you tell me.", "hard; to the lamp"),
 (LYR, "orren_meet_08", "Not here. He listens on these old lines for names, and mine is one he knows.", "low and quick; not an excuse, a fact"),
 (LYR, "orren_meet_09", "There's a room on your road he can't hear. I'll tell you there. All of it.", "a promise; she means it"),
 (ORR, "orren_meet_10", "Aye. And don't you leave it too long.", "to the lamp, gruff; an old argument"))
v2scene("orren_road",
 (HE, "orren_meet_11", "Harrowby's people were sent to the Blackwood.", "flat, already moving on"),
 (ORR, "orren_meet_12", "Then you'll not go in that plate. My grandad burned charcoal on the edge of that wood. Nothing in there fights fair.", "practical, worried, hiding it"),
 (ORR, "orren_intro_03", "Bring me shards and coin. Your armour remembers its shape. I just remind it of its shape.", "matter of fact"))
v2scene("chapter1_close",
 (HE, "chapter1_close_01", "Harrowby first. Then him.", "low, certain"),
 (LYR, "rebirth_5_01", "Those memories aren't orders. You don't owe the dead your future.", "close, intimate"),
 (RK, "chapter1_close_02", "She's right, I'm afraid. I find that very trying.", "dry; on the heir's side and hers"))
# optional at the Lamphouse
v2scene("orren_idle", (ORR, "orren_idle_01", "A fine blade's no use if you don't know how to care for it.", "to the work, not the knight; plain", OPT))
v2scene("orren_talk_warden",
 (HE, "orren_talk_warden_01", "What was he like? Not the stories.", "quiet", OPT),
 (ORR, "orren_talk_warden_02", "Late for everything but a fight. He'd bring me broken things and say they'd do better with me.", "fond", OPT),
 (HE, "orren_talk_warden_03", "He left me with your da for a fortnight.", "not a complaint; a fact they have carried", OPT),
 (ORR, "orren_talk_warden_04", "Aye. My ma kept your place at the table for a year.", "gently; then back to the work", OPT),
 title="The Warden", kind="topic")
v2scene("orren_talk_luck",
 (HE, "orren_talk_luck_01", "His sword. The one in the block. You knew it?", "curious", OPT),
 (ORR, "orren_talk_luck_02", "Knew it? My da sharpened it every spring, and his da before him. Your folk called it the luck of the house.", "warm; a story he likes", OPT),
 (HE, "orren_talk_luck_03", "Why did yours keep it?", "direct", OPT),
 (ORR, "orren_talk_luck_04", "Nobody remembered. Calders keep Marrek steel. That's all I was ever told.", "a shrug in it; he has wondered too", OPT),
 title="The Luck of the House", kind="topic")
v2scene("w_talk_sword",
 (HE, "w_talk_sword_01", "This sword. They say it is enchanted.", "doubtful", OPT),
 (RK, "w_talk_sword_02", "It is a tool nobody remembers how to make. That is all an enchantment has ever been.", "dry", OPT),
 (RK, "w_talk_sword_03", "Keep it clean. It will outlast us both, and it knows it.", "wry", OPT))
v2scene("w_talk_lyra",
 (RK, "w_talk_lyra_01", "Our voice in the walls says she has waited a very long time. Ask her how she knows how long.", "needling", OPT),
 (LYR, "w_talk_lyra_02", "I counted.", "cool", OPT),
 (RK, "w_talk_lyra_03", "From inside? One cannot count from inside. I tried.", "dry", OPT),
 (LYR, "w_talk_lyra_04", "Then we counted differently. I had something to wait for.", "quiet, firm", OPT))
v2scene("w_talk_smith",
 (HE, "w_talk_smith_01", "Orren does not trust you.", "even", OPT),
 (RK, "w_talk_smith_02", "Sensible. His line kept the old craft alive by trusting nothing they couldn't take apart.", "approving", OPT),
 (RK, "w_talk_smith_03", "I should like him, if he would stop looking at my seam.", "dry", OPT))
v2scene("w_talk_kings",
 (HE, "w_talk_kings_01", "Thirteen kings. Did you know them?", "curious", OPT),
 (RK, "w_talk_kings_02", "I knew eleven. One died too early to matter. One I have been made to forget.", "dry", OPT),
 (HE, "w_talk_kings_03", "Which one?", "direct", OPT),
 (RK, "w_talk_kings_04", "If I could tell you that, they would have done poor work.", "wry", OPT))
v2scene("w_talk_people",
 (LYR, "w_talk_people_01", "They were people. Every one you have cut down.", "quiet", OPT),
 (RK, "w_talk_people_02", "They were volunteers. That is worse, and she knows it.", "flat", OPT),
 (LYR, "w_talk_people_03", "They were lied to.", "sharp", OPT),
 (RK, "w_talk_people_04", "They were. By persons like me, in rooms like this. I merely wrote it down neatly.", "unsparing", OPT))
# Scenes Phone Test 03 plays that the revised chapter does not: the death greetings and "this time" (ordinary deaths are
# not canon), "Coming Back", the female first of the house, and Orren's old first-visit greeting (the reunion replaces it).
V2_RETIRED = ["sanctuary_return", "w_talk_return", "gen1_close_f", "orren_intro"] + ["rebirth_%d" % i for i in range(6)]

# ---------------------------------------------------------------- status, voices still to record, and what plays now
import copy
V2_TAKES = _takes
def _sha(t):
    return hashlib.sha1(t.encode()).hexdigest()[:12]
def _ok_take(f, text):
    """A take may play for these words: the file is there and was recorded from exactly them."""
    return os.path.exists("assets/audio/vo/" + f) and V2_TAKES.get(f) == _sha(text)
def _old_ok(lid, f, text):
    """A Phone Test 03 take, where the words are unchanged and Phone Test 03 itself plays it."""
    old = L.get(lid)
    if old is None or old["text"] != text or old.get("recorded") is False or not os.path.exists("assets/audio/vo/" + f):
        return False
    return V2_TAKES.get(f, _sha(text)) == _sha(text) or f in V2_VERIFIED
# Takes whose takes.json hash does not match their words, checked by listening to the transcript instead (local
# faster-whisper base.en, no cost). The hash in takes.json is stale; WS7 owns that file and is asked to correct it.
V2_VERIFIED = {"orren_intro_03.ogg": "2026-11-30 transcript: 'Bring me shards and coin. Your armour remembers its shape. I just remind it's its shape.'"}
V2_SUFFIX = {"corran_e": "_corran", "elin_fd": "_elin"}
for lid, ln in V2L.items():
    if ln["speaker"] == "text":
        ln["status"] = "TEXT"
        ln["record"] = []
        ln["play"] = {"m": "", "f": ""}
        ln["recorded"] = False
        ln["chars"] = len(ln["text"])
        continue
    old = L.get(lid)
    ln["status"] = "NEW" if old is None else ("KEEP" if old["text"] == ln["text"] else "CHANGED")
    ln["chars"] = len(ln["text"])
    voices = ln["voice"] if isinstance(ln["voice"], dict) else {b: ln["voice"] for b in ("m", "f")}
    play = {}
    need = []
    for b in ("m", "f"):
        if ln.get("body", b) != b:
            play[b] = ""
            continue
        v = voices[b]
        new_f = "ch1/%s%s.ogg" % (lid, V2_SUFFIX.get(v, ""))
        if ln["speaker"] == "player":
            old_f = "%s_%s.ogg" % (lid, b)
        elif ln["speaker"] == "taren":
            old_f = "%s_m.ogg" % lid          # the father is always male D; his female takes are retired
        else:
            old_f = "%s.ogg" % lid
        if _ok_take(new_f, ln["text"]):
            play[b] = "res://assets/audio/vo/" + new_f
        else:
            play[b] = "res://assets/audio/vo/" + old_f if _old_ok(lid, old_f, ln["text"]) else ""
            # still to record: any new or changed words, and every heir line (Corran moves to E; Elin's takes are placeholders)
            if (ln["status"] != "KEEP" or ln["speaker"] == "player" or not play[b]) and v not in need:
                need.append(v)
    ln["record"] = need
    ln["play"] = play
    ln["recorded"] = any(play.values())

# ---------------------------------------------------------------- check against the script's own table
# docs/CHAPTER1_SCRIPT.md "Lines to record" is canon: every row must be here with the same speaker, words and tag.
import re as _re
_rows = {}
_sp = {"Narrator": NR, "Monarch": MO, "Taren": TA, "Lyra (Voice)": LYR, "Rook": RK, "Archive": AV, "Orren": ORR,
       "Heir": HE, "Heir (Corran)": HE, "Heir (Elin)": HE}
_script = open("docs/CHAPTER1_SCRIPT.md").read().split("## Lines to record", 1)[1]
for row in _script.splitlines():
    m = _re.match(r"\| (\d+) \| ([a-z0-9_]+)( \(optional\))? \| ([^|]+) \| (.+) \| (KEEP|NEW|CHANGED) \|", row)
    if m:
        _rows[m.group(2)] = (V2_WHO[_sp[m.group(4).strip()]], m.group(5).strip(), m.group(6), bool(m.group(3)))
_spoken = [l for l in V2L if V2L[l]["speaker"] != "text"]
assert set(_rows) == set(_spoken), ("script table and data differ", set(_rows) ^ set(_spoken))
for lid, (who, text, tag, opt) in _rows.items():
    ln = V2L[lid]
    assert (ln["speaker"], ln["text"], ln["status"], ln["optional"]) == (who, text, tag, opt), (lid, ln["speaker"], ln["text"], ln["status"], (who, text, tag, opt))

# ---------------------------------------------------------------- the chapter, unit by unit (CHAPTER1_IMPLEMENTATION_PLAN.md section 1)
# `played_by`: the script that stages it. `placeholder`: what is not real yet (shown as a caption over a dark frame by
# src/cine/cine_sequence.gd until the set, the model or the screen exists). `beats` (sequence units only): the shot list
# that src/cine/cine_sequence.gd plays: shot (a caption for a shot to be filmed), say (a scene), insert (words on screen),
# act (an interaction), choose (who returns), objective, silence.
BLADES = [
 {"name": "Hearthsteel", "role": "Balanced", "finish": "Satin grey, temper colours at the shoulders, oxblood grip.", "orren": "The one I'd carry myself.", "item": "w_rusted_sword"},
 {"name": "Tidewater", "role": "Light and quick", "finish": "Watered steel like tide-lines on sand.", "orren": "Quick in the hand. Don't trust it to stop a big man.", "item": "w_dawnline"},
 {"name": "Forge-Black", "role": "Heavy; breaks guards", "finish": "Black from the fire, edges ground bright.", "orren": "It'll break a guard. It'll break your back too, if you swing it all day.", "item": "w_censer_sword"},
 {"name": "Long Watch", "role": "Precise; punishes a staggered foe", "finish": "Long, narrow, a tally etched down the fuller.", "orren": "For someone patient. Wait for the gap, then go through it.", "item": "w_starfall"},
]
UNITS = [
 {"id": "1.0", "title": "Title and New Legacy", "played_by": "src/main.gd _new_journey", "scenes": [],
  "real": "the menu; New Legacy starts the revised chapter when the switch is on", "placeholder": ""},
 {"id": "1.1", "title": "Generation I: the road", "played_by": "src/cine/prologue.gd beat 1", "scenes": ["opening", "gen1_open", "gen1_letter"],
  "purpose": "the world in six lines, and why this man is walking: a letter",
  "real": "the six designed shots, the walker, the card, the narration",
  "placeholder": "the letter is a plain text card (the handwritten insert, the letter prop and the hand animation do not exist yet); the court is not yet dressed as a living court"},
 {"id": "1.2", "title": "Generation I: before the throne", "played_by": "src/cine/prologue.gd beat 2", "scenes": ["gen1_monarch", "gen1_throne", "gen1_sister", "gen1_guard"],
  "purpose": "what the Monarch was and what he is; Lyra as the reason Taren came",
  "real": "the hall, the seated Monarch, the cutting pattern, the guardian stepping out",
  "placeholder": "the old masked Monarch stands in for concept 02; no helm off/on; the new lines play over the hall's existing shots"},
 {"id": "1.3", "title": "Generation I: the Royal Gatekeeper", "played_by": "src/cine/prologue.gd beat 3", "scenes": [],
  "purpose": "the first lesson in the sword", "real": "the duel, the prompts, the retry", "placeholder": ""},
 {"id": "1.4", "title": "Generation I: the records, the clash, the wound", "played_by": "src/cine/prologue.gd beat 4", "scenes": ["gen1_records", "gen1_restored", "gen1_panel"],
  "purpose": "he cannot be killed by a blade; the records say Lyra is integrated, not dead",
  "real": "the walk to the panel, the playable clash and its cut rule",
  "placeholder": "on the deciding cut the frozen duel carries \"I am not the thing that is keeping me\" and the panel text card; the kneel, the restoration light, the thrust and the marked door are not built"},
 {"id": "1.5", "title": "Generation I: the fall", "played_by": "src/cine/prologue.gd beat 5", "scenes": ["gen1_seal", "gen1_engine", "gen1_kneel", "gen1_last", "gen1_close_m"],
  "purpose": "the inheritance, on screen and in plain terms; a voice that knows his child; his death",
  "meaning": "a man who cannot win chooses what his death will leave, and leaves it for a child he will not see again",
  "real": "the chamber, the slab, the walk to the block, the strike, the kneel, the light passing to the cradle, the emblem",
  "placeholder": "the voice at the grille and his last line play over the existing staging; no wounded walk, slump or grille light going out; three seconds of silence are held"},
 {"id": "1.6", "title": "The years", "played_by": "src/cine/time_jump.gd", "scenes": ["gen1_years", "gen1_years_after"],
  "purpose": "why twenty-two years: the machine gives nothing to anyone under thirty; the family went on",
  "meaning": "every generation leaves a child at a door",
  "real": "the view, the card, the dissolve to the aged fortress",
  "placeholder": "the three wordless family shots are captions (no child, youth or partner models exist)",
  "beats": [
   {"shot": "Cairnmouth, autumn dusk. A child of eight at the forge door, looking up the headland road. Behind, a table with a place laid and nobody in it. A woman's hand on the child's shoulder.", "secs": 3.2},
   {"shot": "The beach below the town, ten years on. The same child at eighteen in the road watch's surcoat, at drill, square-footed: their father's stance. A big young smith watching from the slipway.", "secs": 3.2},
   {"shot": "The forge door at dawn, twelve years on. The heir at thirty in plain plate. Their partner holds a child of five. A hand on the child's head, a moment too long; then the road.", "secs": 3.2}]},
 {"id": "1.7", "title": "Who returns", "played_by": "src/cine/cine_sequence.gd (until WS6's heir_choice.gd)", "scenes": [],
  "purpose": "the player chooses who climbs, so the arrival shows them",
  "real": "the choice itself: Game.choose_heir and Game.choose_blade",
  "placeholder": "plain buttons over a dark frame, not the screen over the aged fortress; the blades are the four existing models under the new names until WS2 adds them",
  "blades": BLADES, "names": {"m": "Corran", "f": "Elin"},
  "beats": [{"choose": "body", "title": "WHO RETURNS"}, {"choose": "name", "title": "THEIR NAME"}, {"choose": "blade", "title": "THE BLADE ORREN MADE YOU"}]},
 {"id": "1.8", "title": "The arrival", "played_by": "src/cine/arrival.gd", "scenes": ["gen2_arrive_m", "gen2_arrive_f"],
  "purpose": "who has come, and why", "real": "the dusk road, the chosen knight, the chapter card THE BROKEN CROWN, the title", "placeholder": "Elin's line is a subtitle (its words changed)"},
 {"id": "1.9", "title": "The buried door, the father, the cradle", "played_by": "src/cine/cine_sequence.gd", "scenes": ["entry"],
  "purpose": "the heir enters the machine of their own will; the player sees the father is dead; a night and a day pass",
  "meaning": "the child of the man in the pod lies down in the machine that took what he knew, knowing what it cost",
  "real": "", "placeholder": "every shot is a caption over a dark frame: no door prop, pod window, block decals or time-lapse yet",
  "beats": [
   {"shot": "Past the fallen arc, the great stones lie across the old approach like felled trees. Between two of them, under fallen stone, the turf cut back: a low door of dark metal with the family mark.", "secs": 3.6, "tint": "#1d2420"},
   {"shot": "A gauntlet pulled off; a bare hand on the plate. A pause long enough to doubt. A lamp wakes above the door, a line of light runs round the hand, and the door draws back into the hill.", "secs": 3.6, "tint": "#1d2420"},
   {"shot": "The chamber, dark but for the cradle's lamps coming up one by one. The father's sword stands in the block as he left it: dust, two notches, dried blood, the core in the pommel dark, the print of a bare right hand on the grip. The heir lays their own hand over it. It is a little smaller.", "secs": 4.8, "tint": "#101416"},
   {"shot": "The first stasis pod. Frost on the window; its lamp dark. The heir wipes the frost: Taren, grey and still, hands folded, the right one bare. Their breath fogs the glass. Nothing behind it breathes. Forehead to the glass, for one breath.", "secs": 5.2, "tint": "#0e1418"},
   {"act": "LAY DOWN YOUR BLADE"},
   {"shot": "The heir's blade goes into the holder's clamps, in front of the father's; its pale, blank core faces the block. The helm comes off. A long look at the cradle; a hand not quite steady on the rail.", "secs": 3.6, "tint": "#101416"},
   {"say": "entry"},
   {"shot": "The cage swings over; the clamps close. Through the oculus: dusk, night, day, night. A band of light passes over the cradle again and again; by day, light runs from the father's pommel into the heir's blade.", "secs": 5.0, "tint": "#0c1220"}]},
 {"id": "1.10", "title": "The awakening", "played_by": "src/cine/awakening.gd",
  "scenes": ["awakening", "awakening_inherit", "awakening_carry", "witness_call", "witness_chamber", "awakening_shield", "first_road"],
  "purpose": "what was inherited and what was not; the voice was with him at the end; a friend found in a box; the way out",
  "meaning": "the father's last words reach the child twenty-two years late",
  "real": "the cage, the get-up, the memory flash, TAKE UP YOUR SWORD, WAKE IT, Rook's discovery, the door, the shield, the passage",
  "placeholder": "the new lines play over the existing staging (no look to a pod, no glowing core in the pommel, no held silences)"},
 {"id": "1.11", "title": "The Fallen Courtyard", "played_by": "src/ui/explore.gd (WS3) with src/core/companion.gd",
  "scenes": ["courtyard_0", "w_courtyard_approach", "courtyard_1", "w_courtyard_chest", "courtyard_2", "courtyard_3", "w_courtyard_gate", "ch1_winch_memory",
             "courtyard_4", "w_courtyard_passage", "courtyard_5", "w_courtyard_candle", "courtyard_6", "w_sentinel_approach", "sentinel_memory", "w_sentinel_victory"],
  "purpose": "the guardians were people; a memory that is not the heir's own; the Sentinel and what he guards",
  "real": "the whole route, the stops, the fights and the lesson, the Sentinel",
  "placeholder": "the winch-house memory is heard at stop 3 without its two seconds of picture; the sky line and RELIEVE HIM wait for their triggers (requests to WS3 and WS1)"},
 {"id": "1.12", "title": "The waystation", "played_by": "src/cine/cine_sequence.gd", "scenes": ["station_arrive", "station_record", "station_stair"],
  "purpose": "proof that the villages are still being taken, and where they go; a name the heir knows; the first crack in Rook",
  "meaning": "the quietest room in the chapter is the worst one",
  "real": "", "placeholder": "captions over a dark frame: the room is not built (WS3), the terminal and the shoe are not props yet",
  "beats": [
   {"shot": "The lock-plate goes dark; the iron leaf swings in. Stairs down under the keep to a long pale hall, light in bars from a clerestory. Benches in rows. Numbered collars on hooks. Couches with straps and a ring of fine needles. A rail-cart line into a tunnel: over its mouth, BLACKWOOD HOLDING. Footprints in the dust, many, fresh.", "secs": 5.0, "tint": "#1c1f22"},
   {"say": "station_arrive"},
   {"act": "READ THE RECORD"},
   {"shot": "Rook settles against a terminal of dark glass; his ring turns; the glass lights.", "secs": 2.4, "tint": "#141a20"},
   {"say": "station_record"},
   {"shot": "On the end of a bench, a child's shoe. The heir picks it up, turns it over, and sets it down again, square, as if someone will come back for it.", "secs": 4.0, "tint": "#1c1f22"},
   {"silence": 2.0},
   {"say": "station_stair"},
   {"shot": "The stair down, narrow, cut in the cliff; candle smoke, and the sound of a hammer below.", "secs": 3.0, "tint": "#20160e"}]},
 {"id": "1.13", "title": "The Lamphouse: Orren", "played_by": "src/cine/cine_sequence.gd, then src/ui/sanctuary.gd (WS6)",
  "scenes": ["orren_meet", "orren_core", "orren_lamp", "orren_road"],
  "purpose": "home; the man who raised them; a promise from the voice, with a reason; the means to go on",
  "meaning": "the first place in the game where somebody is glad to see you",
  "real": "the hub, the forge and the shop after the reunion",
  "placeholder": "the reunion is captions over a dark frame (Orren at 40 does not exist; the hub is not dressed as the Lamphouse)",
  "beats": [
   {"shot": "The Lamphouse: a vaulted chamber in the cliff, the sea through a slot of window, the undying lamp in its niche, the furnace, anvils, a kettle, a cot, a small cup on the bench exactly the size of Rook. Orren at the anvil, his back to the stair. He hears the step, stops hammering, and does not turn round. Then he does. He puts the hammer down.", "secs": 5.4, "tint": "#2a1a10"},
   {"say": "orren_meet"},
   {"shot": "He takes the sword in both hands, turns it to the light, and stops at the pommel.", "secs": 2.6, "tint": "#2a1a10"},
   {"say": "orren_core"},
   {"shot": "The heir turns to the lamp in its niche.", "secs": 1.8, "tint": "#22180e"},
   {"say": "orren_lamp"},
   {"say": "orren_road"}]},
 {"id": "1.13b", "title": "The close, at the sea door", "played_by": "src/cine/cine_sequence.gd (the first set-out from the Lamphouse)",
  "scenes": ["chapter1_close"], "purpose": "the objective, and the voice's caution", "real": "",
  "placeholder": "a caption over a dark frame (the sea door is not built)",
  "beats": [
   {"shot": "At the sea door the heir stops, and looks back up the stair.", "secs": 2.6, "tint": "#16202a"},
   {"say": "chapter1_close"},
   {"objective": "THE BLACKWOOD · FIND THE HOLDING"}]},
 {"id": "1.14", "title": "Defeat", "played_by": "src/main.gd _duel_done (Overlays.death)", "scenes": [],
  "real": "the retry screen; no line is spoken (the death greetings are retired under story_v2)", "placeholder": ""},
]
_unit_ids = [u["id"] for u in UNITS]
for u in UNITS:
    for sid in u["scenes"]:
        assert sid in V2S or sid in S, (u["id"], sid)
    for b in u.get("beats", []):
        if "say" in b:
            assert b["say"] in V2S or b["say"] in S, (u["id"], b["say"])
# the scenes the road plays at its stops, and the new companion cues (src/core/companion.gd)
V2_COMPANION = copy.deepcopy(COMPANION)
V2_COMPANION["stage"]["courtyard"]["3"] = V2_COMPANION["stage"]["courtyard"]["3"] + ["ch1_winch_memory"]
V2_COMPANION["topics"] = [t for t in V2_COMPANION["topics"] if t["id"] != "w_talk_return"] + [{"id": "orren_talk_warden"}, {"id": "orren_talk_luck", "after_scene": "orren_talk_warden"}]
V2_COMPANION["cues"] = {"sky": {"courtyard": "w_courtyard_sky"}, "memory": {"courtyard": "ch1_winch_memory"}, "relief": {"courtyard": "sentinel_relief"}}
V2_NAMES = dict(NAMES, taren="", monarch="The Monarch", witness="Rook", archivist="Archive", text="")
V2_NAME_RULES = {"lyra": {"flag": "lyra_revealed", "before": "Voice"},          # until the Cathedral of Ash (owner decision 25)
                 "witness": {"flag": "rook_named", "before": "Device"}}         # until he says his name (witness_name_02)

# ---------------------------------------------------------------- totals, and the files
def _by_voice():
    out = {}
    for lid in V2_ORDER:
        ln = V2L[lid]
        for v in ln["record"]:
            e = out.setdefault(v, {"takes": 0, "chars": 0, "optional": 0, "lines": []})
            e["takes"] += 1
            e["chars"] += ln["chars"]
            e["optional"] += ln["chars"] if ln["optional"] else 0
            e["lines"].append(lid)
    return out
V2_REC = _by_voice()
_count = {k: sum(1 for l in _spoken if V2L[l]["status"] == k) for k in ("NEW", "CHANGED", "KEEP")}
V2_TOTALS = {"spoken_ids": len(_spoken), "text_ids": sum(1 for l in V2L.values() if l["speaker"] == "text"), "status": _count,
             "takes": sum(e["takes"] for e in V2_REC.values()), "chars": sum(e["chars"] for e in V2_REC.values()),
             "optional_chars": sum(e["optional"] for e in V2_REC.values()),
             "playing_a_take_now": sum(1 for l in _spoken if V2L[l]["recorded"]),
             "by_voice": {v: {k: e[k] for k in ("takes", "chars", "optional")} for v, e in V2_REC.items()}}
OUT2 = {"about": "Chapter I, script v3 (docs/CHAPTER1_SCRIPT.md), behind the story_v2 switch. Laid over data/dialogue.json by "
                 "src/core/story.gd for a profile with the flag story_v2. Written by tools/gen_dialogue.py; do not edit by hand.",
        "lines": V2L, "scenes": V2S, "order": V2_ORDER, "retired": V2_RETIRED, "names": V2_NAMES, "name_rules": V2_NAME_RULES,
        "companion": V2_COMPANION, "voices": V2_VOICES, "units": UNITS, "totals": V2_TOTALS}
for path in ["data/dialogue_v2.json", "docs/DIALOGUE_DATABASE_V2.json"]:
    json.dump(OUT2, open(path, "w"), indent=1)
print("story_v2: %d spoken lines (%d NEW, %d CHANGED, %d KEEP) + %d on screen; %d play a take now; to record: %d takes, %d characters (%d optional)" % (
    len(_spoken), _count["NEW"], _count["CHANGED"], _count["KEEP"], V2_TOTALS["text_ids"], V2_TOTALS["playing_a_take_now"],
    V2_TOTALS["takes"], V2_TOTALS["chars"], V2_TOTALS["optional_chars"]))
for v, e in V2_REC.items():
    print("  %-9s %3d takes %5d chars (%d optional)" % (v, e["takes"], e["chars"], e["optional"]))

# ---------------------------------------------------------------- the recording sheet (docs/CHAPTER1_RECORDING_SHEET.md)
_scene_of = {}
for sid, sc in list(S.items()) + list(V2S.items()):
    for lid in sc["lines"]:
        if lid in V2L:
            _scene_of[lid] = sid
_unit_of = {}
for u in UNITS:
    for sid in u["scenes"] + [b["say"] for b in u.get("beats", []) if "say" in b]:
        _unit_of.setdefault(sid, u)
_VORDER = ["narrator", "monarch", "taren_d", "lyra_g1", "lyra", "corran_e", "elin_fd", "rook", "archive", "orren"]
def _md(t):
    return t.replace("|", "\\|").replace("\n", " / ")
W = []
W.append("# Hollow Reign: Chapter I recording sheet (story_v2)\n")
W.append("Written by `tools/gen_dialogue.py` from the same data the game plays (`data/dialogue_v2.json`); do not edit by hand. "
         "Script: `docs/CHAPTER1_SCRIPT.md` v3 (its \"Lines to record\" table is checked line by line when this is written). "
         "Voices: `docs/VOICE_SELECTION.md`.\n")
W.append("**Status: ready for the owner's approval. Nothing on this sheet has been recorded.** Recording spends the owner's "
         "plan characters and needs the owner's approval first; the owner has also still to listen to the three voice picks "
         "(Taren male D, Corran male E, Elin female D). Nobody has heard any voice on this sheet say these words.\n")
W.append("## Totals\n")
W.append("| Voice | Who | Takes | Characters | of which optional | Voice (id) | Chain |")
W.append("|---|---|---|---|---|---|---|")
for v in _VORDER:
    e = V2_REC.get(v)
    if not e:
        continue
    vv = V2_VOICES[v]
    W.append("| %s | %s | %d | %s | %s | %s (`%s`) | %s |" % (v, vv["who"], e["takes"], format(e["chars"], ","), format(e["optional"], ","), vv["voice"], vv["id"], vv["chain"]))
W.append("| **All** | | **%d** | **%s** | **%s** | | |\n" % (V2_TOTALS["takes"], format(V2_TOTALS["chars"], ","), format(V2_TOTALS["optional_chars"], ",")))
W.append("Characters are the spoken words, counted once per take (what the voice service bills); the direction tag is not "
         "counted. Lines in the chapter: %d spoken ids (%d NEW, %d CHANGED, %d KEEP; the arrival line is two ids, Corran's "
         "and Elin's) and %d on screen (the letter and the records panel), which are never recorded. %d spoken ids play an "
         "existing take today: KEEP lines whose Phone Test 03 take was recorded from exactly these words.\n" % (
         len(_spoken), _count["NEW"], _count["CHANGED"], _count["KEEP"], V2_TOTALS["text_ids"], V2_TOTALS["playing_a_take_now"]))
W.append("## How to record (when approved)\n")
W.append("- One voice at a time, never two speech jobs at once; each take uses its line's direction as the delivery tag.")
W.append("- Files: `assets/audio/vo/ch1/<id>.ogg`; heir lines `assets/audio/vo/ch1/<id>_corran.ogg` and `<id>_elin.ogg`. "
         "Never overwrite a Phone Test 03 file in `assets/audio/vo/`: Phone Test 03 still plays them.")
W.append("- Note each take in `assets/audio/vo/takes.json` as `ch1/<file>` with the first 12 hex digits of the SHA-1 of its "
         "exact words, then run `python3 tools/gen_dialogue.py`. The game plays a take only when that hash matches the line's "
         "words; until then the line is a subtitle over silence (or its Phone Test 03 take where the words are unchanged).")
W.append("- Taren is always male voice D; his four kept takes stay, his female takes are retired. Corran is male E, so every "
         "heir line is recorded again in E, kept words included: no D take of the heir survives into Phone Test 04.")
W.append("- Lyra's three Generation I lines take the heavier, broken machine edge (`lyra_g1`, a new chain preset); all her "
         "other lines the approved stronger edge. She is subtitled \"Voice\" until the Cathedral of Ash.")
W.append("- Orren: the brogue tag goes before the words (not counted); check each take by transcript for a doubled reading. "
         "orren_intro_01 may first be trimmed from its existing take (the new words are the old take without its first sentence).")
W.append("- Archive: the same voice and settings as sentinel_memory_01/_02.\n")
for v in _VORDER:
    e = V2_REC.get(v)
    if not e:
        continue
    vv = V2_VOICES[v]
    W.append("## %s: %s\n" % (vv["who"], vv["voice"]))
    W.append("%d takes, %s characters (%s optional). Voice `%s`; chain: %s.%s\n" % (e["takes"], format(e["chars"], ","), format(e["optional"], ","),
             vv["id"], vv["chain"], (" " + vv["note"][0].upper() + vv["note"][1:] + ".") if vv.get("note") else ""))
    W.append("| # | Id | File | Words | Chars | Status | Direction | Where |")
    W.append("|---|---|---|---|---|---|---|---|")
    for i, lid in enumerate(e["lines"]):
        ln = V2L[lid]
        sid = _scene_of.get(lid, "")
        u = _unit_of.get(sid)
        where = ("%s %s" % (u["id"], u["title"])) if u else sid
        f = "ch1/%s%s.ogg" % (lid, V2_SUFFIX.get(v, ""))
        W.append("| %d | %s%s | `%s` | %s | %d | %s | %s | %s (`%s`) |" % (i + 1, lid, " (optional)" if ln["optional"] else "", f, _md(ln["text"]), ln["chars"],
                 ln["status"], _md(ln["dir"]), where, sid))
    W.append("")
W.append("## Not recorded\n")
for lid, ln in V2L.items():
    if ln["speaker"] == "text":
        W.append("- `%s` (on screen, %d characters): \"%s\". %s." % (lid, ln["chars"], _md(ln["text"]), ln["dir"][0].upper() + ln["dir"][1:]))
W.append("- Every KEEP line of the narrator, the Monarch, Lyra, Rook, Archive and Orren, and Taren's four kept lines: their "
         "Phone Test 03 takes say these words and play as they are.")
open("docs/CHAPTER1_RECORDING_SHEET.md", "w").write("\n".join(W) + "\n")
