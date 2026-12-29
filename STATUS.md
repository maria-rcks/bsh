# Status

bsh runs scripts: `bsh file`, `bsh -c text`, `bsh < file`. `bsh -i` or `bsh` at a terminal shows a prompt with job control (Ctrl+C, Ctrl+Z, `fg`, `bg`, `jobs`, `%1`), history (`$HISTFILE`, `!!` and its relatives) the usual keys of readline's emacs mode, Ctrl+R included, and completion with Tab: commands, files, variables, users, and what `complete` defines. The package bash-completion works. `~/.inputrc` and vi mode are missing. The editor needs a terminal; with `TERM=dumb` or `--noediting` lines are read as the terminal gives them. The history is written when the shell ends, also by SIGHUP; `PROMPT_COMMAND='history -a'` writes every line at once. The file only grows, `$HISTFILESIZE` is ignored. It is young: don't trust it with a machine you need.

## Known faults

The shell now stops a command list when `set -n` takes effect. A subshell restores the working directory before its caller continues, and a script that takes a descriptor the shell was using no longer takes over its output. Functions can hide a caller's read-only variable and restore shell options with `local -`.

On December 26, 2026, the previous public build (`9502ecd`) removed a file Bash kept in 28 no-execution checks. Seven of 13 additional cases left different files. The corrected build matched Bash on the files in all 41 cases, including inaccessible directories, failed assignments and a local change to `noclobber`. A separate QEMU boot with bos checked that both shell names ran the corrected code.

The checks below cover particular scripts and Bash versions. Compatibility is incomplete. See the remaining differences below before using bsh as a system shell.

## Build

```sh
./build.sh bsh
```

Needs [Blood](https://blood-lang.org), last built with 0.0.20, and on Ubuntu 24.04 `apt-get install clang lld musl-tools`. The result is one static file for x86-64-v3.

With [blibc](https://github.com/maria-rcks/blibc) in place of musl it is Blood down to the C library, all but the 526 lines of `src/glue.c` and `src/prim.ll`, LLVM IR for what the allocator needs and for copying memory. Build blibc first, then, with glibc's headers installed:

```sh
BLIBC=path/to/blibc/out/lib ./build.sh bsh
```

It runs without `tee`, `memfd_create` and `pidfd_open` too. `<( )` and `>( )` need `/dev/fd`. On a console that has no terminal calls (`TCGETS` fails), `bsh -i` echoes, corrects and reads Ctrl+C itself.

## How close to bash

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
- After an error in a stage of a pipeline that is one simple command, bash runs the EXIT trap of the script in there too, and once more at its end. bsh runs it once.
- A function that calls itself for ever inside `( )` ends the whole shell, in bash only the `( )`. `set -x` in the EXIT trap of a `( )` shows one `+` less after `eval`.
- After `declare ..` or an array in between, `x=$(IFS=; echo $*)` can be one word in one shell and several in the other.
- History expansion in a script that switches it on with `set -H -o history`: `^old^new` and `!!` are taken for commands there. When Ctrl+C ends the last stage of a pipeline and has a trap, `$?` in the trap is 130 in bsh and 0 in bash.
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

It says `bsh can't do this yet`, runs nothing of that command and exits with 125. Inside `$( )` or `( )` that ends the whole script too.

- `>& "$v"` where the value of `v` itself holds a `$`, a backquote or `<(`: bash expands it once more and even runs commands that stand in it
- `bind` at a prompt, and its lists everywhere (elsewhere it warns like bash and does nothing)
- `fc`, and `history` with options other than `-c`, `-a`, `-w` and `-r`
- `help` and `enable`
- `set -k`. The options for old versions of bash, and `cdspell` at a prompt, are accepted and change nothing
- `pushd` and `popd` with `+N`, `-N` or `-n`, `dirs +N`, `jobs -n`, `jobs -x`, `jobs -l` with a pipeline, `mapfile -C`
- a reference to a whole array (`declare -n r='a[@]'`), `${!a[@]}` with an operator, `a=([1]={x,y})`, `declare a[ 1 ]=x` with blanks in the subscript
- an alias inside a here-document, a range such as `x{Z..a}y` that runs over a backquote
- a function whose name holds an expansion, an `IFS` that isn't ASCII
- sorting names or comparing words with characters other than Latin, Greek and Cyrillic letters and common signs, in a locale with an order of its own such as `en_US.UTF-8`; `C` and `C.UTF-8` have no such limit

`sh` mode is meant to follow bash's POSIX mode, and [doesn't everywhere](#known-faults). dash's own answers haven't been compared.

## Measured

[docs/numbers.md](docs/numbers.md) has every test, every shell, the machine, the noise and the commands to repeat it.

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
