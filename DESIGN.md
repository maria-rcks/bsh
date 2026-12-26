# Design

bsh runs bash scripts with bash's output, faster than any other shell. This page says how, and where it stops.

## From text to answers

**Parser** (`src/parse.blood`). Recursive descent, one pass, one line of the script at a time, because a mistake in line 90 must not keep lines 1 to 89 from running. When the text ends inside a command, the parser asks for more and starts that command again. An alias goes into the text and the command is read again too.

**Compact form** (`src/code.blood`). Every command, word and expression becomes a run of `u32` in one list. Literal text lies in one buffer, names are numbers. A loop or function runs from there and is never parsed again. The code of a line is dropped after it ran, unless it defined a function. In a large script even that is dropped: the function's syntax has been checked, and its first call reads it again. Arithmetic is parsed with the script; only an expression whose `$x` turns out not to be a number is read again as text, as bash would.

**Names.** A variable, function, builtin and program of the same name share one number, so finding any of them is one step.

**Values** (`src/state.blood`). 16 bytes: a number, or text in blocks of 16, 32, 64 .. bytes that are used again. `i=$((i+1))` never makes text. `s+=x` and `s="$s.."` grow in place.

**Words** (`src/expand.blood`). Words are built at the end of one buffer that is cut back after each command. Plain words, `"$x"` and `$x` without special characters take short paths. Everything else keeps one mark per byte that says whether it was quoted, and is split and matched afterwards.

## No process where none is needed

`$( )`, `( )`, the last stage of a pipeline and stages that only print run inside the shell. Whatever they change is put aside first and put back at the end: variables, options, parameters, the folder, redirections. When such a subshell reaches something that can't be put back (`exec`, a trap, `&`, `umask`, reading `$BASHPID`), it forks right there: the new process goes on with the work, and the shell returns to where the subshell began. So the decision is made as late as possible and never has to be guessed. What was put aside stays with the shell; the new process forgets it, or a function that is still running there would undo its own work when it returns.

A subshell without a process has no life of its own, and a script can tell when a signal comes. So as soon as a signal has a trap, everything that takes time gets a process: the subshell first, and then a program's redirections if there is a `$( )` or a named pipe in them. Without a trap a signal ends the subshell and the shell together, which looks the same from outside.

**The shell's own descriptors** (`src/own.blood`). Saved ones, pipes and the way back to a folder need numbers, and a script may want any number for itself. Whoever holds one keeps a ticket, and only a table knows the number. When the script takes that number, the shell's descriptor moves away. The way back from a changed folder is such a descriptor; if it is lost all the same, the script ends there and doesn't go on in the wrong folder.

Programs start with `vfork`, and all their redirections are opened beforehand, so a failure is reported like bash does. `bash -c` with a program at the end becomes that program, as in bash.

## Job control

At a prompt, and after `set -m` in a script (`src/control.blood`), every pipeline is a process group of its own and the one in front owns the terminal, so Ctrl+C and Ctrl+Z reach it and not the shell. A process group can only stop as a whole when all of it is processes. So the shortcuts above end here: `( )` and the last stage of a pipeline are forked. Functions, loops and groups still run in the shell, as in bash: when a program in a loop is stopped, the loop ends and the line goes on.

## What a script could notice

- **Output waits a little.** Builtins that print share one buffer. It is written out before anything that takes time, starts a program, opens a file, writes to another descriptor or reads, and after 200 commands at the latest. It never waits when a failure could be noticed: `$?`, `&&`, `if`, `set -e`, a full disk, a closed pipe while SIGPIPE is ignored.
- **Input is read ahead** only where it can be given back. In a file the position is set back before anybody else reads. Of a pipe the shell looks at a copy (`tee(2)`) and takes only what it used.

- **Signals** are only counted when they come. The shell looks between commands and wherever it waits, runs the trap there, and ends what the signal ends: a list, a loop, a subshell, the script.
- **Memory of its own.** The code of functions, traps and aliases that are defined again is dropped from time to time; functions that are still called are read again from their text. The shell runs on a stack of 1 GB of which only the used part takes memory, so deep nesting ends like in bash, late.

## What it can't do, it refuses

A few things are known but missing: `bsh can't do this yet: ..`, exit code 125, before that command has done anything. [STATUS.md](STATUS.md) lists them. Doing something else than bash without saying so is a bug.

## Checking

The measure is the bash that is installed. `test/compare.py` runs cases in both and compares output, errors, exit code and the files left behind; it reads Oils' spec files too. `test/fuzz.py` writes random scripts, or mangles real ones for the parser. Both run on a machine that may break.

## What Blood can't say

`src/glue.c`, 525 lines: system calls that answer `-errno`, `vfork` and `clone`, signal handlers that only count, the stack, and libc's regular expressions, floating-point formatting, time zones and user names. The rest is Blood.
