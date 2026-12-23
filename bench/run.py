#!/usr/bin/env python3
"""run.py DIR [--bsh FILE] [--rows REGEX] [--shells a,b] [--rounds N] [--json FILE] [--table FILE]

Runs every row of rows.txt in every shell, in turn on the same machine, and prints the medians. bash's output is the
measure: a shell that prints anything else in a row gets no time there. setup.py DIR comes first."""
import argparse, hashlib, json, os, platform, re, shutil, signal, statistics as st, subprocess, sys, time

A = argparse.ArgumentParser(); A.add_argument('dir'); A.add_argument('--bsh'); A.add_argument('--rows', default=''); A.add_argument('--shells')
A.add_argument('--rounds', type=int, default=7); A.add_argument('--json'); A.add_argument('--table'); A = A.parse_args()
HERE = os.path.dirname(os.path.abspath(__file__)); W = os.path.abspath(A.dir); D = W + '/data'; S = W + '/src'; T = W + '/work'
os.makedirs(T + '/bin', exist_ok=True)
SHELLS = {'bash': ['bash'], 'dash': ['dash'], 'ash': ['busybox', 'ash'], 'mksh': ['mksh'], 'ksh93': ['ksh93'], 'zsh': ['zsh', '--emulate', 'ksh'], 'yash': ['yash'], 'osh': ['osh']}
VERSION = {'bash': 'bash --version', 'dash': "dpkg-query -W -f '${Version}' dash", 'ash': 'busybox | head -1', 'mksh': "mksh -c 'echo $KSH_VERSION'", 'ksh93': "ksh93 -c 'echo ${.sh.version}'",
           'zsh': 'zsh --version', 'yash': 'yash --version', 'osh': 'osh --version'}
if A.bsh: SHELLS = {'bsh': [os.path.abspath(A.bsh)], **SHELLS}
if A.shells: SHELLS = {k: v for k, v in SHELLS.items() if k in A.shells.split(',') or k in ('bash', 'bsh')}
for k, v in list(SHELLS.items()):
    p = shutil.which(v[0])
    if not p: print('missing', k, file=sys.stderr); del SHELLS[k]; continue
    SHELLS[k] = [os.path.realpath(p) if k != 'ash' and k != 'osh' else p] + v[1:]
    # One path that starts the shell, for scripts that start themselves again.
    w = f'{T}/bin/{k}'
    if os.path.lexists(w): os.unlink(w)
    if len(v) == 1: os.symlink(SHELLS[k][0], w)
    else: open(w, 'w').write('#!/bin/sh\nexec ' + ' '.join(SHELLS[k]) + ' "$@"\n'); os.chmod(w, 0o755)
ENV = {'PATH': os.environ['PATH'], 'HOME': T, 'LC_ALL': 'C.UTF-8', 'TERM': 'dumb', 'D': D, 'S': S, 'W': T, 'TMPDIR': '/tmp', 'GIT_CONFIG_NOSYSTEM': '1'}
HWM = '\nwhile read -r k v u; do case $k in VmHWM:) echo $v;; esac; done </proc/$$/status\n'


def rows():
    out = []; cur = None
    for l in open(HERE + '/rows.txt'):
        if l.startswith('=== '):
            g, n, m = l[4:].rstrip('\n').split(' | ', 1)[0], *l[4:].rstrip('\n').split(' | ', 1)[1].rsplit(' | ', 1)
            cur = {'group': g, 'name': n, 'mode': m, 'text': ''}; out.append(cur)
        elif cur: cur['text'] += l
    return [r for r in out if re.search(A.rows, r['group'] + ' | ' + r['name'])]


def run(argv, cwd, env, limit=60):
    """Runs one command. Its output goes to a file, as in a log. Returns seconds, the output and the status."""
    o = os.open(T + '/out', os.O_RDWR | os.O_CREAT | os.O_TRUNC); e = os.open('/dev/null', os.O_RDWR); here = os.getcwd(); os.chdir(cwd)
    signal.signal(signal.SIGALRM, lambda *_: None)
    a = time.perf_counter_ns()
    pid = os.posix_spawnp(argv[0], argv, env, file_actions=[(os.POSIX_SPAWN_DUP2, e, 0), (os.POSIX_SPAWN_DUP2, o, 1), (os.POSIX_SPAWN_DUP2, e, 2), (os.POSIX_SPAWN_CLOSE, o), (os.POSIX_SPAWN_CLOSE, e)], setpgroup=0)
    signal.signal(signal.SIGALRM, lambda *_: os.killpg(pid, 9)); signal.alarm(limit)
    _, s = os.waitpid(pid, 0)
    b = time.perf_counter_ns(); signal.alarm(0); os.chdir(here)
    n = os.fstat(o).st_size; data = os.pread(o, n, 0); os.close(o); os.close(e)
    return (b - a) / 1e9, data, os.waitstatus_to_exitcode(s)


