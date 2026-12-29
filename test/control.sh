# Job control without a terminal. Process numbers never show.

### groups with set -m
set -m
sleep 5 &
p=$!
g=$(ps -o pgid= -p $p)
[ "$g" -eq "$p" ] && echo own group
kill -- -$p
wait $p
echo $?

### the shell's group without it
sleep 5 &
p=$!
[ "$(ps -o pgid= -p $p)" -eq "$(ps -o pgid= -p $$)" ] && echo same group
kill $p
wait $p
echo $?

### fg in a script
set -m
sleep 0.1 &
fg
echo $?
(exit 3) &
fg %1
echo $?

### fg without job control
sleep 0.1 &
fg
echo $?
bg
echo $?
wait

### a pipeline is one group
set -m
sleep 5 | sleep 5 &
p=$!
g=$(ps -o pgid= -p $p)
[ $g -ne $p ] && echo of the first
kill -- -$(echo $g)
wait $p
echo $?

### stop and go on
set -m
sleep 0.3 &
kill -STOP %1
sleep 0.1
jobs
kill -CONT %1
sleep 0.1
jobs
wait
echo $?
jobs

### jobs with options
set -m
sleep 1 &
sleep 2 &
jobs
jobs -r
jobs -s
jobs %1
jobs -p | wc -l
jobs %4
echo $?
kill %1 %2

### set -m shows in $-
case $- in *m*) echo on ;; *) echo off ;; esac
set -m
case $- in *m*) echo on ;; *) echo off ;; esac
set -o | grep monitor
set +m
case $- in *m*) echo on ;; *) echo off ;; esac

### subshells and pipelines under set -m
set -m
x=1
(x=2; echo $x)
echo $x
echo a b | read y
echo "<$y>"
echo a b | { read y z; echo "$z"; }
echo $(echo in; (echo deeper))
f() { echo f | cat; }
f
(exit 7)
echo $?
true | (exit 6)
echo $? "${PIPESTATUS[@]}"
false | true
echo $? "${PIPESTATUS[@]}"

### an INT trap in a script under set -m
set -m
trap 'echo got' INT
sh -c 'kill -INT $$'
echo $?

### %- after a job was killed
sleep 0.1 &
sleep 0.2 &
kill -15 %-
echo $?
sleep 0.05
wait %-
echo $?

### jobs that were killed leave the list after a command
for m in - +; do
  set ${m}m
  sleep 1 & kill $!; wait $!; echo $?; jobs
  sleep 1 & kill $!; sleep 0.05; echo between; jobs
  sleep 1 & kill -PIPE $!; sleep 0.05; echo between; jobs
done
sleep 1 & kill -HUP $!; sleep 0.05; echo between; jobs

### a killed job, with set -m
set -m
sleep 1 & kill -9 $!; sleep 0.05; jobs; echo -; jobs

### ( ) in the background is one process
(echo $BASH_SUBSHELL; exit 3) & wait $!; echo $?
(kill $BASHPID) & wait $!; echo $?
(echo $BASH_SUBSHELL) | cat
echo x | (cat; echo $BASH_SUBSHELL) | cat

### SIGINT under set -m
set -m
sleep 1 & kill -INT $!; wait $!; echo $?
sleep 1 & kill -INT $!; sleep 0.05; echo between; jobs

### command substitutions keep the caller's PIPESTATUS during expansion
false | true
printf '%s\n' "$(printf rev)" "${PIPESTATUS[*]}" "$?"
set -o pipefail
true | false | true
out=$(printf result; exit 7) codes=("${PIPESTATUS[@]}")
printf '%s\n' "$?" "$out" "${codes[@]}" >result

### each stage inherits the previous PIPESTATUS
false | true
printf x | /bin/echo "${PIPESTATUS[*]}"
true | false
printf x | { printf '%s\n' "${PIPESTATUS[*]}"; cat; }
echo "${PIPESTATUS[*]}"

