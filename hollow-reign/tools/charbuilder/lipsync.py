#!/usr/bin/env python3
"""Character Builder: lip-sync cues for voiced lines.

    python3 tools/charbuilder/lipsync.py orren_intro_01 monarch_intro_01     # named lines
    python3 tools/charbuilder/lipsync.py --speaker orren                     # every voiced line of a speaker
    python3 tools/charbuilder/lipsync.py --all

Writes assets/audio/vo/<line_id>.lip.json next to the .ogg:
    {"duration": s, "method": "align" | "envelope", "cues": [[t, shape, gain], ...], "stress": [t, ...]}
shape is one of the 14 Meta visemes the builder exports ("" = mouth at rest); FaceDriver (src/chars/face_driver.gd)
blends between cues. Stress times are the loud vowels: the face nods and lifts its brows a little on them.

How: the text of the line (data/dialogue_v2.json, then data/dialogue.json) is force-aligned to the audio with
PocketSphinx (pip install pocketsphinx; BSD licence, runs offline, nothing is uploaded), phone by phone, and each
phone maps to a viseme. Words the dictionary lacks get a rough letter-to-sound guess. If the alignment fails (the
recording departs from the script), the line falls back to its loudness envelope: the jaw follows the syllables and
the vowel shape cycles, which reads as speech at conversation distance but does not close on the M, B and P.
Rhubarb Lip Sync would do the same job; its binaries could not be downloaded here, so it is not used.
"""
import sys, os, json, subprocess, re, argparse
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
VO = os.path.join(ROOT, "assets", "audio", "vo")
VIS = {"AA": "aa", "AH": "aa", "AW": "aa", "AY": "aa", "AE": "E", "EH": "E", "EY": "E", "IH": "I", "IY": "I", "Y": "I",
       "AO": "O", "OW": "O", "OY": "O", "UH": "U", "UW": "U", "W": "U", "ER": "RR", "R": "RR", "P": "PP", "B": "PP", "M": "PP",
       "F": "FF", "V": "FF", "TH": "TH", "DH": "TH", "T": "DD", "D": "DD", "K": "kk", "G": "kk", "NG": "kk", "HH": "kk",
       "CH": "CH", "JH": "CH", "SH": "CH", "ZH": "CH", "S": "SS", "Z": "SS", "N": "nn", "L": "nn"}
VOWELS = {"aa", "E", "I", "O", "U"}
G2P = [("tion", "SH AH N"), ("ough", "AO"), ("igh", "AY"), ("sh", "SH"), ("ch", "CH"), ("th", "TH"), ("ph", "F"), ("ck", "K"), ("qu", "K W"),
       ("ee", "IY"), ("ea", "IY"), ("oo", "UW"), ("ou", "AW"), ("ow", "OW"), ("ai", "EY"), ("ay", "EY"), ("oi", "OY"), ("au", "AO"),
       ("a", "AE"), ("b", "B"), ("c", "K"), ("d", "D"), ("e", "EH"), ("f", "F"), ("g", "G"), ("h", "HH"), ("i", "IH"), ("j", "JH"), ("k", "K"),
       ("l", "L"), ("m", "M"), ("n", "N"), ("o", "AA"), ("p", "P"), ("r", "R"), ("s", "S"), ("t", "T"), ("u", "AH"), ("v", "V"), ("w", "W"),
       ("x", "K S"), ("y", "IY"), ("z", "Z")]


def guess(word):
    out, i = [], 0
    while i < len(word):
        for k, v in G2P:
            if word.startswith(k, i):
                out.append(v)
                i += len(k)
                break
        else:
            i += 1
    return " ".join(out) or "AH"


def texts(line_id):
    base = re.sub(r"_(m|f)$", "", line_id)
    out = []
    for f in ("dialogue_v2.json", "dialogue.json"):
        p = os.path.join(ROOT, "data", f)
        if not os.path.exists(p):
            continue
        d = json.load(open(p))
        for src in (d.get("lines", {}), d):
            for k in (line_id, base):
                e = src.get(k) if isinstance(src, dict) else None
                if isinstance(e, dict) and e.get("text") and e["text"] not in out:
                    out.append(e["text"])
    return out


def speaker(line_id):
    for f in ("dialogue_v2.json", "dialogue.json"):
        p = os.path.join(ROOT, "data", f)
        if os.path.exists(p):
            d = json.load(open(p))
            e = d.get("lines", {}).get(line_id) or d.get(line_id)
            if isinstance(e, dict):
                return e.get("speaker", "")
    return ""


