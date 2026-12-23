#!/usr/bin/env python3
"""setup.py DIR : make the test data and fetch the real scripts the rows use. Needs git, make, a C compiler and perl.

The scripts keep their own licenses and are never part of this repository."""
import hashlib, os, random, subprocess, sys, urllib.request
from concurrent.futures import ThreadPoolExecutor

W = os.path.abspath(sys.argv[1]); D = W + '/data'; S = W + '/src'
os.makedirs(D, exist_ok=True); os.makedirs(S, exist_ok=True)
FETCH = {
    'zlib': ('https://zlib.net/fossils/zlib-1.3.1.tar.gz', '9a93b2b7dfdac77ceba5a558a580e74667dd6fede4585b91eefb60f03b72df23'),
    'hello': ('https://ftp.gnu.org/gnu/hello/hello-2.12.1.tar.gz', '8d99142afd92576f30b0cd7cb42a8dc6809998bc5d607d88761f512e26c7db20'),
    'ffmpeg': ('https://ffmpeg.org/releases/ffmpeg-7.1.tar.xz', '40973d44970dbc83ef302b0609f2e74982be2d85916dd2ee7472d30678a7abe6'),
    'autoconf': ('https://ftp.gnu.org/gnu/autoconf/autoconf-2.72.tar.xz', 'ba885c1319578d6c94d46e9b0dceb4014caafe2490e437a0dbca3f270a223f5a'),
    'git': ('https://www.kernel.org/pub/software/scm/git/git-2.47.1.tar.xz', 'f3d8f9bb23ae392374e91cd9d395970dabc5b9c5ee72f39884613cd84a6ed310'),
    'testssl': ('https://codeload.github.com/testssl/testssl.sh/tar.gz/refs/tags/v3.2.1', None),
}


def fetch(name):
    url, want = FETCH[name]
    if os.path.isdir(f'{S}/{name}'): return
    data = urllib.request.urlopen(url, timeout=100).read()
    got = hashlib.sha256(data).hexdigest()
    if want and got != want: sys.exit(f'{url} has changed: {got}')
    os.makedirs(f'{S}/{name}.part', exist_ok=True)
    subprocess.run(['tar', '-x', '-J' if url.endswith('xz') else '-z', '--strip-components=1', '-C', f'{S}/{name}.part'], input=data, check=True)
    os.rename(f'{S}/{name}.part', f'{S}/{name}')
    print('fetched', name, got)


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'w') as f: f.write(text)


