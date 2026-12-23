# The numbers

Best of twelve shells in 48 of 69 tests, tied in 10, behind in 11. Only shells that print exactly what bash prints count, and a dash means that one doesn't, or can't run the test at all.

8 processors, AMD EPYC, Linux 7.0.0, 2026-12-23, bsh at commit c11e557. Medians of 5 rounds, three for scripts of several seconds, with all shells in turn. Milliseconds, or KB where it says so; less is better, the best is bold. Everything ran twice: "noise" is how far half of the other shells moved against each other between the two runs, 2% at least, and results closer than that are tied.


| start-up | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| nothing: `-c :` | 0.44 | 1.15 | 0.51 | **0.42** | 0.71 | 0.78 | 1.19 | 0.93 | 2.23 | 1.34 | 1.10 | – | tied with BusyBox ash | 9% |
| one builtin: `-c 'echo hi'` | 0.60 | 1.30 | 0.63 | **0.52** | 0.79 | 0.95 | 1.28 | 0.95 | 2.31 | 1.41 | 1.05 | 8.64 | 1.15x slower than BusyBox ash | 6% |
| one program: `-c /bin/true` | 0.67 | 1.15 | 0.81 | **0.60** | 0.96 | 1.06 | 1.32 | 0.99 | 2.26 | 1.73 | 1.37 | 8.58 | 1.11x slower than BusyBox ash | 7% |
| two programs: `-c '/bin/true; /bin/true'` | **1.24** | 1.91 | 1.34 | 1.28 | 1.80 | 1.49 | 1.94 | 1.48 | 2.97 | 2.53 | 1.79 | 9.45 | tied with BusyBox ash | 12% |
| an empty script file | **0.47** | 1.17 | 0.52 | 0.54 | 0.63 | 0.77 | 1.12 | 1.01 | 2.54 | 1.56 | 1.10 | 8.85 | tied with dash | 11% |

| parsing | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| 20,000 lines of functions, never called | 11.0 | 25.6 | **8.31** | 13.1 | 28.3 | 16.7 | 20.4 | 22.9 | 61.3 | 122 | – | – | 1.32x slower than dash | 2% |
| 20,000 plain commands | **17.1** | 114 | 27.3 | 29.3 | 52.8 | 44.7 | 58.3 | 78.1 | 67.8 | 510 | – | – | 1.60x faster than dash | 6% |
| 6,000 lines of case, if and here-documents | **4.41** | 8.51 | 5.01 | 5.08 | 22.6 | 19.6 | 21.2 | 12.1 | 13.9 | 74.6 | – | – | 1.14x faster than dash | 11% |

| loops | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| while with [ ] and $(( )) | **6.94** | 73.3 | 35.4 | 28.9 | 55.7 | 39.0 | 62.6 | 88.4 | 48.6 | 567 | – | – | 4.2x faster than BusyBox ash | 8% |
| for over 30,000 words | **3.17** | 19.3 | 3.99 | 6.09 | 8.34 | 6.16 | 10.9 | 16.4 | 12.6 | 173 | – | – | 1.26x faster than dash | 10% |
| for ((;;)) | **4.79** | 59.9 | – | – | – | 16.2 | 40.4 | – | 50.9 | 200 | – | – | 3.4x faster than ksh93 | 10% |
| until, nested, with break and continue | **9.84** | 100 | 26.7 | 44.1 | 66.6 | 40.6 | 88.7 | 138 | 161 | 1,624 | – | – | 2.7x faster than dash | 5% |

