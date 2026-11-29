#!/usr/bin/env python3
"""Archivist audition (owner approved ~1.5 credits, 2026-11-29): three flat, even preset voices from
docs/VOICE_CATALOG.json reading sentinel_memory_01 + 02 as one take on elevenlabs_v4 (about 0.46 credits each).
Light treatment only: a small room and loudness. Output marketing/audition/archivist_round/. One job at a time.
Nobody has listened to these."""
import json, os, subprocess, tempfile, time
CAT = json.load(open("docs/VOICE_CATALOG.json"))
LINE = "Record incomplete. Observer lost. Memory retained. ... Subject: gate sergeant. Forty-one years in service. Volunteered. Term promised: one winter."
OUT = "marketing/audition/archivist_round"
FX = "aecho=0.85:0.3:40|80:0.12|0.06,loudnorm=I=-18:TP=-2"
def hf(*a, timeout=150):
	r = subprocess.run(["higgsfield"] + list(a) + ["--json"], capture_output=True, text=True, timeout=timeout, stdin=subprocess.DEVNULL)
	try:
		return json.loads(r.stdout)
	except Exception:
		return {"error": (r.stderr or r.stdout)[-300:]}
for k, name in enumerate(["Knox", "Ines", "Xenia"], 1):
	path = "%s/archivist_%d_%s.mp3" % (OUT, k, name)
	if os.path.exists(path):
		continue
	v = CAT[name]
	f = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False)
	json.dump([{"text": LINE, "voice_id": v["id"], "voice_type": v.get("voice_type", "preset")}], f); f.close()
	out = hf("generate", "create", "elevenlabs_v4", "--dialogue", "@" + f.name, "--stability", "0.8")
	jid = out[0] if isinstance(out, list) and out and isinstance(out[0], str) else (out[0].get("id") if isinstance(out, list) and out else None)
	if not jid:
		print(name, "FAILED", out); continue
	url = ""
	for _ in range(75):
		j = hf("generate", "get", jid, timeout=60)
		if isinstance(j, dict) and j.get("status") == "completed" and j.get("result_url"):
			url = j["result_url"]; break
		if isinstance(j, dict) and j.get("status") in ("failed", "nsfw", "canceled"):
			break
		time.sleep(4)
	if not url:
		print(name, "no result", jid); continue
	raw = path + ".raw"
	subprocess.run(["curl", "-sS", "-m", "120", "-o", raw, url], check=True)
	subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-af", FX, "-ar", "44100", "-c:a", "libmp3lame", "-q:a", "3", path], check=True)
	os.remove(raw)
	print(k, name, "job", jid, flush=True)
