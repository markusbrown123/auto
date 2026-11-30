extends Node
## Sound effects, ambience and crossfading music, mixed on six buses. All audio is original:
## effects are synthesised by tools/gen_audio.py; four music cues and all speech are generated.

## Flat variant sets for the sounds that have no pool of their own (picked without repeating the last one).
const VARIANTS := {"roar": 2, "armor": 3}      # roar: the owner's pack takes (tools/sfx_install3b.py)
## Combat and footstep one-shots. Every file in these pools starts with PREROLL seconds of silence (tools/gen_audio_combat.py),
## so a start offset of 0..PREROLL is sample-accurate and costs no attack. pool -> [file format, variants,
## pitch jitter (+/- fraction), volume jitter (+/- dB), voice family].
const PREROLL := 0.004
const POOLS := {
	"clash": ["clash_%d", 6, 0.025, 1.0, "metal"], "block": ["block_%d", 4, 0.025, 1.0, "metal"],
	"parry": ["parry_%d", 3, 0.02, 0.8, "parry"], "guard_break": ["guard_break_%d", 3, 0.025, 1.0, "break"],
	"hit_armor": ["hit_armor_%d", 4, 0.03, 1.0, "hit"], "hit_flesh": ["hit_flesh_%d", 4, 0.04, 1.0, "flesh"],
	"whoosh_light": ["whoosh_light_%d", 3, 0.07, 1.5, "whoosh"], "whoosh_med": ["whoosh_med_%d", 3, 0.07, 1.5, "whoosh"],
	"whoosh_heavy": ["whoosh_heavy_%d", 3, 0.06, 1.5, "whoosh"],
	# the air of the blade, 0.7-9 kHz (CC0 swishes): the whooshes are under 300 Hz and a phone speaker plays none of it
	# (docs/VOICE_AND_SOUND_RESEARCH.md): this layer is what is heard of a swing there
	"air": ["air_%d", 4, 0.06, 1.5, "layer"],
	"thump": ["thump_%d", 2, 0.04, 1.0, "layer"], "crack": ["crack_%d", 3, 0.03, 1.0, "layer"],
	"rattle": ["rattle_%d", 3, 0.04, 1.5, "layer"], "swell": ["swell_%d", 3, 0.03, 1.0, "layer"],
	"jingle": ["jingle_%d", 4, 0.05, 2.0, "layer"],
	"step_stone": ["step_stone_%d", 6, 0.05, 1.0, "step"], "step_metal": ["step_metal_%d", 6, 0.05, 1.0, "step"],
	"step_grass": ["step_grass_%d", 6, 0.05, 1.0, "step"], "step_snow": ["step_snow_%d", 6, 0.05, 1.0, "step"],
	"step_water": ["step_water_%d", 4, 0.05, 1.0, "step"],
	# generated slots (tools/sfx_buy.py): count 0 = none required; whatever numbered files exist are used (see _n)
	"shield_hit": ["shield_hit_%d", 0, 0.03, 1.0, "shield"], "draw": ["draw_%d", 0, 0.03, 1.0, "foley"],
	"sheath": ["sheath_%d", 0, 0.03, 1.0, "foley"], "body_fall": ["body_fall_%d", 0, 0.03, 1.0, "fall"],
	"rustle": ["rustle_%d", 0, 0.05, 1.5, "foley"], "roll": ["roll_%d", 0, 0.04, 1.0, "foley"],
	# the owner's pack armour-movement takes (armor_1..3, also played flat as "armor"), as a pool for the sidestep
	"armor_mv": ["armor_%d", 3, 0.04, 1.5, "foley"],
	# the owner's pack takes, round 3 (tools/sfx_install3.py, docs/sfx_picks_3.tsv): blows that land hard, the last blow
	# and the fall, the shield taking a heavy hit or grinding, and the knight's own breath, effort and pain (per body)
	"stagger": ["stagger_%d", 0, 0.03, 1.0, "hit"], "finisher": ["finisher_%d", 0, 0.02, 0.8, "break"],
	"death": ["death_%d", 0, 0.03, 1.0, "fall"],
	"shield_heavy": ["shield_heavy_%d", 0, 0.03, 1.0, "shield"], "shield_scrape": ["shield_scrape_%d", 0, 0.04, 1.0, "shield"],
	"effort_m": ["effort_m_%d", 0, 0.03, 1.5, "voice"], "effort_f": ["effort_f_%d", 0, 0.03, 1.5, "voice"],
	"pain_m": ["pain_m_%d", 0, 0.03, 1.0, "voice"], "pain_f": ["pain_f_%d", 0, 0.03, 1.0, "voice"],
	"breath_m": ["breath_m_%d", 0, 0.04, 1.5, "voice"], "breath_f": ["breath_f_%d", 0, 0.04, 1.5, "voice"],
}
## Voice families: [most voices at once (the oldest is stolen), minimum seconds between event starts].
## Rapid swipes therefore cannot stack into a wall, and one footstep call cannot become two steps.
const FAMILIES := {"metal": [4, 0.04], "parry": [2, 0.12], "break": [2, 0.2], "hit": [4, 0.04], "flesh": [4, 0.04],
	"whoosh": [3, 0.07], "layer": [8, 0.0], "step": [2, 0.08],
	"shield": [3, 0.06], "foley": [3, 0.08], "fall": [2, 0.3], "armour": [1, 2.5], "breath": [1, 14.0],
	"plate": [1, 1.0],
	"voice": [1, 0.45]}       # the knight's own breath, effort and pain: one at a time, not a grunt on every blow of a flurry
