### subshell keeps changes to itself
f() { x=2; local y=3; z=4; }; x=1; y=1; z=1; (f; echo $x $y $z); echo $x $y $z; r=$(f; echo $x $z); echo $r $x $z
a=(1 2 3); (a[1]=x; a+=(4); echo ${a[@]}); echo ${a[@]}; declare -A m=([k]=v); (m[k]=w; m[n]=1; echo ${m[k]} ${#m[@]}); echo ${m[k]} ${#m[@]}
(f() { echo new; }; f); f; echo $x; (unset x; echo ${x-none}); echo $x; (IFS=:; v=a:b; echo $v); v=a:b; echo $v
(set -- p q; echo $1); echo $#; (exit 9); echo $?; ( (exit 8); echo $? ); (shift; echo $?); (readonly k=1); k=2; echo $k
### subshell with a process halfway
x=1; r=$(x=2; echo a; sleep 0 & wait; echo $x; trap 'echo bye' EXIT; echo b); echo "$r" $x
(cd /; exec pwd); pwd | wc -l; (exec 3>f; echo hi >&3; cat f); (umask 077; umask); umask
y=$(echo one; (echo two; exec echo three); echo four); echo $y; (echo $BASHPID) | grep -cv "^$$\$"
### loops that read
printf '1\n2\n3\n' >f; while read a; do read b; echo "$a-$b"; done <f
while read a; do cat; done <f; { read a; cat; } <f; { read a; read b; echo $b; } <f; cat f | { read a; cat; }; cat f | (read a; read b; echo $b)
printf 'a\nb\n' | while read x; do echo "$x"; done; echo "[$x]"
### nested functions and return
f() { for i in 1 2 3; do [ $i = 2 ] && return 7; echo $i; done; }; f; echo $?; g() { f; echo in $?; return; }; g; echo $?
h() { while :; do break; done; echo out; }; h; k() { (return 3); echo $?; }; k
### output to closed and full places
echo x >/dev/full; echo $?; printf y >/dev/full; echo $?; echo z >&-; echo $?; (echo w) >/dev/full; echo $?
### output order
echo 1; echo 2 >&2; echo 3; ls /nope; echo 4; { echo 5; echo 6 >&2; } 2>&1 | cat; echo 7 | cat; echo 8
### redirection order
{ echo out; echo err >&2; } >f 2>&1; cat f; { echo out; echo err >&2; } 2>&1 >g | cat; cat g; echo a >f >g; cat f g; cat <f <g
f() { echo in; echo er >&2; }; f >f 2>g; cat f g; f 2>/dev/null; x=$(f 2>&1); echo "$x"; x=$(f 2>&1 >/dev/null); echo "$x"; x=$(cd /nope 2>&1); echo "$x"; x=$(cd /nope 2>&1 >/dev/null); echo "$x"
exec 4>&1; x=$(echo hid >&4; echo cap); echo "[$x]"; exec 4>&-; echo a 3>&1 >&3; : >e; [ -s e ]; echo $?; >e2; ls
if true; then echo y; fi >f; cat f; for i in 1 2; do echo $i; done >f; cat f; (echo s; echo t >&2) >f 2>&1; cat f; { cat; } <f
### noclobber
set -C; echo a >f; echo b >f; echo $?; echo c >|f; cat f; echo d >>f; cat f; echo e >/dev/null; echo $?
### here-documents, harder
cat <<E; echo after
a\
b \$ \` "$(echo "x y")" ${n:-d "e"}
E
cat <<\E
$x \$
E
f() { cat <<E
in $1
E
}; f z; while read a; do echo "<$a>"; done <<E
1
2
E
cat <<E | tr a-z A-Z
piped
E
### set -e, the fine print
set -e; x=$(false) || echo a; [ 1 = 2 ] || echo b; false && echo c; echo d; if ! false; then echo e; fi; while false; do :; done; f() { false; echo f; }; if f; then :; fi; (set +e; false; echo g); x=$(false); echo no
### set -e with a pipe
set -e; false | true; echo a; set -o pipefail; (false | true) || echo b; false | true; echo no
### traps in subshells
trap 'echo main' EXIT; (echo sub); (trap 'echo own' EXIT; echo x); echo $(trap 'echo in' EXIT; echo y); :
### trap in a function
f() { trap 'echo r' RETURN; echo f; }; f; trap 'echo err $?' ERR; g() { false; }; g; false || true; (exit 3); if false; then :; fi; echo z
### signals
trap 'echo t; exit 3' TERM; kill $$; echo no
### wait and jobs
(sleep 0.1; exit 4) & p=$!; sleep 0.01 & wait $p; echo $?; wait; wait 99999; echo $?
### wait -n
(exit 3) & wait -n; echo $?; wait -n; echo $?
### background output
{ sleep 0.05; echo late; } & echo early; wait; echo end
### command, builtin and exec
command -v nosuch; echo $?; builtin echo b; echo() { builtin echo "my $*"; }; echo x; command echo y; unset -f echo; (exec echo z); exec 2>&1; ls /nope; exec echo last; echo no
### shell variables
echo $# $$ | grep -c '^0 [0-9]*$'; echo $- | grep -c h; echo ${BASH_VERSINFO[0]} $BASH_VERSION; echo $LINENO; f() { echo $FUNCNAME ${#FUNCNAME[@]} $LINENO ${BASH_LINENO[0]}; }; f; echo ${SECONDS}; [ $RANDOM != $RANDOM ]; echo $?; echo $PPID | grep -c .
RANDOM=42; echo $RANDOM $RANDOM $RANDOM; echo $OSTYPE $HOSTTYPE; echo $0 $BASH_SOURCE; echo $_ | grep -c .
### positional parameters
set -- 1 2 3 4 5 6 7 8 9 10 11; echo $10 ${10} ${11} ${@:2:3} ${@: -2} ${*:9} "${@:11}"; shift 9; echo $@; echo "${#@}" $#; set -- "$@" z; echo "$@"; echo ${@/1/x} ${@#1}
### unusual words
echo a#b #c
echo {a,b}{1,2} a{,b}c {x} {a, b} {1..3}{a..b} "{a,b}" {a,"b c"} \{a,b} ${x:-{a,b}} {a..e..2} {5..1..2} {-1..1} {1..a}
echo a=b; a=b c=d; echo $a$c; echo x=$a "y=$c"; echo $'it\'s' $"loc"; echo "$(echo "a b")" "`echo 'c  d'`"; echo $(( 1 + $(echo 2) )) $((`echo 3`))
### operators close together
true&&echo a;false||echo b;(echo c);{ echo d;};if true;then echo e;fi;echo f|cat;echo g>f;cat<f;! false&&echo h
case x in(x)echo i;;esac;for i in a b;do echo $i;done;while false;do :;done;f(){ echo j;};f;function g(){ echo k;};g
### comments and lines
echo a \
  b # comment \
echo c; # x
# if
if # y
true; then # z
echo d
fi
echo e;

  echo f
### unset things
unset x; echo ${x-u}; x=1; unset x; echo ${x-u}; readonly r=1; unset r; echo $? $r; a=(1 2); unset a; echo ${#a[@]}; f() { local x=l; unset x; echo ${x-gone}; }; x=g; f; echo $x
### string tests
[ -z ]; echo $?; [ -n ]; echo $?; [ ! ]; echo $?; [ "" ]; echo $?; [ ! "" ]; echo $?; [ a -a b ]; echo $?; [ a -o "" ]; echo $?; [ \( a = a \) ]; echo $?; [ -f f -o 1 -eq 1 ]; echo $?; test; echo $?; [ -t 0 ]; echo $?; [ a \< b ]; echo $?
### files
touch a; mkdir d; ln -s a l; ln -s nope b; for t in e f d L h r w x s; do for f in a d l b n; do [ -$t $f ]; echo -n $?; done; done; echo; [ a -ef l ]; echo $?; sleep 0.02; touch c; [ c -nt a ]; echo $?; [ a -ot c ]; echo $?
### echo
echo -n a; echo -e 'b\tc\\n\x41\0101\101'; echo -E 'a\tb'; echo -ne 'x\n'; echo -- -n; echo -nx; echo - ; echo -e 'a\cb'; echo '\n'
### patterns
for p in '*' 'a*' '*c' 'a?c' '[a-c]bc' '[!x]bc' '[[:alpha:]]*' 'a[b]c' '\abc' 'ab' '?' '[]a]bc' 'a[^x]c' '*b*' 'abc*' '***c'; do case abc in $p) echo -n "1 ";; *) echo -n "0 ";; esac; done; echo
shopt -s extglob; for p in '@(abc|x)' '!(abc)' '+(a|b|c)' '*(ab)c' '?(a)bc' 'a!(x)c' '!(x)' '+([a-c])' 'a@(b|x)c'; do [[ abc == $p ]]; echo -n "$? "; done; echo; x=aabbcc; echo ${x##+(a)} ${x%%+(c)} ${x//+(b)/-}
### the word after an error
x=${y?gone}; echo no
### assignment order and status
x=$(exit 3); echo $?; x=1 y=$x; echo $y; x=5 true; echo $x; x=$(echo a) y=$(false); echo $?; a[0]=1 a[1]=2; echo ${a[@]}; x=1; x=2 eval 'echo $x'; echo $x
### case and quotes
x='*'; case abc in "$x") echo q;; $x) echo u;; esac; case '*' in "$x") echo q;; esac; [[ abc == "$x" ]]; echo $?; [[ abc == $x ]]; echo $?; case "a b" in a\ b) echo s;; esac; case ab in a""b) echo t;; esac
### printf again
printf '%s %s\n' a; printf '%3d|%-3d|%+d|% d\n' 1 2 3 4; printf '%.3s|%*d|%-*d|\n' abcdef 5 1 5 2; printf '\x41\102\n'; printf '%5.1f|%g|%G\n' 2.25 0.0001 1e10; printf '%s'; printf 'x%sy\n'; printf '%d %d\n' 1; printf -v v '%s-' a b; echo $v; printf '%u\n' -1; printf '%#x %#o\n' 255 8; printf '%i\n' 08; printf '%(%Y-%m-%d)T\n' 86400
### big and odd numbers
echo $((9223372036854775807+1)) $((-9223372036854775808)) $((9223372036854775807)) $((1<<63)) $((5%-3)) $((-5/2)) $((3>2>1)) $((1?2:3?4:5)) $((a=5,a+1)) $((~5&15)) $((6^3|8)) $((2**3**2)) $((-2**2)) $((16#ff)) $((36#z)) $((1,2))
