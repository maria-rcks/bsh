# Status

bsh runs scripts: `bsh file`, `bsh -c text`, `bsh < file`. `bsh -i` or `bsh` at a terminal shows a prompt with job control (Ctrl+C, Ctrl+Z, `fg`, `bg`, `jobs`, `%1`), history (`$HISTFILE`, `!!` and its relatives) the usual keys of readline's emacs mode, Ctrl+R included, and completion with Tab: commands, files, variables, users, and what `complete` defines. The package bash-completion works. `~/.inputrc` and vi mode are missing. The editor needs a terminal; with `TERM=dumb` or `--noediting` lines are read as the terminal gives them. The history is written when the shell ends, also by SIGHUP; `PROMPT_COMMAND='history -a'` writes every line at once. The file only grows, `$HISTFILESIZE` is ignored. It is young: don't trust it with a machine you need.

## Versions that ran commands out of data

Whoever can set an environment variable, or the key of an array, must not be able to run a command with it. These versions let them:

| What | Versions | Fixed on |
|---|---|---|
| A function in the environment, `BASH_FUNC_g%%=() { ..; }; command`. The command ran when the shell started, also with `-p`, and also when it stood in the name | all from `9b4ea1c` (December 23, 2026) to `9a2a82f` | January 1, 2027 |
| The name of a folder in the prompt, through `\w` or `\W` in `PS1` or `${x@P}`. After `cd` into a folder called `$(command)`, the command ran when the next prompt was drawn. Not with `PS1='$PWD> '` | the same | January 1, 2027 |
| The key of an array in `[[ -v a[$k] ]]` and `[[ a[$k] -eq 1 ]]`, where bash takes it as it is. With `k='$(command)'` the command ran | the same | January 1, 2027 |

Since then such a variable can only define one function with exactly its own name. If anything else stands in it, on the same line or a later one, bsh runs nothing, drops it and says so. bash 5.2 takes the function when the rest stands on a new line, and ignores the rest. A shell started with `-p`, or with more rights than its caller, takes no functions, as in bash. 282 variables and names were compared with bash 5.2.37.

What `\w`, `\W`, `\u`, `\h`, `\H`, `\s` and `\D{}` put into a prompt stays text, and control characters in the first six are written out (`^[`), also those of 8 bits that bash passes on. `PROMPT_DIRTRIM`, `shopt -u promptvars` and backslashes in `PS4` count now. "command not found", `cd`, `pushd`, `set -x` and `declare -p` no longer send control characters from a name to the terminal. Nor do `select`, `pwd`, `dirs` and completion lists. Some messages still send those of 8 bits, as in bash. 1,760 prompts and names were compared with bash 5.2.37, and 22 sessions at a pseudo-terminal.

### Keys of arrays in builtins

A text such as `a[$k]` is a name only if the bracket that closes belongs to the first one and nothing follows it. Anything else is refused before a key in it is expanded. Until `5b46d5c`, `test -v`, `[ -v`, `unset`, `printf -v`, `read` and references took the last bracket for the end, so with `k='x]+$(command)'` the command ran, where bash runs nothing. `(( a[$k] + $x ))` with an `x` that isn't a plain number, such as `1+1`, ran a command in the key too, and took the element for missing.

`unset "a[$k]"`, `test -v "a[$k]"`, `printf -v "a[$k]"`, `read "a[$k]"`, `declare "a[$k]=1"`, `let "a[$k]=1"` and `${!x}` read the key a second time in bash, and bsh does the same, because scripts that write `'a[$k]'` need it. With `k='$(command)'` the command runs in both. To be safe with keys from outside:

- write `'a[$k]'` in single quotes, or `a[$k]=1` and `[[ -v a[$k] ]]`, which take the key as it is,
- or set `shopt -s assoc_expand_once`. Then `unset`, `test -v`, `printf -v`, `read`, `let` and `declare a[$k]=x` take it as it is as well. `declare "a[$k]=x"` and `${!x}` don't, in bash neither. A bare `unset a[$k]` needs no option: it takes any key as it is.

A reference (`declare -n r="a[$k]"`) reads its key each time it is used, in bash too, and only if its own bracket closes it. As in bash, `${#r}` is 0 for a reference to an element and `-v r` is false, without a look at the key. Until January 1, 2027 a reference that led to such a reference, as in a function that gets one by name, was empty and couldn't be set, and `printf -v r` and `declare r=x` did nothing.

An empty key is an error, and nothing lands under it. Until January 1, 2027 bsh ended with 0 there.

Checked with 13,600 combinations of a key, a kind of array and a command, and with random keys, beside bash 5.2.37. In one form bsh still runs what bash doesn't: `let "a[0]+b[$(command)]=1"`, where bash stops at the mistake before it looks at the last part.

### What else is read a second time

Looked for on January 1, 2027, beside bash 5.2.37: 65 variables of the environment with commands in them, in 14 kinds of shells and at a prompt with the Tab key; every way to read a number from a variable; and 3,801 values that one of the two shells prints and the other reads back (`declare -p`, `set`, `export -p`, `alias`, `${x@Q}`, `${x@A}`, `${x@K}`, `printf %q`). Found and fixed:

- with `-p`, `BASH_ENV` and `ENV` were still read, and `CDPATH` and `GLOBIGNORE` counted. The same for a shell with more rights than its caller;
- a shell that began with the user or group of somebody else (a setuid or setgid copy) kept those rights without `-p`. Bash goes back to its caller's before anything runs, and so does bsh now, also after `set +p`. When that fails bsh ends. Checked in 128 ways beside bash 5.2.21, with and without `-p`, as `bash` and `sh`, and with everything in the environment that could run or lead somewhere;
- with `POSIXLY_CORRECT` in the environment bsh didn't switch to POSIX mode, and read `BASH_ENV`;
- `SECONDS=$x` worked `$x` out as a formula;
- keys with a control character, and the key `@`, couldn't be read back from what `declare -p` prints.

`SHELLOPTS` and `BASHOPTS` from the environment have no effect in bsh. In bash they do.

`pwd`, `dirs`, `pushd`, `popd`, `cd -`, `select` and the lists of completion write control characters in names out (`^[`, `M-^[`) when they go to a terminal, where bash sends them on. Into a pipe or a file the bytes go as they are.

## Known faults

The shell now stops a command list when `set -n` takes effect. A subshell restores the working directory before its caller continues, and a script that takes a descriptor the shell was using no longer takes over its output. Functions can hide a caller's read-only variable and restore shell options with `local -`.

On December 26, 2026, the previous public build (`9502ecd`) removed a file Bash kept in 28 no-execution checks. Seven of 13 additional cases left different files. The corrected build matched Bash on the files in all 41 cases, including inaccessible directories, failed assignments and a local change to `noclobber`. A separate QEMU boot with bos checked that both shell names ran the corrected code.

The checks below cover particular scripts and Bash versions. Compatibility is incomplete. See the remaining differences below before using bsh as a system shell.

## Build

```sh
./build.sh bsh
```