## Named events: the first layer is the sound itself (it takes the retrigger gap), the rest are added with an
## optional delay "at" (s), a "vol" trim (dB), a minimum "min" intensity and a "chance".
const EVENTS := {
	"clash": [{"pool": "clash"}, {"pool": "thump", "vol": -8.0, "min": 0.6}],
	"block": [{"pool": "block"}],
	# a cut turned on a foe's raised guard: a thin, high ring with the rattle of the recoil, under the parry's clash
	"deflect": [{"pool": "clash"}, {"pool": "rattle", "vol": -5.0, "at": 0.03}, {"pool": "crack", "vol": -12.0}],
	"parry": [{"pool": "parry"}, {"pool": "swell", "vol": -5.0, "at": 0.03, "chance": 0.85}],
	"guard_break": [{"pool": "guard_break"}, {"pool": "crack", "vol": -2.0}, {"pool": "rattle", "vol": -4.0, "at": 0.09}],
	"hit_armor": [{"pool": "hit_armor"}, {"pool": "thump", "vol": -9.0, "min": 0.9, "chance": 0.6}],
	"hit_flesh": [{"pool": "hit_flesh"}],
	"swing": [{"pool": "@whoosh"}, {"pool": "air", "vol": -3.0}],
	"shield_hit": [{"pool": "shield_hit"}], "draw": [{"pool": "draw"}], "sheath": [{"pool": "sheath"}],
	"body_fall": [{"pool": "body_fall"}], "rustle": [{"pool": "rustle"}],
	# PT03: the sidestep and the roll were the last synthesised movement noises in a fight (dodge.wav, a swept noise
	# burst, and roll.wav, a "cloth and plate rush"): the owner's own pack picks play instead, the plate moving for a
	# sidestep and the rustle of the whole body going over for a roll. roll_N.wav, if they are ever made, still win.
	"dodge": [{"pool": "armor_mv"}],
	"roll": [{"pool": "rustle"}],
	# the owner's pack takes, round 3: played by these names (Sfx.play), each from its own pool. Before this the old
	# single files of the same names were what was heard ("I don't hear the new sound effects for fighting").
	"stagger": [{"pool": "stagger"}], "finisher": [{"pool": "finisher"}], "death": [{"pool": "death"}],
	"shield_heavy": [{"pool": "shield_heavy"}], "shield_scrape": [{"pool": "shield_scrape"}],
	"effort_m": [{"pool": "effort_m"}], "effort_f": [{"pool": "effort_f"}],
	"pain_m": [{"pool": "pain_m"}], "pain_f": [{"pool": "pain_f"}],
	"breath_m": [{"pool": "breath_m"}], "breath_f": [{"pool": "breath_f"}],
}
const SURFACES := {"stone": "stone", "rock": "stone", "metal": "metal", "metal_deck": "metal", "deck": "metal", "grass": "grass",
	"earth": "grass", "dirt": "grass", "grass_earth": "grass", "snow": "snow", "water": "water", "water_shallow": "water", "shallow": "water"}
