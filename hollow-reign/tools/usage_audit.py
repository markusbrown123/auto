#!/usr/bin/env python3
"""Token usage from local Claude Code session records (no network, no cost).

Reads a session transcript and its subagent transcripts and prints JSON totals by model, by agent type, by day, and
the largest agents. Tokens are NOT subscription percentages: the plan's weekly/5-hour meters are only shown by
Claude Code's /usage (or the status line where it exposes rate limits). Use this for relative comparisons only.

  python3 -B tools/usage_audit.py [SESSION_JSONL] [--since=YYYY-MM-DD] [--top=15]
Default session: the newest *.jsonl under ~/.claude/projects/*/.
"""
import glob, json, os, sys
from collections import defaultdict

def args():
    a = {"since": "", "top": 15, "path": ""}
    for s in sys.argv[1:]:
        if s.startswith("--since="): a["since"] = s[8:]
        elif s.startswith("--top="): a["top"] = int(s[6:])
        else: a["path"] = s
    if not a["path"]:
        c = glob.glob(os.path.expanduser("~/.claude/projects/*/*.jsonl"))
        a["path"] = max(c, key=os.path.getmtime)
    return a

def scan(path, since, seen):
    """Totals for one transcript. Assistant messages are de-duplicated by message id (streamed parts repeat usage)."""
    t = defaultdict(lambda: defaultdict(int))
    days = defaultdict(int)
    with open(path, errors="replace") as f:
        for line in f:
            if '"usage"' not in line:
                continue
            try:
                e = json.loads(line)
            except ValueError:
                continue
            m = e.get("message") or {}
            u = m.get("usage")
            if e.get("type") != "assistant" or not u or m.get("id") in seen:
                continue
            ts = e.get("timestamp", "")
            if since and ts[:10] < since:
                continue
            seen.add(m.get("id"))
            r = t[m.get("model", "?")]
            r["calls"] += 1
            r["input"] += u.get("input_tokens", 0)
            r["cache_write"] += u.get("cache_creation_input_tokens", 0)
            r["cache_read"] += u.get("cache_read_input_tokens", 0)
            r["output"] += u.get("output_tokens", 0)
            days[ts[:10]] += u.get("output_tokens", 0) + u.get("cache_creation_input_tokens", 0) + u.get("input_tokens", 0)
    return t, days

def add(dst, src):
    for k, v in src.items():
        for kk, vv in v.items():
            dst[k][kk] += vv

def addflat(dst, src):
    for v in src.values():
        for kk, vv in v.items():
            dst[kk] += vv

def main():
    a = args()
    seen = set()
    by_model = defaultdict(lambda: defaultdict(int))
    by_type = defaultdict(lambda: defaultdict(int))
    by_day = defaultdict(int)
    agents = []
    t, d = scan(a["path"], a["since"], seen)
    add(by_model, t); addflat(by_type["(main session)"], t)
    for k, v in d.items(): by_day[k] += v
    sub = os.path.join(a["path"][:-6], "subagents")
    for p in sorted(glob.glob(os.path.join(sub, "agent-*.jsonl"))):
        meta = {}
        try:
            meta = json.load(open(p[:-6] + ".meta.json"))
        except (OSError, ValueError):
            pass
        t, d = scan(p, a["since"], seen)
        if not t:
            continue
        add(by_model, t)
        addflat(by_type[meta.get("agentType", "?")], t)
        for k, v in d.items(): by_day[k] += v
        tot = sum(r["output"] + r["cache_write"] + r["input"] + r["cache_read"] for r in t.values())
        agents.append({"desc": meta.get("description", "")[:60], "type": meta.get("agentType", "?"),
                       "model": ",".join(t.keys()), "model_named": not meta.get("modelNotNamed", False),
                       "tokens": tot, "calls": sum(r["calls"] for r in t.values())})
    def flat(dd):
        out = {}
        for k, v in dd.items():
            r = dict(v)
            tot = r.get("input", 0) + r.get("cache_write", 0) + r.get("cache_read", 0)
            r["cache_hit"] = round(r.get("cache_read", 0) / tot, 3) if tot else 0
            out[k] = r
        return out
    agents.sort(key=lambda x: -x["tokens"])
    print(json.dumps({"session": os.path.basename(a["path"]), "since": a["since"] or "all",
                      "by_model": flat(by_model), "by_agent_type": flat(by_type),
                      "agents": len(agents), "agents_model_not_named": sum(1 for x in agents if not x["model_named"]),
                      "top_agents": agents[:a["top"]], "by_day_new_tokens": dict(sorted(by_day.items()))}, indent=1))

if __name__ == "__main__":
    main()
