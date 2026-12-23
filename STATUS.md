# Status

bsh runs scripts: `bsh file`, `bsh -c text`, `bsh < file`. `bsh -i` or `bsh` at a terminal shows a prompt with job control (Ctrl+C, Ctrl+Z, `fg`, `bg`, `jobs`, `%1`), history (`$HISTFILE`, `!!` and its relatives) and the usual keys of readline's emacs mode, Ctrl+R included. Completion, `~/.inputrc` and vi mode are missing: Tab does nothing. The editor needs a terminal; with `TERM=dumb` or `--noediting` lines are read as the terminal gives them. The history file only grows, `$HISTFILESIZE` is ignored. It is young: don't trust it with a machine you need.

## Build

```sh
./build.sh bsh
```

Needs [Blood 0.0.19](https://blood-lang.org), and on Ubuntu 24.04 `apt-get install clang lld musl-tools`. The result is one static file for x86-64-v3.

With [blibc](https://github.com/maria-rcks/blibc) in place of musl it is Blood down to the C library, all but the 160 lines of `src/glue.c`. Build blibc first, then, with glibc's headers installed:

```sh
BLIBC=path/to/blibc/out/lib ./build.sh bsh
```

It runs without `tee`, `memfd_create` and `pidfd_open` too. `<( )` and `>( )` need `/dev/fd`. On a console that has no terminal calls (`TCGETS` fails), `bsh -i` echoes, corrects and reads Ctrl+C itself.

## How close to bash

Compared with bash 5.2.21: output, error texts, exit code and the files left behind all have to be the same.

| Cases | Same |
|---|---|
| Our own, `test/*.sh` | 124 of 124 |
| Prompt and job control in a pseudo-terminal, by what stands on the screen, `test/prompt.py` and `test/jobs.py` | 50 of 50 |
| Keys at the line editor, by what the lines ran and the history file, `test/edit.py` | 15 of 15 |
| Oils' spec files for bash's language | 2,491 of 2,609, two more or less from run to run |
| One-liners like the ones people type, `bench/oneliners.txt` | 339 of 339 |
| Real scripts in [the table](docs/numbers.md) | all |
| Functions of git, bash-completion and others through `declare -f` | all of about 1,900 |
| Random scripts, `test/fuzz.py` | about 99 of 100 |

What the fuzzer still finds is nearly all the wording of errors for nonsense, mostly in arithmetic, and line numbers inside `$( )`. When a background program is killed inside a loop or group, bash's message names the line of the loop, bsh's the line of the command.

### Why Oils' cases differ

118 cases:

| Cases | Cause |
|---|---|
| 33 | subscripts and references at their edges: `${!a[@]}` with an operator behind it, `declare -n` to something invalid or circular, `a[]`, a list given to one element |
| 24 | scripts that are wrong anyway: another message or line number, or one shell stops earlier |
| 21 | the two runs can't be the same: times, process numbers, `$RANDOM`, or an interactive bash inside the case |
| 12 | refused, see below |
| 9 | `set -x` and `$_`: details of the text |
| 6 | `trap .. ERR` and `DEBUG`: one run more or less, or another line number |
| 4 | aliases that end inside a here-document or substitution |
| 9 | one of a kind |

A few of these still give another **result** without saying so, which breaks our own rule, so they come next: `"${x-'}'}"`, `[^]]` from a variable in `${x//$p}`, `$_` after an assignment, `~` in `([key]=~)` of an associative array, more than 128 characters from `%(..)T` in `printf`, the bare number of runs of the ERR and DEBUG traps in pipelines, and some of the 33.

## What it refuses

It says `bsh can't do this yet`, runs nothing of that command and exits with 125.

- `fc`, `bind`, `history` with options other than `-c`, `^old^new`, and `!` with `:` and anything but `$`, `^` or `*`
- `help`, `enable`, `compopt`, most of `compgen`, listing completions
- `set -k`, `shopt -s extdebug` and the options for old versions of bash
- `pushd` and `popd` with `+N`, `-N` or `-n`, `dirs +N`, `hash -p`, `-d` and `-l`, `jobs -n`, `jobs -x`, `jobs -l` with a pipeline, `mapfile -C`
- a reference to a whole array (`declare -n r='a[@]'`), `${!a[@]}` with an operator
- a function whose name holds an expansion, an `IFS` that isn't ASCII
- sorting names or comparing words that aren't ASCII, in a locale with an order of its own such as `en_US.UTF-8`; in `C` and `C.UTF-8` everything works

`sh` mode follows bash's POSIX mode so far. dash's own answers haven't been compared.

## Measured

[docs/numbers.md](docs/numbers.md) has every test, every shell, the machine, the noise and the commands to repeat it.

## Check

Only where a shell with a mistake can do no harm:

```sh
python3 test/compare.py ./bsh test/*.sh
python3 test/fuzz.py ./bsh --seconds 60
python3 test/prompt.py ./bsh
python3 test/jobs.py ./bsh
python3 test/edit.py ./bsh
cc -o without test/without.c && BSH=./bsh python3 test/compare.py ./without test/*.sh   # without the three calls
```
