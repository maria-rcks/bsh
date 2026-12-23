#!/usr/bin/env python3
"""fail.py BSH [PART/OF]: every expansion that can fail, in every place where a word can stand, then a line that uses
words of all kinds. Says where bsh crashes, and where it gives another result than bash. All of it takes six minutes on
eight processors; 1/6 to 6/6 are its parts."""
import os, re, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
BSH = os.path.abspath(sys.argv[1])
PART, OF = (int(v) for v in (sys.argv[2] if len(sys.argv) > 2 else '1/1').split('/'))
P = ['x', '1', '@', '*', '#', '?', '-', '$', '!', '0', '_', 'a[1]', 'a[@]', 'a[*]', 'm[k]', 'e', 'u', '9', 'a[9]']
FAIL = [f'${{{p}{s}}}' for p in P for s in (':1:-9', ':0:-99', ':1/0', ':0:1/0', '@Z', ':?', '?gone')] + \
       [f'${{!{p}{s}}}' for p in ('x', '1', 'u', 'e', '@', 'a[1]', '#') for s in ('', ':1:-9', '#a', ':-w')] + \
       ['$((1/0))', '$((1 2))', '${a[1/0]}', '${a[-9]}', '${#a[1/0]}', '${m[]}', '${a b}', '${x/$((1/0))/b}', '${x/b/${x:1:-9}}', '${x#${x:1:-9}}', '${x^^${x:1:-9}}', '${u:=${x:1:-9}}', '${x:+${x:1:-9}}', '${1:=w}', '$[1/0]', '$(echo ${x:1:-9})', '`echo ${x:1:-9}`', '${a[@]:1:-9}', '${@:1:-9}', '${*:1:-1}', '${x@Q}${x:1:-9}', '${r:=5}', '$((r=1))', '$((a[1/0]))', '$((08))', '$((x++))', '${a[@]#${x:1:-9}}', '${x:${x:1:-9}}']
PLACE = ['echo %s', 'echo "%s"', 'echo a%sb*', 'echo "a"%s', 'echo {a,%s}', 'y=%s', 'y="%s"', 'y+=a%s', 'a[%s]=1', 'a[1]=%s', 'a=(1 %s 2)', 'a=([%s]=1)', 'a=([1]=%s)', 'm[%s]=1', 'm=([%s]=v)', 'm=([k]=%s)', 'y=%s true', 'y=%s /bin/true', 'y=%s f', 'local_=%s eval :',
         '[[ %s ]]', '[[ -n %s ]]', '[[ -f %s ]]', '[[ -v %s ]]', '[[ %s == a ]]', '[[ a == %s ]]', '[[ a != %s ]]', '[[ a == b%s* ]]', '[[ a == "%s" ]]', '[[ a < %s ]]', '[[ %s > a ]]', '[[ a =~ %s ]]', '[[ %s =~ a ]]', '[[ 1 -eq %s ]]', '[[ %s -lt 1 ]]', '[[ a -nt %s ]]', '[[ ! ( a == %s || b == b ) ]]', '[[ b == b && a == %s ]]',
         '[ %s ]', '[ -n "%s" ]', '[ a = %s ]', 'test %s -eq 1', 'case %s in a) echo A;; *) echo B;; esac', 'case a in %s) echo A;; *) echo B;; esac', 'case a in b|%s|a) echo A;; *) echo B;; esac', 'case a in "%s"*) echo A;; esac', 'case a in b%s) echo A;; a) echo B;; esac',
         'for i in %s; do echo $i; done', 'for i in a %s b*; do echo $i; done', 'for ((i=%s;i<2;i++)); do echo $i; done', 'for ((i=0;i<%s;i++)); do echo $i; break; done', 'for ((i=0;i<2;i+=%s)); do echo $i; [ $i = 0 ] || break; done', 'if [[ a == %s ]]; then echo A; else echo B; fi', 'while [[ a == %s ]]; do echo A; break; done', 'until [[ a == %s ]]; do echo A; break; done', 'select i in %s; do echo $i; break; done <<< 1',
         'echo hi >%s', 'echo hi >"o%s"', 'cat <%s', 'echo hi 2>&%s', 'cat <<< %s', 'cat <<< "a%s"', 'cat <<X\na%s\nX', 'cat <<X | cat\n%s\nX', '/bin/echo %s', '/bin/echo a >%s', '/bin/cat <<< %s', '{ echo a; } >%s', '(echo a) >%s', 'f() { echo in; } >%s; f', 'exec 7>%s', 'exec {fd}>%s',
         'echo a | cat %s', 'echo %s | cat', 'echo a | [[ a == %s ]]', '(echo %s)', '([[ a == %s ]])', '{ [[ a == %s ]]; }', 'y=$(echo %s)', 'y=$([[ a == %s ]]; echo $?)', 'echo $(case a in %s) ;; esac)', 'cat <(echo %s)', 'echo %s & wait', '[[ a == %s ]] & wait', 'eval "[[ a == \\%s ]]"', 'eval echo %s', "trap '[[ a == %s ]]' EXIT",
         'f %s', 'f() { [[ a == %s ]]; echo in; }; f', 'f() { local y=%s; echo in; }; f', 'f() { local -a y=(%s); echo in; }; f', 'declare y=%s', 'declare -a y=(%s)', 'declare -i y=%s', 'declare "y[%s]=1"', 'export y=%s', 'readonly y=%s', 'unset "a[%s]"', 'printf "%%s\\n" %s', 'printf -v y %s', 'printf -v "a[%s]" x', 'read y <<< %s', 'read "a[%s]" <<< x', 'let y=%s', '((y=%s))', '((%s))', 'echo $((%s+1))', 'echo ${a[%s]}', 'echo ${x:%s}', 'echo ${x:0:%s}', 'echo ${x#%s}', 'echo ${x%%%%%s}', 'echo ${x/%s/b}', 'echo ${x/b/%s}', 'echo ${x//%s}', 'echo ${x^^%s}', 'echo "${x#"%s"}"', 'echo ${u:-%s}', 'echo ${u:=%s}', 'echo ${x:+%s}', 'echo ${u:?%s}', 'echo ${a[@]/%s/b}', 'echo ${@#%s}', 'echo "${a[@]%%%s}"', 'set -- %s; echo $#', 'shift %s', 'return %s', 'cd %s', 'kill -%s $$', 'mapfile -t y <<< %s', 'compgen -W "%s"', 'time echo %s', '! [[ a == %s ]]', '[[ a == %s ]] || echo or', '[[ a == %s ]] && echo and', 'coproc echo %s; wait', 'set -x; [[ a == %s ]]', 'set -x; case a in %s) ;; esac', 'set -x; echo %s', 'function g { case $1 in %s) echo A;; esac; echo in; }; g a']
