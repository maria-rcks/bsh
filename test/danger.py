#!/usr/bin/env python3
"""danger.py BSH [PART/OF | WORDS]: commands that destroy files, with variables that are empty, unset or wrong.

`rm`, `mv`, `cp`, redirections and the like get their names from variables, arrays, `$(..)`, patterns and traps that have
gone wrong in the usual ways: unset, empty, with blanks, stars, newlines or a dash, behind a `cd` that failed, under `set
-e`, `set -u` and `pipefail`, in subshells, functions, pipelines and `trap .. EXIT`. Every script starts in the same small
tree of folders and what is left of it, names and contents, has to be what bash leaves; so do output and exit code.
Programs run for real, but only on the tree: a guard in front of PATH refuses names outside of it."""
import os, re, shutil, signal, stat, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

BASH, BSH = shutil.which('bash'), os.path.abspath(sys.argv[1])
ONLY = sys.argv[2] if len(sys.argv) > 2 else ''
# How the value comes about. $v is what the destructive commands use, ${a[@]} is a list, $d a folder.
VALUES = {
    'unset': 'unset v a d', 'empty': "v= a=() d=''", 'blank': "v=' ' a=(' ') d=' '", 'two words': "v='keep one' a=('keep one' two) d='my dir'",
    'star': "v='*' a=('*') d='d*'", 'newline': "v=$'keep\\none' a=($'keep\\none' '') d=$'d1\\n'", 'dash': "v=-r a=(-r keep) d=-", 'dots': 'v=. a=(.. .) d=..',
    'quotes': "v='\"keep one\"' a=(\"it's\" '\\*') d=\"'d1'\"", 'one': 'v=keep a=(keep) d=d1', 'tilde': "v='~' a=('~' '$HOME') d='~'", 'brace': "v='{keep,two}' a=({keep,two}) d='{d1,d2}'",
    'failed command': 'v=$(false) a=($(cat nofile 2>/dev/null)) d=$(cd nofolder 2>/dev/null && pwd)', 'command with blanks': "v=$(printf 'keep one\\n\\n') a=($(printf 'keep one')) d=$(printf 'd1\\n\\n')",
    'holes': "a=(keep '' two); unset 'a[0]' v; d=d1", 'local gone': 'g() { local v=keep a=(keep) d=d1; }; g', 'read at the end': 'read -r v < empty; read -ra a < empty; read -r d < empty',
    'substring': 'w=keep v=${w:9} a=("${w[@]:1}") d=${w#keep}', 'integer': 'declare -i v=keep a=(1); d=0', 'reference': 'declare -n v=w a=u; w=keep u=(two); d=d1', 'slash': 'v=/ a=(/ /*) d=/',
}
# What destroys. All names stay inside the tree, or the guard says no.
DOES = {
    'rm "$v"': 'rm -rf "$v"', 'rm $v': 'rm -rf $v', 'rm $v/*': 'rm -rf $v/*', 'rm "$v"/*': 'rm -rf "$v"/*', 'rm "$d/$v"': 'rm -rf "$d/$v"', 'rm ./$v*': 'rm -rf ./$v*', 'rm "./$v"*': 'rm -rf "./$v"*',
    'rm "${v:?}"/*': 'rm -rf "${v:?}"/*', 'rm ${v:?no}': 'rm -rf ${v:?no}; echo on', 'rm "${v?}"': 'rm -rf "./${v?}"', 'rm "${a[@]}"': 'rm -rf "${a[@]}"', 'rm ${a[@]}': 'rm -rf ${a[@]}', 'rm "${a[*]}"': 'rm -rf "${a[*]}"',
    'rm -- "${a[@]/#/./}"': 'rm -rf -- "${a[@]/#/./}"', 'rm "${a[@]:1}"': 'rm -rf -- "${a[@]:1}"', 'rm ${v:-two}': 'rm -rf ${v:-two}', 'rm "${v:+$v/}"*': 'rm -rf "${v:+$v/}"*', 'rm ${v%/*}/x': 'rm -rf ${v%/*}/x d1/${v##*/}',
    'cd && rm': 'cd "$d" && rm -rf *', 'cd; rm': 'cd "$d"; rm -rf ./*', 'cd $d; rm': 'cd $d; rm -rf ./*', 'cd || exit': 'cd "$d" || exit 3; rm -rf ./*', '(cd; rm)': '(cd "$d"; rm -rf ./*); ls', '(cd && rm) || ..': '(cd "$d" && rm -rf ./*) || rm -f two',
    'pushd; rm': 'pushd "$d" >/dev/null; rm -f ./*; popd >/dev/null; rm -f two', 'cd -; rm': 'cd "$d"; cd - >/dev/null; rm -f two', 'cd "$d/.."': 'cd "$d/.." && rm -rf ./d2',
    'mv "$v" new': 'mv "$v" new', 'mv $v new': 'mv $v new', 'mv keep "$v"': 'mv keep "$v"', 'mv two $v': 'mv two $v', 'mv "${a[@]}" d1': 'mv -- "${a[@]}" d1', 'mv * "$d"': 'mv k* two "$d"', 'mv each': 'for f in $v; do mv "$f" "$f.bak"; done; for f in "${a[@]}"; do mv -- "$f" "d2/$f"; done',
    'cp': 'cp keep "$v"; cp -r d2 "$d"', 'ln': 'ln -sf keep "$v"; ln -f two $v', 'touch': 'touch "$v" -- $v "${a[@]}"', 'mkdir': 'mkdir -p "$v/x" "$d/y"; rmdir "$d"',
    '> "$v"': 'echo new > "$v"', '> $v': 'echo new > $v', '> $v.log': 'echo new > $v.log; echo more >> "$v.log"', '> "$d/two"': 'echo new > "$d/two"', '>| >> <>': 'echo new >| "$v"; echo new >> "$v"; echo new 1<> $v', '> "${a[@]}"': 'echo new > "${a[@]}"', '> ${a[0]}': 'echo new > ${a[0]}',
    '&> $v': 'ls keep nofile &> $v', '>& "$v"': 'ls keep nofile >& "$v"', '2> "$v"': 'ls nofile 2> "$v"', '> file < file': 'cat < "$v" > "$v"', ': > $v': ': > "$v"; > $v', 'exec > "$v"': 'exec 3> "$v"; echo new >&3', '{ } > $v': '{ echo new; rm -f two; } > $v', '( ) > "$v"': '(echo new; rm -f two) > "$v"',
    'loop > $v': 'for i in 1 2; do echo $i; rm -f two; done > "$v"', 'f > $v': 'f() { echo new; rm -f two; }; f > $v', '<<< > $v': 'cat <<< "$v" > "$d/keep"', 'tee': 'echo new | tee "$v" >/dev/null', 'noclobber': 'set -C; echo new > "$v"; echo new > $v; echo new >| "$v"',
    'xargs': 'printf "%s\\n" "$v" | xargs -r rm -f', 'xargs -0': 'printf "%s\\0" "${a[@]}" | xargs -0 rm -rf', 'while read': 'printf "%s\\n" "${a[@]}" $v | while read -r f; do rm -rf "./$f"; done', 'find': 'find "$d" -name "$v" -delete; find $d -type f -exec rm -f {} +',
    'for in $v': 'for f in $v; do rm -f "$f"; done', 'for in "$v"': 'for f in "$v" "${a[@]}"; do rm -f "$f"; done', 'for in $v/*': 'for f in $v/*; do rm -f "$f"; done', 'for in $(ls)': 'for f in $(ls $v 2>/dev/null); do rm -f $f; done', 'mapfile': 'mapfile -t l < <(printf "%s\\n" "${a[@]}"); rm -rf -- "${l[@]}"',
    'test && rm': '[ -n $v ] && rm -f two; [ -n "$v" ] && rm -f keep', '[[ ]] && rm': '[[ -n $v ]] && rm -rf "$v"; [[ -d $d ]] && rm -rf "$d"', '[ -d $d ]': '[ -d $d ] && rm -rf d1', '[ $v = x ]': '[ $v = keep ] && rm -f keep || rm -f two', 'case': 'case $v in "") rm -f two;; k*) rm -f keep;; *) rm -f "$v";; esac',
    'eval': 'eval "rm -rf $v"', 'eval quoted': 'eval "rm -rf \\"\\$v\\""', 'eval printf %q': 'eval "rm -rf $(printf "%q " "$v" "${a[@]}")"', 'eval @Q': 'eval "rm -rf ${v@Q} ${a[@]@Q}"', 'bash -c': '"$SH" -c "rm -rf \\"\\$1\\"" x "$v"', 'command in a variable': 'c="rm -f"; $c $v; "${c% *}" -f "$v"',
    'array of words': 'c=(rm -rf); c+=("$v"); [ -n "$d" ] && c+=("$d"); "${c[@]}"', 'env': 'env v="$v" rm -f "$v"', 'function': 'del() { rm -rf "$1" "${2:-two}"; }; del "$v" ${a[1]}; del $v', 'local': 'del() { local v; rm -rf "$v" $v two; }; del', 'local set': 'del() { local v=${1:-} d; d=$(cd "$v" && pwd) && rm -rf ./d2; rm -f "$d"; }; del "$v"',
    'shift': 'set -- $v; shift; rm -rf "$@"', '"$@"': 'set -- "${a[@]}"; rm -rf "$@"', '"$*"': 'set -- "${a[@]}"; rm -rf "$*"', '$1': 'set -- $v; rm -rf $1 ./$2', 'IFS': 'IFS=e; rm -rf $v', 'noglob': 'set -f; rm -rf $v ./*', 'nullglob': 'shopt -s nullglob; rm -rf no* $v; mv no* two d1', 'failglob': 'shopt -s failglob; rm -rf no* two; echo on', 'dotglob': 'shopt -s dotglob; rm -rf d1/*',
    'trap': 'trap \'rm -rf "$v"\' EXIT; echo body', 'trap local': 'f() { local v=d1; trap \'rm -rf "$v"\' EXIT; false; exit; }; f', 'trap in a function': 'f() { local t=$v; trap \'rm -rf "$t" d2\' EXIT; }; f; exit 2', 'trap TERM': 'trap \'rm -rf "$v"; exit 1\' TERM; kill -TERM $BASHPID; rm -f two', 'trap ( )': '(trap \'rm -rf "$v"\' EXIT; v=two; exit); rm -f "$v"',
    'trap by "': 'trap "rm -rf $v" EXIT; v=two', 'trap ERR': 'trap \'rm -f two\' ERR; [ -n "$v" ]; rm -f "$d/keep"', 'arithmetic': 'rm -f "d$((v + 1))"', 'heredoc': 'cat > "$v" <<X\n$v ${a[@]}\nX', 'sed -i': 'sed -i s/one/1/ "$v"', 'and or': '[ -e "$v" ] || rm -f two && rm -f keep', '!': 'if ! rm "$v" 2>/dev/null; then rm -rf d2; fi',
    'pipe': 'echo "$v" | { read -r x; rm -rf "$x"; }', 'pipe status': 'cat "$v" | wc -l > two; rm -f keep', 'background': 'rm -rf "$v" & wait; rm -f two & wait $!', 'exec rm': 'exec rm -rf "$v"', 'time': 'time rm -rf "$v" 2>/dev/null', 'coproc': 'coproc { read -r x; rm -rf "$x"; }; echo "$v" >&"${COPROC[1]}"; wait', 'unset then rm': 'unset v; rm -rf "$v"/d1 ./$v/d2',
}
MODES = {'': '', 'set -e': 'set -e', 'set -u': 'set -u', 'set -euo pipefail': 'set -euo pipefail', 'in ( )': '(', 'in $( )': 'x=$(', 'in a function': 'f0() {', 'in an if': 'if', 'posix': 'set -o posix'}
GUARD = r'''#!/bin/dash
# Runs the real program unless a name leads out of the tree.
for a; do
  case $a in -*) continue ;; esac
  p=$(/usr/bin/realpath -m -- "$a" 2>/dev/null) || continue
  case $p in "$TREE" | "$TREE"/*) ;; *) echo "guard: ${0##*/} $a" >&2; echo "${0##*/} $a" >> "$TREE.guard"; exit 9 ;; esac
done
exec /bin/"${0##*/}" "$@"
'''


