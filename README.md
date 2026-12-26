<picture>
  <source media="(prefers-color-scheme: dark)" srcset="logo/wordmark-dark.svg">
  <img src="logo/wordmark-light.svg" alt="bsh" height="56">
</picture>

A shell that runs bash scripts, written in [Blood](https://blood-lang.org). The goal is to run every script that bash runs, with the same output, and to beat every other shell at it. Early work: do not rely on it.

## Performance

<!-- numbers -->
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/numbers-dark.svg">
  <img src="docs/numbers-light.svg" alt="Start and print a word: bsh 1.2 ms, dash 1.4 ms, BusyBox 1.4 ms, bash 2.6 ms. Count to 30,000: bsh 7.6 ms, dash 42 ms, BusyBox 49 ms, bash 96 ms. Read 20,000 lines: bsh 6.7 ms, bash 73 ms, dash 140 ms, BusyBox 229 ms. List decoders with ffmpeg&#x27;s configure: bsh 37 ms, BusyBox 48 ms, dash 58 ms, bash 85 ms. Run 500 programs: bsh 172 ms, dash 183 ms, BusyBox 226 ms, bash 264 ms. Call cat, grep, sed and others: BusyBox 50 ms, dash 96 ms, bsh 99 ms, bash 126 ms." width="760">
</picture>

In the four-shell run, bsh led 59 of 69 tests, tied 3 and lost 7. Against GNU bash alone, bsh won 68 tests. Its stripped binary was larger at 1,724 KB against 1,412 KB. BusyBox ash led several scripts that invoke small tools it has built in.
<!-- /numbers -->

[Four-shell results](docs/numbers.md) · [Earlier twelve-shell results](https://github.com/maria-rcks/bsh/blob/0475ef1f06a40e20ea0844d90365f49cac48b714/docs/numbers.md)

## How close to bash

The [shell checks](STATUS.md#how-close-to-bash) compare output, diagnostics, exit status and files left behind. All 2,751 scripts matched Bash 5.2.21. The [file safety checks](STATUS.md#known-faults) also cover no-execution mode, cleanup after a directory change and read-only variables in functions.

## Build

```sh
./build.sh bsh
./bsh script.sh
```

Needs [Blood](https://blood-lang.org), clang, lld and musl (`apt-get install clang lld musl-tools`) on Linux. It was last built with Blood 0.0.20. With [blibc](https://github.com/maria-rcks/blibc) it is Blood down to the C library: see [STATUS.md](STATUS.md#build).

## License

[MIT](LICENSE). [DESIGN.md](DESIGN.md) says how bsh works, [ORIGINS.md](ORIGINS.md) says where everything comes from, [THIRD-PARTY.md](THIRD-PARTY.md) whose work is in it.
