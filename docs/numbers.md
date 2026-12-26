# The numbers

Best of four shells (bsh, GNU bash, dash, BusyBox ash) in 59 of 69 tests, tied in 3, behind in 7. Against GNU bash alone: faster or smaller in 68 of 69 tests, tied in 0, behind in 1 (stripped binary size). Against dash: faster or smaller in 53 of 57 tests where dash matches bash, tied in 2, behind in 2 (12 rows dash cannot run or does not match bash). Only shells that print exactly what bash prints count, and a dash means that one doesn't, or can't run the test at all.

4 processors, AMD EPYC, Linux 7.0.0, 2026-12-26, bsh at commit `0475ef1` (built with Blood 0.0.22 and musl via `./build.sh`). Medians of 7 rounds, three for scripts of several seconds, after a warm-up round that checks stdout and exit status against GNU bash. Milliseconds, or KB where it says so; less is better, the best is bold. Everything ran twice back-to-back in opposite shell orders on the timed rounds, forward (`bash, bsh, dash, ash`) and reverse (`ash, dash, bsh, bash`). Numbers below are from the reverse-order run. "Noise" is how far half of the other shells moved against each other between the two runs, 2% at least, and results closer than that are tied. With the forward run as primary, bsh led 58 tests, tied 3 and lost 8. Only the four shells installed on this VM were tested; other shells from the earlier 12-shell matrix (`mksh`, `ksh93`, `zsh`, `yash`, `Oils`, `brush`, `fish`, `nushell`) were not installed here.


| start-up | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| nothing: `-c :` | **0.96** | 2.31 | 1.17 | 1.03 | tied with BusyBox ash | 8% |
| one builtin: `-c 'echo hi'` | **1.15** | 2.64 | 1.37 | 1.38 | 1.19x faster than dash | 2% |
| one program: `-c /bin/true` | 1.17 | 1.99 | 2.07 | **1.00** | 1.17x slower than BusyBox ash | 6% |
| two programs: `-c '/bin/true; /bin/true'` | **2.22** | 4.06 | 3.10 | 2.50 | tied with BusyBox ash | 15% |
| an empty script file | **0.60** | 2.25 | 0.93 | 1.13 | 1.56x faster than dash | 3% |

| parsing | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| 20,000 lines of functions, never called | **10.2** | 38.4 | 11.7 | 17.7 | 1.15x faster than dash | 7% |
| 20,000 plain commands | **14.9** | 134 | 32.9 | 38.9 | 2.2x faster than dash | 2% |
| 6,000 lines of case, if and here-documents | **4.95** | 15.1 | 6.58 | 6.74 | 1.33x faster than dash | 9% |

| loops | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| while with [ ] and $(( )) | **7.58** | 95.7 | 41.9 | 49.1 | 5.5x faster than dash | 2% |
| for over 30,000 words | **3.71** | 35.8 | 8.29 | 12.1 | 2.2x faster than dash | 5% |
| for ((;;)) | **6.95** | 88.8 | – | – | 12.8x faster than bash | 5% |
| until, nested, with break and continue | **11.6** | 138 | 49.3 | 64.9 | 4.3x faster than dash | 2% |

