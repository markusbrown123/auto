#!/usr/bin/env python3
"""Authoring script for data/regions.json. Each road is seven stops:
a first blood, a fork, a second foe type, a shortcut mechanism, an elite or
an optional hunt, a breath, and the guardian.
The three generations that are told as differences from these roads are written by tools/gen_generations.py, which
reads data/regions.json: run it after this script whenever a road changes."""
import json
def fight(label, hint, foe): return dict(type="fight", label=label, hint=hint, foe=foe)
def boss(label, hint, foe, optional=False): return dict(type="boss", label=label, hint=hint, foe=foe, optional=optional)
def chest(label, hint, items, gold=0, shards=0, **k): return dict(type="treasure", label=label, hint=hint, items=items, gold=gold, shards=shards, **k)
def shrine(label, hint): return dict(type="shrine", label=label, hint=hint)
def lever(label, hint, flag): return dict(type="lever", label=label, hint=hint, flag=flag)
def st(prompt, *opts, pouches=1): return dict(prompt=prompt, options=list(opts), pouches=pouches)
R = [
 dict(id="courtyard", name="The Fallen Courtyard", theme="courtyard", amb="wind", requires=None,
  blurb="The gate of a fortress nobody has garrisoned in centuries. Morning still comes here. Nothing else does.",
  shortcut=dict(flag="courtyard_gate", stage=4, label="The Winch Gate"),
  stages=[
   st("The outer wall has fallen in on itself. Something in garrison plate still walks its rounds.",
      fight("The Breach", "Steel scrapes on stone ahead.", "hollow_soldier")),
   st("Beyond the rubble the path divides.",
      chest("The Guardhouse", "A door hangs from one hinge.", ["a_garrison_gauntlets"], gold=60, shards=1),
      fight("The Rampart Stair", "A longer way, and watched.", "hollow_soldier")),
   st("A banner still flies on the barbican. Someone is standing under it, at attention.",
      fight("The Barbican", "Light on his feet. He salutes first.", "banneret")),
   st("A winch-house stands beside the inner gate. Its chain is rusted but whole.",
      lever("Turn the Winch", "The gate would stay open behind you.", "courtyard_gate"),
      chest("The Well", "Something glints below the waterline.", ["r_iron"], gold=40, shards=1, needs="courtyard_gate")),
   st("The gate passage. It is narrow, and it is occupied.",
      fight("The Gate Passage", "He fills it wall to wall.", "rampart_brute"),
      chest("The Murder Hole", "A ladder up, behind a loose stone.", ["a_garrison_helm"], gold=80, shards=1)),
   st("A chapel alcove survives against the keep wall. A single candle burns.",
      shrine("Kneel", "Rest a moment. Wounds close.")),
   st("The inner ward. He is standing exactly where he was posted.",
      boss("The Inner Ward", "Embers drift from the gatehouse.", "ashen_sentinel")),
  ]),
 dict(id="blackwood", name="The Blackwood", theme="blackwood", amb="wind", requires="courtyard",
  blurb="The royal hunting forest. The trees grew in over the road, and over the hunters.",
  shortcut=dict(flag="blackwood_bridge", stage=4, label="The Rope Bridge"),
  stages=[
   st("The road gives out under roots. Lanterns hang in the branches, still lit.",
      fight("The Lantern Road", "Someone is keeping them lit.", "blackwood_stalker")),
   st("A deer trail leaves the road. The road goes on.",
      fight("The Road", "Hoofprints, then bootprints.", "blackwood_stalker"),
      boss("The Deer Trail", "White antlers move between the trunks.", "pale_huntsman", optional=True)),
   st("Briars have been woven across the way. Not by the wind.",
      fight("The Briar Gate", "Two blades part the thorns from inside.", "thornblade"),
      chest("The Hollow Oak", "Wide enough to hide a man. Or his things.", ["a_black_gauntlets"], gold=110, shards=2)),
   st("A ravine. A bridge of rope lies coiled on your side of it.",
      lever("Cast the Bridge", "It will hold. It will also remain.", "blackwood_bridge"),
      chest("The Charcoal Burner's Hut", "The door is barred from outside.", ["w_woodcutter"], gold=90, shards=2)),
   st("The trees here have been cut and stacked, very neatly, for a very long time.",
      fight("The Woodpile", "The woodcutter is still at work.", "woodward")),
   st("A gibbet tree, and beneath it a spring.",
      shrine("Drink", "The water is cold and clean."),
      chest("Under the Gibbet", "The hanged have dropped their purses.", ["a_black_legs"], gold=140, shards=2, needs="blackwood_bridge")),
   st("A clearing of stumps. Every one has been used as a block.",
      boss("The Clearing", "A cleaver drags somewhere in the dark.", "hollow_executioner")),
  ]),
 dict(id="cathedral", name="The Cathedral of Ash", theme="cathedral", amb="fire", requires="blackwood",
  blurb="A cathedral raised over a research works. Someone burned it to keep what was underneath. It is still burning.",
  shortcut=dict(flag="cathedral_door", stage=4, label="The Sacristy Door"),
  stages=[
   st("Pilgrims' steps, worn into bowls. Ash falls like first snow.",
      fight("The Pilgrim Stair", "Robed figures turn toward you.", "ash_acolyte")),
   st("A censer the size of a bell swings across the porch, and a knight swings it.",
      fight("The Porch", "Slow. Do not mistake that for safe.", "censer_knight"),
      chest("The Almoner's Box", "Chained to the wall. The chain is ash.", ["x_candle"], gold=150, shards=2)),
   st("At the great doors, a woman in red is waiting. She has been waiting a long time.",
      boss("The Cathedral Steps", "Two blades. No hesitation.", "crimson_widow")),
   st("Inside, the nave is open to the sky. A side door leads to the sacristy.",
      lever("Unbar the Sacristy", "A way in that avoids the steps.", "cathedral_door"),
      chest("The Reliquary", "Saints' bones, and what was buried with them.", ["a_vigil_gauntlets"], gold=160, shards=3)),
   st("The choir is still singing. There is nothing left of them to sing with.",
      fight("The Choir Loft", "It reaches for you with the hymn.", "choir_wraith")),
   st("Votive candles, hundreds, none burned down.",
      shrine("Light One", "Warmth without smoke.")),
   st("The bell tower has fallen through the crossing. Something has made its den in the bronze.",
      boss("The Crossing", "The bell tolls by itself.", "cathedral_beast")),
  ]),
 dict(id="crypt", name="The Sunken Crypt", theme="crypt", amb="crypt", requires="cathedral",
  blurb="Not a burial place. The minds the Crown stored were kept here, and then the river was let in.",
  shortcut=dict(flag="crypt_sluice", stage=4, label="The Sluice Gate"),
  stages=[
   st("Stairs descend into black water. Lamps burn beneath its surface.",
      fight("The Drowned Stair", "A squire, still carrying his lord's shield.", "drowned_squire")),
   st("The ossuary. Skulls are stacked to the vault.",
      chest("The Ossuary", "One niche is sealed with newer mortar.", ["a_vigil_legs"], gold=200, shards=3),
      fight("The Processional", "Heavy footfalls in the water.", "crypt_warden")),
   st("Something pale is pressed against a tomb lid, drinking what seeps out.",
      fight("The Weeping Tomb", "It turns. It is not finished.", "tomb_leech")),
   st("A sluice wheel. Turning it would drain the lower halls.",
      lever("Open the Sluice", "The water would not come back.", "crypt_sluice"),
      shrine("The Dry Niche", "A saint's alcove above the waterline.")),
   st("With the water gone, a lower door stands revealed.",
      chest("The Royal Vault", "Sealed since before the flood.", ["a_vigil_helm"], gold=300, shards=4, needs="crypt_sluice"),
      fight("The Gallery of Kings", "Their effigies have been defaced.", "crypt_warden")),
   st("A reliquary lamp, lit, in a room with no door but the one you came by.",
      shrine("Sit by the Lamp", "It asks nothing.")),
   st("The oldest tomb. Its keeper has not left his post.",
      boss("The First Tomb", "A lantern, held very still.", "gravewarden")),
  ]),
 dict(id="roost", name="The Wyrm's Roost", theme="roost", amb="wind", requires="crypt", optional=True,
  blurb="A volcanic fortress. Under it they kept a thing built to break sieges, and never told it the wars were over.",
  shortcut=dict(flag="roost_chain", stage=4, label="The Feeding Chain"),
  stages=[
   st("The cliff road. The stone is glazed, as if it ran once.",
      fight("The Glass Road", "A knight in scale. Not his own.", "scalebound")),
   st("The falconry, roofless. The perches are man-height.",
      fight("The Mews", "He whistles. Nothing comes. He draws instead.", "ash_falconer"),
      chest("The Tack Room", "Harness for something with a long neck.", ["a_wyrm_gauntlets"], gold=340, shards=4)),
   st("Bones, heaped. Among them something small is learning to hunt.",
      fight("The Boneyard", "Small for a dragon. Not small.", "cinder_whelp")),
   st("A chain as thick as a tree runs down the cliff to the valley, with a cage on it.",
      lever("Free the Counterweight", "The cage would ride up and down at your word.", "roost_chain"),
      chest("The Keeper's Cell", "He locked himself in. It did not help.", ["a_wyrm_legs"], gold=300, shards=4)),
   st("The egg chamber. The shells are old. One is not.",
      chest("The Clutch", "Warm ash, and something under it.", ["r_brood"], gold=420, shards=5, needs="roost_chain"),
      fight("The Brood Guard", "Two knights swore to guard the clutch. One is left.", "scalebound")),
   st("A spring runs hot from the rock. Someone cut a basin for it.",
      shrine("Bathe Your Hands", "Heat without harm.")),
   st("The summit. The sky is very large here, and part of it is looking at you.",
      boss("The Summit", "A shadow crosses the sun, and comes back.", "cinder_wyrm")),
  ]),
 dict(id="citadel", name="The Frozen Citadel", theme="citadel", amb="wind", requires="crypt",
  blurb="The mountain fortress. Its king had the gates frozen shut, and himself with them.",
  shortcut=dict(flag="citadel_lift", stage=4, label="The Ice Lift"),
  stages=[
   st("The pass. Soldiers stand in ranks along it, upright, rimed white.",
      fight("The Frozen Rank", "One of them is breathing.", "frost_thrall")),
   st("The curtain wall, sheathed in ice.",
      fight("The Wall Walk", "A duellist practises alone, as he has for an age.", "rime_duelist"),
      chest("The Armoury", "The racks are frozen solid.", ["a_frost_gauntlets"], gold=320, shards=4)),
   st("Below the keep, a pit. A chain runs down into it, and the chain is moving.",
      fight("The Kennel Stair", "A thrall bars the way down.", "frost_thrall"),
      boss("The Pit", "Whatever is on the chain has heard you.", "rimewyrm", optional=True)),
   st("A counterweight lift, iced into its shaft.",
      lever("Break the Ice", "It would run from the pass to the keep.", "citadel_lift"),
      shrine("The Brazier", "Someone kept one fire alive.")),
   st("The great stair. Halfway up it, a shape that was part of the wall steps out.",
      fight("The Great Stair", "The air itself resists you.", "glacier_brute")),
   st("The queen's solar. Frost flowers cover every pane.",
      chest("The Solar", "A jewel case, frozen shut.", ["r_frost", "a_frost_helm"], gold=400, shards=5, needs="citadel_lift"),
      shrine("The Window Seat", "The view is all white. It is restful.")),
   st("The hall of the winter throne.",
      boss("The Winter Throne", "He has not moved in an age. He moves now.", "frostbound_king")),
  ]),
 dict(id="deep", name="The Hollow Deep", theme="deep", amb="crypt", requires="citadel", optional=True,
  blurb="Under the throne is where the Crown sent what it had no use for. All of it is still down there, together.",
  shortcut=dict(flag="deep_stair", stage=4, label="The Unlit Stair"),
  stages=[
   st("The stair goes down past where stairs should stop. People stand along it, facing the wall.",
      fight("The Long Stair", "One turns. There is no one in it.", "husk")),
   st("A gallery of names, carved floor to roof. Most have been licked smooth.",
      fight("The Gallery of Names", "It is eating one now. It looks up.", "soul_eater"),
      chest("The Unread Wall", "A few names survive. Something was hidden behind them.", ["a_hollow_gauntlets"], gold=520, shards=6)),
   st("The dark here has a grain to it, like wood. Like something growing.",
      fight("The Grain", "It comes apart from the dark as it moves.", "soul_eater")),
   st("A second stair, unlit, climbing. It smells of candle smoke — the sanctuary's.",
      lever("Mark the Way", "You could find this from above.", "deep_stair"),
      shrine("The Last Candle", "Someone carried it this far.")),
   st("A hall where oaths were sworn. The banners hang empty; the words are gone out of them.",
      fight("The Oath Hall", "It has eaten promises. It is very strong.", "oath_eater"),
      chest("The Reliquary of Vows", "One vow, kept, in a lead box.", ["a_hollow_legs", "a_hollow_helm"], gold=600, shards=7, needs="deep_stair")),
   st("Stillness. A place it has already emptied, and so does not visit.",
      shrine("Rest in the Emptied Place", "Nothing here wants anything.")),
   st("The bottom. It is not dark. It is occupied.",
      boss("The Bottom", "It says a name. It might be yours.", "devourer")),
  ]),
 dict(id="throne", name="The Hollow Throne", theme="throne", amb="wind", requires="citadel",
  blurb="The last hall, and the machine at the end of it. Somebody stayed to keep it running.",
  shortcut=dict(flag="throne_door", stage=4, label="The King's Door"),
  stages=[
   st("The royal mile. Statues of every monarch, each with the face struck off.",
      fight("The Royal Mile", "The honour guard still stands.", "throne_guard")),
   st("The antechamber, hung with banners gone to thread.",
      fight("The Antechamber", "The king's own blade. He bows.", "kingsblade"),
      chest("The Treasury", "Open. Unguarded. Nearly empty.", ["a_regal_gauntlets", "a_regal_legs"], gold=600, shards=6)),
   st("A figure sits on the steps with a crown in its lap, turning it over and over.",
      fight("The Steps", "It was a king. It has forgotten which.", "crownless")),
   st("A small door behind the arras, for the king's private use.",
      lever("Unlock the King's Door", "Kings do not use the front.", "throne_door"),
      shrine("The Chapel Royal", "The last quiet place.")),
   st("The last guard. He has not been relieved. He does not expect to be.",
      fight("The Last Post", "He raises his sword like a man lifting a door.", "throne_guard"),
      chest("Behind the Throne", "Where a king hides what matters.", ["x_heart"], gold=800, shards=8, needs="throne_door")),
   st("The throne room doors. They are open. They have always been open.",
      shrine("Steady Yourself", "Breathe."),
      boss("The Roof of the Hall", "Something vast is folded up among the rafters. It has been listening.", "azhurion", optional=True)),
   st("The Hollow Throne.",
      boss("The Hollow Throne", "The crown turns toward you.", "forgotten_monarch")),
  ]),
]
# Some stops draw their foe from a pool, so a road is not the same twice.
POOLS = {
 "The Rampart Stair": ["hollow_soldier", "pike_sergeant"], "The Gate Passage": ["rampart_brute", "gate_colossus"],
 "The Road": ["blackwood_stalker", "veil_dancer"], "The Briar Gate": ["thornblade", "veil_dancer"], "The Woodpile": ["woodward", "maulbeast"],
 "The Pilgrim Stair": ["ash_acolyte", "censer_adept"], "The Porch": ["censer_knight", "bell_ringer"],
 "The Drowned Stair": ["drowned_squire", "tomb_mummer"], "The Processional": ["crypt_warden", "crypt_crawler"],
 "The Gallery of Kings": ["crypt_warden", "crypt_crawler", "tomb_mummer"],
 "The Mews": ["ash_falconer", "scalebound"], "The Brood Guard": ["scalebound", "brood_keeper"],
 "The Wall Walk": ["rime_duelist", "rime_glaive"], "The Kennel Stair": ["frost_thrall", "frost_drake"], "The Great Stair": ["glacier_brute", "hoarbeast"],
 "The Grain": ["soul_eater", "name_thief"], "The Oath Hall": ["oath_eater", "the_unburied"],
 "The Antechamber": ["kingsblade", "herald"], "The Last Post": ["throne_guard", "throne_colossus"],
}
used = set()
for r in R:
    assert len(r["stages"]) == 7, r["id"]
    for s in r["stages"]:
        for o in s["options"]:
            if o["label"] in POOLS:
                assert o["foe"] in POOLS[o["label"]], o["label"]
                o["foes"] = POOLS[o["label"]]; used.add(o["label"])
