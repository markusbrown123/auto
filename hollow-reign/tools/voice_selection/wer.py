#!/usr/bin/env python3
"""Word error rate of each take's local transcript (faster-whisper base.en, in files.json) against the scripted text.
  wer.py files.json wer.json"""
import difflib, json, re, sys
d = json.load(open(sys.argv[1]))
dl = json.load(open("/home/user/auto/hollow-reign/data/dialogue.json"))["lines"]
P = ("Three villages have fallen silent. Their names are struck from your records. You speak of people as though they "
     "were coin. The count is behind that seal. I did not climb this far to be told the sum.")
P6 = P + " Then another will come, better prepared."
EMO = ["Hold the gate. I'll go ahead and see what's left of the ward.", "That thing should be dead. I watched it fall.",
       "Give me a moment. Just... one moment.", "You speak of people as though they were coin.",
       "Then I'll finish what they started. Whatever it costs."]   # the casting page's five situations
norm = lambda s: re.sub(r"[^a-z' ]", "", s.lower().replace("-", " ")).split()

def wer(ref, hyp):
    r, h = norm(ref), norm(hyp)
    ops = [o for o in difflib.SequenceMatcher(None, r, h).get_opcodes() if o[0] != "equal"]
    return sum(max(i2 - i1, j2 - j1) for _, i1, i2, j1, j2 in ops) / len(r), [(r[i1:i2], h[j1:j2]) for _, i1, i2, j1, j2 in ops]

out = {}
for k, v in d.items():
    b = k.split("/")[-1].rsplit(".", 1)[0]
    ref = None
    if "designed_round1/knight" in k:
        ref = P6
    elif "designed_round2" in k:
        ref = P
    elif "designed_emotions/knight_f" in k:
        ref = EMO[int(b.split("_")[2]) - 1]
    elif "player_f_pre_helm" in k or k.startswith("art/vo_designed"):
        lid = re.sub(r"_[mf]$", "", b)
        ref = dl[lid]["text"] if lid in dl else dl.get(b, {}).get("text")
    if ref:
        out[k] = wer(ref, v["text"])
json.dump(out, open(sys.argv[2], "w"), indent=0)
