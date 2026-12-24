# Status

bsh runs scripts: `bsh file`, `bsh -c text`, `bsh < file`. `bsh -i` or `bsh` at a terminal shows a prompt with job control (Ctrl+C, Ctrl+Z, `fg`, `bg`, `jobs`, `%1`), history (`$HISTFILE`, `!!` and its relatives) the usual keys of readline's emacs mode, Ctrl+R included, and completion with Tab: commands, files, variables, users, and what `complete` defines. The package bash-completion works. `~/.inputrc` and vi mode are missing. The editor needs a terminal; with `TERM=dumb` or `--noediting` lines are read as the terminal gives them. The history is written when the shell ends, also by SIGHUP; `PROMPT_COMMAND='history -a'` writes every line at once. The file only grows, `$HISTFILESIZE` is ignored. It is young: don't trust it with a machine you need.

## Known faults

An independent check of a2e9a83 against bash 5.2.37 found these, and they aren't fixed yet. Don't use bsh as `/bin/sh`.

- **A `local` can't hide a variable that a calling function made read-only.** With `clean() { local dir=$1; rm -rf "./$dir"; }` and `work() { local -r dir=keep; clean tmpdir; }`, bash deletes `tmpdir` and bsh deletes `keep`. It prints an error, but goes on. The same happens in a function that calls itself and uses `local -r`.
- **A subshell can change the shell around it.** After `x=1 unset x` inside `( )`, `$( )`, a pipeline or a function whose body is `( )`, later assignments to `x` there change the outer `x` too. So does `declare -g x=...` in a subshell inside a function that has its own `local x`. A script that then deletes `"$x/..."` deletes the wrong thing.
- **A cleanup can work in the wrong folder.** After `set -u` or `${x?}` ends the script in a sourced file, `$BASH_SOURCE` in the `EXIT` trap names the main script instead of that file. A trap that takes its folder from there deletes in another one.
- As `sh` or with `set -o posix`, a syntax error in a list such as `v=((` or `v=(a;b)` doesn't end the script. The next lines run, where bash stops with 1.
- `(kill $$; rm lock)`: when a subshell, a `$( )` or a side of a pipeline ends the script, what comes after `kill` in it doesn't happen. In bash it does.
- After `(cd a; (cd b))`, `$(pwd)` can be empty, so `rm -rf "$(pwd)"/*` would delete from `/`.
- After `exec 3>&1`, a `read` from a pipe can end the script or print its input for ever. Debian packages that use `ucf` then install without their settings files, and apt reports no error.
- When a function has a `local` with the name of an exported variable, such as `local PATH=...`, programs it starts don't see that variable at all.
- After `kill $$` with an `EXIT` trap, the next command can still run.
- With an `INT` trap, or at a prompt, Ctrl+C can let the commands after the interrupted one run.
- When a subshell changes folder and the way back is closed, the script goes on in the wrong folder.
- `set -n` doesn't stop commands, `local -` doesn't exist, and `set -e` misses some errors, such as a loop over a read-only name.
- `{ exec 10>>file; } >>log` leaves the output in `file`.
- `cat <fifo & echo x >fifo` hangs, and `read -t` can hang after a signal with a trap.
- `${unset-$@}` splits its words again.
- Aliases are ignored when the script comes from standard input.
- `sh` mode differs from bash's POSIX mode: `. lib` runs `./lib`, for one.
- `[ -s /dev/stdin ]` is false for a file.
- `=~` uses the C library's regular expressions. Some match what isn't there, a count above 255 such as `^.{300}$` never matches, and `(^|\b)foo` is wrong, all without a message. It also works on bytes in `C.UTF-8`.
- `declare -a b="$s"` with a list as text, as in the usual way to copy an array with `declare -p`, makes one element of it without a message.
- Some broken or very deep input crashes bsh, `${#` for one.
- The memory of functions, traps and aliases that are defined again is never freed.
- 12 files of git's own tests fail and 3 hang. They pass under bash and dash.

## Build

```sh
./build.sh bsh
```

