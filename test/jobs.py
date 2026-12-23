#!/usr/bin/env python3
"""jobs.py BSH [--bash]: job control at a prompt in a pseudo-terminal, in bsh and bash, compared by what stands on the
screen. Process numbers become PID. With --bash it only shows what bash does."""
import re
import sys
from concurrent.futures import ProcessPoolExecutor

only = '--bash' in sys.argv
names = [a for a in sys.argv[2:] if a != '--bash']
sys.argv = sys.argv[:2]
C, Z, D = '\x03', '\x1a', '\x04'
CASES = {
    'start and end in the background': ['sleep 0.3 &\n', 'echo now\n', 0.6, 'echo later\n', 'exit\n'],
    'end with a status or signal': ['(sleep 0.1; exit 3) &\n', 0.4, 'echo a\n', 'sleep 9 &\n', 'kill %1\n', 0.3, 'echo b\n', 'sleep 9 &\n', 'kill -9 %%\n', 0.3, 'echo c\n', 'exit\n'],
    'stop, list, go on': ['sleep 1.2\n', 0.3, Z, 0.2, 'echo $?\n', 'jobs\n', 'fg\n', 1.6, 'echo $?\n', 'jobs\n', 'exit\n'],
    'stop and bg': ['sleep 1.5\n', 0.3, Z, 0.2, 'bg\n', 'jobs\n', 'bg\n', 1.7, 'echo x\n', 'exit\n'],
    'stop a pipeline': ['sleep 1.5 | cat\n', 0.3, Z, 0.2, 'echo $?\n', 'jobs\n', 'fg %1\n', 1.8, 'echo ${PIPESTATUS[@]}\n', 'exit\n'],
    'stop a subshell': ['(sleep 1.5; echo rest)\n', 0.3, Z, 0.2, 'jobs\n', 'fg\n', 1.8, 'exit\n'],
    'stop in a list': ['sleep 1.5; echo after $?\n', 0.3, Z, 0.3, 'sleep 1.4 && echo and\n', 0.3, Z, 0.3, 'sleep 1.3 || echo or $?\n', 0.3, Z, 0.3, 'jobs\n', 'echo\n', 'exit\n', 0.2, 'exit\n'],
    'stop in a loop and a function': ['f() { sleep 1.6; echo in $?; }\n', 'f; echo out $?\n', 0.3, Z, 0.3, 'jobs\n', 'for i in 1 2; do sleep 1.$i; echo $i $?; done; echo end\n', 0.3, Z, 0.4, Z, 0.4, 'jobs\n', 'exit\n'],
    'stop in a substitution': ['x=$(sleep 0.8; echo v); echo "<$x>"\n', 0.3, Z, 0.9, 'exit\n'],
    'several jobs': ['sleep 5 &\n', 'sleep 6 &\n', 'sleep 7 &\n', 'jobs\n', 'jobs -p | wc -l\n', 'kill %2\n', 0.3, 'jobs\n', 'kill %1 %3\n', 0.3, 'jobs\n', 'exit\n'],
    'the order of stopped jobs': ['sleep 5 &\n', 'sleep 6\n', 0.3, Z, 0.2, 'sleep 7 &\n', 'cat\n', 0.3, Z, 0.2, 'jobs\n', 'bg %-\n', 'jobs\n', 'jobs %+\n', 'jobs -l | cut -c 1-5\n', 'jobs -r\n', 'jobs -s\n', 'kill %sl\n', 'kill %5\n', 'echo\n', 'exit\n', 0.2, 'exit\n'],
    'Ctrl+C with a trap': ["trap 'echo got' INT\n", 'sleep 20\n', 0.3, C, 0.2, 'echo ok\n', 'exit\n'],
    'Ctrl+C in a list': ['sleep 20; echo after\n', 0.3, C, 0.2, 'echo $?\n', 'sleep 20 || echo or\n', 0.3, C, 0.2, 'exit\n'],
    'Ctrl+C in a loop and a function': ['f() { sleep 20; echo in; }\n', 'f; echo out\n', 0.3, C, 0.2, 'for i in 1 2; do sleep 20; done; echo no\n', 0.3, C, 0.2, 'echo ok\n', 'exit\n'],
    'Ctrl+C in a subshell and a pipeline': ['(sleep 20; echo in); echo out\n', 0.3, C, 0.2, 'sleep 20 | cat; echo out\n', 0.3, C, 0.2, 'sleep 20 | (cat; echo x); echo out\n', 0.3, C, 0.2, 'echo ok\n', 'exit\n'],
    'leaving with a stopped job': ['sleep 9\n', 0.3, Z, 0.2, 'exit\n', 'exit\n'],
    'leaving, but not yet': ['sleep 9\n', 0.3, Z, 0.2, D, 'echo stay\n', D, D],
    'the terminal belongs to the program': ['cat\n', 'typed\n', D, 'cat | cat\n', 'more\n', D, 'read x; echo "<$x>"\n', 'val\n', 'exit\n'],
    'reading in the background': ['cat & sleep 0.2\n', 0.5, 'jobs\n', 'fg\n', 'abc\n', D, 'exit\n'],
    'wait and disown': ['sleep 0.3 &\n', 'wait\n', 0.4, 'echo w $?\n', 'sleep 5 &\n', 'disown\n', 'jobs\n', 'exit\n'],
    'waiting for one': ['(sleep 0.1; exit 4) &\n', 0.4, 'wait %1; echo $?\n', 'jobs\n', 'sleep 0.3 & wait $!; echo $?\n', 0.5, 'exit\n'],
    'no such job': ['fg\n', 'bg\n', 'fg %3\n', 'jobs %2\n', 'kill %4\n', 'wait %5\n', 'exit\n'],
    'a job that stops by itself': ["sh -c 'kill -STOP $$; echo woke'\n", 0.3, 'jobs\n', 'fg\n', 0.3, 'exit\n'],
    'job control off': ['set +m\n', 'sleep 0.3 &\n', 'fg\n', 0.5, 'echo a\n', 'exit\n'],
    'a program that dies': ["sh -c 'kill -9 $$'\n", 0.2, 'echo $?\n', "sh -c 'kill $$'; echo $?\n", "(kill -9 $BASHPID)\n", "sh -c 'kill -9 $$' | cat\n", 'exit\n'],
    'told in the middle of a line': ['sleep 0.1 & sleep 0.3; echo x; sleep 0.1; echo y\n', 0.8, 'echo z\n', 'exit\n'],
    'stopped behind the back': ['sleep 3 &\n', 'kill -STOP $!; sleep 0.1\n', 0.3, 'echo a\n', 'echo b\n', 'kill -CONT $!; sleep 0.1\n', 0.3, 'echo c\n', 'jobs\n', 'kill -STOP %1; sleep 0.1; kill -9 %1; sleep 0.1; echo d\n', 0.4, 'echo e\n', 'exit\n'],
    'stopped, killed, later': ['sleep 3\n', 0.2, Z, 0.2, 'kill -9 %1; sleep 0.1; echo a\n', 0.3, 'echo b\n', 'jobs\n', 'exit\n'],
    'nested loops': ['for i in 1 2; do for j in a b; do sleep 2; echo no; done; echo $i; done; echo end\n', 0.3, Z, 0.4, 'g() { sleep 2; echo g; }; for i in 1 2; do g; echo $i; done; echo end\n', 0.3, Z, 0.4, 'while sleep 2; do echo w; done; echo $?\n', 0.3, Z, 0.3, 'echo\n', 'exit\n', 0.2, 'exit\n'],
    'conditions': ['if sleep 2; then echo then; else echo else; fi\n', 0.3, Z, 0.4, '{ sleep 2; echo in; } > /dev/null; echo out\n', 0.3, Z, 0.4, '! sleep 2; echo $?\n', 0.3, Z, 0.4, 'exit\n', 'exit\n'],
    'a loop in a pipeline': ['for i in 1 2; do sleep 1; echo $i; done | cat\n', 0.3, Z, 0.3, 'jobs\n', 'fg\n', 2.2, 'exit\n'],
    'fg, then a signal': ['sleep 9\n', 0.2, Z, 0.2, 'fg\n', 0.3, C, 0.3, 'echo $?\n', 'sleep 9 &\n', '(sleep 0.3; kill -9 $!; sleep 0.2) & fg %1\n', 0.8, 'echo $?\n', 'exit\n'],
    'Ctrl+C while waiting': ['sleep 2 &\n', 'wait; echo no\n', 0.3, C, 0.2, 'echo $?\n', 'jobs\n', 'kill %1\n', 'exit\n'],
    'eval and source': ["eval 'sleep 2; echo a'\n", 0.3, Z, 0.3, "echo 'sleep 3; echo b $?' > f; . ./f; echo c\n", 0.3, Z, 0.3, 'jobs\n', 'exit\n'],
    'texts of jobs': ['x=1 sleep 3 >/dev/null 2>&1 &\n', '{ sleep 3; } &\n', 'if true; then sleep 3; fi &\n', 'true && sleep 3 &\n', '! sleep 3 &\n', 'jobs\n', 'kill %1 %2 %3 %4 %5; exit\n'],
    'a script with set -m': ["echo 'set -m; sh -c \"kill -STOP \\$\\$; echo woke\"; echo $?; jobs; fg; echo $?; sh -c \"kill -9 \\$\\$\"; sleep 9; echo $?' > f\n", 'bash f\n', 0.4, C, 0.2, 'exit\n'],
    'suspend': ['suspend\n', 'exit\n'],
}

sys.path.insert(0, __file__.rsplit('/', 1)[0])
import prompt  # noqa: E402  the pseudo-terminal of the other test, which doesn't run when imported


def clean(r): return re.sub(r'\b\d{4,7}\b', 'PID', r[0]), r[1]


def one(c):
    a = clean(prompt.talk([prompt.BASH, '--norc', '--noediting', '-i'], c[1]))
    return c[0], a, None if only else clean(prompt.talk([prompt.BSH, '--norc', '-i'], c[1]))


bad = 0
with ProcessPoolExecutor(8) as pool:
    for name, a, b in pool.map(one, [c for c in CASES.items() if len(names) == 0 or c[0] in names]):
        if only: print(f'### {name} => {a[1]}\n{a[0]}'); continue
        if a != b: bad += 1; print(f'DIFFERS {name}\n--- bash {a[1]}\n{a[0]}\n--- bsh {b[1]}\n{b[0]}\n')
if not only: print(f'{len(CASES) - bad} of {len(CASES)} the same')
sys.exit(bad > 0)
