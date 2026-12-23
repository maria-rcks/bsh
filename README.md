<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="bsh" height="56">
</picture>

A shell that runs bash scripts, written in [Blood](https://blood-lang.org). The goal is to run every script that bash runs, with the same output, and to beat every other shell at it. Early work: do not rely on it.

## How much faster

<!-- numbers -->
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="Start and print a word: bsh 0.4 ms, BusyBox 0.5 ms, dash 0.5 ms, mksh 0.7 ms, yash 0.9 ms, ksh93 1.0 ms, fish 1.1 ms, bash 1.2 ms. Count to 30,000: bsh 6.8 ms, dash 32 ms, ksh93 33 ms, BusyBox 36 ms, Oils 57 ms, mksh 60 ms, zsh 65 ms, bash 78 ms. Read 20,000 lines: bsh 9.3 ms, ksh93 30 ms, bash 76 ms, yash 91 ms, dash 159 ms, mksh 193 ms, zsh 215 ms, BusyBox 274 ms. List decoders with ffmpeg&#x27;s configure: bsh 47 ms, BusyBox 56 ms, dash 64 ms, ksh93 65 ms, yash 78 ms, bash 98 ms, zsh 102 ms, mksh 125 ms. Run 500 programs: ksh93 473 ms, dash 509 ms, bsh 547 ms, BusyBox 598 ms, mksh 619 ms, yash 748 ms, bash 852 ms, Oils 877 ms. Call cat, grep, sed and others: BusyBox 167 ms, dash 248 ms, bsh 312 ms, ksh93 329 ms, mksh 338 ms, yash 346 ms, bash 381 ms, zsh 461 ms." width="760">
</picture>

Best of twelve shells in 47 of 69 tests, tied in 9, behind in 13. bsh is behind where scripts call many small tools, which BusyBox has built in, in loading large files of functions, and in size, for example. A shell only counts in a test if it prints exactly what bash prints.
<!-- /numbers -->

[All tests](docs/numbers.md)

## How close to bash

339 of 339 everyday one-liners, 2,760 of 2,849 of [Oils](https://oils.pub)' test cases and all real scripts tried so far give the same output, errors, exit code and files as bash 5.2. Most of what bsh can't do yet it refuses before the command does anything; [STATUS.md](STATUS.md) has the rest, a few wrong results among it.

## Build

```sh
./build.sh bsh
./bsh script.sh
```

Needs [Blood](https://blood-lang.org), clang, lld and musl (`apt-get install clang lld musl-tools`) on Linux. It was last built with Blood 0.0.20. With [blibc](https://github.com/maria-rcks/blibc) it is Blood down to the C library: see [STATUS.md](STATUS.md#build).

## License

[MIT](LICENSE). [DESIGN.md](DESIGN.md) says how bsh works, [ORIGINS.md](ORIGINS.md) says where everything comes from, [THIRD-PARTY.md](THIRD-PARTY.md) whose work is in it.
