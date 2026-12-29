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
### exec without a program keeps its descriptors and reports failures
exec 8>received
echo "$?"
echo first >&8
exec -- 9>&8
exec 8>&-
printf 'second\n' >&9
exec 9>&-
echo "$?"
exec 8>missing/target
echo "$?"
exec
echo "$?"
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
### a command read inside of another one leaves nothing behind in it
echo a $(f() { echo in f; }; f x y) b >out $(g() { :; } 2>/dev/null; echo c) d; cat out
echo 1 `h() { echo h $1; }; h 2` 3; echo a $((echo b; echo c) | cat; k() { :; }) d
echo x `echo ( y` z 2>/dev/null; echo "rc $?"; A=1 B=2 env | grep -c '^[AB]='; echo $(A=3 echo q >&2) 2>/dev/null r
### words of every kind that is read without a detour
x=v; y='a b'; echo plain/a-b,c:d=e@f+g^h%i.j] }x "$x" $x "$y" $y $x; echo "$x"$x "$x"a $x/b "$x" >o; cat<o; echo $x>o; cat <o
shopt -s extglob; touch ab.c; echo ab.@(c|d) "$x"@(a) $x+(b) a:~ x=~ b=$x c="$x"; echo a}b {a,b}$x $x{a,b} $x<(:) | sed 's/[0-9]*$//'
z=$x w="$x" q=a:b/c-d; echo $z "$w" $q; case $x in v) echo yes;; esac; [[ $x == v && "$x" = v ]] && echo both; echo $x# "$x"#a #b
echo $x\
w "$x"\
w pla\
in; echo end$x; echo $xy"$x"; echo -n - -- ! [ ]
### the same expression again, but not the same meaning
p='a.c'; for i in 1 2; do [[ abc =~ $p ]]; echo -n "$? "; [[ abc =~ "$p" ]]; echo -n "$? "; [[ a.c =~ "$p" ]]; echo -n "$? "; [[ ABC =~ $p ]]; echo -n "$? "; shopt -s nocasematch; [[ ABC =~ $p ]]; echo -n "$? "; shopt -u nocasematch; done; echo
for r in 'x(' '(a)(b)?' '^b' 'c$' '[' '(.)\1' ''; do for i in 1 2; do [[ abbc =~ $r ]] 2>/dev/null; echo "$? ${BASH_REMATCH[*]-none} ${#BASH_REMATCH[@]}"; done; done
[[ aé =~ ^..$ ]]; echo $?; [[ aé =~ ^...$ ]]; echo $?; [[ aé =~ ^..$ ]]; echo $?
### case patterns as they stand and put together
s='*'; q='a?'; for w in 'a.c' 'a*' '*' 'ab' '[x]' x '' 'a/b' '\*'; do case $w in [x]) echo -n 1;; \*) echo -n 2;; a\*) echo -n 3;; "$s"x) echo -n 4;; *.c) echo -n 5;; "$q") echo -n 6;; $q) echo -n 7;; a*b) echo -n 8;; '[x]') echo -n 9;; "") echo -n e;; "\\"*) echo -n b;; *) echo -n r;; esac; done; echo
shopt -s nocasematch extglob; for w in A.C AB xyz; do case $w in *.c) echo -n 1;; a@(b|c)) echo -n 2;; +([x-z])) echo -n 3;; esac; done; echo
v='#a'; x='#abc#abc'; echo "${x/$v/-} ${x/"$v"/-} ${x/'#a'/-} ${x//$v/-}"; v='%c'; echo "${x/$v/-} ${x/"$v"/-}"
### folders below folders, also without free descriptors
mkdir -p a/x/1 a/y/2 b/x/3 'c d/x/1' .h/x/1; touch a/x/1/f a/y/2/f b/x/3/g 'c d/x/1/f' .h/x/1/f a/f; ln -s a l; ln -s nowhere m; echo */*/*/f; echo */x/*; echo ./*/x/*/; echo */; echo $PWD/*/x/1/* | sed "s,$PWD,.,g"; echo */../a/*/1; echo a/*/../f*
chmod 0 b; echo */*/*; chmod 755 b; shopt -s dotglob; echo */x; shopt -s globstar; echo a/**/f **/1/; for n in 4 5 6 7; do (ulimit -n $n; echo */*/*/*); done
### names in the order of the language
touch a B b A ab aB Ab a-b a_b a.b _a -z- 1 10 2 '1 0' abcdefgh1 abcdefgh-2 ABCDEFGH1 Abcdefgh0 é e f z; for l in C C.UTF-8 en_US.UTF-8; do LC_ALL=$l; echo *; echo a* [A-B]*; done
rm é; LC_ALL=en_US.UTF-8; echo *; echo *b*
### long texts change hands
i=0; l=0123456789abcdef; while [ $i -lt 14 ]; do l=$l$l; i=$((i+1)); done; printf %s "$l" >f; x=$(cat f); y=$x; echo ${#x} ${#y} ${x:9:3}; for z in "$(cat f)" "" a; do echo ${#z}; done; f() { local q=$(cat f); echo ${#q}; x=$(cat f f)$q; }; f; echo ${#x}; (x=$(cat f); echo ${#x}); x+=$(cat f); echo ${#x}; x=$(cat f; echo; echo); echo ${#x}
readonly r=1; a[2]=$(cat f); echo ${#a[2]}; export e=$(cat f); echo ${#e}; unset e; v=$(cat f) w=$(cat f f) true; echo ${#v}${#w}; v=$(cat f) w=$(cat f f); echo ${#v} ${#w}; IFS=0; set -- $(cat f); echo $#; r=$(cat f); echo no
### functions that call themselves in a subshell, with a program as their last command
mkdir a b; f() { [ $1 -lt 4 ] && f $(($1+1)); echo "a $1"; wait; mkdir -p ./d$1; }; x=$(f 1); echo "$x"; ls; rmdir d?; (f 1); ls; rmdir d?; f 1 | cat; ls
f() { [ $1 -gt 1 ] && f $(($1-1)); rm -r ./$1; echo $? & wait $!; /bin/ls -d [0-9]; }; mkdir 1 2 3 4; x=$(f 3); echo "$x"; ls; g() { f $1; echo g; /bin/echo $1; }; mkdir 1 2 3; x=$(g 3); echo "$x"; ls
f1() { trap 'echo v' RETURN; f2; }; f2() { sh -c 'echo p'; }; x=$(f1); echo "$x"; (f1); f1 | cat; x=$(f1; :); echo "$x"; x=$(:; f1); echo "$x"
### a variable of a function that hides one of its caller
mkdir keep tmp; clean() { local dir=$1; rm -rf "./$dir"; }; work() { local -r dir=keep; clean tmp; }; work; ls; f() { local x; [ $1 = 0 ] || f $(($1-1)); echo "$1 ${x-U}"; }; x=v f 3; echo "${x-U}"
f() { export x; }; g() { x=1 f; echo "g $x"; unset x; echo "g $x"; }; x=0; g; echo $x; g() { x=1 f; local x; echo "g $x"; x=2; }; g; echo $x; g() { local x=l; x=1 f; echo "g $x"; }; x=0; g; echo $x; f() { local -r x; }; x=k f; echo $x; (x=2; echo no)
f() { local -n r=y; g; echo "f $y"; }; g() { local y=1; r=o; r+=2; echo "g $y $r"; }; y=G; f; echo $y; declare -n s=y; h() { local y=1; s=o; echo "h $y"; }; h; echo $y; f() { local -g x=in; echo $x; }; f; f() { local x=l; declare -g x=out; echo $x; }; f; echo $x; x=1 x=2 f; echo $x
### who says that a program was killed
printf 'kill -9 $$\n' > k; x=$( (sh k) ); echo $?; x=$(echo; (sh k)); echo $?; x=$( (sh k); echo a); echo $?; x=$( ( (sh k) ) ); echo $?; f() { (sh k); }; x=$(f); echo $?; x=$( (sh k; echo a) ); echo $?; ( (sh k) ); echo $?; (echo; sh k); echo $?
### subshells inside of others that outlive a signal to the shell
( ( kill $$; echo a > m1 ); echo b > m2 ); echo no
( cat < <( kill $$; echo a > m1 ); echo b > m2 ); echo no
trap 'echo "end $?"; ( (echo a); false; echo "$?" ); echo "$?"' EXIT; (exit 7); (kill -TERM $$; exit 5); echo no
### what is no number, for an integer variable
declare -i y; getopts a:b y -z; echo "on $?"
echo "$? $y $OPTIND"; f() { local -i y; getopts a:b y -a; echo in; }; f || echo or
echo $?; x=$(f; echo no); echo "$? [$x]"; declare -i d; read d <<< "1 +"; echo no
echo "$? $d"; for d in 1 "2 +" 3; do echo $d; done; echo no
echo $? $d; declare -ai l; mapfile -t l <<< "1 +"; echo no
echo $? "${l[*]}"; read -a l <<< "1 1+ 3"; echo no
echo $? "${l[*]}"; { read d; echo no; } <<< "1 +" | cat; echo $?
### what an EXIT trap sees after an expansion that ends the script
f2() { trap 'echo "t $dir ${FUNCNAME[*]} | ${BASH_SOURCE[*]##*/} | $* $#"' EXIT; local dir=tmp; set -- a b; eval 'x=5; eval "f3 q"'; }; f3() { local dir=3; f4; }; f4() { local dir=4; : "${nope?gone}"; }; f2 1 2 3
printf '%s\n' 'f() { local v=1; echo $u; }; f' > lib; echo '. ./lib' > lib2; set -u; dir=g; trap 'echo "t ${v-U} ${FUNCNAME[*]-none} $FUNCNAME | ${BASH_SOURCE[*]##*/} | ${BASH_SOURCE##*/}"' EXIT; f() { local dir=f; . ./lib2; }; f
f4() { local dir=4; : "${nope?gone}"; }; T='echo "t $dir ${FUNCNAME[*]-none} [$*]"'; set -- S1 S2; f2() { local dir=tmp; (trap "$T" EXIT; f4 q); eval '(trap "$T" EXIT; f4 q)'; x=$(trap "$T" EXIT; f4 q); echo "$x"; x=$( (trap "$T" EXIT; f4 q) ); echo "$x"; { trap "$T" EXIT; f4 q; } | cat; (trap "$T" EXIT; eval 'f4 q'); eval '(trap "$T" EXIT; eval "f4 q")'; cat <(trap "$T" EXIT; f4 q); echo "$dir $*"; }; f2 a b; echo "$*"
f4() { local dir=4; cat < ${nope?gone}; echo "f4 $? $dir"; : > ${nope?gone}; echo no; }; T='echo "t $dir ${FUNCNAME[*]-none}"'; f2() { local dir=tmp; eval '(trap "$T" EXIT; f4 q)'; (trap "$T" EXIT; f4 q); }; f2 a b
### what programs get of references, and who hears Ctrl+C
export r=tmp; e() { env | grep '^[rxy]=' | sort; echo -; }; declare -n r=x; e; x=5; e; r=y; e; for r in a b; do e; done; declare +n r; e; f() { local -n r=q; e; }; f; e; (declare -n r=in; e); e; export v=1; declare -n v; v=t; env | grep ^v=
### declare through a reference of the function's own
x=v; g() { local -n m=x; declare m=5; declare -p m x; m=6; echo "$x"; declare -a m; m[2]=q; declare -p x; }; g; declare -p x; h() { local -n m; declare -A m; declare -p m; }; h; k() { local -n m=x; declare -r m; declare -p x; }; k; x=2; echo $x; declare -n z; declare -a z; declare -p z
### traps that functions set or remove, under eval and in the DEBUG trap itself
g() { trap 'echo T' ERR; false; echo on; }; eval g || echo o; trap - ERR; g || echo o; trap - ERR; if eval 'g; false'; then :; fi; trap - ERR; echo g > lib; . ./lib || echo o; trap - ERR; eval false || echo o; x=$(eval g || echo o); echo "$x"
trap 'echo "D $BASH_COMMAND"; f' DEBUG; f() { trap - DEBUG; echo in; }; echo a; x=$(trap -p); echo "$x"; trap - DEBUG; echo b
### the first command and its DEBUG trap in eval and source
printf '%s\n' 'echo "file $?"' 'return 12' >lib
trap 'echo "debug $?"' DEBUG
false; eval 'echo "eval $?"; false'; echo "after eval $?"
false; source ./lib; echo "after source $?"
set -T
false; eval '. ./lib'; echo "after nested $?"
### DEBUG listings in nested sourced files with and without functrace
printf '%s\n' 'echo "inner $?"' 'trap -p DEBUG' 'trap -p' 'return 7' >inner
printf '%s\n' 'trap -p DEBUG' 'false' '. ./inner' 'echo "back $?"' 'trap -p DEBUG' >outer
trap ': other' USR1
trap 'echo "debug $?"' DEBUG
source ./outer; trap -p DEBUG
set -T
source ./outer; trap -p DEBUG
### DEBUG reset in a sourced file and visibility during RETURN
printf '%s\n' 'trap - DEBUG' 'return 8' >lib
trap 'echo caller' DEBUG
trap 'echo returning; trap -p DEBUG' RETURN
. ./lib; echo "after $?"; trap -p DEBUG
set -T
. ./lib; echo "after $?"; trap -p DEBUG
### DEBUG replacement in a sourced file survives a nested reset
echo 'trap - DEBUG' >inner
printf '%s\n' 'trap "echo replacement" DEBUG' '. ./inner' 'trap -p DEBUG' >outer
trap 'echo caller' DEBUG
. ./outer; trap -p DEBUG
### DEBUG listing in a file sourced by the trap itself
echo 'echo file; trap -p DEBUG' >lib
trap '. ./lib' DEBUG
echo command
trap - DEBUG
### empty input and a first assignment in eval and source
: >empty
printf '# blank\n' >blank
false; eval ''; echo "empty eval $?"
false; eval '# blank'; echo "comment $?"
false; . ./empty; echo "empty file $?"
false; source ./blank; echo "blank file $?"
false; eval 'v=$?'; echo "assignment $? value $v"
### errexit and ERR when a sourced file returns the status passed through eval
printf '%s\n' 'return "$?"' >lib
set -eET
trap 'echo "err $?"' ERR
trap 'echo "debug $?"' DEBUG
trap 'echo "exit $?"' EXIT
fail() { return 7; }
fail || eval 'source ./lib'
echo success >published
### what the RETURN trap sees of the command before `return`
f() { trap 'echo "st $?"' RETURN; false; return 3; }; f; echo "e $?"; trap - RETURN; g() { trap 'echo "st $?"' RETURN; (exit 5); return $((1+1)); }; g; echo "e $?"; trap - RETURN; printf '%s\n' "trap 'echo \"st \$?\"' RETURN" false 'return 3' > l; h() { . ./l; echo "a $?"; }; h; echo "e $?"
### names without a value behind ${!x}
f() { local r; echo "[${!r}] [${!r:-d}] ${!r+set}."; g; }; g() { echo "[${!r}]"; }; f; export s; echo "[${!s}]"; declare -n n; echo "[${!n}]"; echo no
### references to themselves
declare -n r=x; x=5; f() { local -n r=r; echo "[$r] ${#r}"; r=z; echo "[$r]"; read r <<< k; }; f 2>/dev/null; declare -p r x; q=U; g() { local -gn q=q; echo "in $?"; }; g 2>/dev/null; exec 2>/dev/null; echo "[$q]"; q=4; echo no
echo "$?"; h() { local -r a=1; declare -n a=z; echo "$?"; declare -p a; }; h 2>/dev/null; shopt -s localvar_inherit; i() { local -n m=x; j; echo "$x"; }; j() { local m; echo "$m"; m=in; }; i
### where a POSIX script ends, and what its EXIT trap sees there
f() { local a=1; trap 'echo "[$a] $# $1"' EXIT; eval "$2"; echo no; }; set -o posix; a=2; for c in 'unset -x' 'export 1a=3' '. ./nofile' ': > ./' 'exec > ./' 'readonly q=1; for q in 1; do :; done' 'for 1x in 1; do :; done' 'shift 5'; do for e in '' 'set -e; '; do bash -c "$(declare -f f); set -o posix; a=2; ${e}g() { local a=1; trap 'echo \"[\$a] \$# \$1\"' EXIT; $c; echo no; }; g 9" 2>/dev/null; echo "$?"; done; done
### a DEBUG trap that a DEBUG trap sets
f() { trap 'echo b' DEBUG; }; trap 'echo a; f; echo c' DEBUG; echo x; echo y
### subshells that begin in the EXIT trap
trap '(trap "echo in; exit 5" EXIT); echo $?; x=$(trap "echo in" EXIT); echo "[$x]"; x=$( (trap "echo in" EXIT) ); echo "[$x]"; { trap "echo c" EXIT; } | cat; (trap "echo d" EXIT) & wait; (false; exit); echo $?; x=$(false; exit); echo $?; f' EXIT; f() { local d; d=$(g; echo s); echo "$d"; }; g() { (trap 'echo more' EXIT; echo in); }; exit 4
### a read-only name behind ${x:=..}, a list for the other kind of array, and an element before the first
readonly x=; f() { : ${x:=k}; }; f & wait $!; echo $?; f | cat; echo "${PIPESTATUS[*]}"; (f); echo $?; : ${x:=k} & wait $!; echo $?; y=$(f); echo $?; m[1]=1; g() { declare -gA m=([k]=2); echo "$?"; }; g 2>/dev/null; a[-9]=1
echo $?; declare -p a; b=3; b[-9]=1
declare -p b; h() { trap 'echo "st $?"' ERR; [ $1 = 1 ] && h 2; }; if eval 'h 1'; then echo y; else echo n; fi
### the RETURN trap while the DEBUG trap runs
set -T; p() { echo "[$1]"; }; trap 'echo r' RETURN; p a; trap 'p v' DEBUG; echo x; p b; trap - DEBUG; p c; echo 'echo l' > l; trap '. ./l' DEBUG; echo y
### command substitution has its own stdout when comparing descriptors
{ x=$([ /dev/stdout -ef /dev/stderr ]; echo $?); y=$([[ /dev/fd/1 -ef /dev/fd/2 ]]; echo $?); z=$(test /proc/self/fd/1 -ef /proc/self/fd/2; echo $?); echo "$x $y $z"; } 2>&1
### backticks inside a quoted default preserve escaped quotes
unset x; printf '<%s>\n' "${x:-`echo \"a b\"`}"; set -o posix; printf '<%s>\n' "${x:-`echo \"a b\"`}"
### readonly assignment with redirection exits in posix mode
set -o posix; readonly x; x=2 2>/dev/null; echo should-not-run