## Mix buses and the setting that scales each, with a fixed trim so the layers sit in order:
## dialogue on top, then combat, interface, music, ambience underneath.
const BUSES := ["Music", "Dialogue", "Combat", "Ambience", "Interface", "Cinematics"]
## Five sliders over six buses: Interface follows Combat effects; Cinematics follows only the Master
## slider, which sits on the Master bus itself (see Game.apply_settings / Game.bus_level).
const BUS_SETTING := {"Music": "music", "Dialogue": "dialogue", "Combat": "combat", "Ambience": "ambience", "Interface": "combat", "Cinematics": "master"}
const BUS_TRIM := {"Music": -3.0, "Dialogue": 0.0, "Combat": -1.0, "Ambience": -7.0, "Interface": -5.0, "Cinematics": -2.0}
const INTERFACE_SOUNDS := ["loot", "levelup", "ui_tap", "ui_back", "ui_confirm"]
const AMBIENT_SOUNDS := ["bell"]
## Per-bed trim on top of the ambience player's -8 dB. PT03 review (owner): "reduce wind" under the menu, and "sometimes
## wind is too loud" (its gusts run 5 LU over its quiet passages).
const AMB_TRIM := {"wind": -3.0}
const CINEMATIC_SOUNDS := ["victory", "death", "finisher", "sting_fight", "sting_victory", "sting_defeat"]      # stingers that belong to the staged moments
var _cache := {}
var _pool: Array = []
var _counts := {}               # pool -> number of numbered files found (see _n)
var _last := {}                 # pool or sound -> last variant played
var _voices: Array = []         # {p, fam, t0, end} for every voice believed to be sounding (ms)
var _gate_at := {}              # voice family -> ms of the last event start
var _pan_side := 1.0
## Surface under the characters' feet for `play("footstep")` and `footstep("")`; set by whoever owns the scene.
var default_surface := "stone"
var _music: Array = []
var _music_i := 0
var _music_name := ""
var _amb: AudioStreamPlayer
var _amb_name := ""
var _layer: AudioStreamPlayer
var _layer_tween: Tween
## Dev: `-- --audiolog=<file>` writes one line for every sound start (and every footstep request) to that file:
## game clock, kind, name/file, bus, volume, pitch, who asked (`log_who`, set by the caller) and the calling stack.
## Off by default; nothing is computed while it is off.
var _alog: FileAccess
var _alog_t := 0.0              # game clock since launch, seconds (scaled delta, so it is the clock a fixed-fps run keeps)
var log_who := ""               # dev: the caller of the next logged sound names itself here (a rig's path and state)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# six mix buses; a limiter on the master keeps stacked impacts from clipping
	for b in BUSES:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
	if AudioServer.get_bus_effect_count(0) == 0:
		# (PT03 review: the old AudioEffectLimiter let the Generation I mix through at up to 1.5x full scale, hundreds of
		# clipped samples every half second, heard as crackle. The hard limiter holds its ceiling.)
		var lim := AudioEffectHardLimiter.new()
		lim.ceiling_db = -1.0
		lim.pre_gain_db = 0.0
		lim.release = 0.12
		AudioServer.add_bus_effect(0, lim)
	# whooshes are panned by sending them through two side buses that feed Combat
	for side: Array in [["CombatL", -0.35], ["CombatR", 0.35]]:
		if AudioServer.get_bus_index(side[0]) < 0:
			AudioServer.add_bus()
			var bi := AudioServer.bus_count - 1
			AudioServer.set_bus_name(bi, side[0])
			AudioServer.set_bus_send(bi, "Combat")
			var pn := AudioEffectPanner.new()
			pn.pan = side[1]
			AudioServer.add_bus_effect(bi, pn)
	for i in 24:
		var p := AudioStreamPlayer.new()
		p.bus = "Combat"
		add_child(p)
		_pool.append(p)
	for i in 2:
		var m := AudioStreamPlayer.new()
		m.bus = "Music"
		m.volume_db = -60.0
		add_child(m)
		_music.append(m)
	_layer = AudioStreamPlayer.new()
	_layer.bus = "Music"
	_layer.volume_db = -60.0
	add_child(_layer)
	_amb = AudioStreamPlayer.new()
	_amb.bus = "Ambience"
	_amb.volume_db = -8.0
	add_child(_amb)
	Game.apply_settings()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--audiolog="):
			_alog = FileAccess.open(a.trim_prefix("--audiolog="), FileAccess.WRITE)
			if _alog:
				_alog.store_line("t\tframe\tkind\tname\tbus\tvol_db\tpitch\twho\tstack")
	if _alog and "--audiolog_motion" in OS.get_cmdline_user_args():
		# dev: one `mot` line per rig per frame, taken after every node has posed (priority 1000): what is on screen
		var m := _MotionLog.new()
		m.process_priority = 1000
		m.process_mode = Node.PROCESS_MODE_ALWAYS
		m.sfx = self
		add_child(m)
	if _alog and "--audiolog_levels" in OS.get_cmdline_user_args():
		_levels_on()

func _process(delta: float) -> void:
	_alog_t += delta
	if not _caps.is_empty():
		_levels_tick(delta)
	if not _after_one_shot.is_empty():
		_one_shot_tick()
	if _alog and floori(_alog_t) != floori(_alog_t - delta):
		# once a second: every rig in the tree that could put a foot down, and what it is doing
		var rigs: Array = []
		for n: Node in get_tree().root.find_children("*", "Node3D", true, false):
			if n.has_method("_log_name") and bool(n.get("footsteps")):
				rigs.append(n.call("_log_name", "-"))
		var m := get_tree().root.get_node_or_null("Main")
		var cur: Variant = m.get("current") if m else null
		log_who = "screen=" + (str((cur as Node).get_script().resource_path.get_file()) if cur is Node and (cur as Node).get_script() else "-")
		alog("rigs", str(rigs.size()), "", 0.0, 1.0)
		log_who = ""
		for r: String in rigs:
			_alog.store_line("\t\trig\t%s" % r)

func logging() -> bool:
	return _alog != null

## Dev (`--audiolog_motion`): per frame, after everything has moved, each rig's ankles over the ground, blade-tip speed,
## chest height and the blade tip's distance to the nearest other rig's chest (`mot` lines in the audio log; read by
## tools/sfx_sync_report.py against the sound starts).
class _MotionLog extends Node:
	var sfx: Node
	var _tip := {}
	func _process(dt: float) -> void:
		if dt <= 0.0:
			return
		var rigs: Array = []
		for n: Node in get_tree().root.find_children("*", "Node3D", true, false):
			if n.has_method("blade_tip") and n.has_method("_log_name") and (n as Node3D).is_visible_in_tree():
				rigs.append(n)
		for r: Node3D in rigs:
			var id := r.get_instance_id()
			var tip: Vector3 = r.call("blade_tip")
			var spd := 0.0
			if _tip.has(id):
				spd = tip.distance_to(_tip[id]) / dt
			_tip[id] = tip
			var near := 99.0
			for o: Node3D in rigs:
				if o != r:
					near = minf(near, tip.distance_to(o.call("chest_point")))
			var feet := ""
			var sk: Variant = r.get("skin")
			var bd: Variant = r.get("body")
			if sk != null and is_instance_valid(sk) and bool(sk.get("ok")) and bd is Node3D:
				var xf: Transform3D = (bd as Node3D).global_transform
				var gr: Callable = r.get("ground")
				for side: String in ["Left", "Right"]:
					var w: Vector3 = xf * (sk.call("point", side + "Foot") as Vector3)
					var gy: float = float(gr.call(w.x, w.z)) if gr.is_valid() else r.global_position.y
					feet += " %s=%.3f" % [side.substr(0, 1), w.y - gy - float(sk.call("ankle_height", side)) * xf.basis.get_scale().y]
			var who := "%s#%d%s tip=%.2f near=%.2f chest=%.3f walk=%.2f mode=%d" % [str(r.name), id % 100000, feet, spd, near,
				(r.call("chest_point") as Vector3).y - r.global_position.y, float(r.get("_walk_amount")), int(r.get("mode"))]
			sfx.log_who = who
			sfx.alog("mot", str(r.name))
		sfx.log_who = ""

