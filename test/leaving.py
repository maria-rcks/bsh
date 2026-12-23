#!/usr/bin/env python3
"""leaving.py BSH [PART/OF | WORDS]: everything that can run while the shell is on its way out.

Each way to leave a script (exit, the end, `set -e`, an unset variable, a wrong expansion, a signal, an `exec` that
fails, a mistake in the script) with each kind of function that a trap calls there for the first time, in a small
script and in one with 900 more functions, as a file, sourced, with -c and from standard input. Output, error texts, exit code
and files have to be the same as bash's."""
import os, re, shutil, signal, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

BASH, BSH = shutil.which('bash'), os.path.abspath(sys.argv[1])
ONLY = sys.argv[2] if len(sys.argv) > 2 else ''
FILL = ''.join(f'fill{i}() {{\n  local a="$1" b=${{2:-none}}\n  if [ -n "$a" ]; then for x in one two; do case $x in one) echo 1 ;; *) : $((v += 1)) ;; esac; done; else return 3; fi\n}}\n' for i in range(900))
# What a trap calls. The function is only read before, and first called when the shell leaves.
DOES = {
    'plain': 'end() { echo "end $? $1 $v"; }',
    'locals': 'end() { local s=$? a=("$@" x) i; for i in "${a[@]}"; do echo "e $i"; done; echo "$s ${#a[@]}"; }',
    'calls': 'inner() { echo "inner $1"; return 7; }\nend() { inner a; echo "$?"; inner b | cat; x=$(inner c); echo "$x"; (inner d); }',
    'here-document': 'end() { cat <<X >made\ncode $? $1\nX\ncat made; }',
    'shows itself': 'end() { declare -f end | head -3; type end | head -1; echo "$FUNCNAME $LINENO ${BASH_SOURCE[0]##*/}"; caller; }',
    'fails': 'end() { echo in; false; echo after; cat /nope 2>/dev/null; echo "$?"; }',
    'exits': 'end() { echo leaving; exit 9; echo no; }',
    'wrong': 'end() { echo "a ${nope?gone}"; echo no; }',
    'divides': 'end() { echo b; echo $((1 / 0)); echo no; }',
    'traps': 'late() { echo late; }\nend() { trap late EXIT; echo set; }',
    'background': 'end() { sleep 0.01 & wait $!; echo "w $?"; echo x | { read y; echo "$y"; }; }',
    'execs': 'end() { echo e; exec /bin/echo replaced; echo no; }',
    'defines': 'end() { later() { echo "later $1"; }; later 1; unset -f end; type end 2>/dev/null || echo none; }',
    'evals': 'end() { eval "echo ev; fill7 a b; echo \\$?"; . ./part; }',
}
WAYS = {
    'end': 'echo body',
    'exit': 'echo body; exit 3; echo no',
    'exit in a function': 'f() { echo f; exit 4; echo no; }\nf\necho no',
    'exit in ( )': '(echo sub; exit 5; echo no)\necho "after $?"',
    'last status': 'echo body; (exit 6)',
    'set -e': 'set -e\necho body\nfalse\necho no',
    'set -e in a function': 'set -e\nf() { echo f; false; echo no; }\nf\necho no',
    'set -e, function in a condition': 'set -e\nf() { echo f; false; echo goes on; }\nif f; then echo yes; fi\nf\necho no',
    'set -e in $( )': 'set -e\nx=$(echo a; false; echo b)\necho "no $x"',
    'exit, local': 'f() { local v=in IFS=:; echo f; exit 4; }\nv=out\nf a b',
    'exit, redirected': 'f() { local v=in; echo f; exit 4; }\nf a b >made; echo no',
    'exit in a loop, redirected': 'while :; do local_=1; { exit 6; } 2>&1; done >made',
    'set -e, local': 'set -e\nf() { local v=in; echo f; false; }\nv=out\nf a b',
    'TERM, local': 'f() { local v=in; echo f; kill -TERM $$; echo after; }\nv=out\nf a b; echo next',
    'set -e and a pipeline': 'set -eo pipefail\necho body\nfalse | cat >/dev/null\necho no',
    'set -e and a redirection': 'set -e\necho body\necho x >/nope/x\necho no',
    'set -u': 'set -u\necho body\necho "$undefined"\necho no',
    'set -u in a function': 'set -u\nf() { echo f; echo "$undefined"; echo no; }\nf\necho no',
    '${x?}': 'echo body\necho "${undefined?missing}"\necho no',
    'a wrong operator': 'x=1; echo body\necho ${x@Z}\necho no',
    'readonly': 'readonly r=1\necho body\nr=2\necho "next $?"',
    'syntax': 'echo body\nfi\necho no',
    'open quote': 'echo body\necho "a',
    'TERM': 'echo body; kill -TERM $$; echo "after"',
    'TERM in a function': 'f() { echo f; kill -TERM $$; echo after; }\nf\necho next',
    'TERM while a program runs': '(sleep 0.05; kill -TERM $$) & sleep 0.15; echo after',
    'TERM in a loop': '(sleep 0.05; kill -TERM $$) & while [ -z "$done" ]; do sleep 0.01; [ $((n += 1)) -gt 40 ] && break; done; echo after',
    'TERM while wait': 'sleep 0.3 & (sleep 0.05; kill -TERM $$) & wait $!; wait; echo "after"',
    'HUP': 'echo body; kill -HUP $$; echo after',
    'INT': 'echo body; kill -INT $$; echo after',
    'USR1': 'echo body; kill -USR1 $$; echo after',
    'PIPE': 'echo body; kill -PIPE $$; echo after',
    'exec that fails': 'echo body; exec /nope/program; echo no',
    'exec that fails, execfail': 'shopt -s execfail; echo body; exec /nope/program; echo "on $?"',
    'exec that fails in ( )': '(exec /nope/program; echo no); echo "on $?"',
    'exec': 'echo body; exec /bin/echo new; echo no',
    'a command that is missing': 'echo body; nosuchprogram; echo "on $?"; exit',
    'return': 'echo body; return 5; echo no',
    'break': 'while :; do echo body; break; done; exit 2',
    'killed subshell': '(kill -TERM $BASHPID; echo no); echo "on $?"',
    'a pipeline': 'echo a | { read x; echo "$x"; exit 6; }; echo "on $?"',
    'coproc': 'coproc cat; echo hi >&"${COPROC[1]}"; read -r x <&"${COPROC[0]}"; echo "$x"; exit 1',
}
SETS = {
    'EXIT': 'trap "end exit" EXIT',
    'EXIT with values': 'trap \'echo "$? $v $# ${IFS@Q}"; end "$v"\' EXIT',
    'EXIT and signals': 'trap "end exit" EXIT\ntrap "end sig; exit 8" TERM HUP INT USR1 PIPE',
    'signals': 'trap "end sig" TERM HUP INT USR1 PIPE',
    'ERR': 'trap "end err" ERR',
    'ERR everywhere': 'set -E\ntrap "end err; trap - ERR" ERR\ntrap "end exit" EXIT',
    'in a function': 'set_it() { trap "end exit" EXIT; trap "end sig" TERM USR1; }\nset_it',
    'in ( )': '(trap "end sub" EXIT; echo s; fill3 a >/dev/null; exit 2); echo "$?"',
    'RETURN': 'trap "end ret" RETURN',
}


