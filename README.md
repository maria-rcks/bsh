<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="bsh" height="56">
</picture>

A shell that runs bash scripts, written in [Blood](https://blood-lang.org). The goal is to run every script that bash runs, with the same output, and to beat every other shell at it. Early work: do not rely on it.

## How much faster

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="Start and print a word: bsh 0.4 ms, BusyBox 0.5 ms, dash 0.5 ms, mksh 0.7 ms, yash 0.9 ms, ksh93 1.0 ms, fish 1.1 ms, bash 1.2 ms. Count to 30,000: bsh 6.8 ms, dash 32 ms, ksh93 33 ms, BusyBox 36 ms, Oils 57 ms, mksh 60 ms, zsh 65 ms, bash 78 ms. Call a function 20,000 times: bsh 6.0 ms, dash 15.8 ms, BusyBox 24 ms, ksh93 30 ms, mksh 41 ms, Oils 45 ms, bash 64 ms, yash 67 ms. Read 20,000 lines: bsh 9.3 ms, ksh93 30 ms, bash 76 ms, yash 91 ms, dash 159 ms, mksh 193 ms, zsh 215 ms, BusyBox 274 ms. Run ffmpeg’s configure: bsh 47 ms, BusyBox 56 ms, dash 64 ms, ksh93 65 ms, yash 78 ms, bash 98 ms, zsh 102 ms, mksh 125 ms. Run 500 programs: ksh93 473 ms, dash 509 ms, bsh 547 ms, BusyBox 598 ms, mksh 619 ms, yash 748 ms, bash 852 ms, Oils 877 ms." width="760">
</picture>

Fastest of twelve shells in 47 of 69 tests, tied in 9, behind in 13. Behind is mostly where scripts start many small programs, and its size: dash is a ninth of it.

[All tests](docs/numbers.md)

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
