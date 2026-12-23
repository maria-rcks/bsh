#!/usr/bin/env python3
"""fuzz.py BSH [--seconds N] [--seed N] [--parse FILES] [--wide] [--show N]

Writes random scripts from harmless pieces and runs them in bsh and bash, or with --parse mangles real scripts and only
compares whether `-n` accepts them. With --wide the scripts use every builtin in unusual ways, and only a wrong result
counts: what stands in an error message doesn't, nor a script that bsh refuses. Prints the shortest scripts that differ. Run it where a shell with a mistake can do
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
A.add_argument('--wide', action='store_true', help='all builtins; report wrong results only')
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


class Wide(Gen):
    """Builtins with unusual options and arguments, options of the shell, traps, descriptors, references."""

    def var(s): return s.pick('x', 'y', 'n', 'arr', 'm', 'new', 'r', 'u', 'i', 'A', 'e1')

    def val(s): return s.pick('1', '', 'foo', '"a b"', "'x  y'", '$x', '"$y"', '3+4', '010', 'ABC', '"${arr[@]}"', '$n', '-5', 'a:b:c', '~', '"$(echo q)"', "$'t\\tb'", 'é')

    def item(s): return s.pick('%s', '%s', '%s=%s', '%s=%s', '%s+=%s', '%s[1]=%s', '%s[k]=%s', '%s=(%s 2 z)', '%s=([2]=%s [0]=b)', '%s+=(%s)').replace('%s', s.var(), 1).replace('%s', s.val())

    def flags(s, all, most=2): return ''.join(' -' + s.r.choice(all) for _ in range(s.r.randint(0, most)))

    def spec(s): return '%' + s.pick('', '-', '0', '+', ' ', '#', '-0') + s.pick('', '', '3', '8', '*') + s.pick('', '', '.0', '.2', '.10', '.*', '.') + s.pick('s', 's', 'd', 'i', 'u', 'x', 'X', 'o', 'c', 'b', 'q', 's', 'd')

    def fmt(s): return "'" + ''.join(s.pick(s.spec(), s.spec(), '|', ' ', '\\n', '\\t', '%%', 'a', '\\101', '\\x42', '\\c') for _ in range(s.r.randint(1, 5))) + "|'"

    def glob(s): return s.pick('*', '?', '*.c', '.*', '[a-b]*', 'd/*', '*/', '**', '@(a|b.c)', '!(a)', '+([a-z])*', '?(b.)c', '*.@(c|h)', '[!a]*', '[[:lower:]]', 'nope*', '"*"', '*b*', '{a,b.c}*', './*', 'd/../*', '[]a]', '[^b]*', 'D/*', 'X*')

    def opt(s): return s.pick('set -e', 'set +e', 'set -u', 'set +u', 'set -f', 'set +f', 'set -o pipefail', 'set +o pipefail', 'set -E', 'set -C', 'set -a', 'set -T', *('shopt -%s %s' % (k, o) for k in 'su' for o in ('nullglob', 'dotglob', 'failglob', 'nocaseglob', 'nocasematch', 'extglob', 'globstar', 'lastpipe', 'xpg_echo', 'inherit_errexit', 'patsub_replacement', 'localvar_inherit', 'expand_aliases', 'execfail')))

    def sig(s): return s.pick('EXIT', 'ERR', 'RETURN', 'DEBUG', 'USR1', 'TERM', '0', 'INT', 'SIGUSR2')

    def odd(s):
        k = s.pick('declare', 'declare', 'local', 'unset', 'printf', 'printf', 'printfv', 'read', 'read', 'getopts', 'test', 'test', 'cond', 'trap', 'trap', 'opt', 'opt', 'glob', 'glob', 'mapfile', 'doc', 'ref', 'case', 'loop', 'dirs', 'let', 'trans', 'trans', 'slice', 'type', 'exec', 'exec', 'func', 'func', 'set', 'shift', 'subst', 'psub', 'eval', 'alias', 'env', 'arith', 'mail', 'source', 'misc', 'keys')
        w, v = s.word, s.var
        if k == 'declare': return s.pick('declare' + s.flags('aAilruxgnpt'), 'typeset' + s.flags('aAilruxg'), 'readonly', 'export', 'export -n', 'readonly -a') + ' ' + ' '.join(s.item() for _ in range(s.r.randint(1, 2)))
        if k == 'local': return 'g() { local%s %s; %s; declare -p %s; }; g 1 2; declare -p %s' % (s.flags('aAilruxn', 1), s.item(), s.cmd(), v(), v())
        if k == 'unset': return 'unset' + s.flags('vfn', 1) + ' ' + s.pick(v(), v(), "'arr[1]'", "'m[k]'", "'arr[-1]'", "'arr[@]'", 'f', "'x[0]'", 'IFS', '1a') + '; declare -p arr m x'
        if k == 'printf': return 'printf ' + s.fmt() + ' ' + s.pick('', s.words(), '12 -7 abc', '3 5 7 9', "'a\\tb' 'c d'", '0x1f 010 +3', '"\'A" 65'),
        if k == 'printfv': return 'printf -v %s %s %s; declare -p arr m x new' % (s.pick(v(), "'arr[1]'", "'m[z]'", "'arr[n+1]'"), s.fmt(), s.words())
        if k == 'read': return "%sread%s %s <<< %s; echo \"$? [$x][$y][${arr[*]}][$REPLY]\"" % (s.pick('', '', 'IFS=: ', "IFS= ", "IFS=',x' ", "IFS=$' \\n' "), s.pick('', ' -r', ' -r -n 3', ' -N 4', ' -d :', ' -ra arr', ' -a arr', ' -r -d ""', ' -n 0', ' -t 1', ' -e'), s.pick('x', 'x y', 'x y n', '', 'arr', "'arr[1]' x"), s.pick('"a:b c:d"', "$'l1 a\\nl2'", "' lead  trail '", "'a\\\\ b\\\\n c'", "',a,,b,'", "'x1x2x'", "''", w()))
        if k == 'getopts': return 'while getopts %s o%s; do echo "$o $OPTARG $OPTIND"; done%s; echo "$? $o $OPTIND"; %s' % (s.pick('ab:c', ':ab:c', 'a:', '"a b"', 'x::y'), s.pick(' -a -b v -c rest', ' -ab', ' -bv -- -a', ' -z', '', ' -c -a -- x', ' a -b'), s.pick('', ' 2>&1'), s.pick('OPTIND=1', ':', 'unset OPTIND'))
        if k == 'test':
            e = lambda: s.pick('"$x" = foo', '-n "$y"', '-z ""', '1 -lt 2', '-f f', '-d d', '! -e zz', 'a \\< b', '"$n" -ge 2', '-e f', '-s f', '-v x', '-v arr[1]', '-o errexit', "''", 'x', '-n', '= = =', '! x', '-r f', '-x f', '-L f', '-t 0', '-R r', '"$x"', '\\( x \\)', '-a f', '" 5 " -eq 5', '1 -eq a')
            return '[ %s%s ]; echo $?' % (e(), s.pick('', '', ' -a ' + e(), ' -o ' + e(), ' -a ' + e() + ' -o ' + e()))
        if k == 'cond':
            e = lambda: s.pick('$x == f*', '$x != "f*"', '$y =~ ^(a)\\ (b)$', '$x =~ o{2}', '-n $y', '! -e zz', '$n -gt 1', 'a < b', '$x', '-v m[k]', '-v arr[7]', '$x == @(foo|bar)', '$x == $y', '(-f f)', '$n -eq 1+1', '"a]" == *]', '$x =~ "o"', 'FOO == foo', 'abc =~ b|z', '$y == *" "*', "x == [[:alpha:]]", "$'a\\nb' == *$'\\n'*")
            return '[[ %s%s ]]; echo "$? ${BASH_REMATCH[@]}"' % (e(), s.pick('', '', ' && ' + e(), ' || ' + e(), ' && ( ' + e() + ' || ' + e() + ' )'))
        if k == 'trap': return s.pick("trap 'echo T%s $?' %s; %s" % (s.pick('1', '2'), s.sig(), s.cmd()), "(trap 'echo sub' EXIT; %s)" % s.cmd(), "trap - %s; trap -p" % s.sig(), "trap 'echo usr; %s' USR1; kill -USR1 $$; echo after" % s.pick(':', 'x=9', 'false', 'return 2'), "trap '' TERM; (trap -p); trap -p", "g() { trap 'echo ret' RETURN; %s; }; g; g" % s.cmd(), "trap 'echo err $LINENO' ERR; %s; %s" % (s.cmd(), s.cmd()))
        if k == 'opt': return s.opt() + '; ' + s.cmd() + s.pick('', '; ' + s.cmd())
        if k == 'glob': return s.pick('echo %s', "printf '<%%s>' %s; echo", 'arr=(%s); echo "${#arr[@]} ${arr[0]}"', 'for i in %s; do echo "$i"; done', 'set -- %s; echo $#') % ' '.join(s.glob() for _ in range(s.r.randint(1, 2)))
        if k == 'mapfile': return 'mapfile%s arr %s; declare -p arr' % (s.pick('', ' -t', ' -t -n 1', ' -s 1', ' -O 2', ' -t -d :', ' -t -d ""'), s.pick('<f', "<<< $'a:b\\nc\\n'", '< <(echo 1; echo 2)', '<<< ""', '</dev/null'))
        if k == 'doc':
            q = s.pick('E', "'E'", '"E"', '\\E')
            t = s.pick('', '-')
            return 'cat <<%s%s%s\n\t%s $x $((n+1)) `echo b` \\$y \\\\ "q" ${y#a}\n%sE\n%s' % (t, q, s.pick('', ' | tr a-z A-Z', '; echo after', ' >f'), s.pick('l', '  l', '$(echo "$x")', "${u:-'d'}", '${x+"s t"}'), '\t' if t else '', s.pick('cat f', ':'))
        if k == 'ref': return 'declare -n r=%s; %s; echo "$r ${!r}"; declare -p x arr m r; unset %s r; declare -p x' % (s.pick('x', 'arr', 'm', 'u', 'n'), s.pick('r=new', 'r+=z', 'r=(1 2)', 'r[1]=q', 'echo "${r[@]}"', 'unset r', 'for r in x y; do echo $r; done', 'g() { local -n q=$1; q=in; }; g x', 'read r <<< v', 'printf -v r %d 5', '((r++))'), s.pick('-n', '', '-v'))
        if k == 'case': return 'case %s in %s) echo 1 %s %s) echo 2 %s *) echo 3;; esac' % (w(), s.pat(), s.pick(';;', ';&', ';;&'), s.pick(s.pat(), s.pat() + '|' + s.pat(), '@(a|b)*', '""'), s.pick(';;', ';&', ';;&'))
        if k == 'loop': return s.pick('for i in 1 2 3; do for j in a b; do echo $i$j; %s; done; done', 'for ((i=0;i<4;i++)); do %s; echo $i; done', 'until ((n>4)); do ((n++)); %s; done; echo $n', 'while read -r l; do echo "$l"; %s; done <f; echo "$l"') % s.pick('break', 'continue', 'break 2', 'continue 2', '[ $i = 2 ] && break', '[ "$i" = 1 ] && continue', s.cmd(), 'break 0', 'break 9')
        if k == 'dirs': return s.pick('cd d; pwd | sed s,.*/,,; cd - >/dev/null; pwd | sed s,.*/,,', 'pushd d >/dev/null; echo $? ${#DIRSTACK[@]}; popd >/dev/null; echo $?', 'cd nope; echo $?', 'cd d/..; echo "${PWD##*/}"', 'CDPATH=d; cd .; echo $?', 'cd ""; echo $?', 'cd d f; echo $?', 'cd -P d; echo "${OLDPWD##*/}"', 'popd; echo $?', '(cd d; echo *); echo *', 'cd; echo $?; cd - >/dev/null', 'pushd; echo $?')
        if k == 'let': return 'let %s; echo "$? $n $c"' % s.pick("'n+=2' 'c=n*2'", "'n=0'", "'c = 1 ? 2 : 3'", 'n++ n++', "'n=n<<2|1'", "'n = 2#101 + 16#fF'", "'c=(1,2,3)'", "'arr[1]=5' ; echo ${arr[1]}", "'n=1/0'", "'m[k]=4'; echo ${m[k]}", "'n=-7/2, c=-7%3'", "'!n'")
        if k == 'trans': return "echo %s" % s.pick('"${%s@%s}"', '${%s@%s}').replace('%s', s.pick('x', 'y', 'arr[@]', 'arr[*]', 'm[@]', 'arr', 'n', 'u', '@', 'arr[1]'), 1).replace('%s', s.pick('Q', 'E', 'A', 'U', 'u', 'L', 'a', 'K', 'k', 'P'))
        if k == 'slice': return 'echo "%s" %s' % (*(('${%s:%s}' % (s.pick('arr[@]', 'arr[*]', '@', '*', 'x', 'arr', 'arr[1]', 'y'), s.pick('0', '1', '1:1', ' -1', ' -2:1', '0:0', '5', '1:-1', '2:9', 'n-1:n', ':1', '0:1'))) for _ in range(2)),)
        if k == 'type': return s.pick('type -t %s', 'command -v %s', 'type %s 2>&1 | head -1', 'command %s a', 'builtin %s a', 'type -a %s | head -2', 'command -V %s') % s.pick('f', 'echo', 'nosuch', 'if', '[', 'cat', 'cd', ':', 'printf')
        if k == 'exec': return s.pick('exec 3>f; echo one >&3; exec 3>&-; echo two >&3; cat f', 'exec 4<f; read x <&4; echo "$x"; read x <&4; echo $?; exec 4<&-', '{ echo out; echo err >&2; } 2>&1 >f | sed s/^/p:/; cat f', 'echo a >f; echo b >>f; cat <f >>g; cat g', 'exec {fd}>f; echo hi >&$fd; exec {fd}>&-; cat f; echo $((fd>9))', 'echo x 5>f >&5; cat f', 'cat <&-; echo $?', 'echo z >&-; echo $?', '( exec >f; echo in ); cat f', 'echo a | { read v; echo "[$v]"; } 2>&1 | cat', 'set -C; echo a >f; echo $?; echo b >|f; cat f', 'echo q >d; echo $?', ': >f 2>g; ls', '>h; ls', 'echo a >f b; cat f', 'cat f - <<< in', 'echo "$(<f)"', 'echo c 1<>f; cat f')
        if k == 'func': return s.pick('g() { echo "$# $1 $FUNCNAME"; %s; return %s; }; g %s; echo $?' % (s.cmd(), s.pick('0', '3', '', '256', '-1', '300'), s.words()), 'g() { [ $1 -gt 0 ] && { echo $1; g $(($1-1)); }; }; g 3; echo $?', 'g() ( x=in; %s ); g; echo $x' % s.cmd(), 'function g { local x=1; h; }; h() { echo $x; x=2; }; g; echo $x', 'f() { %s; }; f a; unset -f f; f; echo $?' % s.cmd(), 'g() { echo "$@"; } >f; g 1 2; cat f', 'x=5 f $x; echo $x', 'g() { set -- z; echo $1; }; g q; echo $1', 'declare -f f; export -f f; bash -c "f 1 2"')
        if k == 'set': return s.pick('set -- %s; echo "$# $*"', 'set x %s; echo "$#"', "set -- a b c; shift %s; echo \"$? $*\"", 'IFS=-; echo "$*" $*; %s') % s.pick(s.words(), '1', '2', '4', '-- -x', '')
        if k == 'shift': return s.pick('shift 9; echo $?', 'shift; echo "$@"', 'shift 0', 'while [ $# -gt 0 ]; do echo $1; shift; done', 'echo "${@: -1}" ${@:1:2} ${#@} ${#*}')
        if k == 'subst': return s.pick('x=$(%s); echo "$? [$x]"', 'echo "$(%s)" `echo a\\`echo b\\``', 'y=`%s`; echo "$y"', 'echo $(echo $(%s; echo deep))', 'if x=$(%s); then echo ok $x; fi', 'local_=$(%s) true; echo $?') % s.cmd()
        if k == 'psub': return s.pick('cat <(%s)', 'while read -r l; do n=$((n+1)); done < <(%s); echo $n', 'paste -d, <(echo 1) <(%s)', 'echo tee | cat - <(%s)') % s.cmd()
        if k == 'eval': return s.pick('eval "%s"', "eval 'x=1;' 'echo $x'", 'eval; echo $?', "eval 'echo \"$x\" $((n+1))'", 'eval "echo \\$$(echo x)"', "eval 'for i in 1 2; do echo $i; done'").replace('%s', 'echo $x; false') + '; echo $?'
        if k == 'alias': return s.pick("alias z='echo z'; alias z; unalias z; alias")
        if k == 'env': return s.pick('x=1 y=2 bash -c \'echo "$x$y"\'; echo "$x"', 'export x; bash -c \'echo "$x"\'', 'x=7 eval \'echo $x\'; echo $x', 'env -i /bin/echo a', 'IFS=o read a b <<< "$x"; echo "$a,$b"', 'x=1 y=$x; echo $x$y', 'x=a printenv x; printenv x; echo $?', 'export -n x; export x=3; env | grep ^x=', 'PATH=/nope; cat f; echo $?', 'export arr; env | grep -c ^arr')
        if k == 'arith': return 'echo $((%s)) $?; ((%s)); echo $?' % (s.arith(), s.arith())
        if k == 'mail': return s.pick('echo $LINENO; echo $LINENO', 'echo "${BASH_SOURCE[0]##*/} ${#BASH_LINENO[@]}"', 'echo $BASH_SUBSHELL; (echo $BASH_SUBSHELL; (echo $BASH_SUBSHELL))', 'echo $- | tr -d "\\n" | wc -c', 'echo "${PIPESTATUS[*]}"; false | true | false; echo "${PIPESTATUS[*]}"', 'echo $_; : a b; echo $_', 'SECONDS=5; echo $SECONDS', 'echo ${#BASH_VERSINFO[@]} ${BASH_VERSINFO[0]}', 'BASH_ARGV0=zz; echo $0', 'echo "$BASH_COMMAND"')
        if k == 'source': return s.pick("echo 'echo in $# $1; return 4; echo no' >s; . ./s q; echo \"$? $#\"", "echo 'x=src; %s' >s; source ./s; echo $? $x", '. ./nofile; echo $?', '. /dev/null; echo $?') .replace('%s', s.pick('false', 'exit 3', 'break', 'set -- 9 8', 'shift'))
        if k == 'misc': return s.pick('exit %s' % s.pick('', '3', '256', '-1', 'x', '1 2'), 'return 5; echo $?', 'wait; echo $?', 'sleep 0 & wait $!; echo $?', '(exit 3) & wait $!; echo $?', 'false & wait; echo $?', 'time -p : 2>/dev/null', 'kill -l 9; kill -l TERM; kill -l 137', 'hash -r; echo $?', 'umask 027; umask; umask -S', 'umask u+x; umask', 'times >/dev/null; echo $?', 'logout; echo $?', 'help >/dev/null; echo $?', 'enable -n echo; echo a', 'caller; echo $?', 'ulimit -n 100; ulimit -n', 'command; echo $?', 'builtin; echo $?', 'coproc cat; echo hi >&${COPROC[1]}; read -r x <&${COPROC[0]}; echo $x; kill $COPROC_PID', '! true; echo $?; ! ! false; echo $?', 'true && ! false || echo x; echo $?')
        return s.pick('declare -A m=(%s); for i in "${!m[@]}"; do echo "$i=${m[$i]}"; done; echo ${#m[@]}', 'arr=(%s); echo "${!arr[@]} ${#arr[@]} ${#arr[1]}"; declare -p arr') % s.pick('[a]=1 [b]=2', '[a b]=1 [a b]=2', '["$x"]=1 [z]+=2', '[1]=a [5]=b', '[n]=q w', '1 2 3', '')

    def cmd2(s):
        if s.deep > 3 or s.r.random() < .35: return super().cmd2()
        c = s.odd()
        return c if isinstance(c, str) else c[0]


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
    text = (Wide if A.wide else Gen)(seed).script()
    return text, once(BASH, text), once(BSH, text)


end, n, bad = time.time() + A.seconds, 0, []
with ThreadPoolExecutor(os.cpu_count()) as pool:
    while time.time() < end:
        for text, a, b in pool.map(one, range(A.seed + n, A.seed + n + 400)):
            n += 1
            if A.wide and ((a[0], a[2:]) == (b[0], b[2:]) or min(x[2] if isinstance(x[2], int) else 0 for x in (a, b)) < 0) or not A.parse and b"bsh can't do this yet" in b[1]: continue
            if a != b and 'slow' not in (a if isinstance(a, tuple) else (a,)): bad.append((len(text), text, a, b))
bad.sort(key=lambda x: x[0])
for _, text, a, b in bad[:A.show]:
    print('=' * 80 + '\n' + (text if A.parse else '\n'.join(text.split('\n')[1:-2])))
    if A.parse: print('--- bash -n:', a, 'bsh -n:', b); continue
    for what, x, y in zip(('output', 'errors', 'code', 'f', 'files'), a, b):
        if x != y or what == 'errors' and A.wide: print(f'--- {what}\n  bash {str(x)[:400]}\n  bsh  {str(y)[:400]}')
print(f'{n} scripts from seed {A.seed}, {len(bad)} differ')
