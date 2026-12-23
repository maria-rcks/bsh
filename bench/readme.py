#!/usr/bin/env python3
"""readme.py RUN.json EARLIER.json: writes docs/numbers.md and .json, the picture (races.py) and the README's sentences
from two runs.

Every number comes from the first run. The second only says how much a row moves by itself: that is its noise. A test is
tied when bsh and the best other shell are no further apart than that. Only shells that answer like bash count."""
import html
import json
import os
import re
import statistics as st
import sys

import races

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
A, B = (json.load(open(f)) for f in sys.argv[1:3])
NAMES = ['bsh', 'bash', 'dash', 'ash', 'mksh', 'ksh93', 'zsh', 'yash', 'osh', 'brush', 'fish', 'nu']
CALLED = {'ash': 'BusyBox ash', 'osh': 'Oils', 'nu': 'nushell'}
# The picture in the README: tests that people know from daily use. At least one that bsh loses, if there is one.
SHOWN = [('start-up', 'one builtin', 'Start and print a word'), ('loops', 'while with', 'Count to 30,000'), ('reading', 'while read -r', 'Read 20,000 lines'),
         ('real scripts', 'ffmpeg', "List decoders with ffmpeg's configure"), ('programs', '/bin/true, 500', 'Run 500 programs'), ('programs', 'cat, head, wc', 'Call cat, grep, sed and others')]


def right(r):
    """The shells that gave bash's answer to all of a row, with their medians."""
    return {k: v['median'] for k, v in r['shells'].items() if v.get('same', 1) == v.get('of', 1)}


def fmt(v): return f'{v:,.0f}' if v >= 100 else f'{v:.1f}' if v >= 10 else f'{v:.2f}'


def times(x):
    x = max(x, 1 / x)
    return f'{x:,.0f}' if x >= 20 else f'{x:.1f}' if x >= 1.95 else f'{x:.2f}'


earlier = {(r['group'], r['name']): right(r) for r in B['rows']}
rows, count = [], {'won': 0, 'level': 0, 'lost': 0}
for r in A['rows']:
    now, old = right(r), earlier.get((r['group'], r['name']), {})
    # All shells take turns, so a slower machine slows them all. What counts is how far they moved against each other:
    # half of the others moved less than this between the two runs.
    moved = [now[k] / old[k] for k in now if k in old and k != 'bsh' and old[k]]
    noise = max(st.median([abs(m / st.median(moved) - 1) for m in moved]) if len(moved) > 2 else 0.05, 0.02)
    others = {k: v for k, v in now.items() if k != 'bsh'}
    best = min(others, key=others.get) if others else None
    if 'bsh' not in now: verdict, against = 'lost', "bsh doesn't give bash's answer"
    elif not best: verdict, against = 'won', 'nobody else'
    else:
        x = others[best] / now['bsh']
        verdict = 'level' if abs(x - 1) <= noise else 'won' if x > 1 else 'lost'
        word = ('faster', 'slower') if not r['group'].endswith('(KB)') else ('smaller', 'larger')
        against = f"tied with {CALLED.get(best, best)}" if verdict == 'level' else f"{times(x)}x {word[0] if x > 1 else word[1]} than {CALLED.get(best, best)}"
    count[verdict] += 1
    rows.append({**r, 'noise': noise, 'verdict': verdict, 'against': against, 'best': best})

total = len(rows)
line = f"Best of twelve shells in {count['won']} of {total} tests, tied in {count['level']}, behind in {count['lost']}."


def cell(r, k):
    v = r['shells'].get(k)
    if not v: return '–'
    t = fmt(v['median'])
    if v.get('same', 1) != v.get('of', 1): t += f" ({v['same']} of {v['of']} right)"
    elif v['median'] == min(right(r).values()): t = f'**{t}**'
    return t


esc = lambda s: s.replace('|', '\\|')
out = [f"""# The numbers

{line} Only shells that print exactly what bash prints count, and a dash means that one doesn't, or can't run the test at all.

{A['machine']}, {A['date']}, bsh at commit {A['commit']}. Medians of {A['rounds']} rounds, three for scripts of several seconds, with all shells in turn. Milliseconds, or KB where it says so; less is better, the best is bold. Everything ran twice: "noise" is how far half of the other shells moved against each other between the two runs, 2% at least, and results closer than that are tied.
"""]
g = None
for r in rows:
    if r['group'] != g:
        g = r['group']
        out.append(f"\n| {g} | " + ' | '.join(CALLED.get(k, k) for k in NAMES) + ' | bsh against the best other | noise |\n|---|' + '--:|' * len(NAMES) + '---|--:|')
    out.append(f"| {esc(r['name'])} | " + ' | '.join(cell(r, k) for k in NAMES) + f" | {r['against']} | {r['noise'] * 100:.0f}% |")
out.append('\n## Versions\n\n' + '\n'.join(f"- {CALLED.get(k, k)}: {v.strip()}" for k, v in A['versions'].items()))
out.append("""
bash, dash, BusyBox, mksh, ksh93, yash and zsh are Ubuntu 24.04's packages; `bench/shells.sh` fetches the others. zsh runs as `--emulate ksh`, brush, fish and nushell without their start-up files. fish and nushell have languages of their own and can run few of these tests.

## Repeat it

On Ubuntu 24.04, with nothing else running:

```sh
sudo apt-get install dash busybox-static mksh ksh yash zsh git make gcc perl
bench/shells.sh ~/opt; export PATH=~/opt/bin:$PATH
python3 bench/setup.py ~/work
python3 bench/run.py ~/work --bsh ./bsh --json one.json; python3 bench/run.py ~/work --bsh ./bsh --json two.json
python3 bench/readme.py two.json one.json
```
""")
os.makedirs(ROOT + '/docs', exist_ok=True)
open(ROOT + '/docs/numbers.md', 'w').write('\n'.join(out))

tests, kept = [], []
for group, start, title in SHOWN:
    r = next(r for r in rows if r['group'] == group and r['name'].startswith(start))
    v = right(r)
    # The eight fastest, with bash and bsh in any case.
    first = sorted(v, key=lambda k: (k not in ('bsh', 'bash'), v[k]))[:8]
    tests.append((title, 'ms', {{'ash': 'BusyBox', 'osh': 'Oils', 'nu': 'nushell'}.get(k, k): v[k] for k in first}))
    kept.append({'test': title, 'values': v, 'against': r['against'], 'verdict': r['verdict']})
assert not count['lost'] or any(t['verdict'] == 'lost' for t in kept), 'the picture has to show a test that bsh loses'
json.dump({'count': count, 'tests': kept, 'machine': A['machine'], 'date': A['date'], 'commit': A['commit']}, open(ROOT + '/docs/numbers.json', 'w'), indent=1)
for mode, svg in races.races('bsh', tests).items(): open(f'{ROOT}/docs/numbers-{mode}.svg', 'w').write(svg)
p = ROOT + '/README.md'
s = open(p).read()
block = f"""<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="{html.escape(races.words(tests))}" width="760">
</picture>

{line} bsh is behind where scripts call many small tools, which BusyBox has built in, in loading large files of functions, and in size, for example. A shell only counts in a test if it prints exactly what bash prints.
"""
s = re.sub(r'(<!-- numbers -->\n).*?(<!-- /numbers -->)', lambda m: m[1] + block + m[2], s, flags=re.S)
open(p, 'w').write(s)
print(line)
for r in rows:
    if r['verdict'] != 'won': print(f"{r['verdict']:5} {r['group']}: {r['name']}: {r['against']}")
