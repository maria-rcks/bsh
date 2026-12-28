### exec with a redirection that fails goes on
exec 5>/nope/x; echo $?; echo x >&5; echo still; exec 5<nofile || echo caught
### a descriptor onto itself
: 3>&3; echo $?; : 3>&3-; echo $?; echo hi 1>&1; fd=77; echo no >&$fd; echo $?; cat 7<&7 </dev/null; echo $?
### set -e and !
set -e; f() { false; echo "after false"; }; ! true; echo a; ! { true; }; echo b; ! f; echo not reached
### set -e, ! and a tested function
set -e; f() { false; echo in; }; if ! f; then echo x; else echo y; fi; ! (false); echo c; ! f || echo d; echo e
### set -e that a function turns on itself
f() { set -e; echo $-; false; echo in; }; (! f; echo out); echo $?; (if f; then echo y; fi; echo z); echo $?; g() { set +e; set -e; false; echo g; }; set -e; ! g; echo out; trap 'echo E' ERR; ! false; h() { false; echo h; }; ! h; echo end
### ERR sees the failure inside a negated eval only once
trap 'echo "err $? $BASH_COMMAND"' ERR
! eval 'false; echo continued' >log
echo "continued $?"
trap ':' DEBUG
! eval 'false'
echo "failed $?"
### ERR and EXIT see the correct command after a nested eval
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
! eval 'eval false'
### final subshell keeps its command for EXIT after ERR
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
(false)
### final subshell keeps its status and command across nested calls
trap 'echo "err $? $BASH_COMMAND" >>events' ERR
trap 'echo "exit $? $BASH_COMMAND" >>events' EXIT
( (exit 7) )
### final subshell with a pipeline and redirected ERR
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
{ (true | false); } >out
### final subshell command can be replaced by the next line
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
(false)
echo after
### final subshell followed by a compound test
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
(false)
[[ x == y ]]
### redirected subshell shows its full command in ERR and EXIT
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
(false) >out
### redirected subshell keeps the order of the redirections
set -eE
trap 'echo "err $? $BASH_COMMAND" >&2' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
(echo before; false) 2>&1 >out
echo bad >published
### redirected subshell with a leading redirect inside its body
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
(>out false) 2>&1
### redirected subshell with EXIT alone leaves the previous command
trap 'echo "exit $? $BASH_COMMAND"' EXIT
echo previous
(false) >out 2>&1
### redirected subshell after a standalone redirect with EXIT alone
trap 'echo "exit $? $BASH_COMMAND"' EXIT
>first 2>&1
(false) >out
### redirected subshell as the only command of another subshell
set -eE
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
( (false) >inner ) >out
### redirected subshell leaves no file on a syntax error
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
>out (false)
### redirected subshell preserves the command even when successful
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
(true) >out
### redirected subshell under negation suppresses ERR
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
! (false) >out
### pipeline traps see the final subshell and both statuses
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | (echo ran >>count; false)
### pipeline traps with pipefail and a successful final subshell
set -o pipefail
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
(exit 7) | true | (echo once >>count) >out
### pipeline traps keep the inner ERR separate from the parent
set -eE
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true |
    (echo ran; false) >out 2>&1
