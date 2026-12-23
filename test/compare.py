#!/usr/bin/env python3
"""compare.py BSH FILE... [--jobs N] [--show N] [-k REGEX] [--sh]

Runs every case of the files in bsh and in bash, each in an empty folder of its own, and compares output, errors, exit
code and the files left behind. A case is everything between two lines that begin with `### `. Each gets 10 seconds.
Run it only where a shell with a mistake can do no harm."""
import argparse
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

A = argparse.ArgumentParser()
A.add_argument('bsh')
A.add_argument('files', nargs='+')
A.add_argument('--jobs', type=int, default=os.cpu_count())
A.add_argument('--show', type=int, default=8)
A.add_argument('--sh', action='store_true', help='as sh, beside bash called sh')
A.add_argument('-k', default='')
A = A.parse_args()
BSH = os.path.abspath(A.bsh)
BASH = shutil.which('bash')
HERE = os.path.dirname(os.path.abspath(__file__))
ENV = {'PATH': '/usr/local/bin:/usr/bin:/bin', 'LC_ALL': 'C.UTF-8', 'TERM': 'dumb', 'TZ': 'UTC', 'HERE': HERE}


def cases():
    for f in A.files:
        name, text = '', []
        for line in open(f, encoding='utf-8', errors='surrogateescape'):
            if line.startswith('### '):
                if text: yield f'{os.path.basename(f)}: {name}', ''.join(text)
                name, text = line[4:].strip(), []
            else: text.append(line)
        if ''.join(text).strip(): yield f'{os.path.basename(f)}: {name}', ''.join(text)


def once(shell, text):
    # The folders have names of one length, so that messages and tables can be compared.
    top = tempfile.mkdtemp(prefix='cmp')
    d = top + '/w'
    os.mkdir(d)
    open(top + '/s', 'w', encoding='utf-8', errors='surrogateescape').write(text)
    p = subprocess.Popen(['sh' if A.sh else 'bash', '../s'], executable=shell, cwd=d, env={**ENV, 'HOME': d}, stdin=subprocess.DEVNULL,
                         stdout=subprocess.PIPE, stderr=subprocess.PIPE, start_new_session=True)
    try:
        o, e = p.communicate(timeout=10)
        code = p.returncode
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)
        o, e = p.communicate()
        code = 'too slow'
    left = {}
    for r, ds, fs in os.walk(d):
        for f in fs:
            q = os.path.join(r, f)
            try: left[os.path.relpath(q, d)] = open(q, 'rb').read() if os.path.isfile(q) else None
            except OSError: left[os.path.relpath(q, d)] = 'unreadable'
        for f in ds: left[os.path.relpath(os.path.join(r, f), d) + '/'] = None
    fix = lambda b: re.sub(rb'\b\d{3,7}\b(?= (Killed|Terminated|Aborted|Segm|Hangup))', b'PID', b.replace(top.encode(), b'TOP'))
    shutil.rmtree(top, ignore_errors=True)
    return fix(o), fix(e), code, left


def one(c): return c, once(BASH, c[1]), once(BSH, c[1])


todo = [c for c in cases() if re.search(A.k, c[0])]
bad = 0
with ThreadPoolExecutor(A.jobs) as pool:
    for c, a, b in pool.map(one, todo):
        if a == b: continue
        bad += 1
        if bad > A.show:
            print('DIFFERS', c[0])
            continue
        print('=' * 100 + f'\nDIFFERS {c[0]}\n{c[1].rstrip()[:1200]}')
        for what, x, y in zip(('output', 'errors', 'exit code', 'files'), a, b):
            if x == y: continue
            text = lambda v: v.decode(errors='replace')[:900] if isinstance(v, bytes) else str(v)[:900]
            print(f'--- {what}, bash:\n{text(x)}\n--- {what}, bsh:\n{text(y)}')
print(f'{len(todo) - bad} of {len(todo)} the same')
sys.exit(bad > 0)
