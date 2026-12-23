#!/usr/bin/env python3
"""fuzz.py BSH [--seconds N] [--seed N] [--parse] [--show N]

Writes random scripts from harmless pieces and runs them in bsh and bash, or with --parse mangles real scripts and only
compares whether `-n` accepts them. Prints the shortest scripts that differ. Run it where a shell with a mistake can do
no harm."""
import argparse
import glob
import os
import random
import resource
import shutil
import signal
import subprocess
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

A = argparse.ArgumentParser()
A.add_argument('bsh')
A.add_argument('--seconds', type=int, default=45)
A.add_argument('--seed', type=int, default=int(time.time()))
A.add_argument('--parse', nargs='*', help='mangle these files')
A.add_argument('--show', type=int, default=6)
A = A.parse_args()
BSH, BASH = os.path.abspath(A.bsh), shutil.which('bash')
ENV = {'PATH': '/usr/local/bin:/usr/bin:/bin', 'LC_ALL': 'C.UTF-8', 'TZ': 'UTC'}


class Gen:
    def __init__(s, seed): s.r = random.Random(seed); s.deep = 0

    def pick(s, *a): return s.r.choice(a)

    def name(s): return s.pick('a', 'b', 'c', 'x', 'y', 'arr', 'm', 'n')

    def lit(s): return s.pick('a', 'b', 'foo', 'x y', '*', '?', '[ab]', 'a*', '1', '2', '10', '-3', '0', '', ' ', 'a:b', ':', ' a  b ', 'A', 'é', 'aXbXc', '\\', "it's", '"', '$', '~', '#', 'a/b/c', '-n', '=', '!', '{', '}', '%', '-')

    def pat(s): return s.pick('a', '*', '?', '*b', 'a*', '[a-c]', '[!a]', '*X', 'X*', '[[:alpha:]]', '"*"', '\\*', '??', '*/', '/*', "'?'", '$x', '"$x"', '[a', '*:*')

    def param(s):
        n = s.pick(s.name(), s.name(), s.name(), '1', '2', '#', '?', '@', '*', 'arr[1]', 'arr[@]', 'arr[*]', 'm[k]', 'm[@]', 'arr[-1]', 'x')
        k = s.r.random()
        if k < .35: return '${%s}' % n
        if k < .4: return '${#%s}' % n
        if k < .6: return '${%s%s%s}' % (n, s.pick('-', ':-', '+', ':+', ':=' if n.isalpha() else ':-', '='if n.isalpha() else '-'), s.pick('d', '"d e"', '$y', "'q r'", '', 'a b', '*'))
        if k < .75: return '${%s%s%s}' % (n, s.pick('#', '##', '%', '%%'), s.pat())
        if k < .85: return '${%s%s%s/%s}' % (n, s.pick('/', '//', '/#', '/%'), s.pat(), s.pick('Z', '', '&', '$y', '"a b"', '\\&', '<&>'))
        if k < .93: return '${%s:%s}' % (n, s.pick('0', '1', ' -1', '1:1', '0:2', ' -2:1', '1:-1', '$n', 'n:1'))
        if k < .97: return '${%s%s}' % (n, s.pick('^', '^^', ',', ',,', '@Q', '@U', '@L', '@a'))
        return '${!%s}' % s.pick('x', 'y', 'arr[@]', 'm[@]', 'x*')

    def arith(s, d=0):
        k = s.r.random()
        if d == 0 and k > .9: return s.pick('n', 'c') + s.pick('=', '+=', '-=', '*=', '|=') + s.arith(1)
        if d > 2 or k < .35: return s.pick('1', '2', '7', '0', '10', 'n', 'x', 'c', '$n', '${n}', '$1', '0x1f', '010', 'arr[1]', '3')
        if k < .7: return s.arith(d + 1) + s.pick('+', '-', '*', '/', '%', '<', '>', '<=', '==', '!=', '&', '|', '^', '&&', '||', '<<', '>>', '**', ',', ' + ', ' - ') + s.arith(d + 1)
        if k < .8: return '(' + s.arith(d + 1) + ')'
        if k < .87: return s.pick('-', '!', '~', '+', ' - ') + s.arith(d + 1)
        if k < .9: return '(' + s.pick('n', 'c') + s.pick('=', '+=', '-=', '*=', '|=') + s.arith(d + 1) + ')'
        if k < .97: return s.pick('n++', 'n--', '++n', '--c')
        return s.arith(d + 1) + '?' + s.arith(d + 1) + ':' + s.arith(d + 1)

    def word(s):
        k = s.r.random()
        if k < .2: return s.pick('a', 'b', 'foo', '1', '2', '-x', 'a=b', 'x.c', '*', '?', '*.c', '[ab]*', 'd/*', '~', '\\*', '\\ ', 'a\\ b', 'é')
        if k < .35: return "'" + s.lit().replace("'", '') + "'"
        if k < .55: return '"' + s.r.choice(['', 'a ', ' ']) + s.inner() + s.r.choice(['', ' z', '\\$x', '\\"']) + '"'
        if k < .68: return '$' + s.pick(s.name(), s.name(), '1', '#', '@', '*', '?')
        if k < .82: return s.param()
        if k < .88: return '$((' + s.arith() + '))'
        if k < .93 and s.deep < 2: return '$(' + s.cmd() + ')'
        if k < .95: return s.pick('{a,b}', '{1..3}', 'x{a,b}y', '{a}', '{a,b', '{3..1}', '{a..c}', "{a,'b c'}")
        if k < .97: return s.pick("$'a\\tb'", "$'\\x41'", "$'it\\'s'")
        return s.word() + s.word()

    def inner(s): return s.pick('$' + s.name(), s.param(), '$@', '$*', '$1', '$((' + s.arith() + '))', '$(' + s.cmd() + ')' if s.deep < 2 else '', s.lit().replace('"', '').replace('\\', '').replace('$', '').replace('`', ''))

    def words(s): return ' '.join(s.word() for _ in range(s.r.randint(1, 3)))

    def test(s):
        k = s.r.random()
        if k < .3: return '[ %s %s %s ]' % (s.q(), s.pick('=', '!=', '-eq', '-lt', '-gt', '-ne'), s.q())
        if k < .4: return '[ %s %s ]' % (s.pick('-n', '-z', '-f', '-d', '-e', '!'), s.q())
        if k < .7: return '[[ %s %s %s ]]' % (s.word1(), s.pick('==', '!=', '=', '<', '>'), s.pat() if s.r.random() < .7 else s.word1())
        if k < .8: return '[[ %s =~ %s ]]' % (s.word1(), s.pick('^a', 'b$', '(a)(b)?', '[0-9]+', '$x', '"$x"', 'a.c'))
        if k < .9: return '((%s))' % s.arith()
        return '[[ %s %s ]]' % (s.pick('-n', '-z', '-f', '-d', '-v'), s.pick('x', 'y', '$x', '"$1"', 'd'))

    def q(s): return s.pick('"$%s"' % s.name(), '"%s"' % s.inner(), 'a', '1', '10', '""', '"$n"')

    def word1(s): return s.pick('$' + s.name(), '"' + s.inner() + '"', 'a', 'abc', '1', s.param())

    def cmd(s):
        s.deep += 1
        try: return s.cmd2()
        finally: s.deep -= 1

    def cmd2(s):
        k = s.r.random()
        if s.deep > 3: k *= .55
        if k < .25: return s.pick('echo', 'echo', "printf '<%s>'", "printf '[%s]\\n'", 'echo -n') + ' ' + s.words()
        if k < .35: return s.name() + s.pick('=', '=', '+=') + s.word()
        if k < .38: return s.pick('arr=(', 'arr+=(') + s.words() + ')'
        if k < .41: return s.pick('arr[%s]=%s' % (s.pick('0', '1', '5', 'n%7', '-1'), s.word()), 'm[%s]=%s' % (s.pick('k', '$x', '"a b"'), s.word()), 'unset "arr[1]"', 'unset x', 'unset arr', 'n=5')
        if k < .47: return s.test()
        if k < .5: return s.pick('true', 'false', ':', 'shift', 'set -- ' + s.words(), 'local z=1', 'return 3', 'break', 'continue', '(exit 4)', 'IFS=%s' % s.pick(':', ',', "''", "' '", 'X'), 'unset IFS', 'set -f', 'set +f', 'echo $? ${PIPESTATUS[@]}', 'f ' + s.words())
        if k < .55: return s.pick('read a b <<< ' + s.word(), 'read -r x <<< ' + s.word(), 'cat <<< ' + s.word(), 'declare -p x', 'eval ' + s.word(), 'cat f', "IFS=: read -ra arr <<< " + s.word(), 'echo ' + s.word() + ' >f', 'echo ' + s.word() + ' >>f', 'cat <f')
        if k < .62: return s.cmd() + s.pick(' && ', ' || ', '; ') + s.cmd()
        if k < .68: return s.cmd() + ' | ' + s.pick('cat', 'cat', 'while read -r l; do echo "<$l>"; done', '{ read a; echo "$a"; }', 'tr a-z A-Z', s.cmd())
        if k < .72: return '( ' + s.cmd() + ' )'
        if k < .75: return '{ ' + s.cmd() + '; }'
        if k < .81: return 'if %s; then %s; else %s; fi' % (s.test(), s.cmd(), s.cmd())
        if k < .87: return 'for %s in %s; do %s; done' % (s.pick('i', 'x'), s.words(), s.cmd())
        if k < .91: return 'case %s in %s) %s;; %s|%s) %s;; *) %s;; esac' % (s.word(), s.pat(), s.cmd(), s.pat(), s.pat(), s.cmd(), s.cmd())
        if k < .94: return 'i=0; while [ $i -lt 3 ]; do i=$((i+1)); %s; done' % s.cmd()
        if k < .97: return s.pick('! ', '') + s.cmd()
        return '{ %s; } %s' % (s.cmd(), s.pick('2>&1', '>f', '2>/dev/null', '>&2', '<f'))

    def script(s):
        out = ["touch a b.c x.c; mkdir d; touch d/a d/b; echo 'l1 w' >f; x=foo; y='a b'; n=2; arr=(one 'two 2' three); declare -A m=([k]=v); set -- p 'q r' s; f() { echo \"f:$#:$1\"; }"]
        for _ in range(s.r.randint(1, 4)): out.append(s.cmd())
        out.append('echo "end $? $x|$y|$n|${arr[@]}|$#"')
        return '\n'.join(out) + '\n'


