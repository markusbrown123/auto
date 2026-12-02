extends Node
## Headless check of the armoury (equipment screen):
##   godot --headless --path . res://tests/armory.tscn
## Browsing and previewing every item of every slot must leave the save file byte-identical and the profile
## untouched; Equip must change exactly one slot; locked items cannot be equipped; the scripted drag goes
## down the same path as a finger and comes to rest on an item.
var failed := 0

func ok(cond: bool, what: String) -> void:
	print(("  ok    " if cond else "  FAIL  ") + what)
	if not cond:
		failed += 1

func settle(a: ArmoryScreen) -> void:
	for i in 4000:
		await get_tree().process_frame
		if not a.carousel.moving and a._preview_due < 0.0 and not a._preview_waiting and a._detail_due < 0.0:
			return
	ok(false, "the row came to rest")

## The profile without the two fields the clock changes by itself.
func _press(down: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.pressed = down
	return e

func snap() -> String:
	var p: Dictionary = Game.profile.duplicate(true)
	p.erase("playtime")
	p.erase("last_played")
	return var_to_str(p)

## Progression v2 (rpg2): the eight categories, the folded parts, the relic sockets, the cores and the move offer.
func rpg2_armory(s: Sanctuary) -> void:
	print("-- progression v2")
	Game.set_rpg2(true)
	Game.choose_blade("w_starfall")          # Long Watch, with the Engine's keyed core in its pommel
	Game.grant_item("a_garrison_shoulders")
	Game.equip("a_garrison_shoulders")
	s.show_tab("Armory")
	await get_tree().process_frame
	var a: ArmoryScreen = s.armory
	await settle(a)
	var cats: Array = Game.categories().map(func(c): return str(c.id))
	ok(cats.size() == 8 and a._rail.keys() == cats, "the row is the owner's eight categories (%s)" % ", ".join(a._rail.keys()))
	ok(a.cat == "sword" and a._parts.visible and a._parts.get_child_count() == 2, "swords open with their two parts: the blade and the paired blade")
	# chest armour: the cuirasses then the pauldrons, in one column
	a._enter_cat("chest")
	await settle(a)
	var want: Array = Game.items_for_category("chest", true).map(func(r): return str(r.id))
	ok(a.entries.map(func(e): return str(e.id)) == want and a.entries.any(func(e): return e.slot == "shoulders") and a.entries.any(func(e): return e.slot == "chest"),
		"chest armour lists Game.items_for_category: the cuirasses and the pauldrons folded in (%d)" % want.size())
	ok(a._parts.visible and a._parts.get_child_count() == 2, "the cuirass and the pauldrons are its two parts, each with what is worn")
	a._part_pressed("shoulders")
	await settle(a)
	ok(a.slot == "shoulders" and a._centre_id() == "a_garrison_shoulders", "the pauldrons tab goes to the pauldrons worn, and the camera's part follows (%s)" % a._centre_id())
	ok(a._rpg.visible and Array(a._rpg.find_children("*", "Label", true, false)).any(func(l): return (l as Label).text.contains("part of the chest armour")), "the card says the pauldrons are part of the chest armour")
	a._part_pressed("chest")
	await settle(a)
	ok(a.slot == "chest", "and back to the cuirass")
	a._enter_cat("legs")
	await settle(a)
	ok(a.entries.any(func(e): return e.slot == "boots") and a._parts.get_child_count() == 2, "leg armour folds the boots in")
	# relics: the two sockets
	Game.profile.equipped.ring = null
	Game.profile.equipped.relic = null
	a._enter_cat("relic")
	await settle(a)
	ok(a.entries.any(func(e): return e.slot == "ring") and a.entries.any(func(e): return e.slot == "relic"), "relics list rings too (rings are relics now)")
	ok(not Game.relic_socket_open("ring"), "the second socket starts closed")
	var held_relics: Array = a.entries.filter(func(e): return not e.locked)
	ok(held_relics.size() >= 2, "two relics are held (%d)" % held_relics.size())
	a.carousel.go_to(a.entries.find(held_relics[0]))
	await settle(a)
	ok(a._equip.text == "SET IN SOCKET I", "Equip sets a relic in the socket chosen (%s)" % a._equip.text)
	a._do_equip()
	await settle(a)
	ok(Game.profile.equipped.relic == held_relics[0].id, "and it is set there")
	Game.profile.gold = 2000
	Game.add_material("m_iron", 6)
	ok(Game.open_relic_socket() and Game.relic_socket_open("ring"), "Orren opens the second socket")
	a._part_pressed("ring")
	a.carousel.go_to(a.entries.find(held_relics[1]))
	await settle(a)
	ok(a._equip.text == "SET IN SOCKET II", "the second socket chosen above the column (%s)" % a._equip.text)
	a._do_equip()
	await settle(a)
	ok(Game.profile.equipped.ring == held_relics[1].id and Game.profile.equipped.relic == held_relics[0].id, "both sockets hold a relic")
	# the blade card: role, reach, finish, Orren's line, its core
	a._enter_cat("sword", "w_starfall")
	await settle(a)
	var card_text := "\n".join(Array(a._rpg.find_children("*", "Label", true, false)).map(func(l): return (l as Label).text))
	ok(a._centre_id() == "w_starfall" and card_text.contains("PRECISION") and card_text.contains("REACH ×1.15") and card_text.contains(str(Db.item("w_starfall").line))
		and card_text.contains(str(Db.item("w_starfall").finish.text)) and card_text.contains("Core: Keyed core"), "Long Watch's card: its role, reach, finish, Orren's line and its core")
	ok(a._rows.any(func(r): return str(r[0]) == "Reach"), "reach is among its figures")
	ok(a._mastery.get_child_count() == 4 and (a._mastery.get_child(0) as Label).text in ["MASTERY", "KNOWLEDGE", "TECHNIQUE", "ABILITY"], "mastery is the blade's own track of three tiers")
	ok(not a._offer.visible, "no move offer for a blade that has its core")
	# a blade with an empty housing, equipped: Orren offers to move the core
	var core_id := str(Game.core_in("w_starfall").id)
	Game.equip("w_knight_sword")
	await settle(a)
	a._enter_cat("sword", "w_knight_sword")
	await settle(a)
	ok(a._offer.visible and a._offer.text.contains("MOVE THE CORE") and a._offer.text.contains("40 GOLD") and not a._offer.disabled, "an equipped blade without a core: \"%s\"" % a._offer.text)
	var gold := int(Game.profile.gold)
	a._offer.pressed.emit()
	await settle(a)
	ok(str(Game.core_in("w_knight_sword").get("id", "")) == core_id and Game.core_in("w_starfall").is_empty() and int(Game.profile.gold) == gold - 40,
		"Orren moved the keyed core into it for 40 gold")
	ok(not a._offer.visible, "and the offer is gone")
	# the cores
	a._enter_cat("core")
	await settle(a)
	ok(a._cores.visible and not a.carousel.visible and a.core_sel == core_id, "Weapon cores is a panel of the house's cores, the one in hand first")
	ok(a._name.text == "KEYED CORE" and a._state.text == "IN THE BLADE IN HAND" and a._keys.get_child_count() == 3, "its card: the kind, where it is, three figures")
	var c: Dictionary = Game.cores()[core_id]
	ok((c.abilities as Array).has("singing_edge") and (c.active as Array).has("singing_edge"), "the house ability, Singing Edge, is held ready")
	a._toggle_ready(core_id, "singing_edge")
	await get_tree().process_frame
	ok(not (Game.cores()[core_id].active as Array).has("singing_edge") and a._hint.text.begins_with("No ability held ready"), "a tap lets it go, and the card says so at once")
	a._toggle_ready(core_id, "singing_edge")
	await get_tree().process_frame
	ok((Game.cores()[core_id].active as Array).has("singing_edge") and a._hint.text.contains("Singing Edge (3 perfect parries)"), "and holds it ready again: %s" % a._hint.text)
	a._upgrade.pressed.emit()
	await get_tree().process_frame
	ok(s.tab == "Blacksmith" and (s.screen as ForgeScreen).mode == "core", "Tune opens Orren's core service")
	# off again: Phone Test 03's armoury
	Game.set_rpg2(false)
	s.show_tab("Armory")
	await get_tree().process_frame
	ok(s.armory._rail.size() == ArmoryScreen.RAIL.size() and s.armory.cat == "" and s.armory._parts == null, "switched off, the armoury is the eleven slots again")

func _ready() -> void:
	Game.save_dir_override = OS.get_cache_dir() + "/hollow_reign_armory_test"
	DirAccess.make_dir_recursive_absolute(Game.save_dir_override)
	Game.slot = 1
	Game.new_game()
	for id in ["w_knight_sword", "w_ashen_great", "w_headsman", "w_twin_fangs", "w_monarch", "s_garrison", "s_tower", "a_ash_chest", "a_black_helm",
			"a_vigil_chest", "a_garrison_legs", "r_ember", "x_bell"]:
		Game.grant_item(id)
	Game.equip("a_ash_chest")
	Game.equip("s_tower")
	ok(Game.save(), "the journey is saved before browsing")
	var file := Game.slot_file(1)
	var bytes_before := FileAccess.get_file_as_bytes(file)
	var profile_before := snap()
	ok(bytes_before.size() > 0, "the save file exists (%d bytes)" % bytes_before.size())
	Engine.time_scale = 4.0
	var s := Sanctuary.new()
	add_child(s)
	await get_tree().process_frame
	s.show_tab("Armory")
	await get_tree().process_frame
	var a: ArmoryScreen = s.armory
	ok(a != null and a.carousel != null, "the armoury opens")
	ok(s.backdrop.rig is ArmoryRig, "the knight is the armoury's rig")
	ok((s.backdrop.rig as ArmoryRig).idle_clip != "", "the knight breathes in an authored idle (%s)" % (s.backdrop.rig as ArmoryRig).idle_clip)
	var equipped_look: Dictionary = s.backdrop.knight_look()
	# --- every slot, every item: go to it, let the preview land
	var seen := 0
	var locked := 0
	var visible_change := {}
	for slot: String in ArmoryScreen.RAIL:
		a.apply_preview(a.slot, "")      # back to what is equipped, so a change is counted against the slot that made it
		a._enter_slot(slot)
		await settle(a)
		for i in a.entries.size():
			var e: Dictionary = a.entries[i]
			a.carousel.go_to(i)
			await settle(a)
			seen += 1
			var id := str(e.id)
			if a.carousel.index != i:
				ok(false, "%s is in the middle after go_to" % id)
			if not Game.is_equipped(id) and a.previewing != id:
				ok(false, "%s is the preview" % id)
			if Game.is_equipped(id) and a.previewing != "":
				ok(false, "the equipped %s is not called a preview" % id)
			if s.backdrop.look_now != s.backdrop.knight_look(Game.trial_profile(id) if not Game.is_equipped(id) else {}):
				ok(false, "the knight wears the preview of %s" % id)
			if a.previewing == id and a.last_change != "":
				visible_change[slot] = true
			if e.locked:
				locked += 1
				if not a._equip.disabled:
					ok(false, "Equip is disabled for the locked %s" % id)
				a._do_equip()
				if Game.is_equipped(id) or Game.owns(id):
					ok(false, "a locked item cannot be equipped (%s)" % id)
	var expect := 0
	for it in Db.item_list:
		if ArmoryScreen.RAIL.has(str(it.slot)) and int(it.get("ng_min", 0)) <= 0:
			expect += 1
	ok(seen == expect, "every item of this journey was brought to the middle and previewed (%d of %d)" % [seen, expect])
	ok(locked > 10, "items not yet held are shown locked (%d)" % locked)
	ok(visible_change.has("weapon") and visible_change.has("shield") and visible_change.has("chest"), "weapon, shield and chest previews change the knight (%s)" % str(visible_change.keys()))
	ok(visible_change.has("helm") and visible_change.has("gauntlets") and visible_change.has("legs"),
		"helm, gauntlet and greave previews really change the knight: each is its own piece (%s)" % str(visible_change.keys()))
	ok(not visible_change.has("ring") and not visible_change.has("relic"), "ring and relic previews change nothing that is seen (and the screen says so)")
	ok(ArmoryScreen.part_note(Db.item("a_frost_helm")).begins_with("Worn as its own piece") and ArmoryScreen.part_note(Db.item("a_vigil_helm")).contains("pauldrons")
		and ArmoryScreen.part_note(Db.item("a_garrison_shoulders")).contains("cuirass"), "the notes say what each piece changes, and which two are linked")
	# --- a finger: drag follows 1:1, the flick carries on, the row rests on an item
	a._enter_slot("weapon")
	await settle(a)
	var c := a.carousel
	var start := c.index
	var x0 := c.size.y * 0.5         # (the armoury's collection is a column: the finger goes up and down)
	ok(c.vertical, "the collection is a column: the piece before and the piece after sit above and below")
	c.drag_begin(x0)
	c.drag_move(x0 - 20.0)
	var p0 := c.pos
	c.drag_move(x0 - 20.0 - c.spacing())
	ok(absf((c.pos - p0) - 1.0) < 0.001, "a drag of one item's height moves the column exactly one item")
	ok(c.moving, "the row is moving under the finger")
	for i in 6:
		await get_tree().process_frame
		c.drag_move(x0 - 20.0 - c.spacing() - 40.0 * (i + 1))
	c.drag_end(x0 - 20.0 - c.spacing() - 240.0)
	await settle(a)
	ok(c.index > start + 1 and is_equal_approx(c.pos, float(c.index)), "after a flick the row rests on an item further along (%d → %d)" % [start, c.index])
	c.drag_begin(x0 + c.spacing())
	c.drag_end(x0 + c.spacing())
	await settle(a)
	ok(c.index > start + 2 or c.index == a.entries.size() - 1, "a tap on a neighbour brings it to the middle")
	# --- actions that must not write anything
	for i in a.entries.size():
		if str(a.entries[i].id) == "w_knight_sword":
			c.go_to(i)
	await settle(a)
	a._compare.pressed.emit()
	ok(a.compare_on and a._stats.get_child_count() > 0, "compare shows the equipped figures beside these")
	a._compare.pressed.emit()
	var swing_row := false
	for r in Game.compare("w_ashen_great"):
		if str(r.key) == "swing_time":
			swing_row = int(r.better) < 0 and float(r.delta) > 0.0
	ok(swing_row, "a slower swing is marked worse although the number is larger")
	ok(a.preview_attack(), "Preview Attack plays a cut (%s)" % a.attack_clip("sword"))
	ok((s.backdrop.rig as ArmoryRig).acting(), "the knight is in the cut")
	for i in 900:
		await get_tree().process_frame
		if not (s.backdrop.rig as ArmoryRig).acting():
			break
	ok(not (s.backdrop.rig as ArmoryRig).acting(), "and returns to the idle")
	ok(a.attack_clip("greatsword").begins_with("th_") and a.attack_clip("dual").begins_with("dw_"), "each weapon class has its own cut (%s, %s)" % [a.attack_clip("greatsword"), a.attack_clip("dual")])
	a._enter_slot("shield")
	await settle(a)
	ok(a.preview_block(), "Preview Block raises the shield")
	a._open_inspect()
	await get_tree().process_frame
	ok(a.inspect != null and is_instance_valid(a.inspect), "Inspect opens")
	a.inspect.queue_free()
	a._show_grid(true)
	await get_tree().process_frame
	ok(a._grid != null, "the grid view opens")
	a._show_grid(false)
	ok(not a.play_recall("w_monarch") or ResourceLoader.exists("res://src/fx/recall.gd"), "the Recall hook falls back when the effect is not there")
	# --- leaving puts the equipped look back and nothing was written
	a._enter_slot("weapon")
	c.go_to(a.entries.size() - 1)
	await settle(a)
	s.show_tab("Journey")
	await get_tree().process_frame
	ok(s.backdrop.look_now == equipped_look and not (s.backdrop.rig is ArmoryRig), "leaving the armoury restores the equipped knight")
	ok(snap() == profile_before, "browsing and previewing left the profile untouched")
	ok(FileAccess.get_file_as_bytes(file) == bytes_before, "and the save file byte-identical")
	# --- Equip commits, and changes exactly one slot
	s.show_tab("Armory")
	await get_tree().process_frame
	a = s.armory
	a._enter_slot("weapon")
	for i in a.entries.size():
		if str(a.entries[i].id) == "w_knight_sword":
			a.carousel.go_to(i)
	await settle(a)
	var before: Dictionary = Game.profile.equipped.duplicate()
	var inv_before: Array = Game.profile.inventory.duplicate()
	a._do_equip()
	await get_tree().process_frame
	var changed: Array = []
	for k in before:
		if before[k] != Game.profile.equipped[k]:
			changed.append(k)
	ok(changed == ["weapon"] and Game.profile.equipped.weapon == "w_knight_sword", "Equip changed exactly one slot (%s)" % str(changed))
	ok(Game.profile.inventory == inv_before, "and nothing else in the pack")
	ok(s.armory == a and a.carousel.index < a.entries.size() and str(a.entries[a.carousel.index].id) == "w_knight_sword", "the row kept its place after Equip")
	ok(a.previewing == "" and s.backdrop.look_now == s.backdrop.knight_look(), "the knight now wears it as equipped")
	ok(FileAccess.get_file_as_bytes(file) != bytes_before, "and it was saved")
	var saved = JSON.parse_string(FileAccess.get_file_as_string(file))
	ok(saved is Dictionary and str(saved.get("equipped", saved.get("profile", {}).get("equipped", {})).get("weapon", "")) == "w_knight_sword", "the saved journey has the new weapon")
	# --- Upgrade hands the item to the forge
	a._upgrade.pressed.emit()
	await get_tree().process_frame
	ok(s.tab == "Blacksmith" and s._smith_focus == "w_knight_sword" and s.armory == null, "Upgrade opens the forge on that item")
	# --- the layout: the piece on the left, the knight on the right, one card between, one row of slots along the bottom
	s.show_tab("Armory")
	await get_tree().process_frame
	a = s.armory
	await settle(a)
	await get_tree().process_frame
	ok(Db.EQUIP_SLOTS.all(func(sl): return a._rail.has(sl)), "every equipment slot has a tile (%d)" % a._rail.size())
	var vs: Vector2 = s.get_viewport().get_visible_rect().size
	var sr: Rect2 = a.stage_rect()
	var col: Rect2 = a.carousel.get_global_rect()
	var card: Rect2 = a._card.get_global_rect()
	ok(col.get_center().x < vs.x * 0.36 and col.size.x > vs.x * 0.38 and col.size.y > 360.0, "the piece on show has the left half of the screen to itself (%s)" % str(col))
	ok(sr.position.x > vs.x * 0.6 and sr.size.x > 240.0 and sr.end.x >= vs.x - 1.0 and not sr.intersects(col), "the knight's window is the right of the screen, clear of the column (%s)" % str(sr))
	ok(card.position.x > col.get_center().x and card.end.x <= sr.position.x + 1.0 and card.size.x < 400.0 and card.size.y < 440.0, "one compact card sits between them (%s)" % str(card))
	var row_y := -1.0
	var one_row := true
	var tall := true
	for t: Control in a._rail.values():
		var tr := t.get_global_rect()
		one_row = one_row and (row_y < 0.0 or is_equal_approx(tr.position.y, row_y)) and tr.position.y > card.end.y - 1.0 and not tr.intersects(col)
		tall = tall and tr.size.y >= 80.0 and tr.size.x >= UI.TAP
		row_y = tr.position.y
	ok(one_row, "the slots are one row along the bottom, under the column and the card")
	ok(tall and a._equip.size.y >= 80.0 and a._more.size.y >= 80.0, "the tiles and the card's buttons are a finger high (44 points on the smallest phone)")
	ok(a._seal.state == "equipped" and a._state.text == "EQUIPPED" and a._keys.get_child_count() in [1, 2, 3] and a._mastery.get_child_count() == 3,
		"the card says the piece is worn (the tick), its mastery and at most three figures (%d)" % a._keys.get_child_count())
	ok(not a._drawer.visible and not a._compare.is_visible_in_tree() and not a._sort.is_visible_in_tree(), "the rest is put away until More is asked for")
	a._more.pressed.emit()
	await get_tree().process_frame
	ok(a.more_open and a._compare.is_visible_in_tree() and a._inspect_btn.is_visible_in_tree() and a._fav.is_visible_in_tree() and a._sort.is_visible_in_tree()
		and a._grid_btn.is_visible_in_tree() and a._act.is_visible_in_tree() and a._full_btn.is_visible_in_tree() and a._note.is_visible_in_tree(),
		"More brings up the description, compare, inspect, favourite, sort, grid, the cut and the full body")
	a._full_btn.pressed.emit()
	ok(a.view == "full" and not a.more_open, "Full Body steps back to the whole knight and puts the panel away")
	a._set_view("portrait")
	a._card_input(_press(true))
	for i in 60:
		await get_tree().process_frame
		if a.more_open:
			break
	ok(a.more_open, "a long press on the card opens it too")
	a._card_input(_press(false))
	a._show_more(false)
	# --- the camera goes in on a blade that has just changed, and comes back
	for i in a.entries.size():
		if str(a.entries[i].id) == "w_ashen_great":
			a.carousel.go_to(i)
	await settle(a)
	ok(a.previewing == "w_ashen_great" and a._pulse > 0.0 and a.stage_view.zoom < 0.9 and not a.focused, "a change of blade brings the camera in on it (zoom %.2f)" % a.stage_view.zoom)
	for i in 900:
		await get_tree().process_frame
		if a._pulse <= 0.0:
			break
	ok(a._pulse <= 0.0 and is_equal_approx(a.stage_view.zoom, 1.0), "and it eases back to the portrait")
	var sale := ""
	for e2: Dictionary in Game.shop_catalog():
		if sale == "" and e2.available and str(e2.slot) in ArmoryScreen.RAIL:
			sale = str(e2.id)
	a._enter_slot(str(Db.item(sale).slot), sale)
	await settle(a)
	ok(sale != "" and a._centre_id() == sale and a._equip.disabled and not a._upgrade.disabled and a._upgrade.text == "TO THE SHOP"
		and ArmoryScreen.state_of(sale)[3] in ["affordable", "dear"], "a piece Orren sells reads as for sale and offers the way to his counter (%s)" % sale)
	a._upgrade.pressed.emit()
	await get_tree().process_frame
	ok(s.tab == "Shop" and s.screen is ShopScreen and (s.screen as ShopScreen).sel == sale, "which opens the shop with that piece in the middle")
	ok(not Game.owns(sale), "and nothing was bought on the way")
	s.show_tab("Armory")
	await get_tree().process_frame
	s.armory._enter_slot("offhand")
	await settle(s.armory)
	ok(s.armory.entries.is_empty() and s.armory._note.text != "" and s.armory._equip.disabled, "the off hand, empty for now, says so")
	ok(s.armory._parts == null and s.armory.cat == "" and s.armory._rail.size() == ArmoryScreen.RAIL.size(), "with Progression v2 off the row is the eleven slots, as in Phone Test 03")
	await rpg2_armory(s)
	s.queue_free()
	await get_tree().process_frame
	print("\narmory: %s" % ("PASS" if failed == 0 else "%d FAILED" % failed))
	get_tree().quit(1 if failed > 0 else 0)