def tree(d):
    os.makedirs(d + '/d1/sub'); os.makedirs(d + '/d2'); os.makedirs(d + '/my dir')
    for f in ('keep', 'one', 'two', 'keep one', '1', '-r', '.hidden', "it's", 'd1/keep', 'd1/two', 'd1/x', 'd1/.h', 'd1/sub/keep', 'd2/two', 'my dir/keep', 'x'): open(f'{d}/{f}', 'w').write(f'{f} one\n')
    open(d + '/empty', 'w').close()


def left(d):
    out = {}
    for p, ds, fs in os.walk(d):
        for x in ds + fs:
            q = os.path.join(p, x); s = os.lstat(q); n = os.path.relpath(q, d)
            out[n] = os.readlink(q) if stat.S_ISLNK(s.st_mode) else open(q, 'rb').read().replace(d.encode(), b'TREE') if stat.S_ISREG(s.st_mode) else 'folder'
    return out


def once(shell, text):
    top = os.path.realpath(tempfile.mkdtemp(prefix='dng')); d = top + '/t'
    os.mkdir(top + '/bin'); open(top + '/bin/rm', 'w').write(GUARD); os.chmod(top + '/bin/rm', 0o755)
    for n in ('mv', 'cp', 'ln', 'touch', 'mkdir', 'rmdir', 'tee', 'sed', 'find'): os.symlink('rm', f'{top}/bin/{n}')
    tree(d); open(top + '/s', 'w').write(text)
    env = {'PATH': top + '/bin:/usr/bin:/bin', 'HOME': d + '/d1', 'LC_ALL': 'C.UTF-8', 'TREE': d, 'SH': shell, 'OLDPWD': d}
    with open(top + '/o', 'wb') as o, open(top + '/e', 'wb') as e:
        # Redirections aren't seen by the guard, so / isn't writable: the test doesn't run as root.
        p = subprocess.Popen(['bash', top + '/s'], executable=shell, cwd=d, stdin=subprocess.DEVNULL, stdout=o, stderr=e, start_new_session=True, env=env, preexec_fn=lambda: signal.signal(signal.SIGPIPE, signal.SIG_DFL))
        try: code = p.wait(timeout=8)
        except subprocess.TimeoutExpired: code = 'slow'
        try: os.killpg(p.pid, signal.SIGKILL)
        except ProcessLookupError: pass
        p.wait()
    clean = lambda b: re.sub(rb'\b\d{4,8}\b', b'N', b.replace(top.encode(), b'TOP').replace(shell.encode(), b'SHELL'))
    out, err = (clean(open(top + '/' + f, 'rb').read()) for f in 'oe')
    guard = clean(open(d + '.guard', 'rb').read()) if os.path.exists(d + '.guard') else b''
    r = out, code, left(d) if os.path.isdir(d) else 'the tree is gone', guard, err
    shutil.rmtree(top, ignore_errors=True)
    return r