# ---------------------------------------------------------------- dev: bus levels (`--audiolog_levels`)
## Every 100 ms, the RMS each bus put out over that time (dBFS after its fader and the master's), as `lvl` lines:
## what the mix was, measured, not reckoned from file levels. Capture effects sit first on each bus (pre-fader), so
## the bus's own volume is added back; the Music bus's low-pass is put before the capture (see set_intensity).
const LEVEL_BUSES := ["Dialogue", "Music", "Ambience", "Combat", "Interface", "Cinematics"]
var _caps := {}
var _lvl_acc := {}
var _lvl_t := 0.0

func _levels_on() -> void:
	for b: String in LEVEL_BUSES:
		var idx := AudioServer.get_bus_index(b)
		if idx < 0:
			continue
		var c := AudioEffectCapture.new()
		c.buffer_length = 0.5
		AudioServer.add_bus_effect(idx, c)
		_caps[b] = c
		_lvl_acc[b] = [0.0, 0]

func _levels_tick(dt: float) -> void:
	for b: String in _caps:
		var c: AudioEffectCapture = _caps[b]
		var n := c.get_frames_available()
		if n <= 0:
			continue
		var buf := c.get_buffer(n)
		var g := db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(b)) + AudioServer.get_bus_volume_db(0))
		var s := 0.0
		for f: Vector2 in buf:
			s += (f.x * f.x + f.y * f.y) * 0.5
		_lvl_acc[b][0] += s * g * g
		_lvl_acc[b][1] += n
	_lvl_t += dt
	if _lvl_t < 0.1:
		return
	_lvl_t = 0.0
	var parts: Array = []
	for b: String in _caps:
		var a: Array = _lvl_acc[b]
		parts.append("%s=%.1f" % [b, 10.0 * log(maxf(float(a[0]) / maxf(float(a[1]), 1.0), 1e-12)) / log(10.0)])
		_lvl_acc[b] = [0.0, 0]
	var vo: Variant = Story.get("_player")
	log_who = " ".join(parts) + " voice=" + str(vo is AudioStreamPlayer and (vo as AudioStreamPlayer).playing)
	alog("lvl", "")
	log_who = ""

## Dev: one line of the audio log (see `_alog`). Callers outside this script use it for the players they own.
func alog(kind: String, name: String, bus: String = "", vol_db: float = 0.0, pitch: float = 1.0) -> void:
	if _alog == null:
		return
	var st: Array = []
	for f: Dictionary in get_stack().slice(1):
		if str(f.source).ends_with("sfx.gd"):
			continue
		st.append("%s:%d %s" % [str(f.source).get_file(), int(f.line), str(f.function)])
		if st.size() >= 5:
			break
	_alog.store_line("%.3f\t%d\t%s\t%s\t%s\t%.1f\t%.3f\t%s\t%s" % [_alog_t, Engine.get_process_frames(), kind, name, bus, vol_db, pitch, log_who, " < ".join(st)])
	_alog.flush()

## Where each looping music cue goes back to at its end, in seconds: the PT03 soundtrack, made loopable by
## tools/sfx_music.py (its intro plays once, then the body from here repeats; the file's last second is crossfaded into
## the music just before this point). The numbers are that tool's output: rebuild the files and these change with them.
const MUSIC_LOOP_FROM := {"theme": 0.0, "explore_courtyard": 24.4158, "boss_ashen_sentinel": 49.9345, "hub": 27.5969,
	"boss_forgotten_monarch": 26.9932}
## Cues that are heard once and end (they are written to end): never looped. While one plays, a region's walk cue or the
## sanctuary's (Explore at a stop or back from a fight; the sanctuary after the Sentinel, which follows its victory
## screen) waits for it to finish, so it is never cut off (see `music`).
const ONE_SHOT := ["awakening", "aftermath"]

func _stream(path: String, loop: bool = false) -> AudioStream:
	if not _cache.has(path):
		var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
		if s is AudioStreamOggVorbis and loop and not (path.begins_with("res://assets/audio/music/") and path.get_file().get_basename() in ONE_SHOT):
			s.loop = true
			if path.begins_with("res://assets/audio/music/"):
				s.loop_offset = float(MUSIC_LOOP_FROM.get(path.get_file().get_basename(), 0.0))
		_cache[path] = s
	return _cache[path]

## Public entry point used everywhere. Old names keep working: combat names go through `event`, "footstep" through
## `footstep`. jitter < 0 uses the pool's own pitch jitter (0.06 for flat sounds).
## A short orchestral sting on the theme (fight start, victory, defeat: owner approved 2026-11-29), at its own pitch.
## Falls back to `fallback` (the old effect) where the sting's file is missing.
func sting(name: String, vol_db: float = 0.0, fallback: String = "") -> void:
	if ResourceLoader.exists("res://assets/audio/sfx/%s.wav" % name):
		play(name, vol_db, 1.0, 0.0)
	elif fallback != "":
		play(fallback, vol_db)

