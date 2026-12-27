#!/usr/bin/env python3
"""Compare wait with Bash after a single worker has exited. Run lone_job.py BSH.

Linux with pidfd_open. The worker can't exit until the shell has recorded its
PID. The shell can't start wait until the kernel has confirmed the exit.
"""
import os
from pathlib import Path
import select
import shutil
import subprocess
import sys
import tempfile


def ready(fd):
    if not select.select([fd], [], [], 5)[0]:
        raise TimeoutError('waiting for the worker or shell')


def run(shell, when, target):
    read_fd, write_fd = os.pipe()
    with os.fdopen(read_fd, 'rb'), os.fdopen(write_fd, 'wb', buffering=0) as release, tempfile.TemporaryDirectory() as home:
        # In the middle case cat echoes a handshake, then blocks until stdin closes.
        foreground = {'before': 'read -r go; /bin/true',
                      'during': '/bin/cat',
                      'after': '/bin/true; echo ready; read -r go'}[when]
        script = f'''
(read -r start <&{read_fd}; exit 4) &
worker=$!
echo "$worker"
{foreground}
wait -p found {target}
status=$?
echo "$found"
exit "$status"
'''
        env = {'HOME': home, 'PATH': home, 'LC_ALL': 'C'}
        with subprocess.Popen(['bash', '-c', script], executable=shell, cwd=home, env=env,
                              pass_fds=(read_fd,), start_new_session=True, bufsize=0,
                              stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE) as proc:
            try:
                ready(proc.stdout)
                worker = proc.stdout.readline()
                if not os.path.samefile(f'/proc/{proc.pid}/exe', shell):
                    raise RuntimeError('shell executable changed')
                if when == 'during':
                    proc.stdin.write(b'ready\n')
                if when != 'before':
                    ready(proc.stdout)
                    if proc.stdout.readline() != b'ready\n':
                        raise RuntimeError('foreground handshake failed')
                pidfd = os.pidfd_open(int(worker))
                try:
                    if select.select([pidfd], [], [], 0)[0]:
                        raise RuntimeError('worker exited before release')
                    release.write(b'go\n')
                    ready(pidfd)
                finally:
                    os.close(pidfd)
                out, err = proc.communicate(b'' if when == 'during' else b'go\n', timeout=5)
            except BaseException:
                if proc.poll() is None:
                    proc.kill()
                raise
            return proc.returncode, out == worker, err


if __name__ == '__main__':
    bash = shutil.which('bash')
    bsh = Path(sys.argv[1]).resolve()
    if os.path.samefile(bash, bsh):
        sys.exit('expected distinct Bash and bsh executables')
    for when in ('before', 'during', 'after'):
        for target in ('%-', '%+', '"$worker"', '-n'):
            reference = run(bash, when, target)
            actual = run(bsh, when, target)
            if reference != (4, True, b'') or actual != reference:
                sys.exit(f'{when} foreground command, wait {target}: bash {reference!r}, bsh {actual!r}')
    print('12 of 12 matched status, worker PID and stderr')