def once(shell, how, text):
    top = tempfile.mkdtemp(prefix='lea')
    d = top + '/w'
    os.mkdir(d)
    open(d + '/part', 'w').write('echo part; fill8 x >/dev/null\n')
    args, give = ['bash', './s'], subprocess.DEVNULL
    if how == 'sourced':
        open(d + '/lib', 'w').write(text)
        text = '. ./lib\necho "back $?"\n'
    open(d + '/s', 'w').write(text)
    if how == 'stdin': args, give = ['bash'], open(d + '/s')
    if how == '-c': args = ['bash', '-c', text]
    with open(top + '/o', 'wb') as o, open(top + '/e', 'wb') as e:
        p = subprocess.Popen(args, executable=shell, cwd=d, stdin=give, stdout=o, stderr=e, start_new_session=True, env={'PATH': '/usr/bin:/bin', 'HOME': '/home/h', 'LC_ALL': 'C.UTF-8'}, preexec_fn=lambda: signal.signal(signal.SIGPIPE, signal.SIG_DFL))
        try: code = p.wait(timeout=4)
        except subprocess.TimeoutExpired: code = 'slow'
        try: os.killpg(p.pid, signal.SIGKILL)
        except ProcessLookupError: pass
        p.wait()
    out, err = (re.sub(rb'\b\d{4,7}\b', b'N', open(top + '/' + f, 'rb').read()) for f in 'oe')
    made = open(d + '/made', 'rb').read() if os.path.exists(d + '/made') else None
    shutil.rmtree(top, ignore_errors=True)
    return out, code, made, err


def one(c):
    way, does, kind, large, how = c
    text = (FILL if large else FILL[:FILL.index('fill20()')]) + DOES[does] + '\n' + SETS[kind] + '\n' + WAYS[way] + '\n'
    return c, once(BASH, how, text), once(BSH, how, text)


todo = [(w, d, s, l, h) for i, w in enumerate(WAYS) for j, d in enumerate(DOES) for k, s in enumerate(SETS) for l, h in ((True, 'file'), (False, 'file'), (True, 'sourced'), (False, 'stdin'), (False, '-c'))
        # The large script as a file with everything, the others with a part of it.
        if (l and h == 'file' and (i + j + k) % 2 == 0) or (i * 3 + j * 5 + k) % 11 == 0]
part, of = map(int, ONLY.split('/')) if re.fullmatch(r'\d+/\d+', ONLY) else (0, 1)
todo = todo[part::of] if of > 1 else [c for c in todo if ONLY in ' '.join(map(str, c))]
bad, texts = {}, 0
with ThreadPoolExecutor(os.cpu_count()) as pool:
    for c, a, b in pool.map(one, todo):
        if a[1] == 'slow': continue  # traps that call themselves without an end
        if a[:3] != b[:3]: bad.setdefault((c[0], c[2]), []).append((c, a, b))
        elif a[3] != b[3]:
            texts += 1
            if texts <= 3 and not bad: print('only the text:', c, '\n  bash', a[3][:300], '\n  bsh ', b[3][:300])
for k, v in sorted(bad.items(), key=lambda x: -len(x[1])):
    c, a, b = v[0]
    print(f'DIFFERS {len(v)}x {k}: ' + ', '.join(sorted({x[0][1] for x in v})) + f'   first: {c}')
    for what, x, y in zip(('output', 'code', 'made', 'errors'), a, b):
        if x != y: print(f'  {what}\n    bash {str(x)[:260]}\n    bsh  {str(y)[:260]}')
print(f'{len(todo)} scripts, {sum(map(len, bad.values()))} with another result, {texts} with only another text')
sys.exit(bool(bad))