AFTER = '''
echo "rc $?" "${x: -1}" ${x/b/Q}"c" "$@" ${a[@]:1} *.t
[[ $x == a* ]] && case $x in ab?) echo M;; esac; for i in "$x" $(echo s t); do echo -n "<$i>"; done; cat <<< "$x"; echo "${#a[@]} ${!m[@]} $y"
'''
HEAD = 'x=abc e= a=(one two "three four"); declare -A m=([k]=v); readonly r=1; set -- p "q r" s; f() { echo "f $#"; }\n'


def once(sh, t):
    d = tempfile.mkdtemp(prefix='kind'); open(d + '/z.t', 'w').close(); open(d + '/s', 'w').write(t)
    try:
        q = subprocess.run(['timeout', '5', sh, 's'], cwd=d, stdin=subprocess.DEVNULL, capture_output=True, env={'PATH': '/usr/bin:/bin', 'HOME': '/h', 'LC_ALL': 'C.UTF-8'})
        left = sorted(re.sub(r'\d{4,8}', 'N', x) for x in os.listdir(d))
        r = re.sub(rb'\d{4,8}', b'N', q.stdout.replace(d.encode(), b'D')), q.returncode, left, q.stderr.replace(d.encode(), b'D')
    finally: shutil.rmtree(d, ignore_errors=True)
    return r


def one(c):
    p, f = c; t = HEAD + p.replace('%s', f).replace('%%', '%') + AFTER; b = once(BSH, t)
    if b"can't do this yet" in b[3]: return c, None, b
    crash = b'blood trap' in b[3] or b[1] in (101, 132, 134, 136, 139)
    a = once('/usr/bin/bash', t)
    return c, a, b if not crash else (b[0], 'CRASH', b[2], b[3])


todo = [(p, f) for p in PLACE for f in FAIL][PART - 1::OF]
n = ref = 0
bad = {}
with ThreadPoolExecutor(os.cpu_count()) as pool:
    for c, a, b in pool.map(one, todo):
        n += 1
        if a is None: ref += 1; continue
        if b[1] == 'CRASH' or a[:3] != b[:3]: bad.setdefault((b[1] == 'CRASH', c[0]), []).append((c[1], a, b))
for (cr, p), v in sorted(bad.items(), key=lambda x: (not x[0][0], -len(x[1]))):
    print(('CRASH ' if cr else 'differs ') + f'{len(v)}x  {p!r}  with ' + ' '.join(x[0] for x in v[:9])); f, a, b = v[0]
    print('   bash', a[1], a[0][:150], a[2] if a[2] != b[2] else '', '\n   bsh ', b[1], b[0][:150], b[3][:140] if cr else '', b[2] if a[2] != b[2] else '')
print(f'{n} scripts, {ref} refused, {sum(len(v) for k, v in bad.items() if k[0])} crashes, {sum(len(v) for k, v in bad.items() if not k[0])} with another result')
sys.exit(any(k[0] for k in bad))
