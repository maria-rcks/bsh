# The numbers

Best of twelve shells in 52 of 69 tests, tied in 6, behind in 11. Only shells that print exactly what bash prints count, and a dash means that one doesn't, or can't run the test at all.

8 processors, AMD EPYC, Linux 7.0.0, 2026-12-23, bsh at commit ac1a835. Medians of 5 rounds, three for scripts of several seconds, with all shells in turn. Milliseconds, or KB where it says so; less is better, the best is bold. Everything ran twice: "noise" is how far half of the other shells moved against each other between the two runs, 2% at least, and results closer than that are tied.


| start-up | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| nothing: `-c :` | **0.26** | 0.74 | 0.35 | 0.33 | 0.50 | 0.62 | 0.84 | 0.59 | – | – | – | – | 1.26x faster than BusyBox ash | 8% |
| one builtin: `-c 'echo hi'` | **0.32** | 0.78 | 0.43 | 0.41 | 0.57 | 0.68 | 0.87 | 0.69 | – | – | – | – | 1.29x faster than BusyBox ash | 4% |
| one program: `-c /bin/true` | **0.51** | 0.97 | 0.70 | 0.55 | 0.72 | 0.80 | 1.14 | 0.86 | – | – | – | – | 1.07x faster than BusyBox ash | 4% |
| two programs: `-c '/bin/true; /bin/true'` | **0.85** | 1.54 | 0.99 | 0.98 | 1.48 | 1.21 | 1.52 | 1.19 | – | – | – | – | 1.15x faster than BusyBox ash | 8% |
| an empty script file | **0.24** | 0.69 | 0.35 | 0.31 | 0.53 | 0.62 | 0.81 | 0.63 | – | – | – | – | 1.29x faster than BusyBox ash | 3% |

| parsing | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| 20,000 lines of functions, never called | 6.07 | 18.2 | **5.61** | 8.55 | 16.1 | 10.7 | 13.5 | 18.9 | – | – | – | – | 1.08x slower than dash | 7% |
| 20,000 plain commands | **11.0** | 74.5 | 17.9 | 21.1 | 38.4 | 35.2 | 43.9 | 54.4 | – | – | – | – | 1.63x faster than dash | 3% |
| 6,000 lines of case, if and here-documents | 3.49 | 6.77 | **3.32** | 3.75 | 14.7 | 14.4 | 18.0 | 8.79 | – | – | – | – | tied with dash | 5% |

| loops | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| while with [ ] and $(( )) | **5.65** | 58.7 | 20.5 | 28.8 | 42.4 | 24.6 | 49.0 | 78.2 | – | – | – | – | 3.6x faster than dash | 2% |
| for over 30,000 words | **2.58** | 16.1 | 3.93 | 7.38 | 7.48 | 5.38 | 8.37 | 15.1 | – | – | – | – | 1.53x faster than dash | 9% |
| for ((;;)) | **3.84** | 45.8 | – | – | – | 12.0 | 35.1 | – | – | – | – | – | 3.1x faster than ksh93 | 2% |
| until, nested, with break and continue | **8.66** | 80.0 | 21.7 | 33.4 | 58.6 | 35.3 | 63.8 | 106 | – | – | – | – | 2.5x faster than dash | 2% |