def data():
    r = random.Random(1)
    words = 'alpha beta gamma delta river stone cloud paper light green amber north'.split()
    line = lambda n: ' '.join(r.choice(words) for _ in range(n))
    write(D + '/lines.txt', ''.join(f'{i} {line(6)}\n' for i in range(20000)))
    write(D + '/fields.txt', ''.join(f'u{i}:{r.randrange(9999)}:{line(3)}\n' for i in range(10000)))
    write(D + '/small.txt', ''.join(line(4) + '\n' for _ in range(20)))
    write(D + '/1mb.txt', ''.join(line(10) + '\n' for _ in range(17000)))
    for i in range(2000): write(f'{D}/many/file{r.randrange(10**6)}-{i}.txt', '')
    for i in range(50):
        for c in 'abcdefgh': write(f'{D}/tree/dir{i}/{c}{i}.txt', '')
    f = lambda i: (f'func_{i}() {{\n  local_a="$1"; local_b=${{2:-none}}\n  if [ -n "$local_a" ] && [ "$local_b" != none ]; then\n'
                   f'    echo "function {i}: $local_a" | sed "s/a/b/" >&2\n    for x in one two "$local_b"; do\n      case $x in\n'
                   f'        one) value_{i}=$((value_{i}+1));;\n        *) value_{i}=$(echo "$x" | tr a-z A-Z);;\n      esac\n    done\n'
                   f'  else\n    return {i % 200}\n  fi\n}}\n')
    write(D + '/big-functions.sh', ''.join(f(i) for i in range(1340)))
    write(D + '/big-plain.sh', ''.join(f': "word {i}" $x ${{y:-default}} plain{i} >&2\nvar{i % 100}="value $var{(i + 1) % 100}"\n' for i in range(10000)))
    write(D + '/big-mixed.sh', ''.join(f'case x{i} in\n  a*|b*) echo no;;\n  "x{i}") v=$i;;\nesac\nif [ "$v" = never ]; then\n  echo never {i}\nfi\n: <<EOF\nsome text $v and {i}\nEOF\n' for i in range(600)))
    doc = ''.join(f'line {i} with $x and {line(5)}\n' for i in range(200))
    write(D + '/heredoc.sh', f'x=value; i=0\nwhile [ $i -lt 50 ]; do\nwhile read -r a b; do n=$b; done <<EOF\n{doc}EOF\ni=$((i+1)); done; echo $n\n')
    # The project the one-liners run in.
    P = W + '/project'
    if os.path.isdir(P + '/.git'): return
    c = lambda n: '#include <stdio.h>\n#include "util.h"\n\n// TODO: tidy\n' + ''.join(f'int f{n}_{i}(int a) {{\n    return a + {i}; // a comment that makes this line longer than most\n}}\n\n' for i in range(12))
    write(P + '/src/main.c', c(0) + 'int main(void) {\n    printf("%d\\n", f0_1(2));\n    return 0;\n}\n')
    for n, k in enumerate(('util', 'parse', 'net')): write(f'{P}/src/{k}.c', c(n + 1)); write(f'{P}/src/{k}.h', f'int {k}(int);\n')
    write(P + '/README.md', '# Example\n\nA small  project.\n\n## Use\n\nRun make.\n')
    write(P + '/Makefile', 'all:\n\tcc -o app src/*.c\n'); write(P + '/.gitignore', 'tmp\n')
    write(P + '/conf/app.conf', '# settings\nname=example\nport=8080\ndebug=no\n'); write(P + '/conf/other.conf', '# settings\nname=other\nport=8080\n')
    write(P + '/logs/app.log', ''.join(f'2024-01-{i % 28 + 1:02d} 10:00 {r.choice(["INFO", "ERROR", "WARN"])} request {i}\n' for i in range(300)))
    write(P + '/logs/old.log', ''.join(f'2023-01-01 10:00 ERROR old {i}\n' for i in range(40)))
    write(P + '/data/people.csv', 'name,city,age\nann,oslo,31\nbob,rome,25\ncid,oslo,47\ndan,lima,38\neve,rome,29\n')
    write(P + '/data/numbers.txt', ''.join(f'{r.randrange(1000)}\n' for _ in range(100)))
    write(P + '/data/words.txt', ''.join(f'{r.choice(words)}\n' for _ in range(200)))
    write(P + '/data/passwd', 'root:x:0\ndaemon:x:1\nuser:x:1000\n')
    write(P + '/data/sorted1.txt', 'alpha\nbeta\ngamma\nriver\n'); write(P + '/data/sorted2.txt', 'beta\ndelta\nriver\n')
    e = {**os.environ, 'GIT_AUTHOR_DATE': '2024-01-01T00:00:00Z', 'GIT_COMMITTER_DATE': '2024-01-01T00:00:00Z'}
    subprocess.run('git init -q -b main && git config user.name x && git config user.email x@example.com && git add README.md Makefile .gitignore && git commit -qm "first" '
                   '&& git add . && git commit -qm "add the sources" && echo "More." >> README.md && git commit -qam "say more"', shell=True, cwd=P, env=e, check=True)
    os.makedirs(P + '/tmp', exist_ok=True)


def main():
    data()
    with ThreadPoolExecutor(6) as p: list(p.map(fetch, FETCH))
    if not os.path.exists(S + '/git/built'):  # its tests want a built git, built where it stays: the path goes into its wrappers
        subprocess.run('make -j$(nproc) NO_GETTEXT=1 NO_TCLTK=1 NO_PYTHON=1 NO_CURL=1 NO_EXPAT=1 all && touch built', shell=True, cwd=S + '/git', check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if not os.path.exists(S + '/hello.cache'):
        os.makedirs(W + '/work/prime', exist_ok=True)
        subprocess.run([S + '/hello/configure', '-q', f'--cache-file={S}/hello.cache'], cwd=W + '/work/prime', check=True, stdout=subprocess.DEVNULL)


main()
