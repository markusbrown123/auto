#!/usr/bin/env python3
"""Chooses pack files for each game sound from docs/sfx_catalog.tsv (made on the owner's Mac by tools/sfx_catalog.sh)
and writes docs/sfx_picks.tsv, which tools/sfx_cut.sh reads on the Mac. Choice is by name and length only: nobody has
listened yet. Takes are spread across each numbered series for variety."""
import csv, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
CAT = os.path.join(HERE, "..", "docs", "sfx_catalog.tsv")
OUT = os.path.join(HERE, "..", "docs", "sfx_picks.tsv")
SF = "Swordfighter_01/Swordfighter - Video Games/wav/"
MA = "Medieval Armor Impacts and Movement 1.2/"
GM = "Gamemaster Audio - Pro Sound Collection v1.3 - 16bit 44.1k/Gamemaster Audio - Pro Sound Collection v1.3 - 16bit 44k/"
DS = "Dreamscapes Vol.1/Sounds/"
# slot: kind ("one" one-shot, "amb" ambience loop), how many, then (source prefix, name pattern, how many from it)
PLAN = [
	("clash", "one", [(SF, r"Sword blade hits - Clang", 3), (SF, r"Sword blade hits - Sharp", 3)]),
	("block", "one", [(SF, r"Sword blade hits - Clunk", 4)]),
	("parry", "one", [(MA, r"Weapon_Impact_Parry", 3)]),
	("parry_perfect", "one", [(SF, r"Sword schings - Shiny", 1)]),
	("guard_break", "one", [(MA, r"Shield_Impact_Hard", 4)]),
	("hit_armor", "one", [(SF, r"Sword surface impacts - Metal armour A", 2), (MA, r"Plate_Impact_Hard", 2)]),
	("hit_flesh", "one", [(MA, r"LeatherArmor_Impact_Hard", 3), (MA, r"Person_Impact_Kill", 1)]),
	("whoosh_light", "one", [(SF, r"Swoosh - Tube", 3)]),
	("whoosh_med", "one", [(GM + "Whooshes/", r"whoosh_swish_med_fast", 3)]),
	("whoosh_heavy", "one", [(GM + "Whooshes/", r"whoosh_low_deep_", 3)]),
	("rattle", "one", [(MA, r"Plate_Impact_Glancing", 3)]),
	("jingle", "one", [(MA, r"Chainmail_Rustle", 4)]),
	("armor", "one", [(MA, r"Plate_Rustle", 3)]),
	("shield_hit", "one", [(SF, r"Sword surface impacts - Wood shield A", 2), (MA, r"Shield_Impact_Weak", 2)]),
	("draw", "one", [(SF, r"Sword draw - Scabbard", 2)]),
	("sheath", "one", [(SF, r"Sword sheath - Scabbard", 2)]),
	("body_fall", "one", [(MA, r"Person_Impact_Kill", 2)]),
	("rustle", "one", [(MA, r"LeatherArmor_Rustle", 3)]),
	("step_stone", "one", [(GM + "Footsteps/", r"footstep_concrete_walk", 6)]),
	("step_grass", "one", [(GM + "Footsteps/", r"footstep_grass_walk", 6)]),
	("step_metal", "one", [(GM + "Footsteps/", r"footstep_metal_low_walk", 6)]),
	("ui_tap", "one", [(GM + "User_Interface_Menu/", r"ui_menu_button_click", 1)]),
	("ui_confirm", "one", [(GM + "User_Interface_Menu/", r"ui_menu_button_confirm", 1)]),
	("ui_back", "one", [(GM + "User_Interface_Menu/", r"ui_menu_button_cancel", 1)]),
	("loot", "one", [(GM + "Collectibles_Items_Powerup/", r"coin_bag_ring_gemstone_item", 1)]),
	("amb_courtyard_wind", "amb", [(GM + "Animals_Nature_Ambiences/", r"wind_general_soft_low_loop", 1),
		(GM + "Animals_Nature_Ambiences/", r"wind_cold_howling_haunted_loop_0", 1)]),
	("amb_fire", "amb", [(GM + "Explosion_Fire_Gas/", r"fire_burning_flames_crackle_loop", 1)]),
	("amb_chamber", "amb", [(GM + "Animals_Nature_Ambiences/", r"cave_ambience_loop", 1), (DS, r"Machine Room", 1),
		(DS, r"Resonant Space", 1)]),
]
rows = [r for r in csv.DictReader(open(CAT), delimiter="\t") if r["format"] != "document"]
picks = []
for slot, kind, srcs in PLAN:
	n = 0
	for prefix, pat, k in srcs:
		cands = sorted(r["path"] for r in rows if r["path"].startswith(prefix) and re.search(pat, os.path.basename(r["path"])))
		cands = [c for c in cands if c not in [p[2] for p in picks]]
		if len(cands) < k:
			sys.exit("%s: only %d files match %r under %s" % (slot, len(cands), pat, prefix))
		step = len(cands) / k
		for i in range(k):
			n += 1
			picks.append((slot, kind, cands[int(i * step + step / 2)], n))
with open(OUT, "w") as f:
	f.write("slot\tkind\ttake\tsource\n")
	for slot, kind, src, n in picks:
		f.write("%s\t%s\t%d\t%s\n" % (slot, kind, n, src))
print("%d takes for %d sounds -> %s" % (len(picks), len(PLAN), OUT))
