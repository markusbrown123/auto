#!/usr/bin/env python3
"""Run on the owner's Mac (uses macOS's built-in `afconvert`). Cuts the pack takes listed in docs/sfx_picks.tsv out of
the purchased packs in art/sfx_src/ (git-ignored) into short, levelled game sounds in art/sfx_pack_cuts/, then commits
and pushes only that folder. The raw packs never leave the Mac.
    cd ~/Developer/auto && git pull --rebase --autostash && python3 hollow-reign/tools/sfx_cut.py [docs/sfx_picks_2.tsv]

One-shots: mixed to mono, trimmed to the sound (3 ms before it starts; the tail until it has fallen 50 dB), at most
2.5 s, peak -3 dBFS, 15 ms fade-out, 4 ms of silence in front (the game's PREROLL). Ambiences: kept in stereo,
at most 30 s, peak -6 dBFS, 1.5 s fades. Loops: the whole file untouched but for its level (peak -6 dBFS, at most
60 s), so a pack loop still loops cleanly. All 16-bit, 44.1 kHz WAV."""
import array, os, shutil, subprocess, sys, tempfile, wave

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SRC = os.path.join(ROOT, "art", "sfx_src")
OUT = os.path.join(ROOT, "art", "sfx_pack_cuts")
PICKS = os.path.join(ROOT, sys.argv[1] if len(sys.argv) > 1 else "docs/sfx_picks.tsv")
BRANCH = "claude/hollow-reign-game-dev-srhrwr"
RATE = 44100

def db(x):
	return 10 ** (x / 20.0)

def read16(path):
	w = wave.open(path, "rb")
	ch, sw, rate, n = w.getnchannels(), w.getsampwidth(), w.getframerate(), w.getnframes()
	assert sw == 2 and rate == RATE, "afconvert gave %d-byte samples at %d Hz" % (sw, rate)
	a = array.array("h", w.readframes(n))
	w.close()
	if sys.byteorder == "big":
		a.byteswap()
	return [[a[i] / 32768.0 for i in range(c, len(a), ch)] for c in range(ch)]

def write16(path, chans):
	n = len(chans[0])
	a = array.array("h", [0] * (n * len(chans)))
	for c, s in enumerate(chans):
		for i in range(n):
			a[i * len(chans) + c] = max(-32767, min(32767, int(round(s[i] * 32767))))
	if sys.byteorder == "big":
		a.byteswap()
	w = wave.open(path, "wb")
	w.setnchannels(len(chans))
	w.setsampwidth(2)
	w.setframerate(RATE)
	w.writeframes(a.tobytes())
	w.close()

def one_shot(chans):
	m = [sum(c[i] for c in chans) / len(chans) for i in range(len(chans[0]))]
	peak = max(abs(x) for x in m) or 1.0
	start = next(i for i, x in enumerate(m) if abs(x) > peak * db(-40))
	end = max(i for i, x in enumerate(m) if abs(x) > peak * db(-50)) + 1
	start = max(0, start - int(0.003 * RATE))
	end = min(end, start + int(2.5 * RATE))
	m = m[start:end]
	g = db(-3) / peak
	m = [x * g for x in m]
	f = min(len(m), int(0.015 * RATE))
	for i in range(f):
		m[len(m) - f + i] *= 1.0 - (i + 1) / f
	return [[0.0] * int(0.004 * RATE) + m]

def ambience(chans):
	chans = [c[: 30 * RATE] for c in chans[:2]]
	peak = max(max(abs(x) for x in c) for c in chans) or 1.0
	g = db(-6) / peak
	n = len(chans[0])
	f = min(n // 3, int(1.5 * RATE))
	out = []
	for c in chans:
		c = [x * g for x in c]
		for i in range(f):
			k = i / f
			c[i] *= k
			c[n - 1 - i] *= k
		out.append(c)
	return out

def loop(chans):
	chans = [c[: 60 * RATE] for c in chans[:2]]
	peak = max(max(abs(x) for x in c) for c in chans) or 1.0
	return [[x * db(-6) / peak for x in c] for c in chans]

def git(*args):
	return subprocess.run(["git"] + list(args), cwd=ROOT, check=True)

def main():
	if shutil.which("afconvert") is None:
		sys.exit("afconvert not found: run this on the Mac.")
	if not os.path.isdir(SRC):
		sys.exit("No %s folder." % SRC)
	if subprocess.run(["git", "check-ignore", "-q", "art/sfx_src/x.wav"], cwd=ROOT).returncode != 0:
		sys.exit("Stopping: art/sfx_src is not git-ignored here.")
	rows = [l.rstrip("\n").split("\t") for l in open(PICKS)][1:]
	os.makedirs(OUT, exist_ok=True)
	tmp = tempfile.mkdtemp()
	made, missing = 0, []
	for slot, kind, take, src in rows:
		path = os.path.join(SRC, src)
		if not os.path.isfile(path):
			missing.append(src)
			continue
		conv = os.path.join(tmp, "c.wav")
		subprocess.run(["afconvert", "-f", "WAVE", "-d", "LEI16@%d" % RATE, path, conv], check=True)
		chans = read16(conv)
		out = ambience(chans) if kind == "amb" else loop(chans) if kind == "loop" else one_shot(chans)
		write16(os.path.join(OUT, "%s_%s.wav" % (slot, take)), out)
		made += 1
		print("  %-20s take %s  <- %s" % (slot, take, os.path.basename(src)))
	shutil.rmtree(tmp)
	print("Cut %d of %d takes into %s" % (made, len(rows), OUT))
	if missing:
		print("Not found (%d):" % len(missing))
		for m in missing:
			print("  " + m)
	now = subprocess.run(["git", "rev-parse", "--abbrev-ref", "HEAD"], cwd=ROOT, capture_output=True, text=True).stdout.strip()
	if now != BRANCH:
		sys.exit("Not pushed: this checkout is on '%s', not '%s'." % (now, BRANCH))
	git("add", "art/sfx_pack_cuts")
	git("commit", "-q", "-m", "Pack sound takes cut for audition (%d takes; only these cuts, never the raw packs)" % made, "--", "art/sfx_pack_cuts")
	git("pull", "-q", "--rebase", "--autostash", "origin", BRANCH)
	git("push", "-q", "origin", BRANCH)
	print("Pushed. Tell Claude it is done.")

main()
