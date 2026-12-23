# The numbers

Best of twelve shells in 47 of 69 tests, tied in 9, behind in 13. Only shells that print exactly what bash prints count, and a dash means that one doesn't, or can't run the test at all.

8 processors, AMD EPYC, Linux 7.0.0, 2026-12-23, bsh at commit 85badac. Medians of 5 rounds, three for scripts of several seconds, with all shells in turn. Milliseconds, or KB where it says so; less is better, the best is bold. Everything ran twice: "noise" is how far half of the other shells moved against each other between the two runs, 2% at least, and results closer than that are tied.


| start-up | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| nothing: `-c :` | **0.34** | 1.02 | 0.52 | 0.44 | 0.72 | 0.83 | 1.07 | 0.86 | 2.36 | 1.49 | 1.26 | – | 1.32x faster than BusyBox ash | 17% |
| one builtin: `-c 'echo hi'` | **0.39** | 1.22 | 0.50 | 0.48 | 0.70 | 1.01 | 1.16 | 0.94 | 2.40 | 1.37 | 1.14 | 8.55 | 1.22x faster than BusyBox ash | 10% |
| one program: `-c /bin/true` | **0.86** | 1.42 | 1.28 | 1.04 | 1.24 | 1.33 | 1.72 | 1.28 | 2.75 | 4.06 | 2.57 | 10.4 | 1.21x faster than BusyBox ash | 14% |
| two programs: `-c '/bin/true; /bin/true'` | 1.40 | 2.51 | 1.46 | **1.38** | 2.06 | 2.15 | 2.61 | 2.13 | 4.18 | 4.32 | 2.75 | 10.7 | tied with BusyBox ash | 18% |
| an empty script file | **0.36** | 1.14 | 0.51 | 0.46 | 0.67 | 0.93 | 1.18 | 0.84 | 2.62 | 1.85 | 1.14 | 8.36 | 1.29x faster than BusyBox ash | 10% |

| parsing | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| 20,000 lines of functions, never called | 13.6 | 26.4 | **8.57** | 13.2 | 30.5 | 15.3 | 20.4 | 23.0 | 96.1 | 145 | – | – | 1.58x slower than dash | 8% |
| 20,000 plain commands | **16.1** | 107 | 23.9 | 28.2 | 55.6 | 49.2 | 58.9 | 77.2 | 65.3 | 466 | – | – | 1.49x faster than dash | 8% |
| 6,000 lines of case, if and here-documents | 4.92 | 9.77 | **4.91** | 5.95 | 24.6 | 18.5 | 28.1 | 11.5 | 14.9 | 87.5 | – | – | tied with dash | 8% |

| loops | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| while with [ ] and $(( )) | **6.81** | 78.5 | 31.8 | 36.1 | 59.7 | 33.0 | 65.2 | 92.2 | 56.8 | 587 | – | – | 4.7x faster than dash | 6% |
| for over 30,000 words | **3.27** | 23.9 | 5.56 | 9.10 | 11.9 | 9.93 | 13.4 | 17.5 | 16.2 | 186 | – | – | 1.70x faster than dash | 4% |
| for ((;;)) | **5.34** | 70.8 | – | – | – | 21.0 | 48.3 | – | 59.6 | 214 | – | – | 3.9x faster than ksh93 | 8% |
| until, nested, with break and continue | **9.31** | 99.1 | 32.2 | 45.7 | 92.8 | 48.3 | 83.4 | 116 | 174 | 1,545 | – | – | 3.5x faster than dash | 7% |