### pipeline read follows changes to stdin and restores the caller's file
printf 'outer\ntail\n' >input
exec 0<input
read first
printf 'pipe\n' | (read other <input; read line; echo "$first $other $line")
shopt -s lastpipe
printf 'last\n' | read saved
read tail
echo "$saved $tail"

### pipeline read after replacing or closing stdin
printf 'file\nrest\n' >input
printf 'pipe\n' | (exec 0<input; read line; echo "$line"; /bin/cat)
printf 'pipe\n' | (exec 0<&-; read line; echo "$?")

### pipeline read keeps the unread suffix for the next process
printf 'one\ntwo\nthree\n' | (read first; read -n 2 part; printf '<%s> <%s>\n' "$first" "$part"; /bin/cat)
echo "$? [${PIPESTATUS[*]}]"

### nested substitutions keep separate PIPESTATUS arrays
false
printf '%s\n' "$(true | false; printf '%s\n' "$(/bin/echo inner)" "${PIPESTATUS[*]}")" "${PIPESTATUS[*]}"
false | true
printf '%s\n' "$(cd missing && pwd)" "${PIPESTATUS[*]}" >&2

### a revision lookup must not hide the failure that a wrapper returns
false | cat >patch
rev=$(/bin/echo main) rc=${PIPESTATUS[0]}
echo "$rev" >revision
exit "$rc"

### lastpipe keeps an upstream failure when the final function disables pipefail
shopt -s lastpipe
set -o pipefail
build() { echo revision; return 7; }
collect() { read -r rev; set +o pipefail; }
(exit 8) | build | collect
echo "$? ${PIPESTATUS[*]} $rev"
false | true
echo "next $? ${PIPESTATUS[*]}"

### lastpipe enabling pipefail affects the next pipeline
shopt -s lastpipe
set +o pipefail
false | { set -o pipefail; }
echo "$? ${PIPESTATUS[*]}"
false | true
echo "next $? ${PIPESTATUS[*]}"

### lastpipe failure in a captured function stops publication
set -eo pipefail
shopt -s lastpipe
echo previous >report
check_changes() { echo edited; return 1; }
collect() {
    set +o pipefail
    while IFS= read -r path; do echo "changed $path"; done
}
review() { check_changes | collect; }
paths=$(review)
printf '%s\n' "$paths" >report
echo published >success

### lastpipe still reports a failing final function
shopt -s lastpipe
set -o pipefail
finish() { set +o pipefail; return 5; }
if (exit 7) | finish; then echo success; else echo "$? ${PIPESTATUS[*]}"; fi

### background pipeline failure stops publication under errexit
set -eo pipefail
/bin/cat missing 2>error | /usr/bin/tee log &
wait "$!"
echo published >result

### background pipeline uses the rightmost failure even if it finishes first
set -o pipefail
(/bin/sleep 0.05; echo finished >marker; exit 7) | (exit 3) | true &
p=$!
if wait "$p"; then echo success; else echo "failed $?"; fi
test -f marker && echo complete
wait "$p"
echo "again $?"

### background pipeline keeps pipefail from launch after reaping
set -o pipefail
(exit 6) | /bin/cat >out &
a=$!
set +o pipefail
(exit 9) | true &
b=$!
/bin/sleep 0.05
wait "$a"
echo "first $?"
set -o pipefail
wait "$b"
echo "second $?"

### background pipeline wait -n returns the job pid and waits for earlier stages
set -o pipefail
(/bin/sleep 0.05; exit 4) | true &
p=$!
wait -n -p finished "$p"
echo "$?"
test "$finished" = "$p" && echo same

### background pipeline without pipefail still waits for the producer
set +o pipefail
(/bin/sleep 0.05; echo finished >marker; exit 2) | true &
wait "$!"
echo "$?"
test -f marker && echo complete

### background pipeline includes failures before a process starts
set -o pipefail
no_such_program 2>error | /bin/cat >log &
wait "$!"
echo "$?"
/bin/cat <missing 2>err | true &
wait "$!"
echo "$?"

### background pipeline success, final failure and wait without arguments
set -o pipefail
printf '%s\n' ready | /bin/cat >log &
wait "$!"
echo "success $?"
(exit 8) | (exit 5) &
wait "$!"
echo "last $?"
false | true &
wait
echo "all $?"

