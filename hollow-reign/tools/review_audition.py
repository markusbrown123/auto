#!/usr/bin/env python3
"""Auditions from the owner's review (approved 2026-11-29, about 3 credits each): the Witness in a lighter, original
voice with subtle machine processing (not an imitation of any existing character), and the female knight in a
stronger, commanding voice. ElevenLabs v4 presets from docs/VOICE_CATALOG.json, one two-line take each. Raw takes kept
next to the processed ones; a take whose file exists is skipped, so a rerun never pays twice. Job ids are printed and
written to jobs.json in the output folder. Nobody has listened to these. Output marketing/audition/review_round/."""
import json, os, subprocess, tempfile, time
CAT = json.load(open("docs/VOICE_CATALOG.json"))
OUT = "marketing/audition/review_round"
os.makedirs(OUT, exist_ok=True)
W_TEXT = "Ah. At last. I had begun to suspect the dead were better company. ... So this is what became of the outer court. It had a grander name when it stood."
H_TEXT = "Three villages have fallen silent. Their names are struck from your records. ... You speak of people as though they were coin."
# the Witness: a little machine in the voice (a short metallic comb, a faint phaser, band-limited like a small speaker)
W_FX = "highpass=f=140,lowpass=f=9500,aecho=0.8:0.55:6|11:0.32|0.22,aphaser=in_gain=0.9:out_gain=0.9:delay=2:decay=0.3:speed=0.6,loudnorm=I=-18:TP=-2"
W_DRY = "highpass=f=90,loudnorm=I=-18:TP=-2"
H_FX = "highpass=f=70,aecho=0.9:0.3:35|70:0.06|0.03,loudnorm=I=-18:TP=-2"     # close and dry (the owner: too much echo)
TAKES = [("witness", "Miles", W_TEXT), ("witness", "Evan", W_TEXT), ("witness", "Skye", W_TEXT),
         ("heroine", "Karen", H_TEXT), ("heroine", "Linda", H_TEXT), ("heroine", "Vesper", H_TEXT)]
STAB = "0.6"
if "--round2" in os.sys.argv:
	# round 2 (owner, 2026-11-29, about 4 credits): none of round 1 chosen. The owner's references named real performers and
	# characters; they are NOT imitated. Cast for the qualities only: the Witness a warm, natural, mid-pitched male
	# companion, conversational and a little wry, a light machine shimmer; the female knight regal and composed, low-middle
	# and warm, calm measured authority. ElevenLabs presets (Inworld takes are about 2 credits each: over the approval).
	OUT = "marketing/audition/review_round2"
	os.makedirs(OUT, exist_ok=True)
	W_FX = "highpass=f=85,aecho=0.85:0.4:7|13:0.16|0.1,lowpass=f=11000,loudnorm=I=-18:TP=-2"
	TAKES = [("witness", "Holden", W_TEXT), ("witness", "Julian", W_TEXT), ("witness", "Landon", W_TEXT),
	         ("heroine", "Isabella", H_TEXT), ("heroine", "Helena", H_TEXT), ("heroine", "Livia", H_TEXT)]
	STAB = "0.5"
JOBS = OUT + "/jobs.json"
jobs = json.load(open(JOBS)) if os.path.exists(JOBS) else {}
def hf(*a, timeout=150):
	r = subprocess.run(["higgsfield"] + list(a) + ["--json"], capture_output=True, text=True, timeout=timeout, stdin=subprocess.DEVNULL)
	try:
		return json.loads(r.stdout)
	except Exception:
		return {"error": (r.stderr or r.stdout)[-300:]}
for k, (role, name, text) in enumerate(TAKES, 1):
	raw = "%s/%s_%d_%s_raw.mp3" % (OUT, role, k, name)
	if not os.path.exists(raw):
		jid = jobs.get(raw)
		if not jid:
			v = CAT[name]
			f = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False)
			json.dump([{"text": text, "voice_id": v["id"], "voice_type": v.get("voice_type", "preset")}], f); f.close()
			out = hf("generate", "create", "elevenlabs_v4", "--dialogue", "@" + f.name, "--stability", STAB)
			jid = out[0] if isinstance(out, list) and out and isinstance(out[0], str) else (out[0].get("id") if isinstance(out, list) and out else None)
			if not jid:
				print(name, "FAILED", out); continue
			jobs[raw] = jid
			json.dump(jobs, open(JOBS, "w"), indent=1)
		url = ""
		for _ in range(75):
			j = hf("generate", "get", jid, timeout=60)
			if isinstance(j, dict) and j.get("status") == "completed" and j.get("result_url"):
				url = j["result_url"]; break
			if isinstance(j, dict) and j.get("status") in ("failed", "nsfw", "canceled"):
				break
			time.sleep(4)
		if not url:
			print(name, "no result yet, job", jid); continue
		subprocess.run(["curl", "-sS", "-m", "120", "-o", raw, url], check=True)
	for tag, fx in ([("machine", W_FX), ("dry", W_DRY)] if role == "witness" else [("close", H_FX)]):
		p = "%s/%s_%d_%s_%s.mp3" % (OUT, role, k, name, tag)
		subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-af", fx, "-ar", "44100", "-c:a", "libmp3lame", "-q:a", "3", p], check=True)
	print(k, role, name, "job", jobs.get(raw), flush=True)
