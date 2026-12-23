<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="bsh" height="56">
</picture>

A shell that runs bash scripts, written in [Blood](https://blood-lang.org). The goal is to run every script that bash runs, with the same output, and to beat every other shell at it. Early work: do not rely on it.

## How much faster

<!-- numbers -->
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="Start and print a word: bsh 0.3 ms, BusyBox 0.4 ms, dash 0.4 ms, mksh 0.6 ms, ksh93 0.7 ms, yash 0.7 ms, bash 0.8 ms, zsh 0.9 ms. Count to 30,000: bsh 5.6 ms, dash 20 ms, ksh93 25 ms, BusyBox 29 ms, mksh 42 ms, zsh 49 ms, bash 59 ms, yash 78 ms. Read 20,000 lines: bsh 6.4 ms, ksh93 19 ms, bash 59 ms, yash 70 ms, dash 132 ms, mksh 152 ms, zsh 154 ms, BusyBox 252 ms. List decoders with ffmpeg&#x27;s configure: bsh 24 ms, BusyBox 35 ms, ksh93 36 ms, dash 38 ms, yash 46 ms, bash 57 ms, zsh 60 ms, mksh 74 ms. Run 500 programs: bsh 150 ms, dash 155 ms, ksh93 159 ms, BusyBox 186 ms, yash 213 ms, bash 230 ms, mksh 234 ms, zsh 279 ms. Call cat, grep, sed and others: BusyBox 38 ms, bsh 74 ms, dash 74 ms, ksh93 82 ms, yash 89 ms, mksh 93 ms, bash 101 ms, zsh 103 ms." width="760">
</picture>

Best of twelve shells in 52 of 69 tests, tied in 6, behind in 11. bsh is behind where scripts call many small tools, which BusyBox has built in, in loading large files of functions, and in size, for example. A shell only counts in a test if it prints exactly what bash prints.
<!-- /numbers -->

[All tests](docs/numbers.md)

## How close to bash

339 of 339 everyday one-liners, 2,760 of 2,849 of [Oils](https://oils.pub)' test cases give the same output, errors, exit code and files as bash 5.2. An independent check found ordinary scripts where bsh hangs or deletes the wrong files, so don't use it as `/bin/sh` or for work you care about. [STATUS.md](STATUS.md#known-faults) lists them.

## Build

```sh
./build.sh bsh
./bsh script.sh
```

Needs [Blood](https://blood-lang.org), clang, lld and musl (`apt-get install clang lld musl-tools`) on Linux. It was last built with Blood 0.0.20. With [blibc](https://github.com/maria-rcks/blibc) it is Blood down to the C library: see [STATUS.md](STATUS.md#build).

## License

[MIT](LICENSE). [DESIGN.md](DESIGN.md) says how bsh works, [ORIGINS.md](ORIGINS.md) says where everything comes from, [THIRD-PARTY.md](THIRD-PARTY.md) whose work is in it.
