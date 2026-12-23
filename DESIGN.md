# Design

bsh runs bash scripts with bash's output, faster than any other shell. This page says how, and where it stops.

## From text to answers

**Parser** (`src/parse.blood`). Recursive descent, one pass, one line of the script at a time, because a mistake in line 90 must not keep lines 1 to 89 from running. When the text ends inside a command, the parser asks for more and starts that command again. An alias goes into the text and the command is read again too.

**Compact form** (`src/code.blood`). Every command, word and expression becomes a run of `u32` in one list. Literal text lies in one buffer, names are numbers. A loop or function runs from there and is never parsed again. The code of a line is dropped after it ran, unless it defined a function. In a large script even that is dropped: the function's syntax has been checked, and its first call reads it again. Arithmetic is parsed with the script; only an expression whose `$x` turns out not to be a number is read again as text, as bash would.

**Names.** A variable, function, builtin and program of the same name share one number, so finding any of them is one step.

**Values** (`src/state.blood`). 16 bytes: a number, or text in blocks of 16, 32, 64 .. bytes that are used again. `i=$((i+1))` never makes text. `s+=x` and `s="$s.."` grow in place.

**Words** (`src/expand.blood`). Words are built at the end of one buffer that is cut back after each command. Plain words, `"$x"` and `$x` without special characters take short paths. Everything else keeps one mark per byte that says whether it was quoted, and is split and matched afterwards.

## No process where none is needed

`$( )`, `( )`, the last stage of a pipeline and stages that only print run inside the shell. Whatever they change is put aside first and put back at the end: variables, options, parameters, the folder, redirections. When such a subshell reaches something that can't be put back (`exec`, a trap, `&`, `umask`, reading `$BASHPID`), it forks right there: the new process goes on with the work, and the shell returns to where the subshell began. So the decision is made as late as possible and never has to be guessed.

Programs start with `vfork`, and all their redirections are opened beforehand, so a failure is reported like bash does. `bash -c` with a program at the end becomes that program, as in bash.

## Job control

At a prompt, and after `set -m` in a script (`src/control.blood`), every pipeline is a process group of its own and the one in front owns the terminal, so Ctrl+C and Ctrl+Z reach it and not the shell. A process group can only stop as a whole when all of it is processes. So the shortcuts above end here: `( )` and the last stage of a pipeline are forked. Functions, loops and groups still run in the shell, as in bash: when a program in a loop is stopped, the loop ends and the line goes on.

## What a script could notice

- **Output waits a little.** Builtins that print share one buffer. It is written out before anything that takes time, starts a program, opens a file, writes to another descriptor or reads, and after 200 commands at the latest. It never waits when a failure could be noticed: `$?`, `&&`, `if`, `set -e`, a full disk, a closed pipe while SIGPIPE is ignored.
- **Input is read ahead** only where it can be given back. In a file the position is set back before anybody else reads. Of a pipe the shell looks at a copy (`tee(2)`) and takes only what it used.

## What it can't do, it refuses

A few things are known but missing: `bsh can't do this yet: ..`, exit code 125, before that command has done anything. [STATUS.md](STATUS.md) lists them. Doing something else than bash without saying so is a bug.

## Checking

The measure is the bash that is installed. `test/compare.py` runs cases in both and compares output, errors, exit code and the files left behind; it reads Oils' spec files too. `test/fuzz.py` writes random scripts, or mangles real ones for the parser. Both run on a machine that may break.

## What Blood can't say

`src/glue.c`, 290 lines: system calls that answer `-errno`, `vfork` and `clone`, signal handlers that only count, and libc's regular expressions, floating-point formatting, time zones and user names. The rest is Blood.