echo bad >published
### pipeline traps report a nested subshell just once with errexit
set -eE
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
(true | (false))
### pipeline traps with EXIT alone keep the preceding simple command
trap 'echo "exit $? $BASH_COMMAND"' EXIT
false | true | (exit 4)
### pipeline traps distinguish a lastpipe stage from the pipeline
shopt -s lastpipe
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | (exit 3) >out
### pipeline traps count a redirected first subshell once
set -E -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
(false) >out | /bin/cat
### pipeline traps keep the middle subshell's ERR inside its redirect
shopt -s lastpipe
set -eE -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | (false) >out | /bin/cat
echo bad >published
### pipeline traps keep nested depth and the redirected stage's EXIT
set -E -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
echo payload | (trap 'echo "exit $? $BASH_SUBSHELL"' EXIT; read line; echo "$line"; (false)) >file$BASH_SUBSHELL | /bin/cat >downstream
### pipeline traps apply implicit stderr after the subshell's own redirects
set -E -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
(echo once; echo error >&2; false) >out 2>err |& /bin/cat >downstream
### pipeline traps leave a failed first subshell redirect to the parent
set -E -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
(echo bad >started) >missing/out | /bin/cat
### pipeline traps keep SIGPIPE from a redirected middle subshell
exec 8> >(:)
wait "$!"
set -eE -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
true | (echo data; echo bad >published) >&8 | /bin/cat
### pipeline traps stop a final subshell at the first write to a closed pipe
exec 8> >(:)
wait "$!"
set -eE -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | (echo data; echo bad >published) >&8
### pipeline traps distinguish SIGPIPE in lastpipe from the whole pipeline
exec 8> >(:)
wait "$!"
shopt -s lastpipe
set -E -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | (printf data; echo bad >>published) >&8
### pipeline traps run the final subshell's EXIT before SIGPIPE ends it
exec 8> >(:)
wait "$!"
set -eE -o pipefail
true | (trap 'echo "exit $? $BASH_SUBSHELL $BASH_COMMAND" >exited' EXIT; echo data; echo bad >published) >&8
### pipeline traps let the final subshell catch SIGPIPE
exec 8> >(:)
wait "$!"
true | (trap 'echo caught >>signals' PIPE; echo data; echo after >published) >&8
echo "$? [${PIPESTATUS[*]}]"
### pipeline traps preserve ignored SIGPIPE in the final subshell
exec 8> >(:)
wait "$!"
trap '' PIPE
true | (echo data; echo "$?" >published) >&8
echo "$? [${PIPESTATUS[*]}]"
### pipeline traps let a final subshell redirect away from a closed pipe
exec 8> >(:)
wait "$!"
true | (echo ok >published) >&8
echo "$? [${PIPESTATUS[*]}]"
### pipeline traps let a final subshell finish with a draining reader
exec 8> >(/bin/cat >received)
reader=$!
set -eE -o pipefail
true | (echo data; echo ok >published) >&8
echo "$? [${PIPESTATUS[*]}]"
exec 8>&-
wait "$reader"
### pipeline traps keep SIGPIPE from a builtin redirected inside the final subshell
exec 8> >(:)
wait "$!"
set -eE -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | (echo data >&8; echo bad >published)
### pipeline traps with lastpipe report the redirected builtin's signal to the parent
exec 8> >(:)
wait "$!"
shopt -s lastpipe
set -E
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | (printf data >&8; echo bad >>published)
### pipeline traps isolate a redirected builtin even with the parent's PIPE trap
exec 8> >(:)
wait "$!"
trap 'echo bad >caught' PIPE
true | (builtin echo data >&8; echo bad >published)
echo "$? [${PIPESTATUS[*]}]"
### pipeline traps keep a redirected builtin's own PIPE trap
exec 8> >(:)
wait "$!"
true | (trap 'echo caught >>signals' PIPE; echo data >&8; echo "$?" >published)
echo "$? [${PIPESTATUS[*]}]"
### pipeline traps preserve ignored SIGPIPE for a redirected builtin
exec 8> >(:)
wait "$!"
trap '' PIPE
true | (echo data >&8; echo "$?" >published)
echo "$? [${PIPESTATUS[*]}]"
### pipeline traps signal only a builtin that actually writes to the closed pipe
exec 8> >(:)
wait "$!"
true | (printf '' >&8; echo ok >&8 >published; echo data 9>&8 >&9; echo bad >>published)
echo "$? [${PIPESTATUS[*]}]"
### pipeline traps let an open pipe drain a redirected builtin's output
exec 8> >(/bin/cat >received)
reader=$!
echo payload | (read line; echo "$line" >&8; echo ok >published)
echo "$? [${PIPESTATUS[*]}]"
exec 8>&-
wait "$reader"
### pipeline traps count the final subshell once
set -E
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | (false)
### pipeline traps retain the nested subshell inside a redirected stage
set -eE
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | ( (false) >inner ) >outer
echo bad >published
### pipeline traps count a subshell in a lastpipe stage
shopt -s lastpipe
set -E
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | (false) >out
### pipeline traps restore the depth after a nested pipeline
set -E
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
true | (true | (false))
echo "$? $BASH_SUBSHELL [${PIPESTATUS[*]}]"
### pipeline traps expand the final subshell redirect at the same depth as its body
set -E
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
true | (echo "$BASH_SUBSHELL $(echo $BASH_SUBSHELL)"; false) >file$BASH_SUBSHELL
### pipeline traps with a simple last stage still see that stage
set -o pipefail
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
(exit 7) | true
### pipeline traps keep the preceding simple command for a final arithmetic test
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | ((0)) >out
### pipeline traps distinguish an inherited conditional failure from the parent
set -E
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
(exit 4) | true
true | [[ 1 == 2 ]] >out
### pipeline traps keep the preceding subshell before a final test
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
(true) | ((0)) >out
### pipeline traps see the conditional itself with lastpipe
shopt -s lastpipe
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | [[ 1 == 2 ]] >out
### pipeline traps with lastpipe and errexit evaluate the arithmetic and target once
shopt -s lastpipe
set -e
i=0
trap 'echo "err $? $i $BASH_COMMAND"' ERR
trap 'echo "exit $? $i $BASH_COMMAND"' EXIT
true | ((i++)) >$(echo ran >> count; echo out)
echo bad >published
### pipeline traps with pipefail and a successful final test
set -o pipefail
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
false | ((1)) >out
### pipeline traps run cleanup once when the final redirect cannot open
set -eE
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND" >>events' ERR
trap 'echo "exit $? $BASH_COMMAND" >>events' EXIT
true | ((0)) >missing/out
echo bad >published
### pipeline traps preserve the pipeline status after a failed conditional redirect
set -E -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND" >>events' ERR
true | [[ 1 == 2 ]] 2>errors >missing/out
echo "$? [${PIPESTATUS[*]}]"
### pipeline traps keep the inherited ERR when the redirected test runs
set -eE
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND" >>events' ERR
true | [[ 1 == 2 ]] >out
### pipeline traps keep the lastpipe shell's own redirect failure
shopt -s lastpipe
set -E
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND" >>events' ERR
true | ((0)) >missing/out
### pipeline traps leave a failed first redirect to pipefail
set -E
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND" >>events' ERR
((0)) >missing/out | true
set -o pipefail
((0)) >missing/out | true
### pipeline traps show the implicit redirect after explicit ones
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
echo once >>src 2>&1 |& ((0)) >out
### pipeline traps show a redirected subshell before a conditional with |&
set -E
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
(echo once) >src |& [[ a == b ]] >out
### pipeline traps with |& run cleanup once when the final redirect fails
set -eE
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND" >>events' ERR
trap 'echo "exit $? $BASH_COMMAND" >>events' EXIT
true |& ((0)) >missing/out
echo bad >published
### pipeline traps with |& keep the test itself under lastpipe
shopt -s lastpipe
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true |& [[ a == b ]] >out
### pipeline traps show the implicit redirect to DEBUG and clear it on the next command
trap 'echo "debug $BASH_COMMAND"' DEBUG
trap 'echo "err $? $BASH_COMMAND"' ERR
/bin/true |& ((0)) >out
true | ((0)) >out
### pipeline traps keep the preceding command for a bare brace group
set -eE -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true |& { echo once >>count; false; }
echo bad >published
### pipeline traps with pipefail and a successful bare brace group
set -o pipefail
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
false | { echo done; }
### pipeline traps with EXIT alone after a successful bare brace group
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
echo payload | { read line; echo "$line" >>received; }
### pipeline traps with lastpipe keep the command inside a bare brace group
shopt -s lastpipe
set -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | { echo once >>count; false; }
### pipeline traps keep the preceding command for a redirected brace group
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | { false; } >out
### pipeline traps keep the inherited ERR inside a redirected brace group
set -eE
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
(echo once) >src |& { echo ran; false; } >$(echo target >>count; echo out)
echo bad >published
### pipeline traps with pipefail and a successful redirected brace group
set -o pipefail
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
false |& { echo done; } >out
### pipeline traps with lastpipe see the failure inside the redirected brace group
shopt -s lastpipe
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true |& { echo ran; false; } >out
### pipeline traps keep the preceding command if lastpipe cannot redirect a brace group
shopt -s lastpipe
set -eE
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true |& { echo bad >started; } >missing/out
echo bad >published
### pipeline traps run cleanup once when a brace group cannot redirect
set -eE
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND" >>events' ERR
trap 'echo "exit $? $BASH_COMMAND" >>events' EXIT
true | { echo bad >started; } >missing/out
echo bad >published
### pipeline traps keep the preceding command for a failing if
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | if true; then false; fi
### pipeline traps distinguish an inherited ERR in a redirected else branch
set -eE
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true |& if false; then echo bad >wrong; else echo once >>count; false; fi >out
echo bad >published
### pipeline traps keep a pipefail failure after a successful elif branch
set -o pipefail
trap 'echo "err $? [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
false | if false; then echo bad; elif true; then echo done; else echo bad; fi
### pipeline traps with EXIT alone when an if skips its only branch
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | if false; then echo bad >wrong; fi
### pipeline traps with lastpipe see the selected branch of an if
shopt -s lastpipe
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | if true; then echo once >>count; false; else echo bad >wrong; fi
### pipeline traps write before a later trap can ignore SIGPIPE
exec 8> >(:)
wait "$!"
set -eE -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"; trap "" PIPE; if (( BASH_SUBSHELL )); then echo bad >published; fi' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | { false; } >&8 | true
### pipeline traps catch SIGPIPE before restoring the default
exec 8> >(:)
wait "$!"
set -E -o pipefail
trap 'if (( BASH_SUBSHELL )); then trap : PIPE; echo trap; trap - PIPE; echo done >continued; fi' ERR
true | { false; } >&8 | true
echo "$? [${PIPESTATUS[*]}]"
### pipeline traps keep SIGPIPE when the reader has already exited
exec 8> >(:)
wait "$!"
set -eE -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | { false; } >&8 | true
### pipeline traps deliver inherited ERR output to a draining reader
set -eE -o pipefail
trap 'echo "err $? $BASH_SUBSHELL [${PIPESTATUS[*]}] $BASH_COMMAND"; trap "" PIPE' ERR
trap 'echo "exit $? [${PIPESTATUS[*]}] $BASH_COMMAND"' EXIT
true | { false; } | /bin/cat >data
### stdin traps show a failing arithmetic command
/proc/$$/exe -s <<'SCRIPT'
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
((0))
SCRIPT
### stdin traps show a failing conditional under errexit
/proc/$$/exe -s <<'SCRIPT'
set -e
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
[[ 1 == 2 ]]
echo bad >published
SCRIPT
### stdin traps keep the final successful test for EXIT alone
/proc/$$/exe -s <<'SCRIPT'
trap 'echo "exit $? $BASH_COMMAND"' EXIT
[[ a == a ]]
SCRIPT
### stdin traps show expressions without evaluating them again
/proc/$$/exe -s <<'SCRIPT'
i=0
trap 'echo "err $? $i $BASH_COMMAND"' ERR
trap 'echo "exit $? $i $BASH_COMMAND"' EXIT
((i++))
[[ i++ -eq 0 ]]
SCRIPT
### redirected test shows only the arithmetic command in ERR and EXIT
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
((0)) >out
### redirected test keeps both trap messages in the file under errexit
set -e
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
[[ 1 == 2 ]] >out
echo bad >published
### redirected test from stdin evaluates the target and expression once
/proc/$$/exe -s <<'SCRIPT'
i=0
trap 'echo "err $? $i $BASH_COMMAND"' ERR
trap 'echo "exit $? $i $BASH_COMMAND"' EXIT
((i++)) >$(echo ran >> count; echo out)
SCRIPT
### redirected test keeps a comparison inside the brackets
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
[[ a > b ]] >out 2>&1
### redirected test keeps the full subshell in the pipeline's parent traps
set -E
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
true | ( [[ a == b ]] >inner ) >outer
### EXIT command after errexit inside eval
set -eE
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
eval false
echo bad >published
### EXIT command after a nested eval keeps the outer redirection
set -eE
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
eval 'eval false >inner' >outer
echo bad >published
### EXIT command after a failing pipeline inside eval
set -eE
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
! builtin eval 'true | false' >out
echo bad >published
### EXIT command after an explicit exit in a sourced file
trap 'echo "exit $? $BASH_COMMAND"' EXIT
echo 'exit 7' >lib
eval '. ./lib'
echo bad >published
### EXIT command after a sourced file calls eval
set -eE
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
echo 'eval false' >lib
source ./lib >out
echo bad >published
### EXIT command after a sourced file returns to the caller
set -eE
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
echo 'return 4' >lib
. ./lib
echo bad >published
### ERR inside negated eval in conditional lists and functions
set -E
trap 'echo "err $? $BASH_COMMAND"' ERR
inner() { false; echo inner; }
outer() { ! eval inner; echo "outer $?"; }
outer
if ! eval inner; then echo then; else echo else; fi
! eval false && echo and
! eval true || echo or
false || ! eval 'false || echo handled; false'
echo "after $?"
### errexit enabled before a negated eval
set -eE
trap 'echo "err $?"' ERR
! eval 'false; echo continued'
echo "after $?"
### errexit enabled inside a negated eval
trap 'echo "err $?" >>events' ERR
trap 'echo "exit $?" >>events' EXIT
! eval 'set -e; false; echo bad >inside'
echo bad >outside
### indirect eval through builtin under negation and errexit
set -e
trap 'echo "err $? $BASH_COMMAND" >>events' ERR
trap 'echo "exit $?" >>events' EXIT
! builtin eval false
echo bad >published
### redirected eval restores the caller's streams for EXIT on errexit
set -eE
trap 'echo "err $? $BASH_COMMAND"; echo failure >&2' ERR
trap 'echo "exit $?"; echo leaving >&2' EXIT
! builtin eval 'echo before; false; echo bad >inside' >out 2>&1
echo bad >published
### redirected eval in a function leaves the function's redirection for EXIT
set -eE
trap 'echo "err $?"' ERR
trap 'echo "exit $? $1"' EXIT
f() { ! builtin eval false >inner; echo bad >inside; }
f arg >outer
echo bad >published
### redirected eval keeps its streams for an explicit exit
set -e
trap 'echo "exit $?"; echo leaving >&2' EXIT
! builtin eval 'exit 9' >out 2>err
echo bad >published
### redirected eval keeps its streams for a failing pipeline
set -eE
trap 'echo "err $?"' ERR
trap 'echo "exit $?"' EXIT
! builtin eval 'true | false' >out
echo bad >published
### redirected eval without errexit restores streams on return
trap 'echo "err $?"; echo failure >&2' ERR
trap 'echo "exit $?"; echo leaving >&2' EXIT
! builtin eval 'false; echo continued' >out 2>err
echo "after $?"
echo ok >published
### redirected eval keeps the outer file when the inner eval fails
set -eE
trap 'echo "err $?"' ERR
trap 'echo "exit $?"' EXIT
eval 'eval false >inner' >outer
echo bad >published
### redirected eval does not run a failing ERR trap again in EXIT
set -eE
trap 'echo "err $?"; echo failure >&2' ERR
trap 'echo "exit $?"; echo leaving >&2' EXIT
! builtin eval 'eval false >inner' 2>&-
echo bad >published
### redirected eval inside a function keeps the outer text's file on pipeline failure
set -eE
trap 'echo "exit $? $1"' EXIT
f() { eval 'eval "true | false" >inner' >outer; }
f arg
echo bad >published
### redirected source restores the caller's streams on errexit
set -eE
trap 'echo "err $?"' ERR
trap 'echo "exit $?"' EXIT
echo false >lib
. ./lib >out
echo bad >published
### indirect eval through builtin in a tested function
set -eE
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $?"' EXIT
f() { if ! builtin -- eval 'false; echo bad >inside'; then echo bad; fi; }
f || echo caught
echo bad >outside
### indirect eval keeps the outer command's error handling
set -eE
trap 'echo "err $?"' ERR
v=eval
! command eval 'false; echo command'
echo "status $?"
! "$v" 'false; echo variable'
echo "status $?"
! command builtin eval 'false; echo wrapped'
if eval 'builtin eval false; echo tested'; then echo ok; fi
! builtin command eval false
echo bad >published
### indirect eval with a failed list under builtin command
set -e
trap 'echo "err $?" >>events' ERR
trap 'echo "exit $?" >>events' EXIT
! builtin eval 'false && echo bad'
echo "status $?"
! builtin command eval 'false || echo handled; false && echo bad'
echo bad >published
### builtin command eval shows expanded arguments without the wrapper or its redirects
set -eE
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
v=eval
builtin -- command -- "$v" 'false' '>tmp' >out
echo bad >published
### builtin command eval keeps the pipeline text and redirected output
set -eE
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
builtin command eval 'true | false' >out
echo bad >published
### builtin command eval preserves the outer words across nested calls
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
builtin command eval 'builtin command eval false >inner' >out
### builtin command eval preserves spacing and quotes on explicit exit
trap 'echo "exit $? <$BASH_COMMAND>"' EXIT
builtin command eval -- 'exit 5;  echo "never"' >out
echo bad >published
### builtin command eval as a pipeline stage leaves the parent command intact
set -eE
trap 'echo "err $? $BASH_COMMAND"' ERR
trap 'echo "exit $? $BASH_COMMAND"' EXIT
true | builtin command eval 'false' >out
echo bad >published
### indirect eval and ERR in conditional lists without errexit
trap 'echo "err $? $BASH_COMMAND"' ERR
v=eval
! "$v" false; echo "variable $?"
! command eval false; echo "command $?"
! builtin "$v" false; echo "builtin $?"
! "$v" false && echo handled
! command eval false && echo handled
! builtin eval 'false || echo recovered; false' && echo handled
false || echo done
### empty arguments and separators
set -- one '' two; IFS=:; for i in $*; do echo "<$i>"; done; for i in $@; do echo "[$i]"; done; IFS=; for i in $*; do echo "($i)"; done; set -- '' ''; echo "${*:-none}" "${@:-none}"; unset IFS; for i in $*; do echo no; done
### kill in the background
sleep 5 & kill $!; wait $!; echo $?; sleep 5 & kill -9 $!; wait $!; echo $?
### a file through a process
echo FOO >foo; cat <(<foo); tr A-Z a-z < <(<foo); echo $(<foo) "$(< foo)"
### printf's numbers and octals
printf '%b|' '\141' '\0141' '\1419' 'a\cb'; printf '%u\n' -5; printf '%d\n' 99999999999999999999; echo $?; printf '%d\n' ''; echo $?
### a lone quote
x="'"; echo ${x@Q}; set -x; echo "'" '"' "it's"
### values before changes in arithmetic
n=2; echo $((++n*${n})) $n; n=2; echo $((n|=++n>>7)); c=0; echo $((c-=--c)); (( (n) ++ )); n=5; echo $((-n**2)) $((n--)) $((--n))
### $? in the branches
false; for i in 1; do echo $?; done; if false; then :; else echo $?; fi; false; case a in a) echo $?;; esac; false; case a in b) ;; esac; echo $?; false; case a in a) ;; esac; echo $?
### prefixes and suffixes that are empty
x=; echo "${x/#/pre}" "${x/%/post}" "${x/*/none}"; x=ab; echo "${x/#/pre}" "${x/%/post}" "${x//b/}" "${x/a*/[&]}"
e=; for q in "${u/#/pre}" "${u/%/post}" "${u/*/none}" "${u//*/all}" "${e/*/none}" "${e//*/all}" "${e/a/b}" "${e/#*/x}" "${e/#a/y}"; do echo "[$q]"; done; a=("" b); echo "${a[@]/*/z}"; set -- ""; echo "${@/*/z}" "${1/*/z}" "${2/*/z}"; echo [${u/*/z}] [${e/*/z}]
### a background program that has ended is gone
sleep 0.05 & p=$!; sleep 0.3; kill -0 $p 2>/dev/null; echo $?; wait $p; echo $?; (exit 5) & p=$!; sleep 0.2; ! kill $p 2>/dev/null; echo $?; wait $p; echo $?
### waiting with kill -0
sleep 0.2 & p=$!; n=0; while kill -0 $p 2>/dev/null; do sleep 0.05; n=$((n+1)); [ $n -gt 60 ] && break; done; [ $n -lt 60 ]; echo $?; wait $p; echo $?
### background programs beside a pipeline
sleep 0.05 & (exit 3) | while read x; do :; done; echo ${PIPESTATUS[@]}; (sleep 0.1; exit 4) | { /bin/true; /bin/true; cat; }; echo ${PIPESTATUS[@]}; wait; echo $?
### words that are operators
[ -a -a -a -a -a ]; echo $?; [ -f -o x = x ]; echo $?; [ -n -a -z ]; echo $?; [ ! -f -a x ]; echo $?; [ -d / -a -n x -o -z y ]; echo $?
### [[ ]] and braces, tildes
[[ --X{a,b}X == --@(help|X{a,b}X) ]] && echo 1; [[ x{1,2} == 'x{1,2}' ]] && echo 2; HOME=/h; [[ ~ =~ ~ ]] && echo 3; [[ a/h =~ ~ ]] && echo 4; [[ '~' =~ '~' ]] && echo 5; [[ a~ =~ a~ ]] && echo 6
### a dollar at the end of a line
x=5; echo $\
x "$\
{x}" $\
\
(echo y)
### set with a lone plus
set a b; set +; echo $@; set - +; echo $@; set + -; echo $@; set -f + -e; echo $-; set + x; echo $@
### references to elements
declare -A A=([K]=v); declare -n r='A["K"]'; echo $r; r=w; echo ${A[K]}; key=K; declare -n q='A[$key]'; echo $q; q=z; echo ${A[@]}; a=(0 1 2 3); declare -n e='a[$((1+1))]'; echo $e; ref=1; declare -n ref; echo $? $ref
### an associative list with and without subscripts
declare -A a; a=([j]=1 2 3); echo $? ${#a[@]} ${a[j]}; a=(x 1 y 2); echo ${a[x]}${a[y]}
### a descriptor that looks like a pattern
touch 10; exec 10>&1; echo out >& 1*; echo $?; cat 10
### functions for other shells
f() { echo "f $1"; }; g() ( echo g; exit 3 ); function h
{ echo h; }
export -f f g h; bash -c 'f x; g; echo $?; h'; env | grep -c '^BASH_FUNC_'; export -nf f; bash -c 'f y' 2>/dev/null; echo $?
### cd through a symlink uses the last -L or -P
mkdir -p real/project && ln -s real/project work || exit 1
PATH=/nonexistent
for opts in -PL -LP '-P -L' '-L -P' -LPL -PLP -PLe -PeL; do
    (cd $opts -- work && printf '%s\n' "$PWD" "$OLDPWD" && pwd -L && pwd -P &&
     cd .. && printf '%s\n' "$PWD" "$OLDPWD" && cd - && pwd)
done
### cd through a symlink with the physical shell option
mkdir -p real/project && ln -s real/project work || exit 1
PATH=/nonexistent
set -P
(cd -e work && pwd -L && echo "$PWD" "$OLDPWD")
(cd -P -L work && pwd && pwd -L && cd .. && echo "$PWD" "$OLDPWD")
cd -PL work/.. && echo "$PWD" "$OLDPWD"
### cd through a symlink before writing a build report
mkdir -p 'builds/current tree' && ln -s 'builds/current tree' project || exit 1
PATH=/nonexistent
root=$(cd -P -L -- project && cd .. && pwd) || exit 1
printf '%s\n' done >"$root/report"
(cd -LP project/.. && printf '%s\n' physical >report)
pwd
### cd through a symlink to a missing directory
mkdir -p real/project tools && ln -s real/project work && ln -s real/missing broken || exit 1
PATH=/nonexistent
cd -PL work || exit 1
cd ../tools && echo ok >result
cd -P ../broken/.. && echo wrong >unexpected
echo "$?" "$PWD" "$OLDPWD"
cd -PL ../work/missing
### cd through a symlink back to OLDPWD prints its saved name
mkdir -p real/project && ln -s real/project work || exit 1
PATH=/nonexistent
cd -L work && cd .. && cd -P -
echo "$PWD" "$OLDPWD"
cd - >/dev/null
OLDPWD=./work
cd -P - && echo "$PWD" "$OLDPWD"
### cd through a symlink with a relative HOME or OLDPWD skips CDPATH
mkdir -p real/project && ln -s real/project work && ln -s project real/work || exit 1
PATH=/nonexistent
CDPATH=real
(HOME=work; cd && echo "$PWD" "$OLDPWD")
(OLDPWD=work; cd - && echo "$PWD" "$OLDPWD")
(cd work && echo "$PWD" "$OLDPWD")
### cd through a symlink and update PWD with POSIX pwd -P
mkdir -p real/project && ln -s real/project work || exit 1
PATH=/nonexistent
set -o posix
set -P
cd -L work || exit 1
pwd
echo "$PWD"
pwd -PL
echo "$PWD"
pwd -LP
echo "$PWD"
pwd -L
cd .. && echo "$PWD" "$OLDPWD"
### file substitution under errexit stops before opening the report
set -eo pipefail
printf 'previous\n' >report
printf '%s\n' "$(<missing)" >report
echo published >success
### file substitution under errexit stops inside a conditional
set -e
rev=previous
trap 'echo "exit $? $rev"' EXIT
trap 'echo err' ERR
if rev=$(<missing) 2>errors; then echo "$rev"; else echo fallback; fi
echo continued
### file substitution under errexit stops before the fallback
set -e
echo text >file
rev=$(<file/child) || echo recovered
echo continued
### file substitution under errexit in a pipeline
set -eo pipefail
if printf '%s\n' "$(<missing)" | /bin/cat >report; then
    echo published >success
else
    echo "$? ${PIPESTATUS[*]}"
fi
echo continued
### file substitution under errexit only stops the subshell doing the expansion
set -e
if (rev=$(<missing); echo published >success); then echo yes; else echo "failed $?"; fi
echo continued
### file substitution without errexit can be handled
if rev=$(<missing); then echo yes; else echo "failed $?"; fi
echo "[$rev]"
### file substitution under errexit distinguishes an ambiguous redirect
set -e
files='one two'
rev=$(<$files) || echo "failed $?"
echo continued
### file substitution under errexit reads a valid file
set -e
printf 'current\n\n' >'revision file'
rev=$(<'revision file') || exit 9
printf '%s\n' "$rev" >report