func play(sound: String, vol_db: float = 0.0, pitch: float = 1.0, jitter: float = -1.0) -> void:
	if sound == "footstep":
		footstep("", 1.0, vol_db, pitch, false)
		return
	if sound == "swing" or sound == "swing_heavy":
		# the caller's pitch said how hard the swing was (fast and thin or slow and heavy); the whoosh tier carries that now
		var inten := 1.4 if sound == "swing_heavy" else (0.4 if pitch >= 1.15 else (1.4 if pitch < 0.78 else 1.0))
		event("swing", inten, vol_db, pow(pitch, 0.5), jitter)
		return
	if sound.ends_with("_breath") and not breathing_ok(sound):
		return
	if sound == "parry_perfect" and jitter < 0.0:
		# the owner chose a pack take for the perfect parry apart from the parry's own (docs/sfx_choices.json); it used to
		# be played as an ordinary parry, so that pick was never heard. It plays as itself now (one file), with the
		# parry pool's own small pitch jitter
		jitter = 0.02
	if sound == "armor" and not _gate("plate", _now()):
		# (PT03: scripted plate movement, one at a time and never two inside a second (the prologue had asked for two at
		# once); the walk's own settle, `armour`, stays quiet for 2.5 s after one of these)
		if _alog:
			alog("armour_gated", sound)
		return
	if EVENTS.has(sound) and _n(str(EVENTS[sound][0].pool)) > 0:
		event(sound, 1.0, vol_db, pitch, jitter)
		return
	var file := sound
	if VARIANTS.has(sound):
		file = "%s_%d" % [sound, _pick(sound, VARIANTS[sound])]
	var s := _stream("res://assets/audio/sfx/%s.wav" % file)
	if s == null:
		return
	var j := 0.06 if jitter < 0.0 else jitter
	var pt := pitch * randf_range(1.0 - j, 1.0 + j)
	var p := _voice("misc", _now(), int(s.get_length() / pt * 1000.0) + 30)
	p.stream = s
	p.bus = "Interface" if INTERFACE_SOUNDS.has(sound) else ("Ambience" if AMBIENT_SOUNDS.has(sound) else ("Cinematics" if CINEMATIC_SOUNDS.has(sound) else "Combat"))
	p.volume_db = vol_db
	p.pitch_scale = pt
	p.play()
	if _alog:
		alog("sfx", file, p.bus, vol_db, pt)

## A named combat event: `intensity` 0.1-2 (1 is a normal strike) scales level, nudges pitch down when harder and
## decides which layers and, for "swing", which whoosh weight (under 0.6 light, over 1.25 heavy) play. Returns false
## when the retrigger gap of its voice family swallowed it.
func event(sound: String, intensity: float = 1.0, vol_db: float = 0.0, pitch: float = 1.0, jitter: float = -1.0) -> bool:
	if not EVENTS.has(sound):
		return false
	intensity = clampf(intensity, 0.1, 2.0)
	var layers: Array = EVENTS[sound]
	var pool := _resolve(layers[0].pool, intensity)
	if _n(pool) < 1:
		return false
	if not _gate(POOLS[pool][4], _now()):
		return false
	var whoosh := str(layers[0].pool) == "@whoosh"
	var v := vol_db + clampf(linear_to_db(intensity), -18.0, 6.0)
	var pt := pitch if whoosh else pitch * pow(intensity, -0.1)
	var pan := 0.0
	if whoosh:
		_pan_side = -_pan_side
		pan = _pan_side * randf_range(0.2, 0.7)
	for k in layers.size():
		var lay: Dictionary = layers[k]
		if k > 0 and (intensity < float(lay.get("min", 0.0)) or randf() > float(lay.get("chance", 1.0))):
			continue
		var lp_name := pool if k == 0 else _resolve(lay.pool, intensity)
		if _n(lp_name) < 1:
			continue
		var idx := _pick(lp_name, _n(lp_name))
		var lv := v + float(lay.get("vol", 0.0))
		var at := float(lay.get("at", 0.0))
		if at > 0.0:
			get_tree().create_timer(at).timeout.connect(_launch.bind(lp_name, idx, lv, pt, jitter, pan))
		else:
			_launch(lp_name, idx, lv, pt, jitter, pan)
	return true

## One footstep: heel thud, scuff and surface texture are in the file; an armoured (heavy) character may add a quiet
## armour jingle. Exactly one step sound per call: a call inside the step family's retrigger gap is dropped.
## surface: stone, metal (deck), grass (earth), snow, water (shallow); "" uses `default_surface`.
## weight: 1 is a normal armoured knight, bigger is heavier (louder, lower, jingles more).
func footstep(surface: String = "", weight: float = 1.0, vol_db: float = 0.0, pitch: float = 1.0, jingle: bool = true) -> bool:
	var key := surface.to_lower().replace(" ", "_").replace("/", "_").replace("-", "_")
	var sf: String = SURFACES.get(key, SURFACES.get(default_surface, "stone"))
	var pool := "step_" + sf
	if not _gate("step", _now()):
		if _alog:
			alog("step_gated", pool, "", vol_db, pitch)
		return false
	weight = clampf(weight, 0.4, 2.5)
	var v := vol_db + 6.0 * (weight - 1.0)
	var pt := pitch * pow(weight, -0.35)
	_launch(pool, _pick(pool, _n(pool)), v, pt, -1.0, 0.0)
	_gate_at["step"] = _now()   # a cold stream load inside _launch must not count against the retrigger gap
	if jingle and weight >= 0.9 and randf() < clampf(0.2 + 0.4 * (weight - 0.9), 0.0, 0.6):
		_launch("jingle", _pick("jingle", _n("jingle")), v - 20.0, pitch * randf_range(0.9, 1.1), -1.0, 0.0)
	return true