| variables | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| assign and join | **10.5** | 96.6 | 28.9 | 40.4 | 60.4 | 40.4 | 57.2 | 91.3 | 59.1 | 1,004 | – | – | 2.8x faster than dash | 4% |
| build a 100 KB string | **2.79** | 3,701 | 231 | 280 | 914 | 29.5 | 376 | 1,209 | 73.2 | 580 | – | – | 10.6x faster than ksh93 | 7% |
| s+=text, 50,000 times | **3.61** | 50.1 | – | – | – | 22.8 | 64.9 | – | 297 | 94.8 | – | – | 6.3x faster than ksh93 | 2% |
| ${x#..} ${x%..} ${x##..} ${x%%..} | **8.37** | 65.1 | 18.5 | 21.4 | 48.2 | 48.5 | 48.4 | 40.2 | 57.7 | 474 | – | – | 2.2x faster than dash | 3% |
| ${x:-..} ${x:+..} ${#x} | **4.63** | 39.2 | 10.8 | 13.6 | 22.9 | 15.9 | 21.7 | 37.7 | 25.0 | 326 | – | – | 2.3x faster than dash | 2% |
| ${x/a/b} ${x//a/b} ${x:1:3} | **8.96** | 44.6 | – | – | – | 26.5 | 33.4 | – | 106 | 192 | – | – | 3.0x faster than ksh93 | 14% |
| split on IFS | **7.16** | 31.6 | 10.4 | 14.0 | 30.4 | 15.5 | 36.2 | 35.1 | 33.4 | 353 | – | – | 1.45x faster than dash | 4% |
| case with patterns | **11.0** | 48.1 | 13.3 | 21.0 | 41.6 | 29.7 | 36.6 | 111 | 38.1 | 796 | – | – | 1.21x faster than dash | 4% |
| [[ == ]] and [[ =~ ]] | **8.75** | 71.0 | – | – | – | 8.89 | 66.5 | – | 62.8 | 286 | – | – | tied with ksh93 | 4% |

| arithmetic | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| $(( )) with six operators | **5.47** | 66.1 | 17.8 | 34.0 | 48.9 | 38.7 | 39.0 | 64.7 | 41.6 | 666 | – | – | 3.3x faster than dash | 4% |
| (( )) | **2.84** | 42.6 | – | – | – | 25.2 | 24.9 | – | 36.4 | 123 | – | – | 8.8x faster than zsh | 8% |
| primes below 3,000 by division | **8.52** | 92.7 | 30.9 | 44.0 | 77.2 | 41.0 | 78.6 | 110 | 99.5 | 848 | – | – | 3.6x faster than dash | 4% |

| arrays | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| append, sum and copy 20,000 | **6.99** | 52.6 | – | – | – | 55.2 | 109 | – | 42.4 | 205 | – | – | 6.1x faster than Oils | 6% |
| sieve to 20,000 | **5.38** | 75.3 | – | – | – | 37.9 | 256 | – | 39.5 | 324 | – | – | 7.0x faster than ksh93 | 13% |
| associative, 5,000 keys | **3.18** | 15.8 | – | – | – | 9.74 | 11.5 | – | 12.1 | 80.5 | – | – | 3.1x faster than ksh93 | 11% |

| functions | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| call with two arguments | **6.02** | 63.9 | 15.8 | 23.8 | 40.9 | 30.3 | 114 | 67.4 | 45.4 | 531 | – | – | 2.6x faster than dash | 3% |
| recursion: fib 17 with local | **3.96** | 40.6 | – | – | 18.2 | – | 35.7 | 31.9 | 165 | 253 | – | – | 4.6x faster than mksh | 5% |

| output | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| echo 30,000 lines | **43.1** | 123 | 58.3 | 68.1 | 92.6 | 71.6 | 99.6 | 150 | 108 | 794 | – | – | 1.35x faster than dash | 2% |
| printf with four fields | **20.6** | 46.2 | 25.1 | 29.4 | 5,584 | 28.9 | 40.1 | 58.5 | 49.2 | 286 | – | – | 1.22x faster than dash | 13% |
| echo into a file, opened each time | **14.9** | 31.3 | 20.6 | 20.6 | 26.3 | 27.0 | 27.6 | 34.0 | 31.6 | 141 | – | – | 1.38x faster than dash | 2% |

| command substitution | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| $(echo) | **0.68** | 241 | 124 | 126 | 170 | 3.78 | 227 | 199 | 442 | 93.6 | – | – | 5.6x faster than ksh93 | 8% |
| $(function) with a local change | **1.34** | 331 | 165 | 165 | 227 | 5.37 | 311 | 281 | 579 | 170 | – | – | 4.0x faster than ksh93 | 4% |
| $(/bin/true) | **116** | 228 | 155 | 169 | 205 | 160 | 253 | 208 | 282 | 377 | – | – | 1.33x faster than dash | 3% |
| $(basename) and $(dirname) | 179 | 247 | 241 | **74.6** | 233 | 200 | 231 | 255 | 323 | 354 | – | – | 2.4x slower than BusyBox ash | 10% |
| $(cat file) of 1 MB | 57.7 | 82.0 | 52.4 | 56.0 | 109 | **36.3** | 112 | 197 | 101 | 68.8 | – | – | 1.59x slower than ksh93 | 10% |
| subshell ( ) | **1.86** | 419 | 205 | 219 | 256 | 5.33 | 393 | 379 | 508 | 40.4 | – | – | 2.9x faster than ksh93 | 10% |

| pipelines | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| echo into read | **3.80** | 254 | 181 | 154 | 199 | 124 | 188 | 274 | 369 | 103 | – | – | 27x faster than brush | 7% |
| echo \| /bin/cat | **200** | 347 | 255 | 301 | 238 | 278 | 393 | 273 | 344 | 383 | – | – | 1.19x faster than mksh | 9% |
| three programs | 273 | 295 | **223** | 232 | 296 | 258 | 335 | 297 | 377 | 536 | – | – | 1.22x slower than dash | 12% |
| cat into while read, 20,000 lines | **15.1** | 177 | 119 | 277 | 127 | 50.8 | 161 | 375 | 246 | 417 | – | – | 3.4x faster than ksh93 | 4% |

| globbing | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| * over 2,000 names | 20.8 | 29.6 | 16.6 | **16.4** | 21.5 | 27.5 | 27.3 | 35.2 | 33.5 | 75.9 | – | – | 1.27x slower than BusyBox ash | 9% |
| */[a-c]*.txt over 50 folders | 6.56 | 7.32 | **5.36** | 5.45 | 6.55 | 9.21 | 7.93 | 9.54 | 12.4 | 28.2 | – | – | 1.22x slower than dash | 7% |

| reading | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| while read -r, 20,000 lines | **9.27** | 75.6 | 159 | 274 | 193 | 30.1 | 215 | 91.5 | 331 | 515 | – | – | 3.2x faster than ksh93 | 7% |
| while IFS=: read -r a b c | **9.67** | 50.2 | 68.7 | 105 | 76.2 | 19.9 | 92.0 | 48.2 | 130 | 261 | – | – | 2.1x faster than ksh93 | 2% |
| a here-document of 200 lines, 50 times | **8.33** | 124 | 122 | 240 | 146 | 24.1 | 267 | 64.5 | 319 | 567 | – | – | 2.9x faster than ksh93 | 10% |

| programs | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| /bin/true, 500 times | 547 | 852 | 509 | 598 | 619 | **473** | 1,116 | 748 | 877 | 1,633 | – | – | 1.16x slower than ksh93 | 8% |
| found in PATH, with a variable and a redirection | 406 | 602 | 345 | **132** | 497 | 407 | 644 | 500 | 675 | 1,024 | – | – | 3.1x slower than BusyBox ash | 7% |
| ten in the background, then wait | 171 | 124 | 99.7 | **91.5** | 106 | 126 | 222 | 120 | 132 | 784 | – | – | 1.87x slower than BusyBox ash | 11% |
| cat, head, wc, grep, sed, cut, tr, sort on a small file | 312 | 381 | 248 | **167** | 338 | 329 | 461 | 346 | 488 | 540 | – | – | 1.87x slower than BusyBox ash | 7% |

| other | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| eval | **9.33** | 63.6 | 20.3 | 25.6 | 42.1 | 32.1 | 40.6 | 60.1 | 53.0 | 567 | – | – | 2.2x faster than dash | 7% |
| getopts | **11.3** | 41.8 | 11.5 | 16.6 | 75.0 | 13.4 | 27.9 | 36.1 | 72.9 | 238 | – | – | tied with dash | 6% |
| test -f, -d, -s | **19.9** | 53.0 | 26.3 | 31.5 | 40.3 | 25.1 | 60.9 | 67.7 | 59.1 | 424 | – | – | 1.26x faster than ksh93 | 5% |

| memory (KB) | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| at start | **1,184** | 3,660 | 1,852 | 1,672 | 2,228 | 3,388 | 3,780 | 2,888 | 6,936 | 5,076 | – | – | 1.41x smaller than BusyBox ash | 2% |
| after 100,000 loops with strings | **1,256** | 3,692 | 1,852 | 1,736 | 2,292 | 3,408 | 3,792 | 2,880 | 8,580 | 6,156 | – | – | 1.38x smaller than BusyBox ash | 2% |
| with 20,000 lines of functions loaded | 6,416 | 15,444 | **4,520** | 4,524 | 8,488 | 8,632 | 4,816 | 13,448 | 29,072 | 50,212 | – | – | 1.42x larger than dash | 2% |
| with a 1 MB variable | 4,284 | 5,812 | 3,924 | **3,532** | 4,388 | 5,560 | 7,820 | 12,848 | 9,984 | 6,856 | – | – | 1.21x larger than BusyBox ash | 2% |

| real scripts | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| autoconf's config.sub, 60 systems | 521 | 941 | 679 | **481** | 819 | 850 | 1,208 | 937 | 1,296 | 5,282 | – | – | tied with BusyBox ash | 14% |
| GNU hello: configure --help | **41.2** | 81.8 | 107 | 51.4 | 72.3 | 58.0 | 94.0 | 94.1 | 96.8 | 293 | – | – | 1.25x faster than BusyBox ash | 15% |
| GNU hello: configure, answers cached | **2,041** | 2,962 | 2,583 | 2,070 | 3,028 | 2,682 | 2,824 | – | 3,306 | 6,193 | – | – | tied with BusyBox ash | 10% |
| zlib: configure | 463 | 578 | **448** | 544 | 524 | 466 | 575 | 496 | 521 | 596 | – | – | tied with dash | 6% |
| ffmpeg: configure --list-decoders | **46.9** | 98.0 | 63.6 | 56.3 | 125 | 64.7 | 102 | 78.2 | 158 | 342 | – | – | 1.20x faster than BusyBox ash | 3% |
| git's tests: t0000-basic, 92 checks | 2,721 | 2,635 | 2,500 | **2,463** | 2,581 | – | 2,764 | 2,475 | 2,556 | 3,058 | – | – | tied with BusyBox ash | 15% |
| git's tests: t3070-wildmatch, 1,891 checks | **8,631** | 10,263 | 12,464 | 10,614 | 24,373 | – | 14,236 | 16,157 | 18,753 | 31,703 | – | – | 1.19x faster than bash | 7% |
| testssl.sh, 25,000 lines of bash: --help | **103** | 173 | – | – | – | – | – | – | – | 953 | – | – | 1.68x faster than bash | 5% |
| 226 one-liners any shell runs | 1,455 | 1,746 | 1,483 (224 of 226 right) | 735 (219 of 226 right) | 1,473 (224 of 226 right) | **1,400** | 2,074 (224 of 226 right) | 1,134 (224 of 226 right) | 2,309 (225 of 226 right) | 2,955 (225 of 226 right) | 1,833 (157 of 226 right) | 4,745 (62 of 226 right) | tied with ksh93 | 5% |
| 113 one-liners for bash | **334** | 678 | 1,216 (17 of 113 right) | 278 (43 of 113 right) | 382 (67 of 113 right) | 555 (80 of 113 right) | 1,651 (86 of 113 right) | 476 (39 of 113 right) | 870 (97 of 113 right) | 1,102 (107 of 113 right) | 748 (13 of 113 right) | 2,262 (1 of 113 right) | 2.0x faster than bash | 5% |

| size (KB) | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| the program, stripped | 1,098 | 1,412 | **127** | 2,075 | 303 | 1,399 | 953 | 435 | 2,035 | 7,872 | 14,674 | 81,546 | 8.7x larger than dash | 2% |

## Versions

- bash: GNU bash, version 5.2.21(1)-release (x86_64-pc-linux-gnu)
- dash: 0.5.12-6ubuntu5
- BusyBox ash: BusyBox v1.36.1 (Ubuntu 1:1.36.1-6ubuntu3.1) multi-call binary.
- mksh: @(#)MIRBSD KSH R59 2024/02/01 +Debian
- ksh93: Version AJM 93u+m/1.0.8 2024-01-01
- zsh: zsh 5.9 (x86_64-ubuntu-linux-gnu)
- yash: Yet another shell, version 2.55
- Oils: Oils 0.38.0		https://oils.pub/
- brush: brush 0.5.0 (git:c10a423)
- fish: fish, version 4.10.1
- nushell: 0.118.0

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
