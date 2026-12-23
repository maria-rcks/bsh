<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="bsh" height="56">
</picture>

A shell that runs bash scripts, written in [Blood](https://blood-lang.org). The goal is to run every script that bash runs, with the same output, and to beat every other shell at it. Early work: do not rely on it.

## How much faster

<!-- numbers -->
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="Start and print a word: BusyBox 0.5 ms, bsh 0.6 ms, dash 0.6 ms, mksh 0.8 ms, yash 0.9 ms, ksh93 0.9 ms, fish 1.0 ms, bash 1.3 ms. Count to 30,000: bsh 6.9 ms, BusyBox 29 ms, dash 35 ms, ksh93 39 ms, Oils 49 ms, mksh 56 ms, zsh 63 ms, bash 73 ms. Read 20,000 lines: bsh 11 ms, ksh93 27 ms, bash 68 ms, yash 87 ms, dash 179 ms, mksh 199 ms, zsh 228 ms, Oils 285 ms. List decoders with ffmpeg&#x27;s configure: bsh 47 ms, BusyBox 91 ms, ksh93 92 ms, dash 94 ms, yash 114 ms, bash 121 ms, zsh 141 ms, mksh 165 ms. Run 500 programs: bsh 220 ms, ksh93 226 ms, dash 243 ms, BusyBox 289 ms, mksh 303 ms, yash 312 ms, bash 332 ms, zsh 377 ms. Call cat, grep, sed and others: BusyBox 59 ms, dash 97 ms, ksh93 113 ms, bsh 114 ms, yash 137 ms, bash 142 ms, mksh 142 ms, zsh 149 ms." width="760">
</picture>

Best of twelve shells in 48 of 69 tests, tied in 10, behind in 11. bsh is behind where scripts call many small tools, which BusyBox has built in, in loading large files of functions, and in size, for example. A shell only counts in a test if it prints exactly what bash prints.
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