def cases(r, k):
    argv = SHELLS[k]; m, _, f = r['mode'].partition(':'); env = ENV
    if m == 'c': return [(argv + ['-c', r['text'].rstrip('\n')], T, env)]
    if m == 'lines':
        out = []; s = ''
        for l in open(HERE + '/oneliners.txt'):
            if l.startswith('== '): s = l[3:].strip()
            elif s == f: out.append((argv + ['-c', l.rstrip('\n')], W + '/project', env))
        return out
    p = f'{T}/row.sh'
    if m == 'mem': open(p, 'w').write((f'. {D}/{f}\n' if f else '') + r['text'] + HWM)
    elif f: p = f'{D}/{f}'
    elif m == 'real': env = {**env, 'SH': ' '.join(argv), 'SHPATH': f'{T}/bin/{k}'}; open(p, 'w').write(r['text']); return [(['dash', p], T, env)]
    else: open(p, 'w').write(r['text'])
    return [(argv + [p], T, env)]


def measure(r):
    want = None; res = {}
    for n in range(-1, A.rounds):  # the first round warms up and checks the answers
        for k in SHELLS if n < 0 else list(res):
            cs = cases(r, k); reps = 1
            if n >= 0 and len(cs) == 1 and res[k]['first'] < 0.004: reps = 15
            t = 0; outs = []
            for _ in range(reps):
                outs = []
                for c in cs:
                    s, o, x = run(*c, limit=5 if len(cs) > 1 else 60); t += s; outs.append((o, x))
            mem = r['mode'].startswith('mem')
            if n < 0:
                if k == 'bash': want = outs
                res[k] = {'first': t, 'outs': outs, 't': []}
            else: res[k]['t'].append(int(outs[0][0].split()[-1]) if mem else t / reps * 1000)
            if not mem and n >= 0 and k != 'x' and [h(o) for o in outs] != res[k]['hash'] and r['mode'].startswith('lines') is False: res[k]['odd'] = True
        if n < 0:
            for k in list(res):
                q = res[k]; o = q.pop('outs'); q['hash'] = [h(x) for x in o]; good = sum(a == b for a, b in zip(o, want))
                if r['mode'].startswith('mem'): ok = o[0][1] == 0 and o[0][0].strip().isdigit()
                elif r['mode'].startswith('lines'): q['same'] = good; q['of'] = len(want); ok = True
                else: ok = good == len(want)
                if not ok: del res[k]
    return {k: {'median': st.median(q['t']), 'min': min(q['t']), **({'same': q['same'], 'of': q['of']} if 'same' in q else {}), **({'odd': True} if q.get('odd') else {})} for k, q in res.items()}


def h(x): return hashlib.md5(x[0]).hexdigest() + str(x[1])


def size(k):
    p = SHELLS[k][0]; subprocess.run(['strip', '-o', T + '/stripped', os.path.realpath(p)]); return os.path.getsize(T + '/stripped') / 1024


def fmt(v): return f'{v:.0f}' if v >= 100 else f'{v:.1f}' if v >= 10 else f'{v:.2f}'


out = []; a = time.time(); names = list(SHELLS)
order = ['bash'] + [k for k in names if k != 'bash']; SHELLS = {k: SHELLS[k] for k in order}
for r in rows():
    m = measure(r); out.append({**{k: r[k] for k in ('group', 'name')}, 'shells': m})
    print(f"{r['group'][:14]:14} {r['name'][:44]:44}", *(f"{k} {fmt(m[k]['median']) if k in m else '-'}" for k in names), flush=True)
if not A.rows: out.append({'group': 'size (KB)', 'name': 'the program, stripped', 'shells': {k: {'median': size(k)} for k in names}})
ver = {k: subprocess.run(v, shell=True, capture_output=True, text=True).stdout.split('\n')[0] for k, v in VERSION.items() if k in SHELLS}
cpu = next((l.split(':')[1].strip() for l in open('/proc/cpuinfo') if l.startswith('model name')), '')
commit = subprocess.run(['git', '-C', HERE, 'rev-parse', '--short', 'HEAD'], capture_output=True, text=True).stdout.strip()
doc = {'date': time.strftime('%Y-%m-%d'), 'commit': commit, 'machine': f'{os.cpu_count()} processors, {cpu}, Linux {platform.release().split("-")[0]}', 'rounds': A.rounds, 'versions': ver, 'rows': out}
if A.json: json.dump(doc, open(A.json, 'w'), indent=1)
if A.table:
    with open(A.table, 'w') as f:
        f.write(f"# Every row, every shell\n\nMade by `bench/run.py` on {doc['date']}: {doc['machine']}, median of {A.rounds} rounds, all shells in turn. Milliseconds, or KB where it says so; "
                "less is better, the best is bold. A dash means the shell can't run the row or prints something else than bash.\n")
        g = None
        for r in out:
            if r['group'] != g: g = r['group']; f.write(f"\n| {g} | " + ' | '.join(names) + ' |\n|---|' + '--:|' * len(names) + '\n')
            m = r['shells']; full = [v['median'] for v in m.values() if v.get('same', 1) == v.get('of', 1)]; best = min(full) if full else 0
            cell = lambda k: '–' if k not in m else ('**%s**' if m[k]['median'] == best else '%s') % fmt(m[k]['median']) + (f" ({m[k]['same']} the same)" if m[k].get('same', 0) != m[k].get('of', 0) else '')
            f.write(f"| {r['name'].replace('|', chr(92) + '|')} | " + ' | '.join(cell(k) for k in names) + ' |\n')
        f.write('\n' + ', '.join(f'{k}: {v}' for k, v in ver.items()) + '\n')
print(f'{time.time() - a:.0f} s', file=sys.stderr)
