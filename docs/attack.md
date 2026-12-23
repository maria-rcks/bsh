# Where to attack bsh

For somebody who checks bsh without having written it. The aim is one sentence: a script never does anything that bash 5.2 wouldn't, above all with files. A wrong file, a line that runs though bash refuses it, or a loop that goes on under `set -e` counts more than any wrong text of an error.

Run everything where a shell with a mistake can do no harm, and as an ordinary user.

## What to compare with

bash 5.2.21, with the same script as a file, with `-c`, from standard input, sourced and by `eval`: the five read their text in different ways, and mistakes often show in one of them only. Compare output, exit code and the whole folder afterwards. `test/danger.py`, `test/broken.py` and `test/leaving.py` have the machinery; a new list in one of them is a quick start. They share my blind spots, though, so scripts that I haven't thought of are worth more than another seed.

## Where I would look first

**Subshells without a process.** `( )`, `$( )` and the last stage of a pipeline run inside the shell itself, and what they change is put back afterwards: variables, options, folder, traps, functions, descriptors, positional parameters. Everything that isn't on that list leaks. Ideas: `umask`, `ulimit`, `exec 3>f`, `set --`, `shopt`, `hash`, `getopts` in the middle of its options, `cd` into a folder that is then removed, `$RANDOM` with a seed, a subshell that ends by an error in the middle of an expansion. When something can't be put back the subshell becomes a process in the middle of its work (`go_real`), so the same script also has to be tried with a `trap`, `exec` or `wait` halfway through.

**Descriptors.** Redirections of builtins aren't carried out but noted. Mix them: `{ echo a; cat; echo b; } <f >g`, `read` from a file that a program reads on, `exec` inside of a redirected loop, `2>&1 >f` against `>f 2>&1`, closed descriptors 0, 1 and 2 at the start, `{fd}>f`, `>&-`. Output that waits in a buffer has to come before that of a program and may never come twice after a `fork`.

**Words that run twice or not at all.** The name behind `>&` was worked out twice until lately, so `>& "$(mktemp)"` made two files. Every word with an effect in it (`$((n++))`, `$(..)`, `${x:=y}`) in every place where a word can stand should count its runs. `test/fail.py` has the places, but looks at failures only.

**Functions of large files are read, but only built when they are called first.** From 32,768 operations on. A mistake there shows late, in a function that a trap, a completion or another function calls first: a syntax error in such a function, one that replaces or removes itself, `declare -f` before the first call, a sourced file that changes while it runs.

**What a failing expansion ends.** The program, the line, the text of an `eval`, the subshell or the shell, with 1 or 127: `set -u`, `${x:?}`, `${x@Z}`, `$((1/0))`, a wrong subscript. The rules came from asking bash about some hundred combinations each, not from a principle, so the combinations I didn't ask about are guesses. Inside of functions, `case`, `for` lists, here-documents, array lists and `local` are good places.

**Signals and the way out.** The handling is new. A trap that sets a trap, `exit` in a trap in a subshell in a function, a signal while a `$( )` is read, two signals at once, `wait` and a signal, `kill` of a whole group, Ctrl+C with programs that handle it. bash has the EXIT trap run where the shell is, and which redirections still count there follows no pattern that I could see.

**Functions that are written out and read back.** Agents store the functions of a shell with `declare -f` and load them into the next one, so text that comes out wrong is a function that does something else. Here-documents, `[[ =~ ]]`, `case` in `$( )`, extended patterns, comments, functions in functions and `export -f` are the places. The test is simple: `eval "$(declare -f f)"`, and the function still has to do the same.

**A DEBUG trap as a guard.** With `shopt -s extdebug` it can forbid commands. Every way to start one has to show it to the trap first, with the right `$BASH_COMMAND`: pipelines, `&`, `$( )`, `eval`, `coproc`, `time`, `command`, `exec`.

**The allocator, `src/alloc.blood`.** Written by hand, one free list for each size. `CHECK=1 ./build.sh` makes a build that ends when a block is damaged; the tests are clean on it. Very long lines, arrays with a million elements, variables of many megabytes that grow and shrink, `ulimit -v`. Memory that has run out ends the shell with a trace, not with bash's words.

**The parser at the end of a text.** Without a newline, in the middle of a here-document, inside of `$( )`, in a backquote inside of quotes inside of `${ }`. Carriage returns, zero bytes, bytes that aren't UTF-8, a file that grows while bash reads it: bsh reads a script as a whole at the start, bash bit by bit.

**Names with bytes in them.** Blanks, newlines, stars, a dash in front, invalid UTF-8, 255 bytes long, with `nullglob`, `failglob`, `dotglob`, `extglob`, `globstar`, in folders without permission, with links that lead nowhere or in a circle.

**`sh`.** Called by that name bsh follows bash's POSIX mode. Scripts written for dash haven't been compared with dash.

## What I don't trust in my own tests

- They ran on Linux with overlay and ext4, on one kind of processor. Slow disks, full disks, NFS and other kernels haven't been tried from here; bernel has its own cases.
- Differences by timing get repeated and then set aside. One of them could be real.
- A script that bsh refuses with 125 counts as fine. The list in STATUS.md should be complete, and nothing of a refused command may have run.
- The interactive shell is only compared where a pseudo-terminal can follow it.

## Known already

STATUS.md names the differences that are known. One that isn't there is news; one that is there but can destroy something is worse than I thought, and worth saying too.
