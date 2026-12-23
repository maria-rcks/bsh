#!/usr/bin/env python3
"""edit.py BSH : types keys at the line editor of bsh and bash in a pseudo-terminal, and compares what the edited lines
printed and what is in the history file afterwards. How the line looks while it is edited isn't compared."""
import os
import pty
import re
import select
import shutil
import signal
import sys
import tempfile
import time
from concurrent.futures import ProcessPoolExecutor

UP, DOWN, RIGHT, LEFT = '\x1b[A', '\x1b[B', '\x1b[C', '\x1b[D'
CASES = {
    'moving': ['echo ac', LEFT, 'b\r', 'cho x', '\x01', 'e', '\x05', 'y\r', 'cho x', '\x1b[H', 'e', '\x1b[F', 'y\r', 'echo ab', '\x02', RIGHT, LEFT, 'x\r'],
    'deleting': ['echo abc', LEFT, LEFT, '\x1b[3~', '\r', 'echo ab', LEFT, '\x04', '\r', 'echo abc\x7f\x7f', 'z\r'],
    'cutting and putting back': ['echo one two', '\x1bb', '\x0b', '\x19', '\x19', '\r', 'junk echo hi', '\x1bb', '\x1bb', '\x15', '\r', 'echo \x19\r', 'echo one two three', '\x17', '\x17', 'x', '\x19', '\r'],
    'words': ['echo one two', '\x1bb', '\x1bb', 'A', '\x1bf', 'B\r', 'echo a-b/c', '\x1b\x7f', 'x\r', 'echo aa bb', '\x01', '\x1bf', '\x1bd', '\r', 'echo one two', '\x1b[1;5D', 'x\r'],
    'swapping and undoing': ['echo ab', '\x14', '\r', 'echo abc', '\x17', '\x1f', '\r'],
    'history': ['echo 1\r', 'echo 2\r', UP, UP, '\r', 'echo new', UP, DOWN, 'er\r', UP, 'x\r', UP, UP, '\r', '\x10\x10\r', 'history\r'],
    'searching': ['echo apple\r', 'echo pear\r', '\x12', 'app', '\r', '\x12', 'e', '\x12', '\x12', '\r', '\x12', 'app', '\x07', 'echo z\r'],
    'bang': ['echo a "b c" d\r', 'echo !$ !^ !*\r', 'echo "!!" \'!!\' x!\r', '!-2:$\r', '!1\r', '!?b c?\r', '!nosuch\r', '!99\r', 'set +H; echo !!\r'],
    'what is kept': ['for i in 1 2\r', 'do echo $i\r', 'done\r', 'echo "a\r', 'b"\r', 'HISTCONTROL=ignoreboth\r', ' echo secret\r', 'echo d\r', 'echo d\r', 'history 4\r', 'history x\r'],
    'joined lines': ['if true; then\r', 'echo a;\r', 'fi\r', 'echo x |\r', 'cat\r', 'f() {\r', 'echo f\r', '}\r', 'case a in\r', 'a) echo b;;\r', 'esac\r', 'cat <<E\r', 'doc\r', 'E\r', 'history\r'],
    'letters of several bytes': ['echo é日x', LEFT, '\x7f', '\r', 'echo aéb', LEFT, LEFT, '\x1b[3~', '\r'],
    'a line longer than the screen': ['echo ' + 'abcdefghij' * 19, '\x01', '\x05', '\x7f\r'],
    'Ctrl+C': ['echo no\x03', 'echo $?\r', 'if true\r', '\x03', 'echo ok\r'],
    'pasting': ['\x1b[200~echo a\necho b\x1b[201~', '\r'],
    'SIGHUP at the prompt': ['echo 1\r', signal.SIGHUP],
    'SIGHUP while a program runs': ['echo 1\r', 'sleep 9\r', signal.SIGHUP],
    'SIGHUP with a trap for EXIT': ["trap 'echo T >h' EXIT\r", 'echo 1\r', signal.SIGHUP],
    'SIGTERM is ignored': ['echo 1\r', signal.SIGTERM, 'echo 2\r'],
    'a trap while typing': ["trap 'x=5' USR1\r", 'echo a', signal.SIGUSR1, 'b $x\r'],
    'history -a before every prompt': ["PROMPT_COMMAND='history -a'\r", 'echo 1\r', 'echo 2\r', signal.SIGKILL],
    'PROMPT_COMMAND': ["PROMPT_COMMAND='echo \"p $?\"'\r", 'false\r', 'echo $?\r', 'if true\r', 'then :; fi\r', "PROMPT_COMMAND=(false 'echo b $?')\r", 'false\r', 'echo $?\r', 'unset PROMPT_COMMAND\r'],
    'a program gets its keys': ['cat\r', 'typed\r', '\x04', 'read x; echo "<$x>"\r', 'val\r'],
}


def one(c):
    r = []
    for argv in ([shutil.which('bash'), '--norc', '-i'], [os.path.abspath(sys.argv[1]), '--norc', '-i']):
        d = tempfile.mkdtemp(prefix='edt')
        pid, fd = pty.fork()
        if pid == 0:
            os.chdir(d)
            os.execve(argv[0], ['bash'] + argv[1:], {'PATH': '/usr/bin:/bin', 'HOME': d, 'PS1': '$ ', 'LC_ALL': 'C.UTF-8', 'TERM': 'xterm', 'INPUTRC': '/dev/null'})
        out = b''
        for k in [''] + c[1] + ([] if isinstance(c[1][-1], int) else ['exit\r']):
            if isinstance(k, str): os.write(fd, k.encode())
            else: os.kill(pid, k)
            end = time.time() + (0.6 if k == '' else 0.15)
            while time.time() < end:
                if select.select([fd], [], [], 0.03)[0]:
                    try: out += os.read(fd, 65536)
                    except OSError: break
        end = time.time() + 3
        while not (gone := os.waitpid(pid, os.WNOHANG))[0] and time.time() < end: time.sleep(0.02)
        if not gone[0]: os.kill(pid, signal.SIGKILL); os.waitpid(pid, 0)
        # Between these two marks a program has the terminal, not the editor.
        ran = re.findall(rb'\x1b\[\?2004l\r?(.*?)(?=\x1b\[\?2004h|$)', out, flags=re.S)
        f = d + '/.bash_history'
        r.append([x.decode(errors='replace').replace('\r\n', '\n') for x in ran if x.strip()] + [f'-- ended with {gone[1] if gone[0] else "nothing, it still ran"}\n-- history file\n' + (open(f).read() if os.path.exists(f) else 'none')])
        shutil.rmtree(d, ignore_errors=True)
    return c[0], *r


if __name__ == '__main__':
    bad = 0
    with ProcessPoolExecutor(8) as pool:
        for name, a, b in pool.map(one, CASES.items()):
            if a != b: bad += 1; print(f'DIFFERS {name}\n--- bash\n{"".join(a)}\n--- bsh\n{"".join(b)}\n')
    print(f'{len(CASES) - bad} of {len(CASES)} the same')
    sys.exit(bad > 0)