| variables | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| assign and join | **8.65** | 78.9 | 29.7 | 29.2 | 52.1 | 34.2 | 47.5 | 84.1 | – | – | – | – | 3.4x faster than BusyBox ash | 11% |
| build a 100 KB string | **4.22** | 4,553 | 269 | 322 | 1,185 | 34.1 | 504 | 1,541 | – | – | – | – | 8.1x faster than ksh93 | 2% |
| s+=text, 50,000 times | **4.47** | 61.8 | – | – | – | 28.7 | 79.3 | – | – | – | – | – | 6.4x faster than ksh93 | 2% |
| ${x#..} ${x%..} ${x##..} ${x%%..} | **8.77** | 79.2 | 21.8 | 37.9 | 56.9 | 54.4 | 71.4 | 55.5 | – | – | – | – | 2.5x faster than dash | 2% |
| ${x:-..} ${x:+..} ${#x} | **5.17** | 47.0 | 12.9 | 16.9 | 27.1 | 18.5 | 33.3 | 53.2 | – | – | – | – | 2.5x faster than dash | 6% |
| ${x/a/b} ${x//a/b} ${x:1:3} | **12.2** | 45.8 | – | – | – | 34.7 | 39.2 | – | – | – | – | – | 2.8x faster than ksh93 | 16% |
| split on IFS | **8.21** | 47.6 | 19.3 | 25.1 | 45.0 | 24.7 | 64.1 | 70.4 | – | – | – | – | 2.3x faster than dash | 4% |
| case with patterns | 14.4 | 56.9 | **14.0** | 24.6 | 49.4 | 29.0 | 39.4 | 134 | – | – | – | – | 1.03x slower than dash | 2% |
| [[ == ]] and [[ =~ ]] | **6.39** | 75.2 | – | – | – | 14.0 | 68.6 | – | – | – | – | – | 2.2x faster than ksh93 | 12% |

| arithmetic | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| $(( )) with six operators | **5.26** | 77.5 | 22.7 | 37.7 | 69.4 | 58.3 | 52.5 | 82.2 | – | – | – | – | 4.3x faster than dash | 8% |
| (( )) | **4.37** | 54.7 | – | – | – | 31.0 | 22.7 | – | – | – | – | – | 5.2x faster than zsh | 2% |
| primes below 3,000 by division | **10.0** | 117 | 36.8 | 60.3 | 88.4 | 49.8 | 98.1 | 160 | – | – | – | – | 3.7x faster than dash | 4% |

| arrays | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| append, sum and copy 20,000 | **9.28** | 65.7 | – | – | – | 83.8 | 147 | – | – | – | – | – | 7.1x faster than bash | 4% |
| sieve to 20,000 | **7.19** | 104 | – | – | – | 56.1 | 333 | – | – | – | – | – | 7.8x faster than ksh93 | 2% |
| associative, 5,000 keys | **4.39** | 28.7 | – | – | – | 16.0 | 19.6 | – | – | – | – | – | 3.7x faster than ksh93 | 2% |

| functions | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| call with two arguments | **10.2** | 115 | 30.1 | 38.4 | 67.1 | 40.2 | 156 | 103 | – | – | – | – | 3.0x faster than dash | 11% |
| recursion: fib 17 with local | **5.84** | 59.6 | – | – | 23.2 | – | 54.2 | 53.5 | – | – | – | – | 4.0x faster than mksh | 2% |

| output | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| echo 30,000 lines | **65.8** | 184 | 91.2 | 97.8 | 135 | 109 | 148 | 244 | – | – | – | – | 1.39x faster than dash | 2% |
| printf with four fields | **23.7** | 57.0 | 35.6 | 34.7 | 7,301 | 40.8 | 53.5 | 78.1 | – | – | – | – | 1.46x faster than BusyBox ash | 4% |
| echo into a file, opened each time | **21.0** | 36.5 | 23.2 | 24.0 | 37.4 | 31.4 | 35.5 | 48.4 | – | – | – | – | 1.11x faster than dash | 4% |

| command substitution | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| $(echo) | **0.95** | 329 | 173 | 173 | 213 | 4.19 | 274 | 268 | – | – | – | – | 4.4x faster than ksh93 | 8% |
| $(function) with a local change | **1.20** | 321 | 204 | 176 | 234 | 5.08 | 347 | 253 | – | – | – | – | 4.2x faster than ksh93 | 11% |
| $(/bin/true) | 98.7 | 164 | 127 | 129 | 143 | **94.5** | 163 | 133 | – | – | – | – | 1.04x slower than ksh93 | 2% |
| $(basename) and $(dirname) | 97.4 | 155 | 124 | **34.6** | 135 | 106 | 154 | 142 | – | – | – | – | 2.8x slower than BusyBox ash | 3% |
| $(cat file) of 1 MB | **16.0** | 64.9 | 39.2 | 38.8 | 65.8 | 19.2 | 73.5 | 112 | – | – | – | – | 1.20x faster than ksh93 | 9% |
| subshell ( ) | **0.86** | 238 | 151 | 133 | 199 | 2.94 | 254 | 257 | – | – | – | – | 3.4x faster than ksh93 | 7% |

| pipelines | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| echo into read | **2.32** | 184 | 108 | 94.8 | 133 | 66.6 | 93.2 | 132 | – | – | – | – | 29x faster than ksh93 | 8% |
| echo \| /bin/cat | **102** | 159 | 132 | 127 | 145 | 137 | 166 | 147 | – | – | – | – | 1.25x faster than BusyBox ash | 4% |
| three programs | **74.8** | 111 | 92.1 | 84.7 | 95.3 | 94.9 | 115 | 100 | – | – | – | – | 1.13x faster than BusyBox ash | 6% |
| cat into while read, 20,000 lines | **7.60** | 141 | 94.4 | 252 | 108 | 39.1 | 137 | 339 | – | – | – | – | 5.1x faster than ksh93 | 6% |

| globbing | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| * over 2,000 names | **10.1** | 18.1 | 12.4 | 14.8 | 15.5 | 19.4 | 20.3 | 19.5 | – | – | – | – | 1.23x faster than dash | 6% |
| */[a-c]*.txt over 50 folders | **3.45** | 4.52 | 3.51 | 3.55 | 4.00 | 7.73 | 4.57 | 5.64 | – | – | – | – | tied with dash | 11% |

| reading | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| while read -r, 20,000 lines | **6.37** | 58.6 | 132 | 252 | 152 | 18.9 | 154 | 70.1 | – | – | – | – | 3.0x faster than ksh93 | 2% |
| while IFS=: read -r a b c | **6.00** | 32.8 | 46.3 | 87.8 | 57.9 | 12.3 | 68.8 | 42.0 | – | – | – | – | 2.0x faster than ksh93 | 4% |
| a here-document of 200 lines, 50 times | **4.88** | 94.7 | 68.9 | 160 | 99.6 | 11.5 | 168 | 46.9 | – | – | – | – | 2.4x faster than ksh93 | 3% |

| programs | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| /bin/true, 500 times | **150** | 230 | 155 | 186 | 234 | 159 | 279 | 213 | – | – | – | – | 1.03x faster than dash | 2% |
| found in PATH, with a variable and a redirection | 134 | 183 | 131 | **44.4** | 159 | 144 | 203 | 173 | – | – | – | – | 3.0x slower than BusyBox ash | 6% |
| ten in the background, then wait | **20.9** | 43.8 | 29.4 | 27.4 | 35.1 | 39.1 | 55.8 | 34.5 | – | – | – | – | 1.31x faster than BusyBox ash | 4% |
| cat, head, wc, grep, sed, cut, tr, sort on a small file | 74.2 | 101 | 74.5 | **38.5** | 93.1 | 81.6 | 103 | 88.9 | – | – | – | – | 1.93x slower than BusyBox ash | 4% |

| other | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| eval | **6.07** | 40.9 | 11.3 | 17.2 | 28.2 | 22.7 | 28.9 | 43.9 | – | – | – | – | 1.87x faster than dash | 2% |
| getopts | 7.04 | 25.4 | **6.92** | 9.83 | 59.1 | 8.57 | 20.6 | 32.4 | – | – | – | – | tied with dash | 3% |
| test -f, -d, -s | **12.6** | 40.4 | 16.4 | 21.9 | 29.0 | 14.6 | 39.8 | 54.3 | – | – | – | – | 1.16x faster than ksh93 | 3% |

| memory (KB) | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| at start | **1,528** | 3,688 | 1,852 | 1,672 | 2,228 | 3,420 | 3,800 | 2,896 | – | – | – | – | 1.09x smaller than BusyBox ash | 2% |
| after 100,000 loops with strings | **1,528** | 3,672 | 1,852 | 1,736 | 2,292 | 3,428 | 3,824 | 2,916 | – | – | – | – | 1.14x smaller than BusyBox ash | 2% |
| with 20,000 lines of functions loaded | **2,864** | 15,460 | 4,520 | 4,520 | 8,496 | 8,636 | 4,840 | 13,436 | – | – | – | – | 1.58x smaller than dash | 2% |
| with a 1 MB variable | 3,636 | 5,760 | 3,924 | **3,532** | 4,320 | 5,496 | 7,820 | 12,796 | – | – | – | – | 1.03x larger than BusyBox ash | 2% |

| real scripts | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| autoconf's config.sub, 60 systems | **90.1** | 206 | 124 | 103 | 162 | 162 | 256 | 203 | – | – | – | – | 1.14x faster than BusyBox ash | 2% |
| GNU hello: configure --help | 10.2 | 20.1 | 27.2 | **8.87** | 16.3 | 11.2 | 19.7 | 18.5 | – | – | – | – | 1.15x slower than BusyBox ash | 2% |
| GNU hello: configure, answers cached | 1,257 | 1,440 | 1,346 | **1,250** | 1,342 | 1,302 | 1,484 | – | – | – | – | – | tied with BusyBox ash | 3% |
| zlib: configure | 209 | 245 | 205 | **191** | 230 | 212 | 221 | 234 | – | – | – | – | 1.10x slower than BusyBox ash | 5% |
| ffmpeg: configure --list-decoders | **24.4** | 56.8 | 37.9 | 34.6 | 73.9 | 35.8 | 60.5 | 46.3 | – | – | – | – | 1.42x faster than BusyBox ash | 2% |
| git's tests: t0000-basic, 92 checks | 2,682 | 3,065 | 2,653 | 2,766 | 3,178 | – | **2,609** | 2,897 | – | – | – | – | tied with zsh | 4% |
| git's tests: t3070-wildmatch, 1,891 checks | 6,119 | 7,614 | 6,211 | **4,473** | 12,200 | – | 8,936 | 8,289 | – | – | – | – | 1.37x slower than BusyBox ash | 8% |
| testssl.sh, 25,000 lines of bash: --help | **32.2** | 87.0 | – | – | – | – | – | – | – | – | – | – | 2.7x faster than bash | 5% |
| 226 one-liners any shell runs | 313 | 451 | 367 (224 of 226 right) | 167 (219 of 226 right) | 391 (224 of 226 right) | **307** | 520 (224 of 226 right) | 278 (224 of 226 right) | – | – | – | – | tied with ksh93 | 5% |
| 113 one-liners for bash | **83.2** | 178 | 1,071 (17 of 113 right) | 72.1 (44 of 113 right) | 108 (67 of 113 right) | 139 (80 of 113 right) | 1,150 (86 of 113 right) | 116 (39 of 113 right) | – | – | – | – | 2.1x faster than bash | 5% |

| size (KB) | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| the program, stripped | 1,402 | 1,412 | **127** | 2,075 | 303 | 1,399 | 953 | 435 | – | – | – | – | 11.1x larger than dash | 2% |

## Versions

- bash: GNU bash, version 5.2.21(1)-release (x86_64-pc-linux-gnu)
- dash: 0.5.12-6ubuntu5
- BusyBox ash: BusyBox v1.36.1 (Ubuntu 1:1.36.1-6ubuntu3.1) multi-call binary.
- mksh: @(#)MIRBSD KSH R59 2024/02/01 +Debian
- ksh93: Version AJM 93u+m/1.0.8 2024-01-01
- zsh: zsh 5.9 (x86_64-ubuntu-linux-gnu)
- yash: Yet another shell, version 2.55

bash, dash, BusyBox, mksh, ksh93, yash and zsh are Ubuntu 24.04's packages; `bench/shells.sh` fetches the others. zsh runs as `--emulate ksh`, brush, fish and nushell without their start-up files. fish and nushell have languages of their own and can run few of these tests.

## Repeat it

On Ubuntu 24.04, with nothing else running:

```sh
sudo apt-get install dash busybox-static mksh ksh yash zsh git make gcc perl
bench/shells.sh ~/opt; export PATH=~/opt/bin:$PATH
python3 bench/setup.py ~/work
python3 bench/run.py ~/work --bsh ./bsh --json one.json; python3 bench/run.py ~/work --bsh ./bsh --json two.json
python3 bench/readme.py two.json one.json
```
