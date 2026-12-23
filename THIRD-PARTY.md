# Other people's work

The program contains parts of these when it is built:

| What | License | Used for |
|---|---|---|
| [Blood](https://blood-lang.org)'s standard library and runtime | see its repository | everything written in Blood |
| [musl](https://musl.libc.org) | MIT | the C library, linked statically; its regular expressions are TRE, by Ville Laurikari, BSD |

No source of another shell is part of bsh. Should code from dash or mksh ever be used, it will be named here with its license.

Fetched by scripts for tests and measurements, never part of this repository: Oils' spec tests (Apache 2.0), and the packages that `bench/setup.py` names.