def limits():
    resource.setrlimit(resource.RLIMIT_AS, (1 << 30, 1 << 30))
    resource.setrlimit(resource.RLIMIT_CPU, (4, 4))
    resource.setrlimit(resource.RLIMIT_CORE, (0, 0))
    resource.setrlimit(resource.RLIMIT_FSIZE, (4 << 20, 4 << 20))


def once(shell, text, flags=()):
    top = tempfile.mkdtemp(prefix='fzz')
    d = top + '/w'
    os.mkdir(d)
    open(top + '/s', 'w', encoding='utf-8', errors='surrogateescape').write(text)
    with open(top + '/o', 'wb') as o, open(top + '/e', 'wb') as e:
        p = subprocess.Popen(['bash', *flags, '../s'], executable=shell, cwd=d, env={**ENV, 'HOME': '/home/h'}, stdin=subprocess.DEVNULL, stdout=o, stderr=e, start_new_session=True, preexec_fn=limits)
        try: code = p.wait(timeout=6)
        except subprocess.TimeoutExpired:
            os.killpg(p.pid, signal.SIGKILL)
            p.wait()
            code = 'slow'
    o, e = open(top + '/o', 'rb').read(), open(top + '/e', 'rb').read().replace(top.encode(), b'TOP')
    f = open(d + '/f', 'rb').read() if os.path.isfile(d + '/f') else None
    left = sorted(os.listdir(d))
    shutil.rmtree(top, ignore_errors=True)
    if flags: return code if code in (0, 'slow') else 1
    return o, e, code, f, left


