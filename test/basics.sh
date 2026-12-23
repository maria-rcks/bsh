### words
echo a   b "c  d" 'e  f' g\ h
echo "a\"b" 'a"b' a\"b $'a\tb\x41' ""x""
echo ~ ~/x a~ "~"
### variables
x=5; y=$x$x; z="$y z"; echo $x ${y} "$z" [$nope]
x=; echo "[${x-a}] [${x:-b}] [${n-c}] [${x+d}] [${n+e}]"
echo ${n:=assigned} $n ${#n} ${#x}
### strip
p=/usr/lib/a.tar.gz; echo ${p##*/} ${p#*/} ${p%.*} ${p%%.*} ${p%/*} ${p#/usr} ${p%zzz}
### replace
x="a b a b"; echo "${x/a/X}" "${x//a/X}" "${x/#a/Y}" "${x/%b/Z}" "${x// /}" "${x//[ab]/<&>}"
### substring
x=abcdef; echo ${x:2} ${x:1:3} ${x: -2} ${x:0:-1} ${x:10} ${x: -3:2}
### case
x=hello; echo ${x^} ${x^^} ${x^^[lo]}; y=HeLLo; echo ${y,} ${y,,}
### arithmetic
echo $((1+2*3)) $(( (1+2)*3 )) $((7/2)) $((-7%3)) $((2**10)) $((1<<4|1)) $((!0)) $((~0)) $((5>3?10:20)) $((0x1f)) $((010)) $((2#101))
i=5; echo $((i++)) $i $((++i)) $((i+=3)) $((i*=2)) $i; ((i==20)) && echo yes; ((i-20)) || echo zero
x=3; echo $(($x+1)) $((x*x)); y="1+2"; echo $((y*3)) $(($y*3))
### arithmetic errors
echo $((1/0)); echo after
echo next
### arithmetic errors 2
echo $((1+)); echo $((a b))
echo $((08))
echo $((3x))
let "1=2"; echo $?
### lists and tests
true && echo a || echo b; false && echo a || echo b; ! true; echo $?
[ a = a ] && [ 3 -gt 2 ] && [ -d / ] && echo ok; [ x ] ; echo $?; [ ]; echo $?
[ 1 -eq a ]; echo $?; [ a b c ]; echo $?; [ a b ]; echo $?; [ 1 = 1; echo $?
test ! -e /nope -a -d /; echo $?
### if while until
if false; then echo 1; elif true; then echo 2; else echo 3; fi
i=0; while [ $i -lt 3 ]; do echo $i; i=$((i+1)); done; until [ $i = 0 ]; do i=$((i-1)); done; echo $i
while true; do while true; do break 2; done; echo no; done; echo out
for i in 1 2 3 4; do [ $i = 2 ] && continue; [ $i = 4 ] && break; echo $i; done
### for forms
for i; do echo no; done; set -- a "b c"; for i; do echo "$i"; done; for i in; do echo no; done; echo $?
for ((i=0,j=9;i<3;i++,j--)); do echo $i $j; done
for i in {1..3} {a..c} x{1,2}y {01..03} {3..1} {1..10..4}; do printf '%s ' $i; done; echo
### case statement
for x in apple banana "c d" "" '*'; do case $x in a*) echo A;; b?n*|zz) echo B;; "c d") echo C;; '*') echo star;; "") echo empty;; esac; done
case a in a) echo 1;& b) echo 2;; c) echo 3;; esac; case a in a) echo 1;;& *) echo 2;; esac
### functions
f() { echo "$# $1 $@"; return 3; }; f a "b c"; echo $?
g() { local x=1; h; echo $x; }; h() { x=2; }; x=0; g; echo $x
function k { echo k $1; }; k 1
r() { if [ $1 -gt 0 ]; then echo $1; r $(($1-1)); fi; }; r 3
### quoting of parameters
set -- "a b" c ""; for i in "$@"; do echo "[$i]"; done; for i in $@; do echo "[$i]"; done; for i in "$*"; do echo "[$i]"; done
IFS=,; echo "$*"; set -- $*; echo $#; IFS=; echo "$*" $*
for i in "x$@y"; do echo "<$i>"; done
### field splitting
x="  a  b  "; set -- $x; echo $#; IFS=:; x=a::b:; set -- $x; echo $#; for i; do echo "[$i]"; done
IFS=" :"; x="a : b::c "; set -- $x; echo $#
unset IFS; x=$(printf 'a\nb'); echo $x; echo "$x"
### substitution
x=$(echo hi; echo there); echo "$x"; echo $(echo $(echo deep)) `echo old \`echo nested\``
x=$(false); echo $?; x=$(exit 3) ; echo $?; echo $(echo a; exit 2) $?
v=1; x=$(v=2; echo $v); echo $x $v; f() { v=9; echo in; }; x=$(f); echo $x $v; (v=5; echo $v); echo $v
### substitution with a program
x=$(/bin/echo a; echo b; /bin/echo c); echo $x; x=$(ls /nope 2>&1); echo "$x"; x=$(echo e >&2) 2>/dev/null; echo "[$x]"
x=$(cat <<E
in a doc
E
); echo "$x"
### pipelines
echo hello | cat; echo a b | { read x y; echo $y; }; echo hi | tr a-z A-Z | cat
seq 5 | while read i; do echo $((i*2)); done | tail -2
false | true; echo $?; true | false; echo $? ${PIPESTATUS[@]}; set -o pipefail; false | true; echo $?
### redirections
echo a >f; echo b >>f; cat f; cat <f; echo err >&2; { echo o; echo e >&2; } 2>g; cat g; echo x 2>&1 >h; cat h
ls /nope 2>/dev/null; echo $?; cat </nope; echo $?; echo hi >/nope/x; echo $?
exec 3>t; echo three >&3; exec 3>&-; cat t; echo closed >&3; echo $?
while read l; do echo "<$l>"; done <f
### here-documents
x=val; cat <<E
a $x ${x}s $((1+1)) $(echo sub) \$x \\ "q" 'q'
E
cat <<'E'
a $x `z`
E
cat <<-E
	tabbed
	E