## Armour settling as a figure sets off or comes to a stand: one quiet plate-and-mail layer (the `jingle` pool until
## recorded armour-movement files replace it), never more than one at a time and never twice inside 2.5 s whoever asks.
## The caller decides when a weight shift is worth it (FighterRig: a start or a stop, with its own cooldown).
func armour(weight: float = 1.0, vol_db: float = 0.0) -> bool:
	if _n("jingle") < 1 or _now() - int(_gate_at.get("plate", -1000000)) < 2500 or not _gate("armour", _now()):
		return false
	weight = clampf(weight, 0.4, 2.5)
	_launch("jingle", _pick("jingle", _n("jingle")), vol_db - 20.0 + 4.0 * (weight - 1.0), randf_range(0.92, 1.05), -1.0, 0.0)
	return true

# ---------------------------------------------------------------- breathing (locomotion pass, 2026-11-28)
## Breathing is heard only when the moment asks for it (exhaustion, a wound, getting one's breath back after a fight,
## a scene that calls for it), never as a constant: one breath sound at a time, and never two inside 14 s whoever asks
## (family "breath"). A creature's breathing (`*_breath`, e.g. the Sentinel's 2 s exhale on a slam) goes through the same
## gate. `breath(need)` is what a figure asks with: `need` 0..1 (FighterRig: exertion, injury), nothing under 0.55.
## The knight has no breath recordings yet (`breath_m_*`, `breath_f_*`): until they exist `breath` plays nothing.
var _breath_log: Array = []     # dev: [game seconds, need, played] for every ask (the loco probe reads it)

func breathing_ok(sound: String) -> bool:
	var ok := _gate("breath", _now())
	if _alog and not ok:
		alog("breath_gated", sound)
	return ok

func breath(body: String = "m", need: float = 1.0, vol_db: float = 0.0) -> bool:
	_breath_log.append([_alog_t, need, false])
	if need < 0.55:
		return false
	var heavy := need > 0.8
	var file := "breath_%s_%s" % [body, "heavy" if heavy else "low"]
	var s := _stream("res://assets/audio/sfx/%s.wav" % file)
	if s == null or not _gate("breath", _now()):
		return false
	var p := _voice("breath", _now(), int(s.get_length() * 1000.0) + 30)
	p.stream = s
	p.bus = "Combat"
	p.volume_db = vol_db - 14.0 + 6.0 * (need - 0.55)
	p.pitch_scale = randf_range(0.97, 1.03)
	p.play()
	_breath_log[-1][2] = true
	if _alog:
		alog("sfx", file, p.bus, p.volume_db, p.pitch_scale)
	return true

## `play` after `delay` seconds of game time (so it keeps step with a body moving in game time: slow motion slows it).
## PT03: the player's cut is heard as the blade comes forward, not as it gathers (Duel: 0.32 of the swing time, where
## the audio log measured the strike to begin, 5 frames after the swipe for the 0.26 s sword; docs/pt03/audio.md).
func play_after(delay: float, sound: String, vol_db: float = 0.0, pitch: float = 1.0) -> void:
	if delay <= 0.0:
		play(sound, vol_db, pitch)
		return
	get_tree().create_timer(delay).timeout.connect(play.bind(sound, vol_db, pitch))

## Plays `sound` when the figure has actually landed: its chest has dropped more than 0.25 m from where it was, and
## its fall has slowed to under a third of its fastest (the frame it meets the ground). Polled every frame; after
## `limit` seconds it plays anyway. PT03: body_fall had been on a fixed 0.6 s timer, and the audio log measured the
## bodies landing 1.6 to 1.75 s after it (docs/pt03/audio.md).
func when_landed(rig: Node3D, sound: String, vol_db: float = 0.0, limit: float = 4.0) -> void:
	if rig == null or not is_instance_valid(rig) or not rig.has_method("chest_point"):
		play_after(0.6, sound, vol_db)      # (a figure with no chest to follow: the old fixed delay)
		return
	var h0: float = (rig.call("chest_point") as Vector3).y
	var st := {"h0": h0, "prev": h0, "vmax": 0.0, "t": 0.0}
	st["tick"] = func() -> void:
		if not is_instance_valid(rig):
			return
		var dt := get_process_delta_time()
		st.t = float(st.t) + dt
		var h: float = (rig.call("chest_point") as Vector3).y
		var v: float = (float(st.prev) - h) / maxf(dt, 0.0001)
		st.prev = h
		st.vmax = maxf(float(st.vmax), v)
		if (float(st.h0) - h > 0.25 and v < float(st.vmax) / 3.0) or float(st.t) > limit:
			play(sound, vol_db)
			return
		get_tree().process_frame.connect(st.tick, CONNECT_ONE_SHOT)
	get_tree().process_frame.connect(st.tick, CONNECT_ONE_SHOT)

## Number of variants of a pool: the listed count, or more when higher-numbered files exist (generated extras:
## tools/sfx_buy.py writes clash_7.wav and so on). Counted once; numbered files must be contiguous.
func _n(pool: String) -> int:
	if not POOLS.has(pool):
		return 1
	if not _counts.has(pool):
		var n := int(POOLS[pool][1])
		while ResourceLoader.exists("res://assets/audio/sfx/%s.wav" % (str(POOLS[pool][0]) % (n + 1))):
			n += 1
		_counts[pool] = n
	return _counts[pool]

func _now() -> int:
	return Time.get_ticks_msec()

