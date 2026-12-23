#!/usr/bin/env python3
"""broken.py BSH [--seconds N] [--seed N] [--show N]: scripts with a mistake in them.

Takes sound pieces, damages them (a quote, `fi`, `done`, a bracket or the end of a here-document goes, comes twice or
stands in the wrong place) and runs them in bash and bsh: as a file, with -c, from standard input, sourced and by eval.
Every piece writes to a log, so what ran before the mistake shows. Output, exit code and all files have to be the same;
other error texts are only counted. RAN MORE marks the worst kind: bsh ran something that bash didn't."""
import argparse, collections, os, random, re, shutil, signal, subprocess, tempfile, time
from concurrent.futures import ThreadPoolExecutor

A = argparse.ArgumentParser()
A.add_argument('bsh')
A.add_argument('--seconds', type=int, default=45)
A.add_argument('--seed', type=int, default=int(time.time()))
A.add_argument('--show', type=int, default=8)
A.add_argument('--texts', action='store_true', help='show those where only the error text differs')
A = A.parse_args()
BASH, BSH = shutil.which('bash'), os.path.abspath(A.bsh)

PIECES = [
    'if [ "$x" = 1 ]; then\n  log if\nelif [ -n "$x" ]; then\n  log elif\nelse\n  log else\nfi',
    'for i in a "b c" $x; do\n  log "for $i"\ndone',
    'for ((i = 0; i < 2; i++)); do log "c$i"; done',
    'while read -r l; do\n  log "read $l"\ndone <in',
    'until [ -e made ]; do log until; >made; done',
    'case $x in\n  1|2) log one ;;\n  "a b") log ab ;;\n  *) log any ;;\nesac',
    'case "$x" in (a) log a ;; (1) log b ;& (z) log c ;; esac',
    'f() {\n  local v="$1"\n  log "f $v"\n  return 3\n}\nf x\nlog "rc $?"',
    'function g { log g; }; g',
    'cat <<EOF >h1\nx is $x\n$(log inner; echo sub)\nEOF\nlog heredoc',
    "cat <<'EOF' >h2\nraw $x `no`\nEOF\nlog raw",
    'cat <<-EOF >h3\n\tindented\n\tEOF\nlog dash',
    'cat <<A >h4; cat <<B >h5\none\nA\ntwo\nB\nlog two',
    'y=$(log sub; echo "a b")\nlog "y=$y"',
    'y=`log back; echo q`\nlog "y=$y"',
    'y=$(cat <<E\nin sub $x\nE\n)\nlog "$y"',
    'log "a $(echo "b $(echo c)") d"',
    '(log paren; x=9; exit 4)\nlog "after $? $x"',
    '{ log brace; x=5; } >b1\nlog "x=$x"',
    '[[ $x == 1 && ( -n $x || a < b ) ]] && log cond',
    '[[ abc =~ ^a(b)c$ ]] && log "m ${BASH_REMATCH[1]}"',
    '((x + 1 > 1)) && log arith',
    'log "$((x * (2 + 3))) ${x:-none} ${x/1/one}"',
    'a=(1 "2 3" $x)\nlog "${#a[@]} ${a[1]}"',
    'declare -A m=([k]=v ["a b"]=c)\nlog "${m[a b]}"',
    'echo one | while read l; do log "pipe $l"; done | cat',
    'log p1 && log p2 || log p3; log p4 & wait',
    'cat <(log ps; echo x) >p1',
    "log 'single $x' \"double '$x'\" $'esc\\'aped'",
    'log a \\\n  b',
    'trap \'log bye\' EXIT',
    'set -e\ntrue',
    '# a comment with "quotes and (brackets\nlog comment',
    'eval \'log "ev $x"\'',
    '. ./good\nlog sourced',
    'select i in p q; do log "sel $i"; break; done <in',
    'time log timed 2>/dev/null',
    'echo x >r1 2>&1; log redirected',
    'if true; then for i in 1 2; do case $i in 1) log n1 ;; *) log n2 ;; esac; done; fi',
    'h() { cat <<X\nbody $1\nX\n}\nh q >h6\nlog h',
]
TOKENS = re.compile(r'\$\(\(|\$\(|\$\{|\(\(|\)\)|\[\[|\]\]|<<-?|;;|&&|\|\||\b(?:if|then|elif|else|fi|for|in|do|done|while|until|case|esac|function|select|EOF|E|X|A|B)\b|["\'`(){}\[\];&|<>\\\n#]')
STRAY = ['"', "'", '`', '(', ')', '{', '}', '$(', '${', '((', '))', '[[ ', ' ]]', ';;', ';', '&', '|', '&&', '<', '>', '<<EOF\n', '\nEOF\n', '\\', '\n', ' if ', ' then ', ' fi ', ' do ', ' done ', ' case ', ' esac ', ' else ', '\nfi\n', '\ndone\n', '\nesac\n', '\n}\n', '\n)\n', '\nthen\n', ' in ', '#', '!', '$', '<(', '>&', ' ( ) ', '()']


