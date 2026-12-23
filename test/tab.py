#!/usr/bin/env python3
"""tab.py BSH : presses Tab in bsh and bash in a pseudo-terminal of 80 columns, and compares what stands on the screen:
first with a few completions of its own, then with those of the package bash-completion, if it is installed."""
import fcntl
import os
import pty
import re
import select
import shlex
import shutil
import signal
import struct
import sys
import tempfile
import termios
import time
from concurrent.futures import ProcessPoolExecutor

T = '\t'
REAL = '/usr/share/bash-completion/bash_completion'
SETUP = r'''mkdir -p dir1/sub dir2 "sp ace" many; touch file1 file2 other "a b" 'q$x' 'it'"'"'s' .hidden dir1/inner dir1/in2 x:y a=b one.txt one.c; for i in $(seq 1 130); do touch many/m$i; done; mkdir bin; for i in zzprog1 zzprog2 zqonly; do printf '#!/bin/sh\\necho ran '$i' "$@"\\n' >bin/$i; chmod +x bin/$i; done
cat >rc <<'E'
PATH=$PWD/bin:$PATH; PS1='$ '
longname=1 longer=2 lonely=3; zzfunc() { echo F; }; alias zzalias='echo A'
_c() { COMPREPLY=($(compgen -W 'alpha alpine beta --opt= host:one host:two' -- "$2")); [[ $COMP_LINE == *show* ]] && COMPREPLY=("$COMP_CWORD|$COMP_POINT|${COMP_WORDS[*]}|$1|$2|$3|$COMP_TYPE|$COMP_KEY"); }
complete -F _c cc; complete -W 'one two' -o nospace ns; complete -d cdd; complete -F _f -o filenames ff; _f() { COMPREPLY=(dir1 'a b'); }; _n() { compopt -o nospace; COMPREPLY=(val=); }; complete -F _n nn
complete -f -X '!*.txt' tx; complete -W 'x' -o default dd
unset -f command_not_found_handle; for c in cc ns cdd ff nn tx dd newcmd ll; do eval "$c() { printf '<%s>' $c \"\$@\"; echo; }"; done
E
cat >rc2 <<'E'
. ./rc; _l() { complete -W 'loaded' "$1"; return 124; }; complete -D -F _l -o default; complete -W 'EE' -E
E
'''
CASES = {
    'one file': ['echo oth', T, '\r'], 'common part': ['echo fi', T, '1\r'], 'list': ['echo file', T, T, '\r'], 'folder': ['echo dir1/i', T, T, 'n', '\r'], 'folder slash': ['echo dir2', T, '\r'], 'only folder': ['echo ot* di', T, '1', T, 'su', T, '\r'],
    'blank': ['echo sp', T, '\r'], 'blank 2': ['echo a\\ ', T, '\r'], 'in quotes': ['echo "sp', T, '\r'], 'in quotes 2': ["echo 'a ", T, '\r'], 'dollar': ['echo q', T, '\r'], 'quote in name': ['echo it', T, '\r'], 'colon': ['echo x:', T, '\r'], 'equals': ['echo a=', T, '\r'], 'hidden': ['echo .hi', T, '\r'],
    'nothing': ['echo nope', T, T, 'x\r'], 'nothing typed': ['echo ', T, T, '\r'], 'home': ['echo ~/oth', T, '\r'], 'middle': ['echo oth z', '\x1b[D\x1b[D', T, '\r'], 'after redirect': ['cat <oth', T, '\r'], 'assignment': ['x=oth', T, '\r', 'echo $x\r'], 'double dash': ['echo --f=oth', T, '\r'],
    'command': ['zzp', T, '1\r'], 'command one': ['zqo', T, '\r'], 'commands list': ['zz', T, T, '\r'], 'function': ['zzfu', T, '\r'], 'after pipe': ['echo a | zqo', T, '\r'], 'after sudo': ['true; zqo', T, '\r'], 'command in $(': ['echo $(zqo', T, ')\r'], 'path command': ['./bin/zq', T, '\r'], 'keyword': ['whil', T, '\x03'], 'empty line': [T, T, '\x03'], 'after if': ['if zqo', T, '; then :; fi\r'], 'after env': ['x=1 zqo', T, '\r'],
    'variable': ['echo $lonel', T, '\r'], 'variable list': ['echo $long', T, T, '\r'], 'variable brace': ['echo ${lonel', T, '\r'], 'variable in quotes': ['echo "$lonel', T, '"\r'], 'user': ['echo ~roo', T, '\r'],
    'many': ['echo many/', T, T, 'n', '\r'], 'many yes': ['echo many/m1', T, T, '\r'],
    'spec': ['cc al', T, T, 'h', T, '\r'], 'spec words': ['cc x y=z show', T, '\x03'], 'spec colon': ['cc host:o', T, '\r'], 'spec equals': ['cc --o', T, 'v\r'], 'nospace': ['ns on', T, 'x\r'], 'dirs only': ['cdd ', T, T, '\r'], 'filenames': ['ff ', T, T, 'd', T, '\r'], 'compopt': ['nn ', T, 'x\r'], 'filter': ['tx one', T, '\r'], 'default': ['dd oth', T, '\r'], 'loaded': ['newcmd ', T, '\r'], 'spec list': ['cc ', T, T, '\r'], 'spec with path': ['bin/cc al', T, '\r'], 'no match in spec': ['cc zz', T, '\r'],
    'glob': ['echo oth*', T, '\r'], 'backslash': ['echo a\\ b', T, '\r'], 'insert all': ['echo file', '\x1b*', '\r'], 'show': ['echo file', '\x1b?', '\r'], 'case': ['echo FIL', T, '\r'],
}