func _resolve(pool: String, intensity: float) -> String:
	if pool == "@whoosh":
		return "whoosh_light" if intensity < 0.6 else ("whoosh_heavy" if intensity > 1.25 else "whoosh_med")
	return pool

## A variant number 1..count that is never the one played last for this key.
func _pick(key: String, count: int) -> int:
	var last := int(_last.get(key, 0))
	var i := randi_range(1, count)
	if count > 1 and last >= 1 and last <= count:
		i = randi_range(1, count - 1)
		if i >= last:
			i += 1
	_last[key] = i
	return i

## True when the family may start another event now; records the start.
func _gate(fam: String, now: int) -> bool:
	var gap := int(float(FAMILIES[fam][1]) * 1000.0) if FAMILIES.has(fam) else 0
	if now - int(_gate_at.get(fam, -1000000)) < gap:
		return false
	_gate_at[fam] = now
	return true

func _active(fam: String, now: int) -> int:
	var n := 0
	for v: Dictionary in _voices:
		if v.end > now and v.fam == fam:
			n += 1
	return n

## Hands out a player for a new voice. A family at its limit loses its oldest voice; with no free player the oldest
## voice of any family goes.
func _voice(fam: String, now: int, dur_ms: int) -> AudioStreamPlayer:
	var live: Array = []
	for v: Dictionary in _voices:
		if v.end > now:
			live.append(v)
	_voices = live
	var cap := int(FAMILIES[fam][0]) if FAMILIES.has(fam) else 999
	while _active(fam, now) >= cap:
		_steal(fam)
	var used := {}
	for v: Dictionary in _voices:
		used[v.p] = true
	var p: AudioStreamPlayer = null
	for q: AudioStreamPlayer in _pool:
		if not used.has(q):
			p = q
			break
	if p == null:
		p = _steal("")
	_voices.append({"p": p, "fam": fam, "t0": now, "end": now + dur_ms})
	return p

func _steal(fam: String) -> AudioStreamPlayer:
	for i in _voices.size():
		var v: Dictionary = _voices[i]
		if fam == "" or v.fam == fam:
			v.p.stop()
			_voices.remove_at(i)
			return v.p
	return _pool[0]

func _launch(pool: String, idx: int, vol_db: float, pitch: float, jitter: float, pan: float) -> void:
	var spec: Array = POOLS[pool]
	var s := _stream("res://assets/audio/sfx/%s.wav" % (str(spec[0]) % idx))
	if s == null:
		return
	var j: float = float(spec[2]) if jitter < 0.0 else jitter
	var pt := pitch * randf_range(1.0 - j, 1.0 + j)
	var p := _voice(spec[4], _now(), int(s.get_length() / pt * 1000.0) + 30)
	p.stream = s
	p.bus = "CombatL" if pan < -0.15 else ("CombatR" if pan > 0.15 else "Combat")
	p.volume_db = vol_db + randf_range(-float(spec[3]), float(spec[3]))
	p.pitch_scale = pt
	p.play(randf() * PREROLL * 0.9)
	if _alog:
		alog("pool", str(spec[0]) % idx, p.bus, p.volume_db, pt)

## Picks a bespoke track when one has been produced, else the fallback.
func music_for(preferred: String, fallback: String, fade: float = 1.5, restart: bool = false) -> void:
	music(preferred if ResourceLoader.exists("res://assets/audio/music/%s.ogg" % preferred) else fallback, fade, restart)

## `restart`: when this cue is already playing, play it again from its first bar (the opening takes the theme from the
## top whatever the title had reached): the pass under way fades out first, then the new one starts, never one over the
## other.
func music(track: String, fade: float = 1.5, restart: bool = false) -> void:
	if (track.begins_with("explore_") or track == "hub") and one_shot_playing():
		_after_one_shot = [track, fade]
		return
	_after_one_shot = []
	if track == _music_name and not restart:
		return
	var again := track == _music_name and track != ""
	_fight_cue = ""
	_music_name = track
	if _alog:
		alog("music", track, "Music", -5.0)
	set_intensity("explore" if (track.begins_with("explore") or track == "menu") else "combat")
	set_layer("", 0.5)
	var old: AudioStreamPlayer = _music[_music_i]
	_music_i = 1 - _music_i
	var cur: AudioStreamPlayer = _music[_music_i]
	var tw := create_tween().set_parallel(true)
	tw.tween_property(old, "volume_db", -60.0, fade)
	if track != "":
		var s := _stream("res://assets/audio/music/%s.ogg" % track, true)
		if s and again:
			cur.stream = s
			cur.volume_db = -60.0
			tw.chain().tween_callback(old.stop)
			tw.tween_callback(cur.play)
			tw.chain().tween_property(cur, "volume_db", -5.0, 0.3)
			return
		if s:
			cur.stream = s
			cur.volume_db = -40.0
			cur.play()
			tw.tween_property(cur, "volume_db", -5.0, fade)
	tw.chain().tween_callback(old.stop)

var _after_one_shot: Array = []      # [track, fade]: a walk cue waiting for a one-shot cue to end

## Integrated loudness of each music file (LUFS, measured: tools/sfx_music.py for the PT03 cues, ebur128 for the older
## synthesised ones). Story ducks the music 9 dB under a scene; a cue louder than -18 LUFS is ducked by that much more
## (at most 5 dB), so the words keep the same margin over the louder set pieces (docs/pt03/audio.md, section 5).
const MUSIC_LUFS := {"theme": -16.0, "boss_ashen_sentinel": -16.1, "explore_courtyard": -17.9, "hub": -17.9, "awakening": -18.0,
	"aftermath": -18.0, "combat_a": -14.0, "combat_b": -14.0, "final": -14.1, "menu": -14.0, "sanctuary": -14.0}
