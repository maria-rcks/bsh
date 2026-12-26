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
