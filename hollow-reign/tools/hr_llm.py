#!/usr/bin/env python3
"""Runs one task on the LOCAL model (Ollama on this machine) and checks the result: the render worker's "llm" job.

    python tools/hr_llm.py TASK.json OUT_DIR GODOT_PATH        (run from hollow-reign/, by tools/hr_worker.py)

Never a paid or remote API: the only address used is 127.0.0.1:11434, and a model Ollama serves from its cloud
(name containing "cloud", or not stored on this disk) is refused. The task (tools/llm_tasks/*.json):
  id, mode "edit" | "answer" | "ctxtest", task (the instruction), context ["path" or "path:FROM-TO", ...],
  edit ["path", ...] (the only files the model may write, whole), checks [{"cmd": [...], "expect": "text",
  "timeout": s}, ...] ({godot} and {python} are filled in), attempts (default 3), num_ctx (default 16384),
  model (default qwen2.5-coder:14b).
Writes OUT_DIR/result.json (pass, attempts, seconds, tokens), answer.md or change.patch, and attempt logs.
"""
import json, os, re, subprocess, sys, time, urllib.request

URL = "http://127.0.0.1:11434"
SYSTEM = (
    "You work on Hollow Reign, a Godot 4.6 game in GDScript (Mobile renderer, iOS target) with Python tools. "
    "Godot 4 rules: typed GDScript 2.0 (`var x: int`, `func f() -> void`), `@export`, `@onready`, signals with "
    "`.connect(callable)`, `await` (never `yield`), `Input`/`InputEvent` classes as in Godot 4, screen y grows "
    "downward (an upward swipe has negative y). Match the existing code's style. Change nothing the task does not ask for.")
FUNC_FORMAT = ("\n\nThe file is long: reply with ONLY each edited or new function, whole, exactly like:\n<<<FUNC name\n"
               "func name(...) -> ...:\n\t...whole function...\n>>>END\n(for a function inside an inner class: <<<FUNC Class.name). "
               "A new member variable: <<<VAR\nvar x := 0\n>>>END (it is placed above the first edited function). "
               "Nothing else. The file: %s")
FORMAT = ("\n\nReply with each changed file IN FULL, nothing else, exactly like:\n<<<FILE path/from/project/root\n"
          "...the whole file...\n>>>END\nOnly these files may be written: %s")


# generated code is refused before it runs if it reaches for the network, the user's files, credentials or the system
DENY = re.compile(r"\b(socket|urllib|http\.client|requests|ftplib|smtplib|paramiko|winreg|ctypes|_winapi|os\.environ|getenv|"
                  r"expanduser|Path\.home|USERPROFILE|APPDATA|\.ssh|credential|keyring|OS\.execute|OS\.shell_open|"
                  r"OS\.create_process|HTTPRequest|HTTPClient|StreamPeerTCP|PacketPeerUDP|os\.system|rmtree|os\.remove|"
                  r"unlink|DirAccess\.remove|eval\(|exec\()")


def refused(text):
    m = DENY.search(text)
    return m.group(0) if m else ""