REAL_SETUP = r'''
mkdir repo sub; cd repo; git init -q . 2>/dev/null; git config user.email a@b; git config user.name n; touch fileA fileB; git add fileA; git commit -qm x; git branch topic1; git branch topic2; git branch other; cd ..
printf 'all:\n\techo a\nclean:\ninstall:\n' >Makefile; touch t.tar.gz notes.txt pic.png s.zip; mkdir -p .ssh; printf 'Host alphahost betahost\n' >.ssh/config
printf '%s\n' '. /usr/share/bash-completion/bash_completion; PS1="$ "; unset -f command_not_found_handle' 'for c in ssh make tar kill man apt unzip chown; do eval "$c() { echo $c: \"\$@\"; }"; done' >rc
'''
REAL_CASES = {
    'git subcommand': ['cd repo; git chec', T, 'topic1\r'], 'git branch': ['cd repo; git checkout top', T, '1\r'], 'git branches': ['cd repo; git checkout topic', T, T, '1\r'], 'git file': ['cd repo; git add f', T, 'B; git status -s\r'], 'git option': ['cd repo; git log --onel', T, '| wc -l\r'], 'git -C': ['git -C repo checkout ot', T, '\r'],
    'make': ['make cl', T, '\r'], 'make list': ['make ', T, T, 'all\r'], 'tar': ['tar xf t', T, '\r'], 'ssh': ['ssh alph', T, '\r'], 'ls option': ['ls --almos', T, '\r'], 'ls options': ['ls --s', T, T, 'ize\r'], 'option value': ['ls --color=alw', T, '| wc -l\r'], 'cd': ['cd su', T, '; pwd\r'], 'cd only folders': ['cd ', T, T, 'repo\r'],
    'kill signal': ['kill -US', T, T, 'R1 1\r'], 'unzip': ['unzip ', T, '\r'], 'man': ['man prin', T, 'x\r'], 'chown': ['chown roo', T, '\r'], 'export': ['export HOM', T, '\r'], 'type': ['type compge', T, '\r'], 'declare': ['declare -p BASH_VERSIN', T, '| wc -l\r'], 'grep': ['grep --colo', T, 'always a t.tar.gz\r'], 'sudo': ['sudo gi', T, T, '\x03'], 'find': ['find . -maxd', T, '0\r'], 'env': ['env HOM', T, 'x true\r'], 'dd': ['dd i', T, '/dev/null\r'],
    'file with a spec': ['cat notes', T, '\r'], 'redirect': ['echo a >not', T, '\r'], 'variable': ['echo $HOM', T, '\r'],
}