func music_duck_db() -> float:
	return 9.0 + clampf(float(MUSIC_LUFS.get(_music_name, -18.0)) + 18.0, 0.0, 5.0)

## True while a one-shot cue (ONE_SHOT) is still sounding.
func one_shot_playing() -> bool:
	return _music_name in ONE_SHOT and (_music[_music_i] as AudioStreamPlayer).playing

func _one_shot_tick() -> void:
	if not _after_one_shot.is_empty() and not one_shot_playing():
		var t: Array = _after_one_shot
		_after_one_shot = []
		_music_name = ""           # (the one-shot has ended by itself: nothing to fade)
		music(str(t[0]), float(t[1]))

## After a boss has fallen and its record has been left to sit (Duel._finish): its elegy, once, carried on into the
## walk back (the walk's cue waits for it to end). Bosses with no elegy of their own: nothing changes.
const AFTERMATH := {"ashen_sentinel": "aftermath"}
func after_boss(foe_id: String) -> void:
	if AFTERMATH.has(foe_id) and ResourceLoader.exists("res://assets/audio/music/%s.ogg" % AFTERMATH[foe_id]):
		music(str(AFTERMATH[foe_id]), 3.0)

## Music for a duel (Duel), PT03. A boss's cue waits for the fight: the walk's music goes to silence as the meeting
## begins (the bell, the words before steel are said in the wind alone) and the boss cue comes in with the fight's
## first moment (the first `set_intensity("combat")`, which Duel sends only once the fight is on). An ordinary fight
## keeps the region's walk cue playing, opened up by the combat intensity, instead of cutting to the synthesised
## placeholder loops (combat_a/b, which share nothing with the generated cues): the road and its skirmishes are one
## piece of music, and the boss is the one change of cue. Where no region cue plays, the foe's track plays as before.
const FIGHT_KEEPS_REGION := true
var _fight_cue := ""            # a boss cue waiting for the fight to begin
var _fight_kept := false        # the region's cue was kept under an ordinary fight

func fight_music(preferred: String, fallback: String, boss: bool) -> void:
	var cue := preferred if ResourceLoader.exists("res://assets/audio/music/%s.ogg" % preferred) else fallback
	_fight_kept = false
	if boss:
		music("", 2.0)
		_fight_cue = cue
		return
	if FIGHT_KEEPS_REGION and (_music_name.begins_with("explore_") or one_shot_playing()):
		_fight_kept = true
		return
	music(cue)

## The fight is over (won, or ended by the story): a kept region cue plays on, anything else fades to silence.
func fight_over(fade: float = 2.5) -> void:
	_fight_cue = ""
	if _fight_kept:
		_fight_kept = false
		return
	music("", fade)

## A second track played in sync over the current one (boss phase intensity).
## Adaptive music: the same cue is opened up, held back or muffled as the fight changes.
## "explore" soft and distant · "combat" full · "danger" muffled, as if heard through blood.
## (PT03: "explore" was a 5.2 kHz low-pass; the walk now has a cue written for it, whose harp, flute and piano carry
## their brightness above that, so the walk only takes the very top off: 11 kHz.)
const INTENSITY := {"explore": [11000.0], "combat": [20000.0], "danger": [1500.0]}
var _intensity := ""
var _filter: AudioEffectLowPassFilter
func set_intensity(state: String, fade: float = 0.8) -> void:
	if _fight_cue != "" and (state == "combat" or state == "danger"):
		var cue := _fight_cue
		_fight_cue = ""
		music(cue, 0.4)           # the boss cue on the fight's first moment (see fight_music)
	if state == _intensity or not INTENSITY.has(state):
		return
	_intensity = state
	var idx := AudioServer.get_bus_index("Music")
	if idx < 0:
		return
	if _filter == null:
		_filter = AudioEffectLowPassFilter.new()
		_filter.cutoff_hz = 20000.0
		AudioServer.add_bus_effect(idx, _filter, 0)      # first on the bus (a dev level capture measures after it)
	create_tween().tween_property(_filter, "cutoff_hz", float(INTENSITY[state][0]), fade)

func current_music() -> String:
	return _music_name

func set_layer(track: String, fade: float = 1.2) -> void:
	if _layer_tween:
		_layer_tween.kill()
	_layer_tween = create_tween()
	if track == "":
		_layer_tween.tween_property(_layer, "volume_db", -60.0, fade)
		_layer_tween.tween_callback(_layer.stop)
		return
	var s := _stream("res://assets/audio/music/%s.ogg" % track, true)
	if s == null:
		return
	_layer.stream = s
	if _alog:
		alog("music_layer", track, "Music", -5.0)
	_layer.volume_db = -40.0
	_layer.play(_music[_music_i].get_playback_position())
	_layer_tween.tween_property(_layer, "volume_db", -5.0, fade)
	_layer_tween.parallel().tween_property(_music[_music_i], "volume_db", -14.0, fade)

func ambience(track: String) -> void:
	if track == _amb_name:
		return
	_amb_name = track
	if _alog:
		alog("ambience", track, "Ambience", _amb.volume_db)
	_amb.stop()
	if track != "":
		var s := _stream("res://assets/audio/amb/%s.ogg" % track, true)
		if s:
			_amb.stream = s
			_amb.volume_db = -8.0 + float(AMB_TRIM.get(track, 0.0))
			_amb.play()

