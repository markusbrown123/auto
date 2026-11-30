#!/usr/bin/env python3
"""summary.json + edges.json -> markdown tables per role (the appendix of docs/VOICE_SELECTION.md)."""
import json, os
S = json.load(open('summary.json')); E = json.load(open('edges.json'))
def path(r):
    fs = r['files']
    if len(fs) == 1: return '`%s`' % fs[0]
    return '`%s/` (%d files%s)' % (os.path.dirname(fs[0]), len(fs), ', `knight_f_*`' if 'designed_emotions' in fs[0] else ', `gen1_*_m`' if 'gen1_' in fs[0] else '')
cut = lambda r: '%d/%d' % (sum(1 for f in r['files'] if f in E and E[f]['tail_rel'] > -25), r['n'])
f = lambda v, d=1: '–' if v is None else ('%.*f' % (d, v))
def lab(r):
    if r['group'] == 'heroine_round1':
        return r['label'].split('_', 1)[1].replace('_', ' ')
    return r['label']
for role, title in [('f', 'Female heir'), ('m', 'Male heir'), ('father', 'Father')]:
    print('\n### %s\n' % title)
    print('| Candidate | Round | File(s) | f0 median Hz | Pitch range st | Pitch spread st | Between takes st | Syll/s | Artic. syll/s | Pause share | Longest pause s | Pauses ≥0.7 s per min | LUFS | LRA LU | True peak dBTP | Clipped | Noise floor dBFS | SNR dB | Cut endings | ASR log-prob |')
    print('|' + '---|' * 20)
    for r in S:
        if r['role'] != role: continue
        print('| %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %d | %s | %s | %s | %s |' % (
            lab(r), r['group'], path(r), f(r['f0'], 0), f(r['range_st']), f(r['sd_st']), f(r['between_st']), f(r['rate'], 2), f(r['artic'], 2),
            f(r['pause_frac'], 2), f(r['pause_max'], 2), f(r['long_per_min']), f(r['lufs']), f(r['lra']), f(r['tp']), r['clipped'],
            f(r['floor'], 0), f(r['snr'], 0), cut(r), f(r['logprob'], 2)))