| variables | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| assign and join | **9.62** | 84.7 | 23.8 | 31.1 | 71.4 | 37.0 | 52.8 | 92.1 | 52.0 | 1,001 | – | – | 2.5x faster than dash | 3% |
| build a 100 KB string | **3.62** | 4,976 | 311 | 376 | 1,237 | 34.6 | 481 | 1,606 | 63.4 | 790 | – | – | 9.6x faster than ksh93 | 4% |
| s+=text, 50,000 times | **4.71** | 60.0 | – | – | – | 28.8 | 79.3 | – | 198 | 119 | – | – | 6.1x faster than ksh93 | 6% |
| ${x#..} ${x%..} ${x##..} ${x%%..} | **12.8** | 88.9 | 31.4 | 38.9 | 70.8 | 64.5 | 59.7 | 56.5 | 70.8 | 622 | – | – | 2.5x faster than dash | 5% |
| ${x:-..} ${x:+..} ${#x} | **6.92** | 49.1 | 13.9 | 17.1 | 28.8 | 18.9 | 27.3 | 50.3 | 40.7 | 423 | – | – | 2.0x faster than dash | 11% |
| ${x/a/b} ${x//a/b} ${x:1:3} | **8.90** | 46.0 | – | – | – | 27.8 | 30.3 | – | 95.8 | 233 | – | – | 3.1x faster than ksh93 | 4% |
| split on IFS | **7.75** | 35.1 | 11.7 | 15.9 | 28.8 | 16.2 | 42.2 | 44.3 | 37.6 | 407 | – | – | 1.51x faster than dash | 7% |
| case with patterns | **11.5** | 54.3 | 17.7 | 21.4 | 45.8 | 38.2 | 38.5 | 129 | 43.0 | 941 | – | – | 1.54x faster than dash | 2% |
| [[ == ]] and [[ =~ ]] | **8.75** | 82.8 | – | – | – | 8.83 | 76.3 | – | 85.5 | 337 | – | – | tied with ksh93 | 7% |

| arithmetic | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| $(( )) with six operators | **5.73** | 81.0 | 22.9 | 38.9 | 59.3 | 46.1 | 49.9 | 83.7 | 50.6 | 824 | – | – | 4.0x faster than dash | 3% |
| (( )) | **3.11** | 52.3 | – | – | – | 31.0 | 23.6 | – | 41.3 | 134 | – | – | 7.6x faster than zsh | 4% |
| primes below 3,000 by division | **10.8** | 105 | 31.6 | 53.3 | 93.1 | 50.6 | 89.2 | 142 | 110 | 1,007 | – | – | 2.9x faster than dash | 5% |

| arrays | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| append, sum and copy 20,000 | **9.57** | 63.4 | – | – | – | 83.9 | 134 | – | 46.4 | 250 | – | – | 4.9x faster than Oils | 2% |
| sieve to 20,000 | **8.85** | 82.6 | – | – | – | 45.7 | 299 | – | 53.7 | 362 | – | – | 5.2x faster than ksh93 | 2% |
| associative, 5,000 keys | **3.48** | 16.7 | – | – | – | 15.8 | 12.2 | – | 11.7 | 93.6 | – | – | 3.4x faster than Oils | 6% |

| functions | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| call with two arguments | **7.97** | 72.8 | 19.1 | 29.9 | 46.4 | 32.1 | 118 | 93.4 | 52.0 | 633 | – | – | 2.4x faster than dash | 4% |
| recursion: fib 17 with local | **6.52** | 61.2 | – | – | 22.3 | – | 45.5 | 38.7 | 212 | 307 | – | – | 3.4x faster than mksh | 7% |

| output | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| echo 30,000 lines | **55.5** | 175 | 82.0 | 99.6 | 144 | 118 | 138 | 228 | 136 | 1,139 | – | – | 1.48x faster than dash | 12% |
| printf with four fields | **30.4** | 86.9 | 37.8 | 39.2 | 12,021 | 46.8 | 71.9 | 93.4 | 76.9 | 516 | – | – | 1.24x faster than dash | 7% |
| echo into a file, opened each time | **25.8** | 51.7 | 35.1 | 35.7 | 44.3 | 46.4 | 47.7 | 53.2 | 43.8 | 214 | – | – | 1.36x faster than dash | 2% |

| command substitution | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| $(echo) | **1.43** | 457 | 259 | 206 | 242 | 4.43 | 388 | 409 | 835 | 139 | – | – | 3.1x faster than ksh93 | 6% |
| $(function) with a local change | **2.32** | 537 | 287 | 223 | 367 | 7.41 | 426 | 410 | 858 | 239 | – | – | 3.2x faster than ksh93 | 12% |
| $(/bin/true) | **134** | 248 | 185 | 162 | 170 | 154 | 261 | 220 | 279 | 324 | – | – | 1.15x faster than ksh93 | 3% |
| $(basename) and $(dirname) | 126 | 238 | 192 | **46.0** | 188 | 150 | 216 | 183 | 255 | 243 | – | – | 2.7x slower than BusyBox ash | 12% |
| $(cat file) of 1 MB | **19.2** | 76.7 | 41.2 | 41.9 | 77.4 | 23.0 | 85.5 | 146 | 76.6 | 42.6 | – | – | 1.20x faster than ksh93 | 3% |
| subshell ( ) | **1.23** | 306 | 171 | 166 | 225 | 4.25 | 269 | 224 | 403 | 42.8 | – | – | 3.5x faster than ksh93 | 11% |

| pipelines | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| echo into read | **3.87** | 218 | 140 | 128 | 226 | 130 | 205 | 233 | 330 | 124 | – | – | 32x faster than brush | 5% |
| echo \| /bin/cat | **122** | 202 | 168 | 183 | 215 | 181 | 242 | 200 | 257 | 270 | – | – | 1.37x faster than dash | 3% |
| three programs | **119** | 158 | 137 | 151 | 167 | 185 | 198 | 167 | 191 | 272 | – | – | 1.15x faster than dash | 7% |
| cat into while read, 20,000 lines | **18.8** | 195 | 137 | 322 | 139 | 50.4 | 183 | 465 | 245 | 442 | – | – | 2.7x faster than ksh93 | 6% |

| globbing | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| * over 2,000 names | **14.6** | 27.6 | 18.1 | 18.1 | 21.5 | 28.2 | 28.2 | 23.9 | 25.9 | 64.1 | – | – | 1.24x faster than BusyBox ash | 2% |
| */[a-c]*.txt over 50 folders | 6.24 | 8.22 | **5.94** | 6.26 | 6.89 | 9.60 | 8.36 | 9.50 | 10.4 | 32.0 | – | – | 1.05x slower than dash | 2% |

| reading | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| while read -r, 20,000 lines | **10.5** | 68.3 | 179 | 327 | 199 | 26.8 | 228 | 86.9 | 285 | 515 | – | – | 2.5x faster than ksh93 | 8% |
| while IFS=: read -r a b c | **10.1** | 40.5 | 72.1 | 119 | 85.7 | 20.1 | 94.3 | 54.4 | 113 | 257 | – | – | 2.0x faster than ksh93 | 10% |
| a here-document of 200 lines, 50 times | **8.27** | 127 | 105 | 195 | 125 | 17.1 | 219 | 62.8 | 187 | 432 | – | – | 2.1x faster than ksh93 | 8% |

| programs | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| /bin/true, 500 times | **220** | 332 | 243 | 289 | 303 | 226 | 377 | 312 | 449 | 451 | – | – | tied with ksh93 | 6% |
| found in PATH, with a variable and a redirection | 169 | 211 | 170 | **67.7** | 232 | 177 | 266 | 242 | 294 | 274 | – | – | 2.5x slower than BusyBox ash | 3% |
| ten in the background, then wait | **26.0** | 55.0 | 34.9 | 34.6 | 45.7 | 47.5 | 77.2 | 41.7 | 59.6 | 148 | – | – | 1.33x faster than BusyBox ash | 4% |
| cat, head, wc, grep, sed, cut, tr, sort on a small file | 114 | 142 | 97.3 | **59.3** | 142 | 113 | 149 | 137 | 161 | 156 | – | – | 1.92x slower than BusyBox ash | 4% |

| other | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| eval | **7.62** | 51.2 | 14.4 | 19.5 | 37.1 | 25.0 | 32.3 | 46.5 | 49.5 | 452 | – | – | 1.89x faster than dash | 2% |
| getopts | **11.6** | 38.3 | 11.8 | 14.3 | 86.1 | 14.6 | 25.1 | 48.5 | 84.1 | 251 | – | – | tied with dash | 6% |
| test -f, -d, -s | **17.3** | 45.1 | 19.8 | 25.8 | 46.0 | 22.7 | 52.8 | 76.5 | 54.6 | 397 | – | – | 1.14x faster than dash | 12% |

| memory (KB) | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| at start | **1,448** | 3,668 | 1,852 | 1,668 | 2,236 | 3,396 | 3,804 | 2,888 | 7,024 | 7,892 | – | – | 1.15x smaller than BusyBox ash | 2% |
| after 100,000 loops with strings | **1,512** | 3,668 | 1,852 | 1,736 | 2,296 | 3,428 | 3,800 | 2,920 | 8,660 | 7,952 | – | – | 1.15x smaller than BusyBox ash | 2% |
| with 20,000 lines of functions loaded | **2,708** | 15,512 | 4,520 | 4,524 | 8,492 | 8,616 | 4,812 | 13,404 | 29,156 | 53,212 | – | – | 1.67x smaller than dash | 2% |
| with a 1 MB variable | 4,536 | 5,756 | 3,924 | **3,532** | 4,320 | 5,476 | 7,784 | 12,836 | 10,052 | 9,728 | – | – | 1.28x larger than BusyBox ash | 2% |

| real scripts | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| autoconf's config.sub, 60 systems | 215 | 408 | 252 | **200** | 326 | 331 | 467 | 412 | 556 | 3,427 | – | – | tied with BusyBox ash | 10% |
| GNU hello: configure --help | **25.2** | 50.1 | 77.7 | 31.7 | 47.9 | 30.0 | 59.3 | 52.7 | 67.4 | 218 | – | – | 1.19x faster than ksh93 | 3% |
| GNU hello: configure, answers cached | 1,378 | 1,537 | 1,420 | **1,310** | 1,480 | 1,423 | 1,615 | – | 1,807 | 2,861 | – | – | 1.05x slower than BusyBox ash | 3% |
| zlib: configure | **338** | 373 | 346 | 338 | 371 | 375 | 391 | 385 | 373 | 415 | – | – | tied with BusyBox ash | 5% |
| ffmpeg: configure --list-decoders | **47.4** | 121 | 93.9 | 91.3 | 165 | 91.9 | 141 | 114 | 173 | 389 | – | – | 1.92x faster than BusyBox ash | 10% |
| git's tests: t0000-basic, 92 checks | 4,014 | 4,368 | 4,270 | **3,850** | 4,920 | – | 4,456 | 4,793 | 6,108 | 5,401 | – | – | tied with BusyBox ash | 7% |
| git's tests: t3070-wildmatch, 1,891 checks | 7,117 | 10,332 | 7,503 | **5,519** | 14,642 | – | 9,563 | 8,789 | 12,683 | 17,740 | – | – | 1.29x slower than BusyBox ash | 8% |
| testssl.sh, 25,000 lines of bash: --help | **35.0** | 76.3 | – | – | – | – | – | – | – | 291 | – | – | 2.2x faster than bash | 5% |
| 226 one-liners any shell runs | 405 | 592 | 506 (224 of 226 right) | 205 (219 of 226 right) | 485 (224 of 226 right) | **401** | 659 (224 of 226 right) | 377 (224 of 226 right) | 656 (225 of 226 right) | 565 (225 of 226 right) | 464 (157 of 226 right) | 1,895 (62 of 226 right) | tied with ksh93 | 5% |
| 113 one-liners for bash | **101** | 211 | 1,072 (17 of 113 right) | 75.0 (44 of 113 right) | 107 (67 of 113 right) | 131 (80 of 113 right) | 1,186 (86 of 113 right) | 116 (39 of 113 right) | 250 (97 of 113 right) | 214 (107 of 113 right) | 224 (13 of 113 right) | 950 (1 of 113 right) | 2.1x faster than bash | 5% |

| size (KB) | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | bsh against the best other | noise |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|--:|
| the program, stripped | 1,377 | 1,412 | **127** | 2,075 | 303 | 1,399 | 953 | 435 | 2,035 | 7,872 | 14,674 | 81,546 | 10.9x larger than dash | 2% |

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