def api(path, body=None, timeout=1800):
    req = urllib.request.Request(URL + path, data=json.dumps(body).encode() if body is not None else None,
                                 headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.loads(r.read().decode())


def local_model(name):
    if "cloud" in name.lower():
        raise SystemExit("refused: %s is served from Ollama's cloud" % name)
    for m in api("/api/tags").get("models", []):
        if m.get("name") == name and int(m.get("size", 0)) > 10 ** 9:
            return
    raise SystemExit("refused: %s is not a model stored on this machine" % name)


def ctx_text(spec):
    parts = []
    for c in spec.get("context", []):
        path, _, rng = c.partition(":")
        lines = open(path, encoding="utf-8", errors="replace").read().splitlines()
        a, b = (int(x) for x in rng.split("-")) if rng else (1, len(lines))
        parts.append("### %s (lines %d-%d)\n%s" % (path, a, b, "\n".join(lines[a - 1:b])))
    return "\n\n".join(parts)


def put_funcs(path, reply):
    """Replaces whole functions (<<<FUNC name / Class.name) and inserts <<<VAR lines in a long file."""
    lines = open(path, encoding="utf-8").read().split("\n")
    first = None
    for name, body in re.findall(r"<<<FUNC\s+(\S+)\s*\n(.*?)\n>>>END", reply, re.S):
        cls, _, fn = name.rpartition(".")
        start = 0
        if cls:
            start = next(i for i, l in enumerate(lines) if re.match(r"class\s+%s\b" % re.escape(cls), l))
        i = next(j for j in range(start, len(lines)) if re.match(r"\s*(static\s+)?func\s+%s\s*\(" % re.escape(fn), lines[j]))
        ind = len(lines[i]) - len(lines[i].lstrip())
        e = i + 1
        while e < len(lines) and (not lines[e].strip() or len(lines[e]) - len(lines[e].lstrip()) > ind
                                  or lines[e].lstrip().startswith("#") and len(lines[e]) - len(lines[e].lstrip()) > ind):
            e += 1
        while e > i + 1 and not lines[e - 1].strip():
            e -= 1
        new = body.rstrip("\n").split("\n")
        bind = len(new[0]) - len(new[0].lstrip())
        new = [lines[i][:ind] + l[bind:] if l.strip() else l for l in new]
        lines[i:e] = new
        first = i if first is None else min(first, i)
    for body in re.findall(r"<<<VAR\s*\n(.*?)\n>>>END", reply, re.S):
        if body.strip() and body.strip() not in "\n".join(lines):
            at = first if first is not None else len(lines)
            lines[at:at] = body.strip().split("\n") + [""]
    open(path, "w", encoding="utf-8", newline="\n").write("\n".join(lines))
    return bool(re.search(r"<<<FUNC", reply))


def chat(spec, messages):
    t = time.time()
    r = api("/api/chat", {"model": spec.get("model", "qwen2.5-coder:14b"), "messages": messages, "stream": False,
                          "keep_alive": "2m",
                          "options": {"num_ctx": int(spec.get("num_ctx", 16384)), "temperature": 0.2}})
    return r["message"]["content"], {"secs": round(time.time() - t, 1), "prompt_tokens": r.get("prompt_eval_count", 0),
                                     "out_tokens": r.get("eval_count", 0)}


def run_checks(spec, godot):
    log = []
    for c in spec.get("checks", []):
        cmd = [x.replace("{godot}", godot).replace("{python}", sys.executable) for x in c["cmd"]]
        try:
            p = subprocess.run(cmd, capture_output=True, text=True, timeout=int(c.get("timeout", 600)))
            text = (p.stdout or "") + (p.stderr or "")
            ok = p.returncode == 0 and "SCRIPT ERROR" not in text and "Parse Error" not in text \
                and (c.get("expect", "") in text)
        except subprocess.TimeoutExpired:
            ok, text = False, "timed out"
        errs = [l for l in text.splitlines() if re.search(r"ERROR|Error|FAIL|Traceback|error:", l)][:25]
        log.append({"cmd": " ".join(c["cmd"]), "ok": ok, "errors": errs})
        if not ok:
            return False, log
    return True, log


def ctxtest(spec, out):
    rows, filler = [], open("src/ui/explore.gd", encoding="utf-8").read()
    for n in spec.get("sizes", [4096, 8192, 16384, 24576, 32768]):
        body = (filler * 8)[: int(n * 3.0)]          # roughly 0.75-0.85 of the window in tokens
        s = dict(spec, num_ctx=n)
        try:
            _, m = chat(s, [{"role": "user", "content": body + "\n\nIn one line: what file is this?"}])
            ps = subprocess.run(["ollama", "ps"], capture_output=True, text=True, timeout=20).stdout
            m.update({"num_ctx": n, "ollama_ps": ps.strip().splitlines()[-1] if ps.strip() else ""})
        except Exception as e:
            m = {"num_ctx": n, "error": str(e)[:200]}
        rows.append(m)
    json.dump({"id": spec.get("id"), "mode": "ctxtest", "rows": rows}, open(os.path.join(out, "result.json"), "w"), indent=1)


def main():
    spec, out, godot = json.load(open(sys.argv[1], encoding="utf-8")), sys.argv[2], sys.argv[3]
    os.makedirs(out, exist_ok=True)
    local_model(spec.get("model", "qwen2.5-coder:14b"))
    if spec.get("mode") == "ctxtest":
        return ctxtest(spec, out)
    edit = spec.get("edit", [])
    if spec.get("base_sha"):        # the task starts from an older version of the files it edits (a bug since fixed)
        if subprocess.run(["git", "merge-base", "--is-ancestor", spec["base_sha"], "HEAD"]).returncode != 0:
            raise SystemExit("refused: base_sha is not in this branch's history")
        subprocess.run(["git", "checkout", spec["base_sha"], "--", *edit], check=True)
    fmt = (FUNC_FORMAT if spec.get("reply") == "func" else FORMAT) % ", ".join(edit)
    prompt = ctx_text(spec) + "\n\n## Task\n" + spec["task"] + (fmt if spec.get("mode") == "edit" else "")
    messages = [{"role": "system", "content": SYSTEM}, {"role": "user", "content": prompt}]
    res = {"id": spec.get("id"), "mode": spec.get("mode"), "model": spec.get("model", "qwen2.5-coder:14b"),
           "num_ctx": spec.get("num_ctx", 16384), "attempts": [], "pass": False}
    t0 = time.time()
    for i in range(int(spec.get("attempts", 3))):
        reply, m = chat(spec, messages)
        open(os.path.join(out, "attempt%d.txt" % (i + 1)), "w", encoding="utf-8").write(reply)
        if spec.get("mode") != "edit":
            open(os.path.join(out, "answer.md"), "w", encoding="utf-8").write(reply)
            res["attempts"].append(m)
            res["pass"] = None          # graded by the coordinator
            break
        if spec.get("reply") == "func":
            try:
                files = [(edit[0], "")] if put_funcs(edit[0], reply) else []
            except StopIteration:
                files = []
            bad = []
        else:
            files = re.findall(r"<<<FILE\s+(\S+)\s*\n(.*?)\n>>>END", reply, re.S)
            bad = [f for f, _ in files if f not in edit]
        for f, body in files if spec.get("reply") != "func" else []:
            if f in edit:
                os.makedirs(os.path.dirname(f) or ".", exist_ok=True)
                open(f, "w", encoding="utf-8", newline="\n").write(body.rstrip("\n") + "\n")
        why = refused(reply) if spec.get("reply") == "func" else refused("\n".join(b for _, b in files))
        if why:
            ok, log = False, [{"error": "refused before running: the code uses %s (network, personal files, credentials "
                                         "or system calls are not allowed)" % why}]
        else:
            ok, log = (False, [{"error": "no file in the reply" if not files else "files outside the allowed list: %s" % bad}]) \
                if not files or bad else run_checks(spec, godot)
        m.update({"checks": log, "ok": ok})
        res["attempts"].append(m)
        if ok:
            res["pass"] = True
            break
        messages += [{"role": "assistant", "content": reply},
                     {"role": "user", "content": "The checks failed:\n%s\nFix it. Same reply format." % json.dumps(log)[:6000]}]
    if spec.get("mode") == "edit":
        d = subprocess.run(["git", "diff", "--", *edit], capture_output=True, text=True).stdout
        new = [f for f in edit if subprocess.run(["git", "ls-files", "--error-unmatch", f], capture_output=True).returncode]
        for f in new:
            if os.path.exists(f):
                d += "\n--- /dev/null\n+++ b/%s (new file)\n" % f + open(f, encoding="utf-8").read()
        open(os.path.join(out, "change.patch"), "w", encoding="utf-8").write(d)
    res["seconds"] = round(time.time() - t0, 1)
    res["local_tokens"] = sum(a.get("prompt_tokens", 0) + a.get("out_tokens", 0) for a in res["attempts"])
    json.dump(res, open(os.path.join(out, "result.json"), "w"), indent=1)


if __name__ == "__main__":
    main()
