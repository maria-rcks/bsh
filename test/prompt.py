#!/usr/bin/env python3
"""prompt.py BSH : types at a prompt in a pseudo-terminal, in bsh and in bash without its line editor, and compares what
stands on the screen. Then the same keys on a console that has no terminal calls (needs strace)."""
import os
import pty
import re
import select
import shutil
import signal
import sys
import tempfile
import time

BSH = os.path.abspath(sys.argv[1])
BASH = shutil.which('bash')
C = '\x03'
D = '\x04'
CASES = {
    'commands and exit': ['echo hi\n', 'x=5\n', 'echo $x $?\n', 'false\n', 'echo $?\n', 'exit 3\n'],
    'more lines': ['for i in 1 2; do\n', 'echo $i\n', 'done\n', 'cat <<E\n', 'doc $((1+1))\n', 'E\n', 'echo "a\n', 'b"\n', 'exit\n'],
    'end of input': ['echo x\n', D],
    'mistakes go on': ['echo )\n', 'nosuch\n', 'echo ${y?gone}; echo no\n', 'echo $((1/0)); echo no\n', 'readonly r=1; r=2; echo no\n', 'set -u; echo $nope; echo no\n', 'echo still $?\n', 'exit\n'],
    'Ctrl+C at the prompt': ['echo unfinished' + C, 'echo $?\n', 'if true\n', C, 'echo ok\n', 'exit\n'],
    'Ctrl+C in a program': ['sleep 20\n', 0.3, C, 0.2, 'echo $?\n', 'exit\n'],
    'Ctrl+C in a loop': ['while :; do :; done; echo no\n', 0.3, C, 0.2, 'echo $?\n', 'for i in 1 2; do sleep 20; done; echo no\n', 0.3, C, 0.2, 'echo ok\n', 'exit\n'],
    'Ctrl+C in a substitution and a pipeline': ['x=$(sleep 20); echo no\n', 0.3, C, 0.2, 'echo ok\n', 'sleep 20 | cat\n', 0.3, C, 0.2, 'echo ok\n', 'exit\n'],
    'read from the terminal': ['read a b; echo "[$a][$b]"\n', 'one two three\n', 'cat\n', 'typed\n', D, 'exit\n'],
    'prompts': ["PS1='<\\W \\$> '\n", 'cd /\n', 'cd /usr/lib\n', "PS1='$x\\n: '\n", 'x=q\n', 'exit\n'],
    'aliases': ["alias ll='echo long'\n", 'll x\n', 'exit\n'],
    'kill leaves the prompt': ['kill $$\n', 'echo here\n', 'trap "" TERM; sh -c "trap"\n', 'exit\n'],
}


def talk(argv, keys, raw=False):
    d = tempfile.mkdtemp(prefix='prm')
    pid, fd = pty.fork()
    if pid == 0:
        os.chdir(d)
        os.execve(argv[0], ['bash'] + argv[1:] if argv[0] != shutil.which('strace') else argv,
                  {'PATH': '/usr/bin:/bin', 'HOME': d, 'PS1': '$ ', 'LC_ALL': 'C.UTF-8', 'TERM': 'dumb'})
    if raw:
        import tty
        tty.setraw(fd)
    out = b''

    def drain(t, all=False):  # reads until a prompt, or for the whole time
        nonlocal out
        end = time.time() + t
        while time.time() < end:
            if not select.select([fd], [], [], 0.03)[0]:
                if not all and out.endswith((b'$ ', b'> ', b': ')): return
                continue
            try: b = os.read(fd, 65536)
            except OSError: return
            if not b: return
            out += b

    drain(3)
    for at, k in enumerate(keys):
        if isinstance(k, float): drain(k, True); continue
        for part in ([k] if not raw else [c for c in k.replace('\n', '\r')]):
            try: os.write(fd, part.encode())
            except OSError: break
        time.sleep(0.02)
        if not isinstance((keys + [''])[at + 1], float): drain(1.2)
    status = None
    for _ in range(100):
        p, s = os.waitpid(pid, os.WNOHANG)
        if p: status = os.waitstatus_to_exitcode(s); break
        time.sleep(0.02)
    if status is None: os.kill(pid, signal.SIGKILL); os.waitpid(pid, 0); status = 'still there'
    drain(0.1)
    os.close(fd)
    shutil.rmtree(d, ignore_errors=True)
    text = out.decode(errors='replace').replace('\r\n', '\n').replace('\r', '')
    return re.sub(r'bash: (cannot set terminal process group.*|no job control in this shell)\n', '', text), status


def main():
    bad = 0
    for name, keys in CASES.items():
        a = talk([BASH, '--norc', '--noediting', '-i'], keys)
        b = talk([BSH, '--norc', '-i'], keys)
        if a != b:
            bad += 1
            print(f'DIFFERS {name}\n--- bash {a[1]}\n{a[0]}\n--- bsh {b[1]}\n{b[0]}\n')
    st = shutil.which('strace')
    if st:
        # Raw keys, no echo, and the call that asks for a terminal fails: what a bare console looks like.
        got = talk([st, '-qq', '-o', '/dev/null', '-e', 'trace=ioctl', '-e', 'inject=ioctl:error=ENOTTY', BSH, '--norc', '-i'],
                   ['echo hix\x7f\x7f there\n', 'echo no' + C, 'echo $?\n', 'read v; echo "<$v>"\n', 'abc\n', 'if true\n', 'then echo é\x7fe; fi\n', D], raw=True)
        want = '$ echo hix\b \b\b \b there\nh there\n$ echo no^C\n$ echo $?\n130\n'
        if not got[0].startswith(want) or 'e\n$ exit\n' not in got[0]: bad += 1; print('DIFFERS bare console', got[1], repr(got[0]))
    print(f'{len(CASES) + 1 - bad} of {len(CASES) + 1} the same')
    sys.exit(bad > 0)


if __name__ == '__main__': main()