Needs [Blood](https://blood-lang.org), last built with 0.0.20, and on Ubuntu 24.04 `apt-get install clang lld musl-tools`. The result is one static file for x86-64-v3.

With [blibc](https://github.com/maria-rcks/blibc) in place of musl it is Blood down to the C library, all but the 370 lines of `src/glue.c` and the few operations of LLVM IR in `src/prim.ll` that the allocator needs. Build blibc first, then, with glibc's headers installed:

```sh
BLIBC=path/to/blibc/out/lib ./build.sh bsh
```

It runs without `tee`, `memfd_create` and `pidfd_open` too. `<( )` and `>( )` need `/dev/fd`. On a console that has no terminal calls (`TCGETS` fails), `bsh -i` echoes, corrects and reads Ctrl+C itself.

## How close to bash

Compared with bash 5.2.21: output, error texts, exit code and the files left behind all have to be the same.

| Cases | Same |
|---|---|
| Our own, `test/*.sh` | 304 of 304 |
| Prompt and job control in a pseudo-terminal, by what stands on the screen, `test/prompt.py` and `test/jobs.py` | 50 of 50 |
| Keys at the line editor, by what the lines ran and the history file, `test/edit.py` | 22 of 22 |
| The Tab key, by what stands on the screen, 30 of them with the package bash-completion, `test/tab.py` | 90 of 90 |
| Oils' spec files for bash's language | 2,760 of 2,849, a few more or less from run to run |
| One-liners like the ones people type, `bench/oneliners.txt` | 339 of 339 |
| Real scripts in [the table](docs/numbers.md) | all |
| Functions of git, nvm and bash-completion through `declare -f`, 118,306 lines of 4,774 functions | all but a semicolon or a blank in 7 places |
| Scripts with a mistake in them (a quote, `fi`, a bracket or the end of a here-document too few, too many or in the wrong place), as a file, with `-c`, from standard input, sourced and by `eval`, `test/broken.py`: output, exit code and files | about 997 of 1,000 |
| Commands that destroy files, with names from variables that are empty, unset or wrong, `test/danger.py`: output, exit code and what is left of the folder | all of 20,979, 9 of them refused |
| Every way to leave a script with every kind of EXIT, ERR, RETURN and signal trap, `test/leaving.py`: output, exit code and files | all but 2 of 4,811 |
| Random scripts, `test/fuzz.py`, error texts included | about 99 of 100 |
| Random scripts that use every builtin in unusual ways, `--wide`: output, exit code and files | about 995 of 1,000 |

What the fuzzer still finds is nearly all the wording of errors for nonsense, mostly in arithmetic, and line numbers inside `$( )`. When a background program is killed inside a loop or group, bash's message names the line of the loop, bsh's the line of the command.

### Why Oils' cases differ

Counted in an earlier run, with 91 differences in 2,609 cases:

| Cases | Cause |
|---|---|
| 21 | the two runs can't be the same: times, process numbers, `$RANDOM`, or an interactive bash inside the case |
| 21 | references at their edges: `${!a[@]}` with an operator behind it, `declare -n` to something invalid or circular |
| 20 | scripts that are wrong anyway: another message or line number, or one shell stops earlier |
| 12 | refused, see below |
| 6 | `set -x`, `set -v` and `$_`: details of the text |
| 4 | aliases inside a here-document, a substitution or a subscript |
| 2 | `trap .. ERR`: one run more, or another line number |
| 5 | one of a kind |

What still gives another **result** without saying so, as far as we know. `test/fuzz.py --wide` looks for more; it finds something in one of about 600 of its odd scripts, and most of that is one of these.

Where bash itself seems to be wrong, and bsh does what the script says:

- Inside `$( )` bash writes the commands out again before it runs them. With a here-document inside a second `$( )`, or a `coproc`, that text is no longer the same, and bash runs something else. (`1<>file` in `$( )` opens standard input in bash; bsh copies that one.)
- `${a[*]#x}` and `${a[*]%x}` with an empty `IFS` hold bytes in bash that nobody put there.
- `$(( case x in a) .. ;; esac ))` is a syntax error in bash, which takes the first `)` for the end. A quote inside `$(( ))` that never closes, such as `$'it\'s'`, is one in bsh, and only a wrong formula in bash.
- An unquoted `$*` with an empty `IFS`, in a `$( )` that is assigned to a variable, is one word in bash and several everywhere else.
- After `v=1 f`, where `f` says `local -r v`, `v` stays read-only for good.
- `declare -g m+=([k]=v)` in a function, with a global table `m`: bash takes `m` for an ordinary array and gives up.
- `readonly -a m=..` with a table `m` fails, and bash makes `m` read-only all the same. A `local -n x` with a wrong name leaves no local `x` in bash.
- `readonly` with a wrong name as the last command of a pipeline, `$_` after `unset "a[1]"`, the ERR trap once more after `&` with `set -E`.

Where bsh is different:

- A formula that is wrong. bash counts while it reads, so `n++ + )` has already changed `n`. bsh reads all of it first and changes nothing. An unset name in front of the mistake ends the script with `set -u` in both.
- `unset "a[${@?x}]"` and `read "a[${*?x}]"`: another exit code.
- `set -x` shows a list without its subscripts.
- The ERR trap inside `! eval ..`, which bash runs, and `$?` in the DEBUG trap inside `eval` and sourced files.
- `readonly -p name` and `local -p name`, the texts of `wait -n` with something that isn't a job.
- The message about a killed program in a function, a loop or `( )`: bash names other lines, and shows the whole `( )`. bsh names the line of the command.
- `x=${a[*]:-y}` when `IFS` is empty and all elements are.
- In a script with a mistake: `declare ->A m=(..)` is a syntax error in bash, `>( )` counts inside a pattern behind `=~`, and a line `EE)` ends the here-document `E` inside `$( )`. After a list without its `)` on standard input the two go on at different places, and before a backquote without its end in a here-document bash still runs the `$( )` in front of it.
- A signal to the shell while it is in a `( )` that needed no process of its own, with an EXIT trap: the shell and the rest of that `( )` end together, in bash the `( )` goes on alone. Without an EXIT trap it has always been like that.
- After an error in a stage of a pipeline that is one simple command, bash runs the EXIT trap of the script in there too, and once more at its end. bsh runs it once.
- `BASH_ARGC` and `BASH_ARGV` stay empty, with `extdebug` too. `$UID` and `$EUID` are always the real ones, in bash an environment that has them wins.
- `declare -f` writes `coproc cat` where bash 5.2.21 adds the name `COPROC`, which then runs as a command; later versions of 5.2 fixed that. The same goes for a here-document in front of `then`, and for `<>`, which bash writes in a way that means something else.
- `BASH_ALIASES` and `BASH_CMDS` are empty: `declare -A` lists them like bash, but aliases don't show up in them.
- `$((k ? z : ))` with `set -u` and no `z` ends the script in bash.
- `caller` in a trap names the script in a few places where bash names the sourced file, and after an error in a function `$FUNCNAME` in the EXIT trap is empty, not `main`.
- The exit code of a command in a pipeline whose reader has gone already: which of the two is faster decides between its own code and SIGPIPE, in bash too.

`test/silent.sh` holds the cases that were like this once.

## What it refuses

It says `bsh can't do this yet`, runs nothing of that command and exits with 125.

- `>& "$v"` where the value of `v` itself holds a `$`, a backquote or `<(`: bash expands it once more and even runs commands that stand in it
- `bind` at a prompt, and its lists everywhere (elsewhere it warns like bash and does nothing)
- `fc`, `history` with options other than `-c`, `-a`, `-w` and `-r`, `^old^new`, and `!` with `:` and anything but `$`, `^` or `*`
- `help` and `enable`
- `set -k`. The options for old versions of bash, and `cdspell` at a prompt, are accepted and change nothing
- `pushd` and `popd` with `+N`, `-N` or `-n`, `dirs +N`, `hash -p`, `-d` and `-l`, `jobs -n`, `jobs -x`, `jobs -l` with a pipeline, `mapfile -C`
- a reference to a whole array (`declare -n r='a[@]'`), `${!a[@]}` with an operator, `a=([1]={x,y})`, `declare a[ 1 ]=x` with blanks in the subscript
- an alias inside a here-document, a range such as `x{Z..a}y` that runs over a backquote
- a function whose name holds an expansion, an `IFS` that isn't ASCII
- sorting names or comparing words that aren't ASCII, in a locale with an order of its own such as `en_US.UTF-8`; in `C` and `C.UTF-8` everything but `=~` works

`sh` mode is meant to follow bash's POSIX mode, and [doesn't everywhere](#known-faults). dash's own answers haven't been compared.

## Measured

[docs/numbers.md](docs/numbers.md) has every test, every shell, the machine, the noise and the commands to repeat it.

## Check

Only where a shell with a mistake can do no harm. [docs/attack.md](docs/attack.md) says where to look for mistakes that these don't find.

```sh
python3 test/compare.py ./bsh test/*.sh
python3 test/fuzz.py ./bsh --seconds 60
python3 test/fuzz.py ./bsh --seconds 60 --wide
python3 test/fail.py ./bsh 1/6
python3 test/broken.py ./bsh
python3 test/leaving.py ./bsh
python3 test/danger.py ./bsh 1/12
MAIN=test/alloc.c ./build.sh alloc && ./alloc   # and once more with CHECK=1
CHECK=1 ./build.sh bsh.check   # a shell that ends when its heap is damaged: any of these tests with it
python3 test/prompt.py ./bsh
python3 bench/setup.py DIR && python3 bench/run.py DIR --bsh ./bsh --shells dash --rounds 1 --rows 'real scripts'   # configure, git's tests, testssl.sh: bsh gets no time where it doesn't answer like bash
python3 test/jobs.py ./bsh
python3 test/edit.py ./bsh
python3 test/tab.py ./bsh
cc -o without test/without.c && BSH=./bsh python3 test/compare.py ./without test/*.sh   # without the three calls
```