def mangle(r, text):
    lines = text.split('\n')
    a = r.randrange(len(lines))
    part = '\n'.join(lines[a:a + r.randint(1, 40)])
    for _ in range(r.randint(0, 3)):
        i = r.randrange(len(part) + 1)
        k = r.random()
        if k < .4: part = part[:i] + part[i + r.randint(1, 3):]
        elif k < .8: part = part[:i] + r.choice(['(', ')', '"', "'", '`', '$', '{', '}', ';', '&', '|', '<', '>', '\\', '\n', ' ', 'if ', 'fi\n', 'done\n', '$(', '${', '((', '[[ ', ' ]]', '<<E\n', 'case x in ', 'esac\n', '#', '!'])  + part[i:]
        else: j = r.randrange(len(part) + 1); part = part[:min(i, j)] + part[max(i, j):]
    return part + '\n'


def one(seed):
    if A.parse:
        r = random.Random(seed)
        text = mangle(r, open(r.choice(A.parse), errors='surrogateescape').read())
        return text, once(BASH, text, ('-n',)), once(BSH, text, ('-n',))
    text = Gen(seed).script()
    return text, once(BASH, text), once(BSH, text)


end, n, bad = time.time() + A.seconds, 0, []
with ThreadPoolExecutor(os.cpu_count()) as pool:
    while time.time() < end:
        for text, a, b in pool.map(one, range(A.seed + n, A.seed + n + 400)):
            n += 1
            if a != b and 'slow' not in (a if isinstance(a, tuple) else (a,)): bad.append((len(text), text, a, b))
bad.sort(key=lambda x: x[0])
for _, text, a, b in bad[:A.show]:
    print('=' * 80 + '\n' + (text if A.parse else '\n'.join(text.split('\n')[1:-2])))
    if A.parse: print('--- bash -n:', a, 'bsh -n:', b); continue
    for what, x, y in zip(('output', 'errors', 'code', 'f', 'files'), a, b):
        if x != y: print(f'--- {what}\n  bash {str(x)[:400]}\n  bsh  {str(y)[:400]}')
print(f'{n} scripts from seed {A.seed}, {len(bad)} differ')