def pcm(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", "16000", "-f", "s16le", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.int16)


def envelope(x, hop=160):
    n = len(x) // hop
    e = np.sqrt((x[:n * hop].astype(np.float32).reshape(n, hop) ** 2).mean(1))
    k = np.ones(5) / 5
    e = np.convolve(e, k, mode="same")
    return e / max(float(np.percentile(e, 97)), 1.0)


def align(x, text):
    """[(phone, start s, duration s)] or None."""
    from pocketsphinx import Decoder
    words = re.findall(r"[a-z']+", text.lower().replace("’", "'"))
    if not words:
        return None
    dec = Decoder(samprate=16000, loglevel="FATAL")
    for w in set(words):
        if dec.lookup_word(w) is None:
            dec.add_word(w, guess(w.replace("'", "")), True)
    try:
        dec.set_align_text(" ".join(words))
        dec.start_utt(); dec.process_raw(x.tobytes(), full_utt=True); dec.end_utt()
        if dec.hyp() is None:
            return None
        dec.set_alignment()
        dec.start_utt(); dec.process_raw(x.tobytes(), full_utt=True); dec.end_utt()
        al = dec.get_alignment()
    except Exception as e:
        print("   alignment failed:", e)
        return None
    out = []
    for w in al:
        for ph in w:
            out.append((ph.name, ph.start / 100.0, ph.duration / 100.0))
    return out or None


def cues_from_phones(phones, env):
    cues, stress = [], []
    last = None
    for name, t, d in phones:
        v = VIS.get(re.sub(r"\d", "", name).upper(), "")
        a, b = int(t * 100), max(int(t * 100) + 1, int((t + d) * 100))
        loud = float(env[a:b].max()) if a < len(env) else 0.0
        if name.upper() in ("SIL", "+SPN+", "+NSN+") or v == "":
            shape, gain = "", 0.0
        else:
            shape = "viseme_" + v
            gain = round(float(np.clip(0.55 + 0.6 * loud, 0.45, 1.0)) if v in VOWELS else 0.9, 2)
            if v in VOWELS and loud > 0.8 and d > 0.07 and (not stress or t - stress[-1] > 0.45):
                stress.append(round(t + d * 0.3, 2))
        if shape == last and shape != "":
            continue
        # a consonant is reached slightly before it sounds
        cues.append([round(max(0.0, t - (0.02 if v not in VOWELS else 0.0)), 3), shape, gain])
        last = shape
    return cues, stress


def cues_from_envelope(env):
    cues, stress = [], []
    cyc = ["viseme_aa", "viseme_E", "viseme_O", "viseme_I", "viseme_aa", "viseme_U", "viseme_E"]
    k, was, t0 = 0, False, 0.0
    for i in range(1, len(env) - 1):
        t = i / 100.0
        on = env[i] > 0.12
        if on and env[i] >= env[i - 1] and env[i] > env[i + 1] and env[i] > 0.3 and t - t0 > 0.11:
            cues.append([round(t - 0.03, 3), cyc[k % len(cyc)], round(float(np.clip(0.4 + 0.6 * env[i], 0.4, 1.0)), 2)])
            cues.append([round(t + 0.06, 3), "viseme_nn", 0.6])
            if env[i] > 0.85 and (not stress or t - stress[-1] > 0.5):
                stress.append(round(t, 2))
            k += 1
            t0 = t
        if was and not on:
            cues.append([round(t, 3), "", 0.0])
        was = on
    return cues, stress


def make(line_id, force=False):
    ogg = os.path.join(VO, line_id + ".ogg")
    out = os.path.join(VO, line_id + ".lip.json")
    if not os.path.exists(ogg):
        print("no audio:", line_id)
        return False
    if os.path.exists(out) and not force:
        return True
    x = pcm(ogg)
    env = envelope(x)
    best = None
    for text in texts(line_id):
        ph = align(x, text)
        if ph:
            voiced = sum(d for n, t, d in ph if n.upper() != "SIL")
            # a sane alignment spends its phones where the sound is
            hit = np.mean([env[min(int((t + d / 2) * 100), len(env) - 1)] > 0.1 for n, t, d in ph if n.upper() != "SIL"])
            if best is None or hit > best[0]:
                best = (hit, ph, text)
    if best and best[0] > 0.6:
        cues, stress = cues_from_phones(best[1], env)
        method = "align"
    else:
        cues, stress = cues_from_envelope(env)
        method = "envelope"
    dur = round(len(x) / 16000.0, 3)
    cues.append([dur, "", 0.0])
    json.dump({"duration": dur, "method": method, "cues": cues, "stress": stress}, open(out, "w"), separators=(",", ":"))
    print("%-28s %5.2f s  %-8s %3d cues%s" % (line_id, dur, method, len(cues), "  (fit %.2f)" % best[0] if best else ""))
    return True


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("lines", nargs="*")
    ap.add_argument("--speaker")
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--force", action="store_true")
    a = ap.parse_args()
    ids = list(a.lines)
    if a.all or a.speaker:
        for f in sorted(os.listdir(VO)):
            if f.endswith(".ogg"):
                i = f[:-4]
                if a.all or speaker(i) == a.speaker or speaker(re.sub(r"_(m|f)$", "", i)) == a.speaker:
                    ids.append(i)
    for i in ids:
        make(i, a.force)


if __name__ == "__main__":
    main()