def screen(b):
    """What a terminal of 80 columns shows, as lines."""
    rows, r, c = [[]], 0, 0
    i = 0; t = b.decode(errors='replace')
    while i < len(t):
        m = re.match(r'\x1b\[([?0-9;]*)([A-Za-z@])', t[i:])
        if m:
            n = int(m[1]) if m[1].isdigit() else 0; k = m[2]; i += m.end(); row = rows[r]
            if k == 'A': r = max(r - (n or 1), 0)
            elif k == 'B': r += n or 1
            elif k == 'C': c += n or 1
            elif k == 'D': c = max(c - (n or 1), 0)
            elif k == 'K': del row[c:]
            elif k == 'J':
                del row[c:]; del rows[r + 1:]
            elif k == 'P': del row[c:c + (n or 1)]
            elif k == '@': row[c:c] = [' '] * (n or 1)
            while len(rows) <= r: rows.append([])
            continue
        ch = t[i]; i += 1
        if ch == '\r': c = 0
        elif ch == '\n': r += 1
        elif ch == '\b': c = max(c - 1, 0)
        elif ch == '\a': continue
        else:
            if c >= 80: r += 1; c = 0
            while len(rows) <= r: rows.append([])
            row = rows[r]
            while len(row) <= c: row.append(' ')
            row[c] = ch; c += 1
        while len(rows) <= r: rows.append([])
    return '\n'.join(''.join(x).rstrip() for x in rows)


def one(c):
    name, keys, setup, slow = c
    r = []
    for argv0 in (shutil.which('bash'), os.path.abspath(sys.argv[1])):
        d = tempfile.mkdtemp(prefix='tab')
        os.system(f'cd {d} && bash -c {shlex.quote(setup)}')
        pid, fd = pty.fork()
        if pid == 0:
            os.chdir(d)
            signal.signal(signal.SIGPIPE, signal.SIG_DFL)
            rc = d + ('/rc2' if name in ('loaded', 'empty line') else '/rc')
            os.execve(argv0, ['bash', '--rcfile', rc, '-i'], {'PATH': '/usr/bin:/bin', 'HOME': d, 'LC_ALL': 'C.UTF-8', 'TERM': 'xterm', 'INPUTRC': '/dev/null'})
        fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack('HHHH', 50, 80, 0, 0))
        out = b''
        for k in [''] + keys + ['exit\r']:
            os.write(fd, k.encode())
            end = time.time() + ((1.5 if slow else 0.5) if k == '' else 0.7 if slow else 0.2)
            while time.time() < end:
                if select.select([fd], [], [], 0.04)[0]:
                    try: out += os.read(fd, 65536)
                    except OSError: break
        end = time.time() + 1
        while not os.waitpid(pid, os.WNOHANG)[0]:
            if time.time() > end: os.kill(pid, 9); os.waitpid(pid, 0); break
            time.sleep(0.02)
        os.close(fd)
        shutil.rmtree(d, ignore_errors=True)
        r.append(screen(out).replace(d, 'HOME'))
    return name, r


if __name__ == '__main__':
    todo = [(n, k, SETUP, False) for n, k in CASES.items()]
    if os.path.exists(REAL): todo += [(n, k, REAL_SETUP, True) for n, k in REAL_CASES.items()]
    bad = 0
    with ProcessPoolExecutor(8) as pool:
        for name, (a, b) in pool.map(one, todo):
            if a != b: bad += 1; print(f'DIFFERS {name}\n--- bash\n{a}\n--- bsh\n{b}\n')
    print(f'{len(todo) - bad} of {len(todo)} the same')
    sys.exit(bad > 0)