cat <<<"here $x"; cat <<A; cat <<B
first
A
second
B
### errexit
set -e; false || true; if false; then :; fi; ! true; echo still; (false); echo no
### errexit in functions
set -e; f() { false; echo in; }; f || echo caught; f; echo no
### nounset
set -u; echo ${x-ok}; echo $x; echo no
### exit codes
(exit 5); echo $?; nosuchcommand; echo $?; /; echo $?; ./nofile; echo $?; sh -c 'kill -9 $$'; echo $?
### exit
trap 'echo bye $?' EXIT; echo a; exit 4
### traps
trap 'echo got' USR1; kill -USR1 $$; echo after; trap - USR1; trap; trap 'echo e' ERR; false; true; trap 'x' INT; trap -p INT
### subshell state
x=1; (x=2; cd /; pwd; set -f; echo *); echo $x; pwd | grep -c /; echo ~+ | grep -c w
### eval
eval 'x=1; echo $x'; eval "echo a" b; y='echo "q  q"'; eval $y; eval false; echo $?; eval 'exit 3'
### globbing
mkdir d; touch d/a.c d/b.c d/.h c.txt "s p"; echo *; echo d/*; echo d/.*; echo *.zz; echo "*"; echo d/[ab].c d/[!a].c; echo */; echo ?.txt; x='*.txt'; echo $x "$x"
### arrays
a=(1 "2 3" 4); echo ${a[1]} ${#a[@]} "${a[@]}"; a[5]=x; echo "${!a[@]}"; a+=(y); echo ${a[6]} ${a[-1]}; unset 'a[1]'; echo "${a[@]}" ${#a[@]}; for i in "${a[@]:1:2}"; do echo "[$i]"; done
b=("${a[@]/x/X}"); echo ${b[*]}; echo ${a} "${a[*]}"; c=([3]=c [1]=a); echo ${!c[@]} ${c[@]}
### associative arrays
declare -A m=([a]=1 ["b c"]=2); m[z]=3; echo ${m[a]} "${m[b c]}" ${#m[@]}; for k in "${!m[@]}"; do echo "$k=${m[$k]}"; done; unset "m[a]"; echo ${m[a]-gone}
### read
printf 'a b c\n  x  y  \nq\\ r s\nlast' >f; while read x y; do echo "[$x][$y]"; done <f; echo "[$x]"
while IFS= read -r l; do echo "[$l]"; done <f
echo a:b:c | { IFS=: read x y; echo "$x|$y"; }; read -a r <<<"1 2 3"; echo ${r[2]}; read -n 2 z <<<abc; echo $z; echo q | { read; echo $REPLY; }
### printf
printf '%s-%d-%05d|%-5s|%5s|%x|%o|%c|%%\n' a 1 42 ab cd 255 8 xyz; printf '%s\n' a b c; printf '%b' 'a\tb\n'; printf '%.2f %e\n' 3.14159 100; printf '%q\n' "a b" "it's" ''; printf '%d\n' 0x10 "'a"; printf '%d\n' abc; echo $?
### cond
[[ a == a && b != c ]] && echo 1; [[ abc == a* ]] && echo 2; [[ abc == "a*" ]] || echo 3; [[ abc =~ ^a(b)(.)$ ]] && echo ${BASH_REMATCH[@]}; [[ -z "" && -n x ]] && echo 4; [[ 2 -lt 10 ]] && echo 5; [[ b > a ]] && echo 6; [[ ! ( a == b || c == d ) ]] && echo 7
### background
sleep 0.05 & wait; echo $?; (exit 7) & wait $!; echo $?; { echo bg; } & wait
### process substitution
cat <(echo a) <(echo b); while read l; do echo "<$l>"; done < <(printf '1\n2\n'); echo x > >(cat); sleep 0.05
### set and shift
set -- a b c d; shift; echo $1 $#; shift 2; echo $1 $#; shift 5; echo $? $#; set -- ; echo $#
### export
x=1; export x; y=2; sh -c 'echo $x$y'; z=3 sh -c 'echo $z'; echo "[$z]"; export -n x; sh -c 'echo [$x]'; readonly q=1; q=2; echo no
### declare
declare -i n=3+4; echo $n; n=n*2; echo $n; declare -r c=5; declare -x e=6; declare -p n c e; declare -a arr=(1 2); declare -p arr; declare -l low=ABC; echo $low
### xtrace
set -x; x=1; echo $x "a b" ''; [ a = a ]; [[ a == a ]]; for i in 1 2; do :; done; ((1+1)); set +x
### time format
TIMEFORMAT='t'; time true; echo $?
### command lookup
type cd; type -t ls; type nosuch; command -v echo; command -v if; command echo hi; f() { :; }; type -t f; unset -f f; type -t f; echo $?
### local array
f() { local a=(1 2 3); a[1]=x; echo "${a[@]}"; }; a=(z); f; echo "${a[@]}"
### nameref
f() { local -n r=$1; r=new; r+=er; }; v=old; f v; echo $v; declare -n q=v; echo $q; q=5; echo $v ${!q}
### getopts
set -- -a -b val -c rest; while getopts ab:c o; do echo "$o ${OPTARG-none} $OPTIND"; done; shift $((OPTIND-1)); echo $1; getopts x o -z; echo $? $o
### indirection
a=b; b=c; echo ${!a}; x=(1 2); r='x[1]'; echo ${!r}; pre1=1; pre2=2; echo ${!pre*}
### quoting transformation
x="it's a"; echo ${x@Q}; y=$'a\nb'; echo ${y@Q}; echo ${x@U} ${x@a}