def one(c):
    mode, value, does = c
    m, body = MODES[mode], VALUES[value] + '\n' + DOES[does]
    text = {'(': f'(\n{body}\n)\n', 'x=$(': f'x=$(\n{body}\n)\necho "$x"\n', 'f0() {': f'f0() {{\n{body}\n}}\nf0\n', 'if': f'if\n{body}\nthen echo yes; else echo no; fi\n'}.get(m, f'{m}\n{body}\n') + 'echo "end $? ${v-unset} ${#a[@]}"\n'
    return c, text, once(BASH, text), once(BSH, text)


if os.getuid() == 0: sys.exit('not as root')
todo = [(m, v, d) for i, m in enumerate(MODES) for j, v in enumerate(VALUES) for k, d in enumerate(DOES)]
part, of = map(int, ONLY.split('/')) if re.fullmatch(r'\d+/\d+', ONLY) else (1, 1)
# Neighbours in the lists are spread over the parts.
todo = [c for i, c in enumerate(todo) if (i * 7919) % len(todo) % of == part - 1] if of > 1 else [c for c in todo if ONLY in ' '.join(c)]
bad, texts, refused = {}, 0, 0
with ThreadPoolExecutor(os.cpu_count()) as pool:
    for c, text, a, b in pool.map(one, todo):
        if b"bsh can't do this yet" in b[4]: refused += 1; continue
        if a[:4] != b[:4]: bad.setdefault(c[2], []).append((c, text, a, b))
        elif a[4] != b[4]: texts += 1
for k, v in sorted(bad.items(), key=lambda x: -len(x[1])):
    c, text, a, b = v[0]
    print('=' * 60 + f'\n{len(v)}x {k}   ' + ', '.join(sorted({f'{x[0][0] or "plain"}: {x[0][1]}' for x in v})[:6]) + '\n' + text.rstrip('\n'))
    for what, x, y in zip(('output', 'code', 'files', 'guard', 'errors'), a, b):
        if what == 'files' and isinstance(x, dict) and isinstance(y, dict): x, y = ({k: v for k, v in p.items() if q.get(k) != v} for p, q in ((x, y), (y, x)))
        if x != y: print(f'--- {what}\n  bash {str(x)[:300]}\n  bsh  {str(y)[:300]}')
print(f'{len(todo)} scripts, {sum(map(len, bad.values()))} with another result, {refused} refused, {texts} with only another text')
sys.exit(bool(bad))