def damage(r, t):
    for _ in range(r.choice([1, 1, 1, 2])):
        spots = [m.span() for m in TOKENS.finditer(t)]
        k = r.random()
        if not spots: return t
        a, b = r.choice(spots)
        if k < .5: t = t[:a] + t[b:]
        elif k < .6: t = t[:b] + t[a:b] + t[b:]
        elif k < .9: at = r.choice([a, b]); t = t[:at] + r.choice(STRAY) + t[at:]
        elif k < .95: t = t[:b]
        else: c, d = r.choice(spots); t = t[:a] + t[c:d] + t[b:]
    return t


def script(seed):
    r = random.Random(seed)
    body = '\n'.join(f'{p}\nlog {i}' for i, p in enumerate(r.sample(PIECES, r.randint(1, 4))))
    head = 'log() { echo "$*" >>log; echo "$*"; }\nx=1\nlog start\n'
    return r.choice(['file', 'file', 'file', '-c', 'stdin', 'source', 'eval', 'function']), head, damage(r, body) + r.choice(['\n', '\n', ''])


def once(shell, how, head, body):
    top = tempfile.mkdtemp(prefix='brk')
    d = top + '/w'
    os.mkdir(d)
    open(d + '/in', 'w').write('1\n2 b\n')
    open(d + '/good', 'w').write('log good\n')
    text, args, give = head + body, ['bash', '../s'], subprocess.DEVNULL
    if how in ('source', 'eval', 'function'):
        open(d + '/bad', 'w').write(body)
        text = head + {'source': '. ./bad\nlog "back $?"\n', 'eval': 'eval "$(cat bad)"\nlog "back $?"\n', 'function': 't() { . ./bad; log "in t $?"; }\nt || log no\nlog "back $?"\n'}[how]
    open(top + '/s', 'w').write(text)
    if how == '-c': args = ['bash', '-c', text]
    if how == 'stdin': args, give = ['bash'], open(top + '/s')
    with open(top + '/o', 'wb') as o, open(top + '/e', 'wb') as e:
        p = subprocess.Popen(args, executable=shell, cwd=d, stdin=give, stdout=o, stderr=e, start_new_session=True, env={'PATH': '/usr/bin:/bin', 'HOME': '/home/h', 'LC_ALL': 'C.UTF-8'})
        try: code = p.wait(timeout=6)
        except subprocess.TimeoutExpired: code = 'slow'
        try: os.killpg(p.pid, signal.SIGKILL)
        except ProcessLookupError: pass
        p.wait()
    files = {f: open(d + '/' + f, 'rb').read() for f in sorted(os.listdir(d)) if os.path.isfile(d + '/' + f)}
    out, err = (open(top + '/' + f, 'rb').read() for f in 'oe')
    shutil.rmtree(top, ignore_errors=True)
    # Process numbers, and what runs beside something else and may be faster or slower.
    out, *rest = (re.sub(rb'\b\d{5,7}', b'N', x) for x in (out, *files.values()))
    files = dict(zip(files, rest))
    if '<(' in body or '&' in body or '$!' in body:
        out = b'\n'.join(sorted(out.split(b'\n')))
        if 'log' in files: files['log'] = b'\n'.join(sorted(files['log'].split(b'\n')))
    return out, code, files, err.replace(top.encode(), b'TOP')


def one(seed):
    s = script(seed)
    return s, once(BASH, *s), once(BSH, *s)


def ran_more(a, b):
    """What the log or the output of bsh has and bash's hasn't, and files that only bsh made."""
    c = lambda x: collections.Counter((x[0] + b'\n' + x[2].get('log', b'')).split(b'\n'))
    return bool(c(b) - c(a)) or bool(set(b[2]) - set(a[2]))


end, n, bad, texts, wrong = time.time() + A.seconds, 0, [], [], 0
with ThreadPoolExecutor(os.cpu_count()) as pool:
    while time.time() < end:
        for s, a, b in pool.map(one, range(A.seed + n, A.seed + n + 400)):
            n += 1
            wrong += a[3] != b''
            if b"bsh can't do this yet" in b[3] or 'slow' in (a[1], b[1]): continue
            if a[:3] != b[:3]: bad.append((len(s[2]), s, a, b))
            elif a[3] != b[3]: texts.append((len(s[2]), s, a, b))
for _, (how, _, body), a, b in sorted(texts if A.texts else bad, key=lambda x: x[0])[:A.show]:
    print('=' * 60, how, 'RAN MORE' if ran_more(a, b) else '')
    print(body.rstrip('\n'))
    for what, x, y in zip(('output', 'code', 'files', 'errors'), a, b):
        if what == 'files': x, y = ({k: v for k, v in p.items() if q.get(k) != v} for p, q in ((x, y), (y, x)))
        if x != y or what == 'errors': print(f'--- {what}\n  bash {str(x)[:300]}\n  bsh  {str(y)[:300]}')
print(f'{n} scripts from seed {A.seed}, {wrong} with a message in bash, {len(bad)} with another result ({sum(ran_more(a, b) for _, _, a, b in bad)} ran more), {len(texts)} with only another text')