Needs [Blood](https://blood-lang.org) 0.0.30, and on Ubuntu 24.04 `apt-get install clang lld musl-tools`. The result is one static file for x86-64-v3.

With [blibc](https://github.com/maria-rcks/blibc) in place of musl it is Blood down to the C library, all but the 526 lines of `src/glue.c` and `src/prim.ll`, LLVM IR for what the allocator needs and for copying memory. Build blibc first, then, with glibc's headers installed:

```sh
BLIBC=path/to/blibc/out/lib ./build.sh bsh
```

It runs without `tee`, `memfd_create` and `pidfd_open` too. `<( )` and `>( )` need `/dev/fd`. On a console that has no terminal calls (`TCGETS` fails), `bsh -i` echoes, corrects and reads Ctrl+C itself.

## How close to bash

### What agents and Debian's scripts write

On January 1, 2027, 681,436 different commands that agents had run were read by both shells with `-n`, and so were 56,197 different scripts with a `#!` line for `sh`, `dash` or `bash`, from 68,451 packages of Debian 13. 378 very large packages were left out. Of the commands both take the same ones and refuse the same ones. Of the scripts, 17 for bash were good for bash only: most gave a list to `eval` or `let` (`eval local x=($y)`), two had a function with braces in its name, one a `name=\` with the bracket on the next line. All of them are read now. In `sh` scripts, where dash and bash don't agree, bsh sides with bash.

Compared with bash 5.2.21: output, error texts, exit code and the files left behind all have to be the same.

| Cases | Same |
|---|---|
| Our own, `test/*.sh` | 2,751 of 2,751 with Bash 5.2.21. The earlier run with Bash 5.2.37 matched 2,741 of 2,748. The remaining seven differed between Bash versions |
| Prompt and job control in a pseudo-terminal, by what stands on the screen, `test/prompt.py` and `test/jobs.py` | 50 of 50 |
| Keys at the line editor, by what the lines ran and the history file, `test/edit.py` | 22 of 22 |
| The Tab key, by what stands on the screen, 30 of them with the package bash-completion, `test/tab.py` | 90 of 90 |
| Oils' spec files for bash's language | 2,764 of 2,849, a few more or less from run to run |
| One-liners like the ones people type, `bench/oneliners.txt` | 339 of 339 |
| Real scripts in [the table](docs/numbers.md) | all |
| 7,262 shell scripts of three systems and of git, coreutils, curl, ffmpeg and OpenSSH, only read (`-n`), as `bash` and as `sh` | all but a warning about a here-document in 2 |
| Functions of git, nvm and bash-completion through `declare -f`, 118,306 lines of 4,774 functions | all but a semicolon or a blank in 7 places |
| Scripts with a mistake in them (a quote, `fi`, a bracket or the end of a here-document too few, too many or in the wrong place), as a file, with `-c`, from standard input, sourced and by `eval`, `test/broken.py`: output, exit code and files | about 997 of 1,000 |
| Commands that destroy files, with names from variables that are empty, unset or wrong, `test/danger.py`: output, exit code and what is left of the folder | 20,969 matched, 9 refused, 1 temporary “Text file busy” on the test wrapper (matched on all 12 isolated reruns) |
| Every way to leave a script with every kind of EXIT, ERR, RETURN and signal trap, `test/leaving.py`: output, exit code and files | 4,811 of 4,812 matched. One pipeline differed on SIGPIPE and matched on all 12 isolated reruns |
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
- With a trap on SIGCHLD, a program that ends while the words of a command are worked out can make bash lose its place in the script: it reports a missing `)` and drops the line.
- After `v=1 f`, where `f` says `local -r v`, `v` stays read-only for good.
- `declare -g m+=([k]=v)` in a function, with a global table `m`: bash takes `m` for an ordinary array and gives up.
- A `local -n x` with a wrong name leaves no local `x` in bash.
- `=~` with an edge (`^`, `$`, `\b`) in a group that is counted: for bash `a(\b\>|(^x)|){,2}` isn't in `a`.
- `declare -a x` in a function that is called as `x=t f`: bash gives programs a variable `x` with the value `x=t`.
- When an exported variable is made an array inside a function, programs still get the old value in bash until some exported variable changes.
- `readonly` with a wrong name as the last command of a pipeline, `$_` after `unset "a[1]"`, the ERR trap once more after `&` with `set -E`.

Where bsh is different:

- The message for a bad substitution such as `"a${b c}d"` names only the `${ }`, in bash the whole word.
- `set -x` shows a list without its subscripts.
- `local -n x=x` leads to the global `x`, as in bash. bash repeats its warning at every use, bsh gives it once.
- When a subshell can't get back to the folder it came from, bsh says so and ends with 125; bash goes on.
- `=~` with groups inside groups that repeat can leave other text in `BASH_REMATCH`, about once in 1,300 random expressions; whether and where it matches is the same. Expressions that refer back to a group (`(a)\1`) go to the C library, which counts only to 255 and takes `\b` at either end of the text for true.
- `ulimit -t` and other limits that count for a process: a `$( )` that runs into one ends alone in bash. In bsh it has no process of its own, so the shell ends with it.
- `a[a[a[..` a hundred thousand deep doesn't end; bash gives up with an error.
- In scripts, bsh follows Bash 5.2.37 for background jobs ended by SIGINT, SIGPIPE or SIGTERM. Even with `set -m`, the shell keeps their status for `wait -n` or `jobs` without printing a notice. Bash 5.2.21 reported termination with `set -m` in the earlier comparison.
- For a lone worker that exits immediately, Bash 5.2.37 gave different answers across launches of `(exit 4) & /bin/sleep .04; wait %-`. It returned 127 with “no such job” in the original comparison and 4 in the follow-up. bsh returned 4 both times. Save `$!` and use `wait "$pid"` to identify a specific worker.
- For `builtin command eval 'false' >out`, ERR and EXIT now see the same commands as in Bash 5.2.37. A DEBUG trap still misses a call for `eval false`. With another `command` or `builtin` before `eval`, the command text can differ. With only an EXIT trap, `builtin command eval true; (builtin command eval false) >out` still shows `eval false` where Bash shows `eval true`.
- With ERR and EXIT traps printing `$BASH_COMMAND`, a final `(false) >out` prints `( false ) > out` in both traps and ends with 1. With EXIT alone, the trap sees the preceding command. For `true | (false)`, the parent ERR and EXIT traps see `( false )` and `PIPESTATUS` of `0 1`. With `set -E`, the inner ERR trap sees `BASH_SUBSHELL` of 1 in `true | (false)` and 2 in `true | ( (false) )`, with or without `lastpipe`. For `(false) >out | cat` with `set -E`, the subshell runs ERR once at depth 1 and writes to `out`. With `pipefail`, the parent sees `PIPESTATUS` of `1 0`.
- For `((0)) >out` and `[[ 1 == 2 ]] >out`, ERR and EXIT see only the expression in `$BASH_COMMAND`, as in Bash 5.2.37. Inside `(( $(echo once >>count; echo 0) ))`, bsh keeps `>>count` where Bash shows `>> count`.
- For `true | ((0)) >out` or `true | [[ 1 == 2 ]] >out`, the parent traps see `true` by default and the test itself with `lastpipe` on and job control off. For `true |& ((0)) >out`, the parent traps see `true 2>&1` by default. The implicit `2>&1` follows any explicit redirects on the preceding command. With `set -eE` and `lastpipe` off, only the parent runs ERR if the test’s redirect fails to open. If the redirect opens and the test fails, both the child and parent run ERR.
- For `true |& { false; }` with or without `>out`, the parent ERR and EXIT traps see `true 2>&1` by default. With `set -E`, the child’s ERR trap sees `false` and follows the group’s redirections. With `lastpipe` on and job control off, the group runs in the parent and its traps see `false`. For `true | if true; then false; fi`, the parent traps see `true` by default and `false` with `lastpipe` on and job control off.
- With `set -e` and an EXIT trap, a failing pipeline in an `eval` inside a function called by another `eval` can make Bash 5.2.37 print `pop_var_context: head of shell_variables not a function context`. bsh omits that diagnostic.
- Several rounds of `x=1` in front of a function, `eval` or `unset` with `export`, `local` and `declare -g` in between: in about one of 300 random sequences another of the hidden values comes to light, or programs see it when they shouldn't.
- When a `coproc` has ended, bash takes away `COPROC` and with it what nobody has read yet. bsh keeps both.
- An earlier comparison reported that `$(wait -n)` waited for a `coproc` while bash returned 127. With only the parent’s coprocess running and blocked on input, neither shell waited. bsh returned 127 and Bash 5.2.37 returned 0. With `wait -n -p pid`, bsh left `pid` unset and Bash assigned the coprocess PID. Both parents could still exchange data with the coprocess and collect its exit status.
- The message about a killed program in a function or a loop: bash names other lines, bsh the line of the command. When it was all of a `( ) &` or of a `( )` in front of a `|`, bsh names the program and not the `( )`.
- In a script with a mistake: `>( )` counts in bash inside a pattern behind `=~`, and a line `EE)` ends the here-document `E` inside `$( )`. After a list without its `)` on standard input the two go on at different places, and before a backquote or a `${` without its end in a here-document bash still runs the `$( )` in front of it.
- A signal that comes from outside while the shell is in a `( )` or `$( )` that needed no process of its own: both end together. In bash the subshell is another process and goes on alone. With `kill $$` in the script itself, or a program that is told the shell's number or `$PPID`, it is as in bash.
- After an error such as `${x?message}` or an unset name with `set -u` in a stage of a pipeline or a background command that is one simple command, bash runs the EXIT trap of the script in there too, and once more at its end. bsh runs it once, at the end, and stays that way on purpose: with `trap 'rm -rf "$tmp"' EXIT`, `sort "${list?no list}" | head` makes bash delete the folder while the script still uses it. A trap that is set inside the stage or the background command itself runs as in bash.
- A function that calls itself for ever inside `( )` ends the whole shell, in bash only the `( )`. `set -x` in the EXIT trap of a `( )` shows one `+` less after `eval`.
- After `declare ..` or an array in between, `x=$(IFS=; echo $*)` can be one word in one shell and several in the other.
- When Ctrl+C ends the last stage of a pipeline and has a trap, `$?` in the trap is 130 in bsh and 0 in bash.
- `BASH_ARGC` and `BASH_ARGV` stay empty, with `extdebug` too. `$UID` and `$EUID` are always the real ones, in bash an environment that has them wins.
- `declare -f` writes `coproc cat` where bash 5.2.21 adds the name `COPROC`, which then runs as a command; later versions of 5.2 fixed that. The same goes for a here-document in front of `then`, and for `<>`, which bash writes in a way that means something else.
- `**` next to another `**`: bash names some files twice, bsh each once.
- `declare -a 'q[1]=(1 2)'`, a list in quotes for one element: bash fills the whole array, bsh puts the text into the element.
- `RANDOM=9` in front of a command starts the row of random numbers anew only in bash.
- `$$(` inside double quotes, with more quotes before the `)`: bash looks for the end of a `$( )` there and gives up. bsh takes `$$` for the shell's number and runs the command.
- `BASH_ALIASES` and `BASH_CMDS` are empty: `declare -A` lists them like bash, but aliases don't show up in them.
- `$((k ? z : ))` with `set -u` and no `z` ends the script in bash.
- `caller` in a trap names the script in a few places where bash names the sourced file.
- When the reader on descriptor 8 has already exited, both `true | (echo data >&8; echo bad >published)` and `true | (echo data; echo bad >published) >&8` now end the final stage with SIGPIPE (141) and leave `published` absent. The parent’s ERR and EXIT output matched Bash 5.2.37 with `set -E` and each combination of `lastpipe`, `pipefail` and `errexit`. A builtin redirected to a pipe with a reader keeps running without an extra fork.
- With `set -eE -o pipefail` and an ERR trap that writes to stdout, `true | { false; } | true` can return 1 or 141 depending on whether the last stage closes the pipe before the trap writes. On one core, bsh usually returned 141 and Bash 5.2.37 returned 1. Both returned 141 when the reader had already closed and 1 with `cat` draining the pipe. Changing the SIGPIPE trap after a write now leaves that write under the previous signal handling.

`test/silent.sh` holds the cases that were like this once.

## What it refuses

A builtin or an option that isn't there fails with `bsh can't do this yet` and status 2, and the script goes on:

- `bind` at a prompt, and its lists everywhere (elsewhere it warns like bash and does nothing)
- `fc`, and `history` with options other than `-c`, `-a`, `-w` and `-r`
- `help` and `enable`
- `jobs -n`, `jobs -x`, `jobs -l` with a pipeline, `mapfile -C`

What would change the meaning of the lines after it stops the script. bsh says so, runs nothing of that command and exits with 125. Inside `$( )` or `( )` that ends the whole script too.

- `>& "$v"` where the value of `v` itself holds a `$`, a backquote or `<(`: bash expands it once more and even runs commands that stand in it
- a line with `!!`, `!word` or `^old^new` in a script that has switched both `history` and `histexpand` on. What stands before it still runs
- `set -k`, and `set -r` with its restricted shell. The options for old versions of bash, and `cdspell` at a prompt, are accepted and change nothing
- a reference to a whole array (`declare -n r='a[@]'`), `${!a[@]}` with an operator, `a=([1]={x,y})`, `declare a[ 1 ]=x` with blanks in the subscript
- an alias inside a here-document, a range such as `x{Z..a}y` that runs over a backquote
- a function whose name holds a `$`, a backquote or a quote, an `IFS` that isn't ASCII
- sorting names or comparing words with characters other than Latin, Greek and Cyrillic letters and common signs, in a locale with an order of its own such as `en_US.UTF-8`; `C` and `C.UTF-8` have no such limit

`sh` mode is meant to follow bash's POSIX mode, and [doesn't everywhere](#known-faults). dash's own answers haven't been compared.

## Measured

[docs/numbers.md](docs/numbers.md) has every test, every shell, the machine, the noise and the commands to repeat it.

### Looking up programs and redirecting their input

On December 29, 2026, five cases in `test/silent.sh` differed from Bash 5.2.37 at `c5414a5`. With hashing disabled, bsh could still run a cached program or fail with status 127 after it moved. Now `set +h` bypasses the table until hashing resumes. `hash NAME` searches again, and a failed refresh drops the stale entry. Looking up a relative executable can add `./` without changing the table listing. Program lookup precedes redirection, so a failed redirect counts the lookup and its error still takes precedence.

All five cases and 304 other focused cases matched Bash on stdout, stderr, status and files. Of 80 additional checks of lookup, failures, subshells, overrides and traps, 35 matched before and all 80 matched after. Each of the eight names in the small-file row also ran a replacement earlier on PATH.

The original [small-file result](docs/numbers.md) was 99.3 ms for bsh, 95.9 for dash and 49.5 for BusyBox ash. Neither ash nor BusyBox was installed here. The first run rebuilt the original `0475ef1` source with the TLS build adjustment from `3f97d34` for Blood 0.0.23. The original VM used 0.0.22. That rebuild took 201.14 ms, `c5414a5` 197.48, Bash 259.32 and dash 201.98. Median paired wall/CPU differences against dash were +0.18%/−0.01% for the rebuild and −0.87%/−0.74% for `c5414a5`. The earlier dash lead did not reproduce consistently.

Each run used one shared core at low priority. The file row from `bench/rows.txt` ran once per shell per round with `PATH=/usr/bin:/bin` and `LC_ALL=C.UTF-8`. Four blocks of 12 rounds covered all 24 orders twice, excluding warmups. The table gives final medians in milliseconds, wall/CPU including children from `wait4`. Changes are medians of paired percentages against `c5414a5`. Losses count slower wall times.

| Command | c5414a5 | New bsh | Bash 5.2.37 | dash 0.5.12 | Change | Losses |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Small file, 160 programs | 195.23/187.84 | 197.93/190.62 | 253.90/244.55 | 197.46/190.44 | +1.80%/+1.69% | 30/48 |
| Redirected echo | 0.507/0.400 | 0.513/0.409 | 1.760/1.608 | 0.822/0.706 | +1.80%/+2.11% | 15/24 |
| One pipeline to a file | 0.825/0.707 | 0.851/0.738 | 2.795/2.586 | 1.410/1.274 | +2.18%/+3.31% | 16/24 |
| Loop of 160 pipelines | 3.902/3.685 | 3.822/3.594 | 158.29/152.33 | — | −2.02%/−1.53% | 9/24 |
| Closed pipe | 1.364/1.222 | 1.363/1.221 | 3.739/3.491 | — | +2.05%/+1.54% | 17/24 |

The controls use the commands in the next section, with 15 launches per sample except one for the Bash loop. The loop wrote exactly 480 bytes. The closed pipe returned 141 without creating `published`. Dash lacks the syntax for those two controls.

An intermediate build still differed in six lookup checks. Its small-file change was +0.58%/+0.41%. The final build's four wall time changes were +2.78%, +2.61%, +2.71% and −0.88%. The middle half of all pairs spanned −2.36% to +4.14%. Against dash the final wall/CPU change was −0.06%/−0.17% with 24 wall losses. Against Bash it was −21.45%/−21.44% with no wall losses. These runs show no speed gain from the fix.

Separate traces with shell names shadowed by `false` verified exactly 20 repetitions of the same eight GNU executables, all exiting zero. The 474-byte input stayed intact. Output matched Bash byte for byte (31,600 bytes), with status zero, empty stderr and no extra files. Neither the redirected builtin nor the bsh loop launched another process.

With the timed PATH, both bsh builds made 160 `vfork`, 160 `wait4`, 48 `newfstatat`, eight `faccessat` and 41 `openat` calls. Children made 40 `dup2` calls for input. Dash used 160 `vfork`, 320 `wait4` and 80 parent `dup2` calls. Bash forked 160 times and opened the 40 inputs in children. Across six separate traces, median shell peak RSS at exit rose from 1,188 to 1,256 KiB on the row, 1,178 to 1,246 on the redirect and 1,384 to 1,450 on the loop. Bash and dash used 3,480 and 1,818 KiB on the row. Stripped bsh shrank from 1,631,184 to 1,630,416 bytes.

### Why the small-file run used another 64 KiB

On December 29, 2026, two independent builds each of `c5414a5` and `c6bc10c` reproduced the extra 16 executable pages, even for `:`. Each pair was byte-identical. With the redirect, single-stepping the shell found just one function executing in the extra 64 KiB region. The 62-byte `std.rt.rt_host_alloc_aligned` ran 60 times there. It had moved from 0x380240 to 0x37ff80. The kernel also brought in 15 neighboring pages. The two builds had the same live allocator capacity at exit for the small file (102,400 bytes), redirect (95,232) and loop (96,336), counting small blocks outside the free lists.

The startup order now includes this allocator between its first caller, `std.rt.buf_alloc_class_slow`, and `malloc`. All three fit on one page in both revisions with that order. In six traces per shell and command, both new builds matched the executable pages of `c5414a5` exactly. Applying the order to `c5414a5` itself left those pages unchanged. The redirect averaged about one fewer minor fault per launch against `c6bc10c`. The closed pipe already used that region. Stripped size stayed at 1,630,416 bytes with Blood 0.0.23, clang and lld 19.1.7 and musl.

The first four blocks compared the two independent pairs. On the small file, `c6bc10c` changed paired wall/CPU time by +0.07%/−0.08% and +1.78%/+1.70% against `c5414a5`. The redirects cost +3.03%/+2.80% and +2.06%/+1.53%. The two identical builds of `c6bc10c` differed by +1.26%/+1.11% on the small file.

The final six blocks balanced shell positions on one shared core at low priority. Each command ran once per sample for the file and the Bash loop, 12 times otherwise. Warmups were excluded. The table gives median peak shell RSS in KiB at traced exit, then untraced median wall/CPU milliseconds and median paired percentage changes. A is `c5414a5`, B is `c6bc10c`, C is the new order and D is its byte-identical rebuild. The last column counts pairs where C took longer than B in wall time.

| Command | RSS A / B / C | C ms | C vs B | D vs B | C vs A | Losses |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Small file | 1188 / 1256 / 1192 | 195.326/187.996 | −0.42/−0.44 | +1.09/+1.05 | +1.06/+1.12 | 20/42 |
| Redirect | 1180 / 1246 / 1184 | 0.508/0.403 | −0.79/−0.48 | +0.97/−0.51 | −0.39/+1.08 | 19/42 |
| One pipeline | 1508 / 1572 / 1510 | 0.818/0.703 | −1.03/−1.36 | −1.85/−1.81 | −0.76/−1.78 | 15/42 |
| 160 pipelines | 1384 / 1456 / 1388 | 3.848/3.624 | −0.71/−0.47 | −0.17/−0.45 | +1.31/+1.54 | 17/36 |
| Closed pipe | 1570 / 1574 / 1576 | 1.349/1.214 | −0.85/−0.77 | +0.74/+0.55 | +0.96/+1.45 | 17/36 |
| `:` | 856 / 924 / 860 | 0.445/0.345 | −0.80/+0.30 | −0.67/−0.67 | +0.68/+1.04 | 19/42 |

On the small file, Bash measured 249.10/240.28 ms and 3,480 KiB, dash 195.29/188.39 ms and 1,786 KiB. The middle half of C's wall time changes against B ranged from −2.90% to +2.56%. Reordering A alone gave +1.03%/+1.14% on that row. The memory saving reproduced here. There is no clear timing gain.

Two consecutive `cat /dev/null` commands still made one search and one cache hit. With shell names shadowed by `false`, the row launched exactly the same 160 tools. The redirect and 160-pipeline loop started no child, the single pipeline forked once without an external program, and the closed pipe still produced SIGPIPE and status 141. All timed launches checked output, diagnostics, status and files.

All 309 focused cases matched Bash. Another 114 comparisons were unchanged from B, including file contents and symlink targets. Four differed from Bash 5.2.37. The next two sections cover the empty hash table and redirected errors.

### Empty command hash tables

At `1709ba5`, `hash -l` printed an extra line for an empty table and `hash -d nosuch` failed in a fresh shell. Both now succeed silently there. Plain `hash` still prints `hash: hash table empty`. Once the shell has cached a command, a missing name gives status 1 and a diagnostic even after `hash -r`, deleting the last entry or assigning PATH. Running a command with a temporary PATH bypasses the cache and leaves a fresh table uninitialized.

All four new cases differed from Bash on the old build. All 317 focused cases matched Bash 5.2.37 after the change. Of 599 comparisons of status, output, diagnostics and file effects, 302 now match and the other 297 still match. Another 164 of 165 checks matched. The remaining difference involved a temporary PATH during redirection, covered below.

On December 29, 2026, two static musl builds of each revision were byte-identical within each pair. Stripped size grew from 1,631,408 to 1,632,496 bytes. With shell names shadowed by `false`, tracing showed no child for the builtins and exactly 128 executions of `/usr/bin/cat` for the cached loop. Both revisions made one PATH search for that loop. The two corrected commands no longer issue a write.

Six blocks on one shared core balanced the order of the four builds, Bash and, for the non-hash commands, dash. Each successive pair of blocks ran in opposite orders. Samples averaged 15 launches, five for the lookup loop and one for the cached loop. Each launch checked status, both output streams and files. Times are median wall/CPU milliseconds, changes are median paired percentages against `1709ba5`, and losses count slower wall times for the first pair. RSS gives median peak shell KiB from six separate traces per build.

| Command | New ms | RSS | First pair | Second pair | Losses |
| --- | ---: | ---: | ---: | ---: | ---: |
| `:` | 0.454/0.351 | 856 → 860 | −1.12/−1.43 | −0.60/−0.71 | 15/36 |
| `hash -l` | 0.469/0.366 | 1048 → 1052 | −0.98/−2.41 | −0.91/−1.65 | 11/30 |
| `hash -d nosuch` | 0.470/0.366 | 1112 → 988 | −3.33/−3.07 | −4.02/−4.20 | 7/30 |
| `hash` | 0.485/0.382 | 1048 → 1116 | +0.21/+0.91 | +0.13/−0.69 | 15/30 |
| `/usr/bin/true; exit $?` | 1.178/1.041 | 1184 → 1188 | −0.68/−0.64 | −1.59/−1.92 | 16/36 |
| 128 × `cat /dev/null` | 135.077/129.724 | 1188 → 1192 | +0.21/−0.14 | −0.15/−1.43 | 19/36 |
| 256 × `hash -t pick` after `hash -p /usr/bin/true pick` | 1.106/0.974 | 1242 → 1248 | −1.54/+0.16 | −2.25/−3.00 | 13/30 |

Plain `hash` used 64 KiB more resident executable pages in both new builds. Fresh deletion used 128 KiB fewer. Startup and the cached loop showed no clear speed change. Comparing identical new builds gave +1.51% and −0.14% wall time respectively. The cached loop's middle half spanned −1.56% to +2.74% in the first pair. Bash took 1.799/1.636 ms for startup and 176.060/169.234 ms for the cached loop. Dash took 0.844/0.721 and 136.454/131.115 ms.

### Temporary PATH during redirection

At `826f197`, `PATH=a pick <$(hash >during; echo /dev/null)` selected `a/pick` but wrote an empty table to `during` even with a cached `b/pick`. The redirect now sees the original PATH and cache. Lookup still uses the temporary PATH before opening the input. Restoring PATH clears the table even if the input cannot open. A nested lookup increments the inherited hit count only in its own subshell.

All five new cases failed on the old build. All 322 focused cases and 568 direct comparisons matched Bash 5.2.37, including status, output, diagnostics and file effects. The first attempt missed a hit when the redirect itself ran a cached command. After fixing that, 303 of 324 extra checks matched. All 21 remaining differences also occurred at `826f197`. Six involved redirects on builtins or functions with a temporary PATH. The other 15 involved command substitutions inside later assignments, covered below.

With fallback shells shadowed by `false`, tracing showed just the selected `/usr/bin/echo` on success and no child on a missing input. In both builds the 128-command loop launched `/usr/bin/cat` 128 times. A separate syscall trace with the normal PATH counted one file status check and one access check in the shell for that loop.

On December 29, 2026, the stripped static musl binary grew from 1,632,496 to 1,633,680 bytes. Two builds of each revision matched byte for byte. Six blocks on one shared core rotated launch positions and reversed each order in the next block. Samples averaged 12 launches or one cached loop. Every launch checked status, both streams and files against the expected behavior for that revision.

Times are median wall/CPU milliseconds. Changes are median paired wall/CPU percentages against `826f197` for the two pairs of builds. Losses count slower wall times in the first pair. RSS is median peak shell KiB across six separate traces per build in that pair.

| Command | New ms | RSS | First pair | Second pair | Losses |
| --- | ---: | ---: | ---: | ---: | ---: |
| `:` | 0.465/0.357 | 856 → 864 | +0.55/+2.05 | +0.76/+1.49 | 20/36 |
| `/usr/bin/true; exit $?` | 1.209/1.066 | 1184 → 1192 | −0.50/−1.11 | −0.94/−1.59 | 17/36 |
| 128 × `cat /dev/null` | 135.128/130.276 | 1192 → 1200 | +0.99/+1.03 | −0.15/−0.31 | 22/36 |
| Temporary PATH with input from `/dev/null` | 1.726/1.562 | 1384 → 1462 | +3.50/+3.67 | +2.25/+2.44 | 23/30 |
| Temporary PATH with missing input and redirected stderr | 0.628/0.512 | 1384 → 1464 | +5.36/+4.36 | +3.19/+2.29 | 19/30 |
| `hash -l; hash -d no; hash` | 0.507/0.395 | 1120 → 1128 | +0.29/+0.94 | −1.56/−0.31 | 15/30 |

Both redirect cases were slower in both pairs. They now write the populated listing and used 68 KiB more resident executable pages. On startup and the cached loop, comparing the identical new builds gave +1.92% and +0.90% wall time respectively. The first pair's middle half spanned −2.57% to +5.45% on startup and −1.66% to +4.11% on the loop. Bash took 1.866/1.702 ms and 176.235/168.789 ms on those two controls. Dash took 0.859/0.740 ms and 134.308/129.316 ms.

### Earlier assignments in a command substitution

With PATH set to `b` and `b/pick` cached, `PATH=a x=$(hash >prefix; echo "$PATH") show PATH x` used to write an empty table and pass `a` twice to `show`. Bash 5.2.37 lets the first command in the substitution see the temporary variables and the inherited cache. When that command ends, PATH returns to `b` inside the substitution and the cache clears. The outer program still runs from `a`. The file now lists `b/pick` with zero hits and `show` prints `a` then `b`.

All five new cases failed at `0a087a4`. The new build matched Bash in all 327 focused cases, all 568 direct comparisons and 318 of 324 additional checks. The 15 assignment differences are fixed. Another 445 comparisons of output, diagnostics, exit status and file effects matched, including repeated substitutions, hit counts, lookup failures and restored variables. Of those, 378 differed before the fix.

The six cases that still differed at `6cf0d38` gave identical results on both bsh revisions. In four redirects on `echo` and `command pick`, bsh writes the inherited listing where Bash writes an empty table. In two failed function redirects, bsh also retains the entry afterwards. The final `hash -d pick` then succeeds in bsh, while Bash reports the missing entry and exits 1.

With shell names shadowed by `false`, the example executed only `/usr/bin/printenv` as `show`. The successful and failed redirect controls kept the populated listings. They executed only `/usr/bin/echo` and no program respectively. The cached loop still took one PATH search for 128 launches of `/usr/bin/cat`.

The heap and subshell checks caught a temporary assignment range that was restored too late in the first build. Restoring it with the other subshell state passed all 14 checked cases, including a pipeline. The stripped static musl binary grew from 1,633,680 to 1,636,560 bytes. Two builds of each revision matched byte for byte.

The December 29 rerun used the same six interleaved blocks and reversed orders on one shared core, averaging 12 launches per sample or one cached loop. All launches checked status, output, diagnostics and files. Times are median wall/CPU milliseconds. Both pairs show median paired wall/CPU percentage changes from `0a087a4`. Losses count slower wall times in each pair. RSS is median peak shell KiB over six separate traces per build in the first pair.

| Command | New ms | RSS | First pair | Second pair | Losses |
| --- | ---: | ---: | ---: | ---: | ---: |
| `:` | 0.463/0.360 | 864 → 864 | −0.61/−0.50 | −0.05/−1.51 | 15, 18 of 36 |
| `/usr/bin/true; exit $?` | 1.197/1.056 | 1190 → 1190 | −2.75/−3.27 | −1.85/−1.74 | 12, 12 of 36 |
| 128 × `cat /dev/null` | 132.236/127.150 | 1198 → 1256 | −0.73/−0.58 | +0.11/−0.18 | 16, 19 of 36 |
| Temporary PATH with input from `/dev/null` | 1.659/1.507 | 1464 → 1518 | −0.25/−0.69 | −0.43/−0.16 | 14, 14 of 30 |
| Temporary PATH with missing input and redirected stderr | 0.627/0.519 | 1466 → 1520 | −3.01/−3.05 | −3.09/−2.87 | 11, 12 of 30 |
| `hash -l; hash -d no; hash` | 0.509/0.401 | 1128 → 1120 | −0.26/−0.69 | +0.07/+1.45 | 13, 15 of 30 |
| Later assignment with `hash >prefix` | 1.690/1.535 | 1398 → 1516 | −0.86/−0.98 | +1.77/+1.91 | 13, 17 of 30 |

The assignment timings changed direction between pairs. Bash took 4.066/3.813 ms there. On the two redirects the first pair's middle half ranged from −3.02% to +1.63% and −5.70% to +3.00% wall time. Comparing identical new builds gave −0.38% and +0.98% respectively. These noisy results do not establish that the previous slowdown is gone.

Memory grew again. Across both pairs the redirects used another 54–60 KiB of peak RSS and the cached loop used 58–60 KiB more. All three touched another 64 KiB of executable pages. The corrected assignment used 118–120 KiB more peak RSS and 128 KiB more resident code.

### Temporary PATH before a builtin or function redirect

At `6cf0d38`, the redirect in `PATH=a echo hi <$(hash >during; echo /dev/null)` wrote the old listing. So did `command pick`. When a function's input failed to open, bsh also kept the entry afterwards. Bash 5.2.37 writes an empty table in all six cases and the final `hash -d pick` reports the missing entry and exits 1.

Builtins and functions now apply assignments before opening files. The redirect still sees the original variable values. A temporary PATH clears the cache even when the input cannot open. A direct external program still sees the populated listing in its redirect and in the first command of a later assignment. Without a temporary PATH, a plain `command pick` counts the lookup before opening the input, even on failure.

All seven new cases differed on the old build. The new build matched Bash in all 334 focused cases, the 568 direct and 324 additional comparisons above, and all 445 assignment checks. Of 304 more comparisons, 196 failed before the fix and all passed afterwards. The first fix left 17 differences in these checks because `command pick` still looked up the program too late. Comparisons included exit status, both output streams, file names, modes, symlink targets and file bytes.

The December 30 builds used Blood 0.0.23, clang and lld 19.1.7 and musl. Rebuilding `0a087a4` and `6cf0d38` reproduced the previous binary hashes. On the assignment, single-stepping the shell at `6cf0d38` located `hook`, `swap_vars` and `end_prefix` in the extra 64 KiB region starting at 0x2d0000. Only the first two ran there on the external redirect. The assignment also executed 22 instructions in the sort routine at 0x320000–0x32ffff to list a single entry. Both populated listings now skip sorting one entry. The link order groups the lookup and temporary variable functions with `search_path`.

Each cell below gives median resident executable KiB from four separate traces at shell exit. Relinking each revision with the other order separates the layout effect from the code changes. With the new code the new order saves 128 KiB on the two redirects and the assignment, and 64 KiB on the cached loop. It costs 64 KiB at startup and for plain `hash` compared with the new code in the old order. Both end up level with `6cf0d38` on those two controls.

| Command | `0a087a4` | `6cf0d38` | `6cf0d38`, new order | New code, old order | New code, new order |
| --- | ---: | ---: | ---: | ---: | ---: |
| `:` | 616 | 616 | 680 | 552 | 616 |
| Plain hash commands | 872 | 872 | 936 | 808 | 872 |
| 128 × `cat /dev/null` | 936 | 1000 | 936 | 1000 | 936 |
| External redirect, success or missing input | 1192 | 1256 | 1128 | 1192 | 1064 |
| Later assignment | 1128 | 1256 | 1128 | 1192 | 1064 |
| `echo` redirect | 1192 | 1256 | 1192 | 1192 | 1128 |
| `command pick` redirect | 1256 | 1320 | 1256 | 1192 | 1128 |
| Failed function redirect | 1256 | 1320 | 1256 | 1256 | 1192 |

All 21 focused heap and subshell checks matched Bash. With fallback shells shadowed by `false`, tracing showed no child for the builtin or failed function redirect. The successful external and `command pick` redirects launched only `/usr/bin/echo`. The later assignment launched only `/usr/bin/printenv`. The loop launched `/usr/bin/cat` 128 times, with one file status check and one access check in the shell on the normal PATH.

The stripped static binary shrank from 1,636,560 to 1,635,248 bytes. Two independent builds of each revision matched byte for byte. Six interleaved blocks on one low-priority core balanced launch positions and reversed the order in successive pairs of blocks. Each sample averaged 12 launches or one cached loop. Every launch checked status, both streams and files against that revision's expected result.

Times are median wall/CPU milliseconds and changes are median paired wall/CPU percentages against `6cf0d38`. RSS is median peak shell KiB from six separate traces per build in the first pair. Losses count slower wall times in each pair.

| Command | New ms | RSS | First pair | Second pair | Losses |
| --- | ---: | ---: | ---: | ---: | ---: |
| `:` | 0.450/0.355 | 864 → 858 | +0.99/+1.79 | +0.44/+1.01 | 20, 19 of 36 |
| `/usr/bin/true; exit $?` | 1.154/1.021 | 1188 → 1124 | −0.91/−1.05 | +2.34/+1.53 | 13, 22 of 36 |
| 128 × `cat /dev/null` | 131.168/125.984 | 1258 → 1190 | −0.51/−0.39 | −0.23/−0.29 | 16, 17 of 36 |
| External redirect from `/dev/null` | 1.644/1.493 | 1520 → 1324 | −0.23/−0.17 | −0.30/−0.52 | 15, 14 of 30 |
| Missing input, redirected stderr | 0.599/0.489 | 1520 → 1320 | −0.06/−0.98 | −2.26/−2.39 | 15, 9 of 30 |
| `hash -l; hash -d no; hash` | 0.490/0.388 | 1124 → 1120 | −0.33/+0.20 | +2.16/+2.04 | 13, 20 of 30 |
| Later assignment with `hash >prefix` | 1.652/1.500 | 1516 → 1320 | −2.77/−2.68 | −1.47/−1.05 | 11, 10 of 30 |
| `echo` redirect | 0.583/0.482 | 1514 → 1384 | −1.69/−1.42 | −0.36/+0.09 | 10, 13 of 30 |
| `command pick` redirect | 1.643/1.497 | 1580 → 1388 | −1.58/−2.01 | −0.68/−0.51 | 12, 14 of 30 |
| Failed function redirect | 0.597/0.485 | 1580 → 1446 | +1.87/+0.97 | −0.83/−0.66 | 22, 13 of 30 |

Across the two pairs, peak shell RSS fell 192–200 KiB for external redirects, 194–196 KiB for the assignment and 68–72 KiB for the cached loop. Both startup medians increased. The plain hash control used more CPU in both pairs. Wall times for that control, the single external launch and the failed function redirect changed direction between pairs. After the failed function redirect, `hash -d pick` now prints the missing-entry diagnostic.

For each command in the first pair, the middle half of wall time changes crossed zero. Comparing the identical new builds gave −0.76% on startup, +2.02% on the single launch, +1.98% on plain hash and −2.24% on the failed function. Bash took 4.031/3.780 ms for the successful external redirect, 3.182/2.974 ms for missing input, 3.857/3.619 ms for the assignment and 171.840/164.448 ms on the loop. The memory reduction was more consistent than the timing changes.

### Redirected errors when a program cannot start

At `0384294`, a missing cached executable and a non-executable file gave statuses 127 and 126 but left redirected stderr empty. In both traces the shell closed descriptor 4, then tried to write to −1. It now writes the error to 4 before closing it and follows copies like `9>diag 8>&9 2>&8` back to the open file. Lookup still precedes redirection. When a cached `./name` disappears, Bash counts the lookup and retries PATH. The shell now does that too, keeping the old entry if no replacement is found.

All four new cases failed on the old build. All 313 focused cases and 493 additional comparisons matched Bash 5.2.37 on output, diagnostics, status and file effects. The additional checks covered symlink targets, PATH changes, hash invalidation, failed redirects, closed stderr, traps and substitutions. The first 390 had 120 differences before the fix. The first trial fixed those but missed 13 of 55 further checks involving relative paths. The final build passed those and 48 more with current-directory entries.

On December 29, 2026, two builds of each revision were byte-identical within each pair. Stripped size grew from 1,630,416 to 1,631,408 bytes. Six exit traces per build and command showed identical sets of resident executable pages across all four builds. The small-file row and redirect each used 932 KiB of executable pages. With shell names shadowed by `false`, the row still launched exactly 160 external tools and the two failed launches executed no fallback. The closed pipe returned 141 and left no `published` file.

The table gives median wall/CPU time in milliseconds, peak shell RSS in KiB before and after, and median paired percentage changes against `0384294` for both independent pairs. Losses count slower wall times in the first pair. Six blocks on one shared core balanced launch positions and reversed each block's order in the next. Each timed sample averaged 12 launches except the file row and Bash loop, with one each. The failure cases include writing the previously missing messages.

| Command | New ms | RSS | First pair | Second pair | Losses |
| --- | ---: | ---: | ---: | ---: | ---: |
| Small file | 202.475/194.861 | 1192 → 1188 | −1.62/−1.42 | −1.39/−1.57 | 14/36 |
| Redirect | 0.510/0.405 | 1184 → 1180 | −0.46/−0.62 | −0.55/−0.85 | 18/36 |
| One pipeline | 0.838/0.714 | 1510 → 1508 | −0.47/−0.56 | −1.74/−1.46 | 17/36 |
| 160 pipelines | 4.031/3.812 | 1388 → 1384 | +0.60/+1.23 | −0.52/−0.27 | 16/30 |
| Closed pipe | 1.431/1.266 | 1572 → 1568 | −1.44/−1.43 | −0.91/−1.67 | 12/30 |
| Permission denied (126) | 0.632/0.524 | 1316 → 1310 | −3.14/−0.69 | −1.12/−0.90 | 14/30 |
| Missing cached path (127) | 0.661/0.549 | 1444 → 1440 | +2.80/+1.37 | −3.05/−2.27 | 21/30 |

The first trial's paired small-file wall times were 0.39% and 0.99% slower. In the final run the middle half of the first pair spanned −4.28% to +3.06%. Bash took 260.70 ms and dash 204.92 ms on that row. There is no clear speed change.

### Stripped size and startup on Linux

On December 29, 2026, the optimized static musl build went from 1,740,528 bytes at `3f97d34` to 1,632,144 bytes, down 108,384 bytes (6.23%). The code shrank by 72,394 bytes and read-only data by 35,968 bytes. Both builds used Blood 0.0.23, clang and lld 19.1.7, full LTO and the same CPU target.

Using `strip -o` as in `bench/run.py`, the installed Bash 5.2.37 measured 1,298,416 bytes and dash 0.5.12 measured 129,736 bytes. The new bsh is still 1.26 times the size of bash and 12.58 times the size of dash. Both installed shells link dynamically and those sizes exclude shared libraries. The historical four-shell comparison used different packages.

The linker map showed many repeated jump destinations. Requiring at least 40% density for jump tables alone saved 34,240 bytes. Sharing repeated instruction sequences as well brought the smallest trial to 1,582,032 bytes, but slowed a loop of 160 pipelines by 10.3% in 24 paired rounds. Requiring an estimated saving of at least 16 bytes per shared sequence gave up 50,112 bytes of that reduction. In those same rounds, the loop’s median wall time changed by −0.76% and CPU time by +0.21% against the original build.

The table gives median wall time in microseconds per launch on one shared core. In 24 rounds the shell order rotated and reversed. Each round averaged 15 launches per shell, or three for the loop. The last columns give the median change within each pair of bsh builds. Positive means slower.

| Command with `-c` | Old bsh | New bsh | bash | dash | Wall change | CPU change |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `:` | 445 | 443 | 1,328 | 784 | −1.48% | −2.15% |
| `/bin/true` | 1,057 | 1,062 | 1,891 | 1,447 | −0.18% | 0.00% |
| `echo ok >&8` | 504 | 483 | 1,363 | 817 | −5.92% | −6.10% |
| `true \| (echo ok >&8)` | 828 | 816 | 2,342 | 1,402 | −3.03% | −3.05% |
| Final subshell writing to a closed pipe | 1,361 | 1,339 | 3,296 | — | −0.51% | −0.57% |
| Loop of 160 pipelines | 3,922 | 4,191 | 150,476 | — | +2.95% | +4.51% |

The file cases include `exec 8>received`. The arithmetic loop ran `printf "ok\n" | (read line; echo "$line" >&8)`. For the closed pipe, the script ran `exec 8> >(:)`, waited for the reader, set `-eE -o pipefail` and ran `true | (echo data >&8; echo bad >published)`. Dash lacks those loop and process substitution forms. The other shells returned 141 and left `published` absent for the closed pipe. Tracing showed only the expected program for `/bin/true` and no external program for the redirected builtin.

For both startup commands, the middle half of the paired wall time changes spanned zero. The loop was noisier, with a middle half from +0.38% to +16.53% in the final run. Its slowdown did not appear consistently across the two runs of the same binary.

Across ten separate launches reading `VmHWM` from `/proc/$$/status`, median peak resident memory fell from 1,416 to 1,278 KiB for `:`, from 1,484 to 1,348 KiB for the redirected builtin and from 1,616 to 1,544 KiB for the pipeline writing to a file.

### Rechecking the loop of 160 pipelines

The slowdown above reproduced on December 29. Both independent builds of `f638c87` were byte-identical. Compared with `3f97d34`, each took longer in 52 of 72 wall time pairs and 53 of 72 CPU time pairs. The median changes were +2.97%/+2.85% and +2.74%/+2.85% (wall/CPU). Even the two identical builds varied from −2.93% to +4.23% in the middle half of their wall time pairs.

Hardware counters were unavailable. In a separate 80,000-iteration run, 14 of 719 user-time samples landed in shared instruction sequences at `f638c87`. No single sequence had more than two samples. Pipeline dispatch, saving and restoring shell state, allocation and input handling all showed up. This does not isolate the cost of instruction sharing.

The first trial saved two `PIPESTATUS` entries inline and reused consumed input buffer space when draining a pipe. It was still 0.80%/0.89% slower than `3f97d34` and its gain over `f638c87` was within duplicate-build variation. The stripped size was 1,631,952 bytes. The final trial kept buffer reuse, dropped the status change and recorded the type of stdin when the shell successfully installed the final stage’s pipe. The first read still peeks at the real pipe.

In the final loop trial, median paired wall/CPU time fell 3.45%/3.55% against `3f97d34` and 4.26%/4.87% against `f638c87`. Both measures improved in all four blocks. Across 96 pairs its wall time fell in 72 against `3f97d34`, 75 against `f638c87` and 81 against the duplicate. Against `f638c87`, the middle half of paired changes was −7.75% to −1.03% for wall time and −7.89% to −1.45% for CPU. An untimed system call trace counted 2,264 calls instead of 2,584. Each iteration saved one `fcntl` and one `fstat`. Both versions made 160 `tee`, 320 `read` and 320 `write` calls, with no fork or external program.

The table gives median paired percentage changes (wall/CPU). Positive means slower. A is `3f97d34`, B is `f638c87`, C is its duplicate and D is the trial in that row. The short run rotated all shells with three launches each. Later runs cycled through every ordering of bsh builds in each block, alternating Bash first and last. They averaged 15 bsh launches per loop sample for the long run and allocation trial, 30 for the final trial, and one Bash launch. Controls used 15 launches each in 16 initial and 32 trial rounds. All runs used one shared core at low priority and excluded warmups. CPU includes child user and system time from `wait4`.

| Loop block or control | B vs A | C vs A | C vs B | D vs A | D vs B | D vs C |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Short 1 | +1.79/+2.12 | +1.83/+1.84 | −0.76/−0.94 | — | — | — |
| Short 2 | +0.41/−0.54 | −2.02/−1.33 | +2.04/+0.02 | — | — | — |
| Short 3 | +3.31/+4.58 | +2.68/+1.39 | −0.61/+0.19 | — | — | — |
| Short 4 | +1.53/+0.90 | +1.03/+2.33 | +2.86/+1.89 | — | — | — |
| Short, all 48 | +1.53/+2.01 | +1.54/+1.41 | +0.48/+0.06 | — | — | — |
| Long 1 | +3.80/+3.97 | +4.83/+5.07 | +1.83/+1.75 | — | — | — |
| Long 2 | +1.18/+1.18 | +0.51/+0.49 | −0.56/−0.60 | — | — | — |
| Long 3 | +0.39/+0.13 | +2.76/+2.83 | +0.49/+0.44 | — | — | — |
| Long 4 | +4.27/+3.85 | +2.20/+2.77 | −2.13/−2.27 | — | — | — |
| Long, all 72 | +2.97/+2.85 | +2.74/+2.85 | −0.06/−0.12 | — | — | — |
| Allocation trial 1 | +0.27/+0.38 | +0.06/−0.38 | −1.28/−1.24 | +0.78/+0.85 | +0.34/+0.55 | +0.87/+1.19 |
| Allocation trial 2 | +2.91/+3.08 | +5.12/+5.26 | −0.23/+0.04 | +2.40/+2.54 | −0.17/−0.59 | −2.29/−2.37 |
| Allocation trial 3 | −0.78/−0.33 | +1.99/+2.17 | +1.47/+1.36 | −0.45/−0.30 | +0.42/+0.25 | −1.57/−1.59 |
| Allocation trial 4 | +2.25/+1.79 | +0.76/+0.65 | −1.32/−1.60 | −0.06/−0.07 | −1.33/−1.61 | −1.49/−1.23 |
| Allocation trial, all 96 | +1.20/+1.43 | +0.95/+0.95 | −0.33/−0.59 | +0.80/+0.89 | −0.20/−0.59 | −0.95/−0.92 |
| Pipe input 1 | +1.41/+1.09 | +3.21/+2.89 | −0.37/−0.44 | −3.11/−3.32 | −4.90/−5.16 | −5.52/−5.80 |
| Pipe input 2 | −0.31/−0.15 | +2.33/+2.40 | +2.04/+2.10 | −2.57/−2.32 | −2.55/−2.99 | −4.31/−4.81 |
| Pipe input 3 | +0.88/+1.46 | −0.45/+0.33 | +0.04/+0.43 | −4.39/−4.24 | −5.65/−6.00 | −4.78/−5.17 |
| Pipe input 4 | +2.68/+2.17 | +0.90/+1.25 | +1.01/+1.01 | −4.27/−4.37 | −5.83/−6.30 | −5.48/−5.86 |
| Pipe input, all 96 | +1.19/+1.11 | +1.64/+1.69 | +1.30/+1.29 | −3.45/−3.55 | −4.26/−4.87 | −5.03/−5.31 |
| Initial `:` | −3.43/−5.80 | −2.22/−3.02 | +0.74/+1.28 | — | — | — |
| Initial `/bin/true` | −5.40/−5.02 | −3.41/−2.69 | +0.30/−0.25 | — | — | — |
| Initial redirect | −9.64/−9.36 | −8.23/−8.83 | +0.38/+0.42 | — | — | — |
| Initial one pipeline | −2.66/−2.19 | −2.18/−0.74 | +1.15/+1.58 | — | — | — |
| Initial closed pipe | −0.69/−1.75 | +3.53/+2.30 | +3.02/+2.54 | — | — | — |
| Allocation `:` | −3.09/−4.80 | −3.53/−5.21 | −1.15/−1.06 | −4.78/−4.96 | −1.62/−1.12 | −1.02/−0.57 |
| Allocation `/bin/true` | −1.76/−1.66 | +0.67/−1.12 | +0.12/+0.37 | −1.37/−0.85 | −1.43/−0.67 | −1.36/−0.66 |
| Allocation redirect | −3.43/−4.09 | −5.43/−6.25 | −1.62/−1.91 | −4.37/−5.40 | −1.07/−1.46 | +0.85/+1.31 |
| Allocation one pipeline | −1.47/−1.27 | −0.89/−1.09 | +0.06/−0.03 | −0.20/−1.18 | +0.80/+0.38 | +0.84/−0.12 |
| Allocation closed pipe | +0.74/−0.34 | +0.39/−0.08 | +0.48/+0.38 | −0.68/−0.82 | +0.20/+0.47 | −1.28/−0.44 |
| Final `:` | −4.44/−4.59 | −4.69/−4.81 | −0.80/−0.68 | −3.75/−3.86 | −0.54/−0.75 | +0.02/−0.61 |
| Final `/bin/true` | −1.34/−1.80 | −2.19/−2.28 | +0.90/+0.52 | −2.05/−2.58 | +0.07/+0.83 | −0.44/−0.32 |
| Final redirect | −5.21/−5.93 | −5.14/−6.26 | +0.70/+0.67 | −3.98/−3.86 | +2.10/+2.68 | +1.37/+1.90 |
| Final one pipeline | −2.36/−2.34 | −0.05/−0.54 | +2.42/+1.70 | −0.08/−1.54 | +2.12/+1.52 | −0.30/+0.76 |
| Final closed pipe | +1.64/+0.99 | +0.26/−0.01 | −1.07/−0.25 | +0.75/+0.08 | +0.04/+0.36 | +0.12/+0.28 |

Median wall/CPU microseconds per launch in the final run follow. Paired changes above use individual rounds, so they can differ from ratios of these medians.

| Command | A | B | C | Final | Bash |
| --- | ---: | ---: | ---: | ---: | ---: |
| Loop | 4,033/3,798 | 4,056/3,833 | 4,095/3,870 | 3,872/3,654 | 147,722/142,396 |
| `:` | 465/368 | 450/353 | 446/353 | 444/350 | 1,392/1,252 |
| `/bin/true` | 1,118/979 | 1,062/930 | 1,070/934 | 1,065/936 | 2,000/1,834 |
| redirect | 539/438 | 509/410 | 512/411 | 520/424 | 1,466/1,319 |
| one pipeline | 839/719 | 833/718 | 857/738 | 843/724 | 2,436/2,248 |
| closed pipe | 1,357/1,212 | 1,352/1,210 | 1,362/1,218 | 1,367/1,218 | 3,369/3,131 |

The final stripped binary is 1,631,248 bytes, down 896 from B and 109,280 from A. The table gives median peak resident memory in KiB from eight separate launches per command and shell, reading `VmHWM` as above.

| Command | A | B | C | Final | Bash |
| --- | ---: | ---: | ---: | ---: | ---: |
| Loop | 1,620 | 1,484 | 1,484 | 1,476 | 3,216 |
| `:` | 1,416 | 1,280 | 1,280 | 1,276 | 3,198 |
| Redirect | 1,484 | 1,346 | 1,348 | 1,408 | 3,150 |
| One pipeline | 1,616 | 1,544 | 1,544 | 1,540 | 3,184 |

The standalone redirect cost 62 KiB more than B and measured 2.10% slower on wall time. One pipeline measured 2.12% slower than B and 0.30% faster than C. The middle half of every final control’s wall and CPU changes against B spanned zero. These results support a gain for the repeated loop only.

Each timed launch checked exit status, empty output and diagnostics, the exact output file where expected and absence of `published`. The closed pipe still returned 141. Separate traces checked SIGPIPE and native execution with a shell lookup guard. All 218 focused differential cases, 77 with `tee`, `memfd_create` and `pidfd_open` unavailable, and 96 comparisons of traps, depth, `lastpipe`, `pipefail`, error handling and file effects matched Bash 5.2.37.

### Standalone redirection and startup memory

On December 29, 2026, `exec 8>received; echo ok >&8` reproduced the memory increase above. The timing loss was less consistent. Two byte-identical builds of `0013909` measured −0.04%/+0.03% and +1.93%/+1.84% against `f638c87` (paired wall/CPU). Both used 1,244 KiB at exit versus 1,184 KiB for `f638c87`. The shell reading its own peak also showed a 60 KiB increase.

The descriptor operations were the same. The shell opened the file, duplicated its descriptor onto 8, closed the original, checked 8 and wrote three bytes. The linker map and disassembly showed that the no-program path through `exec` ended in the same 64 KiB region as its entry at `f638c87`, but crossed into the next region at `0013909`. The latter had 16 additional resident pages there and one fewer elsewhere. These boundaries depend on the build and kernel.

Moving `exec` next to the file-opening code recovered 64 KiB at exit but added 64 KiB to `:` and 66 KiB to the loop. A separate argument check in builtin dispatch recovered the memory without that shift but added 64 bytes to the binary. The final version reuses the existing decision to keep redirections for `exec` or `exec --` without a program. Once redirection and assignment succeed there is no option or program left to process. The stripped build is 1,631,184 bytes, down 64 from `0013909`, 960 from `f638c87` and 109,344 from `3f97d34`.

The final redirect used 16 fewer resident executable pages and averaged about one fewer minor fault per launch. Both median times improved in all four blocks against `0013909`, by 1.26% wall and 1.51% CPU overall. The middle half of the pairs spanned −3.77% to +2.25% and −3.67% to +1.71% respectively. The memory saving is clearer than the timing gain. The 160-pipeline loop stayed within 0.12% of `0013909` on both measures and retained its gain over `f638c87`. One pipeline and the `exec --` redirect took 0.81% and 1.36% more wall time than `0013909`, with lower CPU time. Every control’s middle half crossed zero against that revision.

Median peak resident memory in KiB over 12 launches, measured from `VmHWM` both by the shell as above and separately at a traced exit without the extra shell code. The single pipeline and Bash loop have only the in-shell measurement.

| Command and measurement | `3f97d34` | `f638c87` | `0013909` | Final | Bash 5.2.37 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Redirect at exit | 1,448 | 1,184 | 1,244 | 1,178 | 3,174 |
| Redirect in shell | 1,484 | 1,348 | 1,408 | 1,344 | 3,210 |
| `:` at exit | 1,060 | 924 | 856 | 854 | 3,170 |
| `:` in shell | 1,412 | 1,280 | 1,276 | 1,276 | 3,210 |
| One pipeline in shell | 1,616 | 1,542 | 1,540 | 1,540 | 3,198 |
| 160 pipelines at exit | 1,588 | 1,388 | 1,384 | 1,384 | — |
| 160 pipelines in shell | 1,620 | 1,480 | 1,480 | 1,480 | 3,218 |

Median wall/CPU microseconds per launch in the final run, using the commands from the size comparison above. The extra redirect control inserts `--` after `exec`.

| Command | `3f97d34` | `f638c87` | `0013909` | Final | Bash 5.2.37 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Redirect | 532/428 | 502/401 | 509/406 | 507/403 | 1,368/1,232 |
| `:` | 461/364 | 442/347 | 436/340 | 434/335 | 1,368/1,231 |
| `/bin/true` | 1,062/936 | 1,057/922 | 1,056/919 | 1,049/917 | 1,924/1,756 |
| One pipeline | 857/732 | 824/707 | 845/727 | 816/698 | 2,375/2,193 |
| Closed pipe | 1,399/1,243 | 1,381/1,224 | 1,360/1,215 | 1,362/1,216 | 3,330/3,095 |
| 160 pipelines | 4,117/3,882 | 4,149/3,934 | 3,910/3,694 | 3,879/3,676 | 153,594/146,883 |
| `exec /bin/true` | 1,077/940 | 1,084/953 | 1,055/919 | 1,070/932 | 1,996/1,817 |
| `exec --` redirect | 538/432 | 510/405 | 515/412 | 509/404 | 1,429/1,282 |

<details>
<summary>Paired results for all redirect blocks and controls</summary>

Each run used four blocks on one low-priority core. Each block tried all 24 orders of four bsh binaries for the redirect, with Bash alternating first and last. Each round averaged 50 launches per shell. Controls used six rounds per block, covering all orders over the run, with 20 launches per shell except one for the Bash loop. Warmups and tracing were separate. Every launch checked status, output, diagnostics, the expected file bytes and the absence of `published`.

Cells give median percentage changes within pairs (wall/CPU). Positive means slower. A is `3f97d34`, B is `f638c87`, C is `0013909` and D is the indicated comparison build. Duplicate independently rebuilt C. Layout moved `exec` in the link order. Dispatch checked the argument count in the builtin dispatcher. Reuse is the final version. Numbered blocks are for the standalone redirect. Other rows give all rounds of the named command.

| Run and command | C vs B | D vs B | D vs C | D vs A |
| --- | ---: | ---: | ---: | ---: |
| Duplicate Block 1 | −0.28/−0.31 | +1.52/+2.33 | −0.17/+0.95 | −3.48/−4.34 |
| Duplicate Block 2 | −0.65/−1.19 | +1.74/+1.62 | +0.54/+0.79 | −4.02/−4.78 |
| Duplicate Block 3 | +0.32/+0.49 | +0.73/+1.23 | +0.11/+0.86 | −5.11/−6.01 |
| Duplicate Block 4 | +2.59/+1.71 | +2.31/+2.75 | +0.39/+0.03 | −3.20/−4.33 |
| Duplicate Redirect | −0.04/+0.03 | +1.93/+1.84 | +0.11/+0.37 | −4.02/−4.60 |
| Duplicate `:` | −0.99/−0.83 | −0.23/−1.72 | −0.20/+0.32 | −6.26/−6.04 |
| Duplicate `/bin/true` | −2.35/−1.54 | −0.64/−1.31 | +0.21/+0.53 | −2.11/−1.94 |
| Duplicate One pipeline | −0.08/−0.53 | −1.25/−0.30 | −0.37/−0.61 | −1.32/−2.47 |
| Duplicate Closed pipe | +0.66/+0.03 | −0.64/−0.89 | −0.68/−0.09 | −1.26/−1.07 |
| Duplicate 160 pipelines | −5.92/−6.05 | −5.01/−5.16 | +0.25/−0.22 | −2.09/−2.60 |
| Layout Block 1 | +0.89/+0.66 | +1.80/+1.73 | −0.21/−0.45 | −2.57/−3.56 |
| Layout Block 2 | +0.85/+1.05 | +0.04/+0.62 | −0.96/−1.01 | −5.48/−6.59 |
| Layout Block 3 | +1.91/+1.83 | −0.57/+0.34 | −1.72/−2.06 | −6.00/−7.51 |
| Layout Block 4 | −1.77/−0.35 | +1.36/+0.93 | +1.22/+0.57 | −3.62/−4.42 |
| Layout Redirect | +0.76/+0.66 | +0.90/+0.84 | −0.39/−0.40 | −5.04/−5.67 |
| Layout `:` | −0.63/−1.70 | −0.22/−0.08 | +2.65/+2.30 | −2.48/−2.73 |
| Layout `/bin/true` | +0.35/+0.24 | +0.24/+0.22 | −0.49/−0.43 | −0.51/−0.86 |
| Layout One pipeline | −0.68/−0.73 | +1.03/+1.01 | +2.86/+3.07 | +1.47/+0.72 |
| Layout Closed pipe | −1.60/−1.66 | −0.02/−0.66 | −0.11/+0.58 | −2.24/−1.29 |
| Layout 160 pipelines | −4.17/−4.55 | −5.47/−5.66 | −0.44/−0.68 | −4.64/−4.47 |
| Dispatch Block 1 | +2.75/+3.17 | +0.26/+1.16 | −1.65/−1.78 | −5.20/−5.96 |
| Dispatch Block 2 | +0.74/+1.30 | −0.89/−0.16 | −1.96/−1.93 | −5.65/−6.13 |
| Dispatch Block 3 | −0.65/+0.67 | −0.24/−0.63 | −0.83/−1.29 | −5.90/−6.36 |
| Dispatch Block 4 | +0.36/+0.05 | −1.19/−0.70 | −1.40/−1.22 | −4.84/−5.07 |
| Dispatch Redirect | +0.70/+1.36 | −0.01/−0.14 | −1.38/−1.55 | −5.41/−5.89 |
| Dispatch `:` | −0.57/−1.31 | −0.47/−1.02 | +0.50/+0.66 | −5.32/−5.87 |
| Dispatch `/bin/true` | −0.43/−0.68 | +3.02/+2.77 | +2.30/+1.91 | +0.97/+0.49 |
| Dispatch One pipeline | +0.15/−0.26 | +2.12/+2.13 | +2.84/+2.72 | +0.85/−0.43 |
| Dispatch Closed pipe | +1.15/+0.79 | −1.58/−1.40 | −2.47/−2.26 | −0.24/−0.02 |
| Dispatch 160 pipelines | −6.01/−5.78 | −4.29/−4.72 | +0.86/+0.74 | −3.89/−4.23 |
| Dispatch `exec /bin/true` | +0.67/+0.71 | +1.78/+0.90 | +0.12/−0.48 | +0.67/−0.02 |
| Dispatch `exec --` redirect | −0.31/−0.51 | +0.05/+0.63 | −0.04/−0.34 | −2.51/−3.29 |
| Reuse Block 1 | +1.34/+1.07 | +0.20/+1.09 | −1.26/−1.51 | −4.76/−6.02 |
| Reuse Block 2 | +1.18/+1.14 | −0.91/−0.36 | −1.05/−1.92 | −5.20/−6.11 |
| Reuse Block 3 | +2.05/+2.14 | −0.14/+0.21 | −2.22/−1.88 | −4.72/−6.41 |
| Reuse Block 4 | +0.02/−0.23 | −1.02/−1.09 | −0.10/−0.25 | −4.67/−5.89 |
| Reuse Redirect | +1.21/+1.30 | −0.32/−0.13 | −1.26/−1.51 | −4.90/−6.12 |
| Reuse `:` | −0.10/−0.81 | −0.03/−3.15 | −0.51/+0.15 | −6.24/−7.03 |
| Reuse `/bin/true` | +0.73/−0.23 | −0.17/−0.19 | −0.26/−0.14 | −1.64/−2.26 |
| Reuse One pipeline | +0.32/+0.25 | −0.90/−1.49 | +0.81/−1.00 | −3.17/−3.60 |
| Reuse Closed pipe | −1.91/−1.45 | −1.43/−0.68 | −0.63/+0.03 | −3.42/−2.18 |
| Reuse 160 pipelines | −5.66/−5.66 | −7.04/−6.83 | −0.05/−0.12 | −4.12/−4.12 |
| Reuse `exec /bin/true` | −1.61/−0.91 | −2.04/−1.87 | +0.29/+0.03 | −2.63/−1.84 |
| Reuse `exec --` redirect | +0.75/+1.62 | +0.52/+0.49 | +1.36/−1.36 | −4.86/−6.43 |

</details>

All 183 focused differential cases and 128 combinations of pipe state, traps, subshell depth, shell options and file effects matched Bash. Separate traces with a shell lookup guard confirmed that the standalone redirect and loop ran without forks or external programs. The redirected builtin writing to a closed pipe still received SIGPIPE, returned 141 to the parent and left `published` absent.

### A builtin writing to a closed pipe

On `8c0096e`, `true | (echo data >&8; echo bad >published)` killed the shell when the reader on descriptor 8 had already exited. Tracing process creation and exit on Linux showed the corrected shell forked once more for that write. The child died from SIGPIPE and the shell returned 141. An open pipe, ignored SIGPIPE and a builtin that wrote nothing kept their previous fork counts. The shell ran the test without executing another program.

Four of seven new cases differed on `8c0096e`. All 178 focused comparisons and a separate 748-case check of files, diagnostics, output and exit status matched Bash 5.2.37 after the change. Run the pipeline cases with `uv run --no-project test/compare.py ./bsh test/found.sh --jobs 1 -k 'pipeline traps'`.

For two optimized musl builds on one shared core, the executable grew by 576 bytes to 1,740,528 bytes. The table gives median paired changes over 16 pairs with alternating order. Positive numbers mean more time. The middle half of the pairs spanned zero in every row, so the measurements don't establish a speed change.

| Work per shell | Wall time | CPU time |
| --- | ---: | ---: |
| 600 pipelines from `printf` to `read` | −0.11% | −0.54% |
| 450 pipelines reading a line and appending it to a file | +1.71% | +2.06% |
| 500 writing the line to an open file on descriptor 8 | +2.41% | +2.09% |
| 400 writing the line to a draining pipe on descriptor 8 | −1.67% | −1.79% |
| 400 redirecting the whole subshell to the draining pipe | +0.54% | +0.75% |
| 60 pipelines from `true` to a subshell writing to the draining pipe and a file | +0.41% | −0.96% |
| 6,000 iterations of `:` without a pipeline | −1.51% | +6.23% |

In six more pairs, the shell read its own peak resident size from `VmHWM` in `/proc/self/status`. Across the pipeline workloads the medians changed by −4 to +4 KiB. The plain loop rose from 1,408 to 1,414 KiB. The launcher's peak masked these differences in `wait4`.

### Waiting for background workers

On `abac283`, a script started a worker pipeline and a logger, terminated the worker, then ran `wait -p finished %-` under `set -e`. bsh waited for the logger, returned 0 and wrote a success file. Bash 5.2.37 and the corrected bsh selected the worker, exited 143 and left the same cleanup files. The worker was still running when the logger started.

All 52 focused script comparisons matched Bash 5.2.37, including seven new cases. Six of those seven differed on `abac283`. Five selected terminal checks also matched. Of 68 checks with shell fallback blocked, 66 matched. Both differences involved the single-job case above.

The follow-up on `6e2d8f8` held the worker on a pipe until the shell recorded its PID. A Linux pidfd confirmed the worker had exited before the shell ran `wait`. Bash 5.2.37 and bsh agreed in all 28 controlled comparisons, including completion before, during and after a foreground command. In separate launches without that synchronization, Bash returned 127 for `%+` and 4 for `%-` and the saved PID. bsh returned 4 for all three. These observations do not establish a consistent difference between the two job selectors.

Run `uv run --no-project test/lone_job.py ./bsh` on Linux with `pidfd_open` for the 12 combinations of those three completion orders and `%-`, `%+`, the saved PID and `wait -n`. Each check compares the exit status, the PID assigned by `wait -p` and stderr.

Run the job selection regressions with `uv run --no-project test/compare.py ./bsh test/control.sh --jobs 1 -k 'previous job|current job|%- after'`.

### Changing pipefail in a pipeline

With `shopt -s lastpipe` and job control off, the final function can change shell options. A pipeline uses the `pipefail` setting from its start. A change in the final function applies to subsequent pipelines.

In a disposable directory, a function piped `git diff --no-index --name-only --exit-code -- left right` into a collector that ran `set +o pipefail`. The script captured the function's output under `set -eo pipefail`. With different files, `9b3e529` returned 0 and replaced the previous report. Bash 5.2.37 and the corrected bsh returned 1 and preserved the report. All three returned 0 with identical inputs.

Three of four new cases differed on `9b3e529`. All four passed in the corrected build, along with 18 related script cases. Run the four with `uv run --no-project test/compare.py ./bsh test/control.sh --jobs 1 -k lastpipe`.

### Pipeline results in agent commands

In a disposable Git repository with a tracked edit, this command returned 0 with `e713944`. Bash 5.2.37 and the corrected bsh returned 1. All three wrote identical patch and revision files, printed nothing and returned 0 on a clean tree.

```sh
git diff --exit-code | cat >patch
rev=$(git rev-parse HEAD) rc=${PIPESTATUS[0]}
printf '%s\n' "$rev" >revision
exit "$rc"
```

The revision lookup used to replace the previous pipeline's statuses while the shell expanded the assignments. Four cases in `test/control.sh` cover this, nested substitutions, later pipeline stages and diagnostics. Run them with `uv run --no-project test/compare.py ./bsh test/control.sh --jobs 1 -k 'PIPESTATUS|revision lookup'`.

Of 823 selected differential cases, 817 matched Bash 5.2.37. Five job-control differences and the reported Bash version also differed on `e713944`, with the same output and diagnostics. Both builds matched all 189 `test/danger.py` cases selected by `pipe status`. The seven [bos agent commands](https://github.com/maria-rcks/bos/blob/6dc8321258c0cd2121eab31092c28ee6dd336e18/blood/shells/inside.sh) also matched when run separately with the supplied bashrc, including the missing `nvm` and `type gs` diagnostics on this host.

Median milliseconds on one shared AMD EPYC 7B13 core, Linux, Blood 0.0.23, musl, Git 2.47.3. Each sample started a shell with `-c`. After one warmup per shell, all six orders ran twice. Each run checked output, diagnostics, status and file contents against Bash.

| Work | Bash 5.2.37 | bsh e713944 | bsh corrected |
|---|---:|---:|---:|
| 1,000 `$(echo …)` substitutions | 598.41 | 3.03 | 3.10 |
| 500 pipes from echo to read | 530.70 | 12.25 | 11.84 |
| for over 30,000 words | 38.94 | 6.45 | 5.43 |
| 100 trips into a subdirectory and back | 9.79 | 3.64 | 3.59 |
| 100 printf redirections to one file, then cat | 25.81 | 23.89 | 23.31 |
| Git status, diff --stat and log piped to head | 14.83 | 10.67 | 11.15 |
| `rev=$(git rev-parse --short HEAD)` and print | 6.79 | 5.37 | 5.12 |
| bos Codex fixed control, 40 loops | 524.47 | 432.03 | 432.66 |

The first three rows use [bench/rows.txt](bench/rows.txt). The [bos control](https://github.com/maria-rcks/bos/blob/6dc8321258c0cd2121eab31092c28ee6dd336e18/blood/codex/bench.py) ran as `sh` on the host with its nine files and a private `tmp/` in place of `/tmp/`. It counted nine files, one match and 2,522 bytes with checksum 3149256062. The two bsh ranges overlapped at 360–511 ms before and 375–516 ms after. These measurements show no clear speed change. They exclude guest boot and live model calls.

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
BOOKS=1 ./build.sh bsh.books   # a shell that writes down its whole state before each subshell and stops if it is another one afterwards: any of these tests with it
python3 test/prompt.py ./bsh
python3 bench/setup.py DIR && python3 bench/run.py DIR --bsh ./bsh --shells dash --rounds 1 --rows 'real scripts'   # configure, git's tests, testssl.sh: bsh gets no time where it doesn't answer like bash
python3 test/jobs.py ./bsh
python3 test/edit.py ./bsh
python3 test/tab.py ./bsh
cc -o without test/without.c && BSH=./bsh python3 test/compare.py ./without test/*.sh   # without the three calls
```