| variables | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| assign and join | **10.5** | 124 | 47.0 | 55.7 | 4.5x faster than dash | 7% |
| build a 100 KB string | **3.45** | 4,352 | 291 | 297 | 85x faster than dash | 6% |
| s+=text, 50,000 times | **5.31** | 92.7 | – | – | 17.4x faster than bash | 5% |
| ${x#..} ${x%..} ${x##..} ${x%%..} | **7.44** | 112 | 34.2 | 39.4 | 4.6x faster than dash | 2% |
| ${x:-..} ${x:+..} ${#x} | **6.33** | 74.1 | 21.2 | 27.2 | 3.3x faster than dash | 7% |
| ${x/a/b} ${x//a/b} ${x:1:3} | **8.99** | 70.0 | – | – | 7.8x faster than bash | 5% |
| split on IFS | **7.72** | 46.6 | 20.1 | 24.2 | 2.6x faster than dash | 2% |
| case with patterns | **6.93** | 79.9 | 20.4 | 34.2 | 2.9x faster than dash | 2% |
| [[ == ]] and [[ =~ ]] | **9.92** | 89.3 | – | – | 9.0x faster than bash | 5% |

| arithmetic | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| $(( )) with six operators | **6.14** | 92.1 | 25.4 | 51.6 | 4.1x faster than dash | 4% |
| (( )) | **5.09** | 82.4 | – | – | 16.2x faster than bash | 5% |
| primes below 3,000 by division | **10.7** | 140 | 45.2 | 79.5 | 4.2x faster than dash | 2% |

| arrays | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| append, sum and copy 20,000 | **9.89** | 99.5 | – | – | 10.1x faster than bash | 5% |
| sieve to 20,000 | **8.05** | 128 | – | – | 16.0x faster than bash | 5% |
| associative, 5,000 keys | **3.91** | 27.3 | – | – | 7.0x faster than bash | 5% |

| functions | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| call with two arguments | **8.82** | 116 | 35.0 | 42.5 | 4.0x faster than dash | 2% |
| recursion: fib 17 with local | **5.92** | 70.0 | – | – | 11.8x faster than bash | 5% |

| output | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| echo 30,000 lines | **64.5** | 190 | 97.4 | 106 | 1.51x faster than dash | 2% |
| printf with four fields | **25.8** | 78.6 | 39.5 | 45.4 | 1.53x faster than dash | 2% |
| echo into a file, opened each time | **22.0** | 48.6 | 30.0 | 26.3 | 1.20x faster than BusyBox ash | 2% |

| command substitution | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| $(echo) | **1.00** | 279 | 152 | 153 | 152x faster than dash | 9% |
| $(function) with a local change | **1.37** | 299 | 137 | 127 | 93x faster than BusyBox ash | 2% |
| $(/bin/true) | **105** | 183 | 140 | 140 | 1.33x faster than BusyBox ash | 2% |
| $(basename) and $(dirname) | 122 | 178 | 134 | **32.7** | 3.7x slower than BusyBox ash | 2% |
| $(cat file) of 1 MB | **13.8** | 70.0 | 43.2 | 43.3 | 3.1x faster than dash | 5% |
| subshell ( ) | **1.00** | 274 | 147 | 151 | 147x faster than dash | 2% |

| pipelines | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| echo into read | **3.11** | 195 | 105 | 113 | 34x faster than dash | 5% |
| echo \| /bin/cat | **111** | 178 | 145 | 145 | 1.30x faster than BusyBox ash | 7% |
| three programs | **94.8** | 118 | 118 | 115 | 1.21x faster than BusyBox ash | 2% |
| cat into while read, 20,000 lines | **8.03** | 131 | 107 | 271 | 13.4x faster than dash | 3% |

| globbing | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| * over 2,000 names | **12.6** | 23.6 | 18.0 | 17.4 | 1.38x faster than BusyBox ash | 8% |
| */[a-c]*.txt over 50 folders | **4.31** | 6.67 | 4.78 | 4.94 | 1.11x faster than dash | 2% |

| reading | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| while read -r, 20,000 lines | **6.71** | 72.8 | 140 | 229 | 10.8x faster than bash | 2% |
| while IFS=: read -r a b c | **7.59** | 48.5 | 61.5 | 101 | 6.4x faster than bash | 4% |
| a here-document of 200 lines, 50 times | **4.81** | 85.9 | 79.5 | 157 | 16.5x faster than dash | 8% |

| programs | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| /bin/true, 500 times | **172** | 264 | 183 | 226 | 1.06x faster than dash | 2% |
| found in PATH, with a variable and a redirection | 157 | 220 | 164 | **44.2** | 3.6x slower than BusyBox ash | 5% |
| ten in the background, then wait | **32.2** | 64.8 | 45.1 | 40.4 | 1.25x faster than BusyBox ash | 2% |
| cat, head, wc, grep, sed, cut, tr, sort on a small file | 99.3 | 126 | 95.9 | **49.5** | 2.0x slower than BusyBox ash | 2% |

| other | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| eval | **8.32** | 67.5 | 21.4 | 28.0 | 2.6x faster than dash | 3% |
| getopts | **6.56** | 39.9 | 13.0 | 15.3 | 2.0x faster than dash | 2% |
| test -f, -d, -s | **15.0** | 59.9 | 24.4 | 31.6 | 1.63x faster than dash | 4% |

| memory (KB) | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| at start | **1,568** | 3,624 | 1,852 | 1,668 | 1.06x smaller than BusyBox ash | 2% |
| after 100,000 loops with strings | **1,564** | 3,712 | 1,852 | 1,736 | 1.11x smaller than BusyBox ash | 2% |
| with 20,000 lines of functions loaded | **3,656** | 15,576 | 4,524 | 4,524 | 1.24x smaller than dash | 2% |
| with a 1 MB variable | **3,268** | 5,808 | 3,924 | 3,532 | 1.08x smaller than BusyBox ash | 2% |

| real scripts | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| autoconf's config.sub, 60 systems | **100** | 271 | 143 | 118 | 1.18x faster than BusyBox ash | 2% |
| GNU hello: configure --help | 15.6 | 32.9 | 41.7 | **12.9** | 1.21x slower than BusyBox ash | 10% |
| GNU hello: configure, answers cached | **1,305** | 1,523 | 1,460 | 1,387 | 1.06x faster than BusyBox ash | 2% |
| zlib: configure | **326** | 347 | 397 | 358 | 1.06x faster than bash | 4% |
| ffmpeg: configure --list-decoders | **36.6** | 84.6 | 58.0 | 48.4 | 1.32x faster than BusyBox ash | 2% |
| git's tests: t0000-basic, 92 checks | 3,693 | 3,900 | 3,948 | **3,564** | tied with BusyBox ash | 5% |
| git's tests: t3070-wildmatch, 1,891 checks | 6,558 | 11,952 | 6,742 | **4,828** | 1.36x slower than BusyBox ash | 22% |
| testssl.sh, 25,000 lines of bash: --help | **32.7** | 87.0 | – | – | 2.7x faster than bash | 5% |
| 226 one-liners any shell runs | **317** | 508 | 369 (224 of 226 right) | 147 (219 of 226 right) | 1.60x faster than bash | 5% |
| 113 one-liners for bash | **74.2** | 173 | 1,071 (17 of 113 right) | 63.7 (44 of 113 right) | 2.3x faster than bash | 5% |

| size (KB) | bsh | bash | dash | BusyBox ash | bsh against the best other | noise |
|---|--:|--:|--:|--:|---|--:|
| the program, stripped | 1,724 | 1,412 | **127** | 2,075 | 13.6x larger than dash | 2% |

## Non-wins

- **level** — start-up: nothing: `-c :` (tied with BusyBox ash, noise 8%)
- **lost** — start-up: one program: `-c /bin/true` (1.17x slower than BusyBox ash, noise 6%)
- **level** — start-up: two programs: `-c '/bin/true; /bin/true'` (tied with BusyBox ash, noise 15%)
- **lost** — command substitution: $(basename) and $(dirname) (3.7x slower than BusyBox ash, noise 2%)
- **lost** — programs: found in PATH, with a variable and a redirection (3.6x slower than BusyBox ash, noise 5%)
- **lost** — programs: cat, head, wc, grep, sed, cut, tr, sort on a small file (2.0x slower than BusyBox ash, noise 2%)
- **lost** — real scripts: GNU hello: configure --help (1.21x slower than BusyBox ash, noise 10%)
- **level** — real scripts: git's tests: t0000-basic, 92 checks (tied with BusyBox ash, noise 5%)
- **lost** — real scripts: git's tests: t3070-wildmatch, 1,891 checks (1.36x slower than BusyBox ash, noise 22%)
- **lost** — size (KB): the program, stripped (13.6x larger than dash, noise 2%)

## Versions

- bsh: commit 0475ef1 (Blood 0.0.22, static musl via `./build.sh`)
- bash: GNU bash, version 5.2.21(1)-release (x86_64-pc-linux-gnu)
- dash: 0.5.12-6ubuntu5
- BusyBox ash: BusyBox v1.36.1 (Ubuntu 1:1.36.1-6ubuntu3.1) multi-call binary.

bash, dash and BusyBox are Ubuntu 24.04's packages.

## Repeat it

On Ubuntu 24.04, with nothing else running:

```sh
./build.sh ./bsh
work=$(mktemp -d)
uv run --no-project python bench/setup.py "$work"
uv run --no-project python bench/run.py "$work" --bsh ./bsh --shells bash,dash,ash --rounds 7 --json forward.json
uv run --no-project python bench/run.py "$work" --bsh ./bsh --shells bash,dash,ash --rounds 7 --reverse --json reverse.json
```