### background pipeline wait keeps the job status until the command list ends
set -o pipefail
(exit 6) | true &
p=$!
wait "$p"; echo "first $?"; wait "$p"; echo "same list $?"
wait "$p"
echo "saved pid $?"

### background pipeline wait -n leaves only the final process status
set -o pipefail
(/bin/sleep 0.03; exit 5) | true &
p=$!
wait -n -p finished; echo "job $?"; wait "$p"; echo "pid $?"
test "$finished" = "$p" && echo same

### a reaped pipeline still identifies the terminated worker in the cleanup trap
set -eo pipefail
trap 'echo "$?" >status; if test "$worker" = "${finished-unset}"; then echo worker >reaped; fi' EXIT
true | /bin/sleep 1 &
worker=$!
kill -TERM "$worker"
/bin/sleep 0.05
wait -n -p finished "$worker"
echo published >result

### wait -n consumes a signalled job once with set -m
set -m
for signal in INT PIPE TERM; do
    true | /bin/sleep 1 &
    worker=$!
    kill -s "$signal" "$worker"
    /bin/sleep 0.05
    wait -n -p finished
    echo "$signal $?"
    test "$worker" = "$finished" && echo worker
    wait -n
    echo "again $?"
    jobs
done

### listing a terminated job keeps the status for an explicit pid wait
/bin/sleep 1 &
worker=$!
kill -TERM "$worker"
/bin/sleep 0.05
jobs
wait -n
echo "next $?"
wait "$worker"
echo "pid $?"

### previous job cleanup must see the terminated worker before publishing
set -eo pipefail
true | /bin/sleep 1 &
worker=$!
/bin/sleep 0.25 &
logger=$!
trap 'echo "$?" >status; if test "$worker" = "${finished-unset}"; then echo worker >reaped; fi; wait "$logger"' EXIT
kill -TERM "$worker"
/bin/sleep 0.05
wait -p finished %-
echo published >result

### current job finishes before the previous job
(/bin/sleep 0.2; exit 7) &
first=$!
(/bin/sleep 0.03; exit 3) &
second=$!
/bin/sleep 0.08
wait -p finished %+; echo "current $?"; test "$finished" = "$second" && echo second
wait -p finished %-
echo "remaining $?"
test "$finished" = "$first" && echo first

### previous job keeps its place when the middle of three jobs finishes first
/bin/sleep 0.25 &
(/bin/sleep 0.03; exit 6) &
worker=$!
/bin/sleep 0.2 &
/bin/sleep 0.08
wait -p finished %-
echo "$?"
test "$finished" = "$worker" && echo worker
wait

### current job aliases resolve before the prior wait removes its job
(/bin/sleep 0.2; exit 7) &
first=$!
(/bin/sleep 0.03; exit 3) &
worker=$!
/bin/sleep 0.08
wait -p a %+; echo "$?"; wait -p b %%; echo "$?"; wait -p c %; echo "$?"
test "$a" = "$worker" && test "$b" = "$worker" && test "$c" = "$first" && echo advanced
wait

### previous job was already done before the new launch
(exit 4) &
old=$!
/bin/sleep 0.05
(/bin/sleep 0.05; exit 3) &
worker=$!
/bin/sleep 0.1
wait -p finished %-
echo "$?"
test "$finished" = "$worker" && echo worker
wait "$old"
echo "old $?"

### current job marks survive completion in the jobs listing
/bin/sleep 0.2 &
(/bin/sleep 0.03; exit 3) &
/bin/sleep 0.08
jobs
wait

### previous job selected by wait -n is consumed only once
(/bin/sleep 0.035; exit 5) &
worker=$!
(/bin/sleep 0.15; exit 8) &
logger=$!
/bin/sleep 0.08
wait -n -p finished %-
echo "$?"
test "$finished" = "$worker" && echo worker
wait -n -p finished
echo "$?"
test "$finished" = "$logger" && echo logger
