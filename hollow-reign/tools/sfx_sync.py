#!/usr/bin/env python3
"""Puts the hit of every impact sound on its first frame. The game starts an impact on the frame of contact; several
pack takes (cut by tools/sfx_cut.py from 3 ms before the first sound of the take) carry 30 to 100 ms of quieter lead-in
before the actual strike (a blade's approach, a breath of room noise), so the strike was heard 2 to 6 frames after
the contact it belongs to. This trims that lead-in to KEEP seconds (faded in with a raised cosine) behind the game's
4 ms of silence (PREROLL), so the strike is heard within about 12 ms of the call. Files whose strike already comes
within LIMIT are left byte for byte as they are, so running it again changes nothing.

    python3 tools/sfx_sync.py [--dry]      # also run by tools/sfx_install.py after it installs the owner's picks

The strike is the first millisecond whose RMS is within 12 dB of the loudest millisecond of the file. Nobody has
listened to the result: what is removed is measured (its length and its level under the strike), not judged."""
import glob, os, re, sys, wave
import numpy as np

R = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SFX = R + "/assets/audio/sfx"
PREROLL = 0.004
KEEP = 0.006
LIMIT = 0.014           # strike no later than this from the file's start: leave it
# sounds the game starts on a contact frame (Sfx pools and the single parry_perfect), and body_fall (on landing)
POOLS = ["clash", "block", "parry", "guard_break", "hit_armor", "hit_flesh", "shield_hit", "body_fall", "step_stone",
	"step_grass", "step_metal", "parry_perfect"]
SINGLES = ["parry_perfect"]          # (the copy the game plays, parry_perfect_1, is in POOLS)


def rd(p):
	w = wave.open(p)
	assert w.getnchannels() == 1 and w.getsampwidth() == 2
	return np.frombuffer(w.readframes(w.getnframes()), dtype="<i2").astype(np.float64) / 32768.0, w.getframerate()


def wr(p, a, sr):
	w = wave.open(p, "wb")
	w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr)
	w.writeframes((np.clip(a, -1, 1) * 32767).round().astype("<i2").tobytes())
	w.close()


def strike(a, sr):
	h = sr // 1000
	e = np.array([np.sqrt(np.mean(a[i:i + h] ** 2)) for i in range(0, len(a) - h, h)])
	ed = 20 * np.log10(e + 1e-9)
	return int(np.argmax(ed >= ed.max() - 12.0)) * h, ed


def files():
	out = []
	for p in POOLS:
		out += sorted(f for f in glob.glob(SFX + "/%s_[0-9]*.wav" % p) if re.fullmatch(r"%s_\d+\.wav" % p, os.path.basename(f)))
	out += [SFX + "/%s.wav" % s for s in SINGLES if os.path.exists(SFX + "/%s.wav" % s)]
	return out


def main(dry=False):
	for f in files():
		a, sr = rd(f)
		s, ed = strike(a, sr)
		if s <= LIMIT * sr:
			print("%-20s strike at %5.1f ms: left as it is" % (os.path.basename(f), s / sr * 1000))
			continue
		k = int(KEEP * sr)
		cut = s - k
		lead_db = ed[int(PREROLL * 1000):cut * 1000 // sr].max() - ed.max() if cut * 1000 // sr > int(PREROLL * 1000) else -99
		body = a[cut:].copy()
		body[:k] *= 0.5 - 0.5 * np.cos(np.pi * np.arange(k) / k)
		out = np.concatenate([np.zeros(int(PREROLL * sr)), body])
		print("%-20s strike at %5.1f ms -> %4.1f ms (removed %5.1f ms of lead-in, loudest %5.1f dB under the strike)%s" % (
			os.path.basename(f), s / sr * 1000, (PREROLL + KEEP) * 1000, (cut - int(PREROLL * sr)) / sr * 1000, lead_db, " [dry]" if dry else ""))
		if not dry:
			wr(f, out, sr)


if __name__ == "__main__":
	main("--dry" in sys.argv)
