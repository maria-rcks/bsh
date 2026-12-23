<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="bsh" height="56">
</picture>

A shell that runs bash scripts, written in [Blood](https://blood-lang.org). The goal is to run every script that bash runs, with the same output, and to beat every other shell at it. Early work: do not rely on it.

## How much faster

<!-- numbers -->
Best of all twelve shells in 47 of 69 rows, level in 9, behind in 13.

| | bsh | bash | dash | BusyBox ash | mksh | ksh93 | zsh | yash | Oils | brush | fish | nushell | against the best other |
|---|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|--:|---|
| Start and print one word, ms | **0.39** | 1.22 | 0.50 | 0.48 | 0.70 | 1.01 | 1.16 | 0.94 | 2.40 | 1.37 | 1.14 | 8.55 | 1.22x faster than BusyBox ash |
| Start and run one program, ms | **0.86** | 1.42 | 1.28 | 1.04 | 1.24 | 1.33 | 1.72 | 1.28 | 2.75 | 4.06 | 2.57 | 10.4 | 1.21x faster than BusyBox ash |
| Count to 30,000, ms | **6.81** | 78.5 | 31.8 | 36.1 | 59.7 | 33.0 | 65.2 | 92.2 | 56.8 | 587 | – | – | 4.7x faster than dash |
| Call a function 20,000 times, ms | **6.02** | 63.9 | 15.8 | 23.8 | 40.9 | 30.3 | 114 | 67.4 | 45.4 | 531 | – | – | 2.6x faster than dash |
| 1,000 times `$(echo)`, ms | **0.68** | 241 | 124 | 126 | 170 | 3.78 | 227 | 199 | 442 | 93.6 | – | – | 5.6x faster than ksh93 |
| Read 20,000 lines, ms | **9.27** | 75.6 | 159 | 274 | 193 | 30.1 | 215 | 91.5 | 331 | 515 | – | – | 3.2x faster than ksh93 |
| Run 500 programs, ms | 547 | 852 | 509 | 598 | 619 | **473** | 1,116 | 748 | 877 | 1,633 | – | – | level with ksh93 |
| ffmpeg's `configure --list-decoders`, ms | **46.9** | 98.0 | 63.6 | 56.3 | 125 | 64.7 | 102 | 78.2 | 158 | 342 | – | – | 1.20x faster than BusyBox ash |
| Memory at start, KB | **1,184** | 3,660 | 1,852 | 1,672 | 2,228 | 3,388 | 3,780 | 2,888 | 6,936 | 5,076 | – | – | 1.41x smaller than BusyBox ash |
| Memory with 20,000 lines of functions, KB | 6,416 | 15,444 | **4,520** | 4,524 | 8,488 | 8,632 | 4,816 | 13,448 | 29,072 | 50,212 | – | – | 1.42x larger than dash |
| Size of the program, KB | 1,098 | 1,412 | **127** | 2,075 | 303 | 1,399 | 953 | 435 | 2,035 | 7,872 | 14,674 | 81,546 | 8.7x larger than dash |
<!-- /numbers -->

The best value is bold. A dash means that the shell can't run the row, or prints something else than bash. bsh is behind where scripts call small tools such as `basename` or `grep`, which BusyBox and ksh93 have built in, in parsing and holding large files of functions, in patterns for file names, in starting many programs at once, and in size: dash is a ninth of it. Built-in tools come next, then the files of functions; [the climb log](docs/climb.md) says what has been tried. [Every row, the machine, the versions, and how to repeat it](docs/numbers.md).

## How close to bash

| Compared with bash 5.2.21, output, errors, exit code and files | Same |
|---|--:|
| Real scripts: `configure` of GNU hello, zlib and ffmpeg, `config.sub` for 60 systems, two of git's own test files, a 25,000-line bash program | all |
| One-liners like the ones people type | 339 of 339 |
| [Oils](https://oils.pub)' test cases for bash's language | 2,491 of 2,609 |

What bsh can't do yet it refuses, before that command does anything. It has a simple prompt with job control, without history, completion or line editing so far. [STATUS.md](STATUS.md) lists what is missing and what differs, [DESIGN.md](DESIGN.md) says how it works.

## Build

```sh
./build.sh bsh
./bsh script.sh
```

Needs [Blood 0.0.19](https://blood-lang.org), clang, lld and musl (`apt-get install clang lld musl-tools`) on Linux. With [blibc](https://github.com/maria-rcks/blibc) it is Blood down to the C library: see [STATUS.md](STATUS.md#build).

## License

[MIT](LICENSE). [ORIGINS.md](ORIGINS.md) says where everything comes from, [THIRD-PARTY.md](THIRD-PARTY.md) whose work is in it.