assert used == set(POOLS), set(POOLS) - used
# Checkpoints (docs/FLOW.md, "Death and checkpoints"): a stage flagged `checkpoint: true` is where a knight who has fallen
# starts the road again. The road's start; the stop before every guardian's approach; the stop after a guardian that is
# not the last; and a stop in any long run between them, so that about every second or third stop is one. Never a stop
# that has a (non-optional) guardian in it.
def _checkpoints(stages):
    n = len(stages)
    boss = [any(o["type"] == "boss" and not o.get("optional") for o in s["options"]) for s in stages]
    forced = {0}
    for i in range(n):
        if boss[i]:
            if i > 0: forced.add(i - 1)
            if i + 1 < n: forced.add(i + 1)
    cps = sorted(i for i in forced if not boss[i])
    out, last = [], 0
    for i in range(n):
        if i in cps:
            out.append(i); last = i
        elif not boss[i] and i - last >= 3 and min([c for c in cps if c > i] or [n]) - i >= 2:
            out.append(i); last = i
    return out
for r in R:
    cps = _checkpoints(r["stages"])
    assert 0 in cps and all(not any(o["type"] == "boss" and not o.get("optional") for o in r["stages"][i]["options"]) for i in cps), r["id"]
    for i, s in enumerate(r["stages"]):
        if i in cps: s["checkpoint"] = True
    print(r["id"], "checkpoints at stops", cps)
# The continuous Courtyard (src/world/court_route.gd, docs/TRAVERSAL_PLAN.md): where each stop stands in the one place,
# [x, height, z, yaw in degrees]. Its frame: the knight stands at the anchor facing -z turned by yaw; the ways onward
# are marked 4.6 m ahead, the camera 4.2 m behind. The geometry round each anchor is built to that frame (a flat
# place about 10 m wide and 12 m deep), so these must move with court_route.gd's FLOORS and LEGS.
COURT_ANCHORS = [[0.0, 3.0, -68.0, 0.0], [0.0, 3.2, -92.0, 0.0], [0.0, 4.5, -116.5, 0.0], [0.0, 5.5, -141.0, 0.0],
                 [0.0, 5.5, -152.0, 0.0], [0.0, 6.2, -184.0, 22.0], [0.0, 8.0, -206.0, 0.0]]
assert R[0]["id"] == "courtyard"
for i, s in enumerate(R[0]["stages"]):
    s["anchor"] = COURT_ANCHORS[i]
json.dump({"regions": R}, open("data/regions.json", "w"), indent=1)
print(len(R), "regions")
