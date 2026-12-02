class_name FoeProfile
extends RefCounted
## Behaviour profiles (in testing). A foe's `profile` in data/bosses.json (tools/gen_bosses.py, PROFILES) is its own
## way of fighting: move list, temper, spacing, combo grammar (feints, delayed blows, punishes), what it does about
## each defence, its openings, its posture or breath, its phases, and the counter it teaches. It is data only: the
## rules that read it are in DuelSim (`prof`, greed, wind, reach, stop_thrust, poise_from, feints, quiet phases).
##
## Off by default: Phone Test 03 plays the roster as it was. On with `--newfoes` (`--oldfoes` forces it off), or the
## Settings > In testing toggle once it exists (`Game.settings.new_foes`, requested from the RPG and UI workstreams).

## Keys a profile replaces on the foe. Anything else in it (temper, teaches, counter) is description, kept as `profile`.
const KEYS := ["hp", "armor", "poise", "poise_regen", "press", "idle", "patience", "adapt", "punish", "greed",
	"greed_punish", "break_time", "wind", "reach", "stop_thrust", "poise_from", "traits", "footwork", "phases"]

static func enabled() -> bool:
	var argv := OS.get_cmdline_user_args()
	if argv.has("--oldfoes"):
		return false
	return argv.has("--newfoes") or bool(Game.settings.get("new_foes", false))

## The foe as the duel should fight it: with its profile laid over it when profiles are on, else as stored.
static func foe(id: String) -> Dictionary:
	var f: Dictionary = Db.foes[id]
	return apply(f) if enabled() else f

## A copy of `f` with its profile laid over it ({} profile, or a generational variant built from a profiled foe:
## returned unchanged, since a variant's numbers are scaled from the stored foe).
static func apply(f: Dictionary) -> Dictionary:
	var p = f.get("profile")
	if not (p is Dictionary) or f.get("variant", false):
		return f
	var out: Dictionary = f.duplicate(true)
	for k: String in KEYS:
		if p.has(k):
			out[k] = p[k].duplicate(true) if (p[k] is Dictionary or p[k] is Array) else p[k]
	for k: String in p.get("rig", {}):
		out.rig[k] = p.rig[k]
	out["profiled"] = true
	return out

## The Chapter I roster the profiles were written for (the Courtyard's road and its guardian).
const CHAPTER_I := ["hollow_soldier", "banneret", "pike_sergeant", "rampart_brute", "gate_colossus", "ashen_sentinel"]
