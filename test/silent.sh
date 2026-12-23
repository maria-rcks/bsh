# Cases where bsh once gave another result than bash without saying so.

### umask takes one mode
umask 022; umask u=, g+, o-; echo $?; umask; umask 077 022; echo $?; umask; umask -S 022 1; echo $?; umask

### pushd and popd with too many folders
cd /; pushd . . >/dev/null; echo $?; pushd /usr /tmp >/dev/null; echo $?; pwd; dirs

### quotes in the word of an expansion inside double quotes
echo "${v-'}'}"; echo "${v-'a b'}"; echo "${v-'}'x}y"; echo "${v:-'$HOME'}" | wc -l; x=1; echo "${x+'}'}"; echo "${v-"}"}"; echo "${v-\}}"
cat <<E
${v-'}'} ${v-'a'}
E

### one lone quote there
echo "${v-it's}"; echo "end'"

### quotes in patterns inside double quotes
x="a'b}c"; echo "${x#a\'}"; echo "${x%'}c'}"; echo "${x%"}c"}"; echo "${x/'}'/-}"; echo "${x/\'/-}"

### bracket patterns from a variable
s='ab^cd^]'; p='[^]]'; echo "${s//$p/z}" ${s//$p/z}; echo ${s//[^]]/z}; p='[]]'; echo "${s//$p/z}"; p='[^^]'; echo "${s//$p/z}"; p='[]^]'; echo "${s//$p/z}"; [[ a == [^]] ]]; echo $?; p='[^]]'; [[ a == $p ]]; echo $?; case a in $p) echo y;; *) echo n;; esac; echo "${s#$p}" "${s%%$p*}"

### ${s//$p/} with other brackets
s='a]b[c-d\e'; for p in '[^a]]' '[a]]' '[]' '[^]' '[[]' '[^[]' '[\]]' '[^\]]' '[a-]' '[^a-]' '[]-a]'; do echo "$p ${s//$p/_}"; done

### $_ after assignments and subshells
: foo; echo "[$_]"; s=bar; echo "[$_]"; declare s=bar; echo "[$_]"; a=(1 2); echo "[$_]"; declare a=(1 2); echo "[$_]"; declare -g d=(1 2); echo "[$_]"; export e=1; echo "[$_]"; a[1]=3; echo "[$_]"; x=$(echo in); echo "[$_]"

### $_ around subshells, pipelines, functions and loops
: one; (: two); echo "[$_]"; : one | : two; echo "[$_]"; f() { : in; }; f arg; echo "[$_]"; { : three; }; echo "[$_]"; for i in a b; do :; done; echo "[$_]"; if true x; then :; fi; echo "[$_]"; [[ a == a ]]; echo "[$_]"; ((1)); echo "[$_]"; case x in x) ;; esac; echo "[$_]"; echo z >/dev/null; echo "[$_]"

### $_ and programs
/bin/echo a b; echo "[$_]"; /bin/true; echo "[$_]"; nosuch q; echo "[$_]"; env | grep '^_='

### tilde in lists
HOME=/h; declare -A a=([x]=~ [y]=~:~ [~]=k); echo "${a[x]}" "${a[y]}" "${!a[@]}"; declare -A c; c=([x]=~ [y]=z:~); echo "${c[x]}" "${c[y]}"; b=(~ [3]=~ [4]=a:~ x=~); echo "${b[@]}"; declare -A d; d[q]=~; echo "${d[q]}"; d+=([r]=~/x); echo "${d[r]}"; declare -a e=([1]=~); echo "${e[1]}"

### a long date
printf '%(%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y)T\n' 0 | wc -c; printf '%(%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y%Y)T\n' 0 | wc -c

### a subscript is worked out once
a=([0]=1 [1]=X [2]=3 [3]=Y); a[a[0]+=1]+=X; declare -p a; i=0; b[i++]+=x; b[i++]+=y; echo $i; declare -p b; i=0; c[i++]=x; ((c[i++]+=5)); echo $i; declare -p c; i=0; read d[i++] <<< v; echo $i; printf -v d[i++] w; echo $i; i=0; echo ${c[i++]:=5}; echo $i; unset c[i++]; echo $i; let 'c[i++]++'; echo $i

### readonly and export with a subscript
readonly b[7]=8; echo $?; export a[7]=8; echo $?; echo "${a[7]}${b[7]}"; b[7]=1; echo "${b[7]}"

### readonly -a without a value
readonly -a r; readonly -A s; readonly -a t=(1); declare -p r s t; declare -ar u; declare -p u

### a special builtin as a function in posix mode
set -o posix
eval 'echo hi'
eval() { echo func; }
echo after

### unset of an element of something else
declare u; unset -v 'u[1]'; echo $?; s=x; unset 's[1]'; echo $?; unset 's[0]'; echo $? "${s-gone}"; unset 'nothing[2]'; echo $?

### a reference that becomes an array
typeset -n r; r=(x y); echo "$r"; declare -p r

### $'\c' and a quote
echo $'\cA' | od -c | head -1
echo -n $'\c'' | od -c

### indirection through nothing
echo "u=${!u-default}"; echo $?
echo "u=${!u}"; echo $?
x=; echo "x=${!x-d}"; echo $?
x=nope; echo "x=${!x-d}"

### empty subscripts
a=(1 2 3); a[]=42; echo $?; echo ${a[@]}; echo ${a[]}; echo $?; echo "${#a[]}"; echo $?

### getopts with a bad name
set -- -c foo -h; getopts 'hc:' opt-; echo $? $OPTARG $OPTIND

### ranges between capital and small letters
echo {a..C}
echo end

### * with no IFS and empty parameters
set -- "" ""; IFS=; echo "1${*-m}"; echo "2${*+p}"; echo "3${*:-m}"; echo "4${*:+p}"; echo 5${*:-m}; echo 6${*:+p}; echo "7${@:-m}"; echo "8${@:+p}"; set -- ""; echo "9${*:-m}"; echo "a${*:+p}"; echo "b${@:-m}"
unset IFS; set -- "" ""; echo "c${*:-m}"; echo "d${@:+p}"; set -- ""; echo "e${*:-m}"; a=(""); echo "f${a[*]:-m}" "g${a[@]:-m}"; a=("" ""); echo "h${a[*]:-m}" "i${a[@]:-m}"; IFS=; echo "j${a[*]:-m}" "k${a[@]:-m}"

### arithmetic with quotes
for ((i = '3'; i < '5'; ++i)); do echo $i; done
for ((i = "3"; i < "5"; ++i)); do echo $i; done
echo $(( "3" + 4 ))
echo $(( '3' + 4 ))
echo next
(( '1' )); echo $?
let "x = '3'"; echo $? $x

### a signal while a program runs
sh -c 'sleep 0.1; kill -USR1 $PPID' & trap 'echo usr1' USR1; sleep 0.3; echo $?
trap 'echo usr2' USR2; sh -c 'sleep 0.1; kill -USR2 $PPID' & wait; echo $?; wait; echo $?

### declare lists a reference by its name
v=1; declare -n nn=v; declare | grep ^nn; declare -p nn; set | grep ^nn

### an element that is read and written in arithmetic
a=(1 2 3); i=0; (( a[i++] = 9, a[i++]++, --a[i++] )); echo $i "${a[@]}"; i=0; : $(( a[i++] *= 2 )); echo $i "${a[@]}"
declare -A m; i=0; m[$((i++))]+=x; m[k$((i++))]+=y; echo $i; declare -p m; (( m[$((i++))] += 2 )); echo $i; declare -p m
i=0; (( a[i++] += a[i++] )); echo $i "${a[@]}"; (( a[a[1]=0] += a[2] )); echo "${a[@]}"

### a subscript with a value for declare -r
declare -r d[2]=5; echo $?; declare -p d; declare -x e[1]=2; declare -p e

### references to nothing yet
typeset -n t; t=(x y); t[1]=5; declare -p t
declare -n k; k+=(1); declare -p k
declare -n m; m[2]=5; declare -p m

### one empty element through a reference
a=("") b=("" ""); for r in 'a[@]' 'a[*]' 'b[@]' 'b[*]'; do echo "$r|${!r:-m}|${!r-m}|${!r:+p}|${!r+p}|"; done; IFS=; for r in 'a[@]' 'b[*]' @ '*'; do set -- "" ""; echo "$r|${!r:-m}|${!r:+p}|"; done

### $! is the program, also when its name comes from a variable
p=sleep; $p 5 & kill $!; wait $!; echo $?; pgrep -P $$ -x sleep; "$p" 5 | cat & wait -n 2>/dev/null & (exec sleep 5) & kill $!; wait $!; echo $?; pkill -P $$ 2>/dev/null; echo end
p=true; $p & wait $!; echo $?; p=nosuch; $p & wait $!; echo $?; p=echo; $p a b & wait $!; echo $?; f() { echo f; return 3; }; p=f; $p & wait $!; echo $?

### a signal during the last command
bash -c "echo \$PPID" >/dev/null; (trap 'echo got' USR1; sh -c 'kill -USR1 $PPID') | cat
trap 'echo last; exit 4' USR2; sh -c 'kill -USR2 $PPID'

### a list for one element
a=(1 2); a[0]=(3 4); echo "status=$?" "${a[@]}"
a[-1]+=(4 5)
echo "status=$?" "${a[@]}"

### ${!#x} is nothing
echo ${!#x}; echo a
echo ${!#}; echo b

### the ERR trap and pipelines
trap 'echo "e $LINENO"' ERR
false | false
{ echo p; false; } | false

true | false
(false) | (false)
true | (false)
(false) | true
{ false; } | { false; }
echo 4; (false; false)
f() { false; }; f | f
x=$(false)
false & wait
! (false)

### the DEBUG trap of for (( ))
trap 'echo "[$LINENO]"' DEBUG
for (( i=3 ; i < 5; ++i )); do
  echo i=$i
done

### a quoted subscript of something that is no array
declare u; unset -v 'u["key"]'; echo $?; a=(one two); unset -v 'a[1]'; echo $?; declare -p a

### a mistake inside a list costs only its line
arr=(a (b) c); echo same
echo next $? ${arr[0]}
declare arr=(b|c)
echo d $?
eval 'arr=(b & c); echo b'; echo $?

### caller, logout and BASH_ARGV0 at the top
caller; echo $?; caller 0; echo $?; logout; echo $?; BASH_ARGV0=zz; echo $0 $BASH_ARGV0

### ${@@A}
set -- p 'q r'; echo "${@@A}" ${*@A}; set --; echo "[${@@A}]"

### declare -p and -n with a list
declare -r -p n=(~ 2 z); declare -p n; a=(1); declare -n a; echo $?; declare -p a

### unset of all elements, and of a name with a subscript as a reference
a=(1 2); unset 'a[@]'; declare -p a; a+=(3); declare -p a; b=(1 2); unset -n 'b[0]'; declare -p b

### the variable of a loop is a reference
x=foo y=bar; declare -n r=x; for r in x y; do echo $r; done; declare -p r x

### writing through a reference to one element
a=(1 2 3); declare -n r='a[1]'; r+=z; declare -p a; r=5; ((r+=2)); declare -p a; r=(1 2); echo $?; r[0]=1; echo $?; unset r; declare -p a; declare -A m=([k]=v); declare -n q='m[k]'; q+=w; declare -p m; unset q; declare -p m

### %c of nothing
printf '%c|%5c|%-3c|' '' '' | od -c

### options that export and readonly don't have
export -t x=1; echo $?; readonly -g y=1; echo $?; declare -p x y

### a trap that is due before a pipeline or subshell
trap 'echo usr; x=9' USR1; kill -USR1 $$; echo after | cat; echo $x; x=1; kill -USR1 $$; (echo sub); echo $x; x=1; y=$(kill -USR1 $$; echo in); echo "$x $y"

### ERR and DEBUG traps set in a function
f() { trap 'echo err $LINENO' ERR; false; g; }; g() { false; :; }; f; false; g; h() { false; :; }; h; trap - ERR; false
k() { trap 'echo dbg' DEBUG; :; m; }; m() { :; }; k; :; m

### slices with a negative length
a=(x); echo "[${a[@]:1:-1}]"; b=(); echo "[${b[@]:0:-1}]"; a=(x y z)
echo "[${a[@]:0:-1}]"; echo $?
set -- p q; echo "[${@:3:-1}]"; echo "[${@:1:-1}]"; echo $?

### pairs of an associative array
declare -A m=([k]=v [j]="a b"); echo "[${m[@]@K}]"; a=(x y); echo "[${a[@]@K}]"

### braces inside $( ) where braces mean nothing outside
[[ $(echo {a,b}) == "a b" ]]; echo $?; cat <<< "$(echo {1..3})"; cat <<< $(echo {1..3}); cat <<< {a,b}; [[ {a,b} == "{a,b}" ]]; echo $?
case $(echo {a,b}) in "a b") echo y;; $(echo {c,d})) echo z;; esac; case {a,b} in {a,b}) echo {x,y};; esac; [[ `echo {a,b}` == "a b" ]]; echo $?; echo x{1,2}$(echo {a,b}); a=($(echo {a,b})); echo ${#a[@]}

### += in a list looks at the old elements
declare -A m=([z]=9); m=([z]+=2); echo "${m[z]}"; m=([z]=1 [z]+=2); echo "${m[z]}"; m=([y]+=5); declare -p m
a=(x y); a=([1]+=z [0]+=q); declare -p a; a=([1]=k [1]+=z); declare -p a

### too many arguments end the line
shift 1 2; echo no
echo $?; shift x; echo no2
f() { return 1 2; echo no3; }; f; echo $?
echo $?; for i in 1; do break 1 2; echo no4; done; echo $?
exit 1 2; echo $?
echo end

### wrong numbers in a list
declare -i y=(é 2 z); echo no
echo $? "${y[@]}"; f() { local -i q=("a b"); echo no; }; f; echo no
declare -ai v; v=(1+1 "x y"); echo no
echo $?

### read -n and escapes
read -N 4 x <<< 'a\\ b\c'; echo "[$x]"; read -n 4 x <<< 'a\\ b\c'; echo "[$x]"; read -n 3 x <<< $'a\\\nbcd'; echo "[$x]"; read -rn 3 x <<< 'a\b'; echo "[$x]"

### unset -n of something that is no reference
m=1; unset -n m; echo "[$m]"; declare -n r=m; unset -n r; echo "[$r][$m]"; unset -n nothing; echo $?

### the level of a subshell in <( )
cat <(echo $BASH_SUBSHELL); echo a | cat <(echo $BASH_SUBSHELL); (cat <(echo $BASH_SUBSHELL))

### small things from random scripts
printf -v x 'a%cb' ''; echo "[$x]"; f() { trap 'echo ret' RETURN; echo $((1/0)); }
f; f
cat f 2>/dev/null | cat; type cat; hash 2>&1; declare -A m=([""]=1 [z]=2); echo ${#m[@]}; g() { trap 'echo err' ERR; return 3; }; g; echo $?; trap - ERR; h() { local -n u=2; declare -p u; }; h

### a caller's local variable is unset and made anew
up() { unset -v "$1"; eval $1=\"\$2\"; }
g1() { local cur= i; cur=x; local "$1" && up $1 val; }
f1() { local cur; g1 cur; echo "1 [$cur]"; }; f1
g2() { local cur=y; up cur val; echo "in [$cur]"; }
f2() { local cur=o; g2; echo "2 [$cur]"; }; cur=glob; f2; echo "[$cur]"
g3() { local a=1; local a; echo "3 [$a]"; local a=2; unset a; echo "[${a-unset}]"; a=5; }; a=g; g3; echo "[$a]"
g4() { unset v; echo "4 [${v-unset}]"; v=n; }; f4() { local v=l; g4; echo "[$v]"; }; v=top; f4; echo "[$v]"
f5() { local w=(1 2); up5; echo "5 ${w[*]}"; }; up5() { unset -v w; eval 'w=("a b" c)'; }; w=x; f5; echo "${w[*]}"
h() { local -a words=(p q); local words cword; up6; }; up6() { unset -v words; eval 'words=(r s t)'; }; f6() { local words cword; h; echo "6 ${words[*]}"; }; f6
r1() { local "$1" && up "$1" "$2"; }; f7() { local z q=1; r1 z zz; r1 q qq; echo "7 $z $q"; }; f7; echo "[${z-}${q-}]"
k() { while [ $# -gt 0 ]; do unset -v "$1"; eval $1=up; shift; done; }; f8() { local m n; j8; echo "8 $m $n"; }; j8() { local m=1 n=2 o; local m n; k m n; }; f8

### the same in subshells
up() { unset -v "$1"; eval $1=\"\$2\"; }
f() { local a=l; g; echo "f [$a]"; }; g() { local a=i; (up a sub; echo "sub [$a]"); echo "g [$a]"; x=$(up a in; echo "$a"); echo "$x [$a]"; up a new; echo "g2 [$a]"; (up a deep; echo "[$a]"); echo "[$a]"; }; a=top; f; echo "[$a]"
h() { unset a; a=5; echo "h $a"; }; a=1 h; echo "[$a]"; (a=2 h; echo "[$a]"); echo "[$a]"; k() { local a=3; h; echo "k $a"; }; k; echo "[$a]"; (k; echo "[$a]"); echo "[$a]"

### set -e and errors that only end the line
set -e
echo $((1/0))
echo a $?; x=abc; echo ${x:0:-9}
echo b $?; a[1/0]=3
echo c $?; shift 1 2
echo d $?; f() { echo $((1/0)); echo in; }; f
echo e $?; declare -i q="a b"
echo f $?; printf -v 'a[1/0]' x
echo g $?; readonly r=1; r=2
echo h

### a bad substitution with set -e
set -e
echo ${a b}
echo no

### words of redirections belong to the program
n=1; cat <<< $((n+=1)); echo $n; read x <<< $((n+=1)); echo $n; /bin/echo ${u:=5} >/dev/null; echo $u; /bin/true >${w:=out}; echo "[$w]"; : >${w:=out}; echo "[$w]"; f() { cat; }; f <<< $((n+=1)); echo $n; { cat; } <<< $((n+=1)); echo $n
cat <<< ${nope?bad}; echo "rc $?"; /bin/true > $((1/0)); echo "rc $?"
echo "rc $?"

### the status that stages and subshells see and leave
(exit 4); echo "${PIPESTATUS[@]}"; echo $((1/0))
echo "${PIPESTATUS[@]} $?"; (exit 3); echo $? | echo $?; (exit 3); : | : | echo $?; (exit 5); cat <(echo $?); (exit 6); { echo $?; } | cat; ! false & wait $!; echo $?

### 1<> inside $( )
printf 'abcdef\n' > f; x=$(echo c 1<>f); echo "[$x]"; cat f; (echo c 1<>f); cat f; x=$(cat <(echo d 1<>f)); echo "$x"; cat f; x=`echo e 1<>f`; echo "[$x]"; cat f

### two signs in a row
n=9 c=3; echo $((7---c)) $c; echo $((n-----c)) $n $c; echo $((7- -5)) $((7--5)) $((7++5)) $((n+ ++c)) $(((1)---c)) $((31 - 7---c|10))
echo $((7--c)); echo $c

### the RETURN trap
. ./nofile; f() { trap 'echo ret' RETURN; x=$(echo ':' >s; source ./s; echo $?); echo "$x"; . ./nofile; }; f; echo ':' >s; . ./s; echo $?

### lists for associative arrays
touch x1 x2; declare -A m; m=(x* v); declare -p m; e=; a=(["$e"]=1 [z]=2); declare -p a; typeset -a -A both; echo $?

### read stops at a name it can't set
readonly y=1; read x y z <<< "a b c"; echo "$? $x $y [$z]"; read -t 1 x <<< 'a\'; echo "$? $x"; read -t 1 x <<< 'a\ b c'; echo "$? $x"

### %1 as a command, cd to nothing, @A of an empty array
%1; echo $?; eval '%x y'; echo $?; cd /; cd ""; echo $OLDPWD; mapfile -t a </dev/null; echo "${a[@]@A}"; BASH_ARGV0=zz; echo "${BASH_SOURCE[0]##*/}"

### failglob with set -e
set -e; shopt -s failglob
for i in a b; do echo nope*; done
echo no

### an error inside [[ ]] and case, and slices after it
x=abc; [[ a != ${x:1:-9} ]]; echo same
echo "rc $?" "${x: -1}"; case ${x:1:-9} in a) echo a;; esac; echo same
echo "rc $?" "${x: -2:1}"; (set -u; [[ a == ${x:nope} ]]); echo "rc $?" "${x: -1}"; [[ a =~ ${x:1:-9} ]]; echo same
echo "rc $?" "${x: -1}"; echo ${x#a${x:1:-9}}; echo same
echo "rc $?" "${x: -1}"; echo ${x/b/${x:1:-9}} ${x%$((1/0))*}; echo same
echo "rc $?" "${x: -1}"; echo ${x//$((1/0))/c}; echo same
echo "rc $?" ${x^^[a-$((1/0))]}; echo same
echo "rc $?" "${x: -1}"

### backquotes are read when they run
shopt -s extglob; touch a.c b.h; y=`echo !(a*)`; echo "[$y]"; f() { echo `echo @(a|b).?`; }; f
if false; then x=`echo (`; fi; echo "rc $?"
x=`echo hi; echo (; echo ho`; echo "rc $? [$x]"
echo "`(`" b `)` c; echo "rc $?"; x=`echo "\`fi\`"`; echo "[$x]"

### a mistake in backquotes and what was before it
f() {
  local a
  a=`echo one
  if x`
  echo "rc $? [$a]"
}
f
cat <<X
`fi` b
X
eval 'x=`fi`; echo "rc $?"'
set -e; x=`fi`; echo no

### aliases in backquotes
alias z='echo Z'; shopt -s expand_aliases
y=`z 1`; echo "[$y]"; y="a `z 2`"; echo "[$y]"
y=$(z 1); echo "[$y]"

### set -u in subscripts and conditions ends the shell with 1
(set -u; a[nope]=1; echo no); echo "rc $?"; (set -u; a=(1); a[nope]+=1; echo no); echo "rc $?"; (set -u; printf -v 'a[nope]' x; echo no); echo "rc $?"; (set -u; declare 'a[nope]=1'; echo no); echo "rc $?"
(set -u; [[ nope -eq 1 ]]; echo no); echo "rc $?"; (set -u; for ((i=nope;i<1;i++)); do :; done; echo no); echo "rc $?"; (set -u; declare -i q=nope; echo no); echo "rc $?"; (set -u; a=(1 2); echo "${a[@]:nope}"; echo no); echo "rc $?"
x=$(set -u; a=([nope]=1 [b]=2); echo no); echo "rc $?"; trap 'echo bye $?' EXIT; set -u; a=([$nope]=1); echo no

### a read-only element ends the shell under set -e
f() { local -r a[1]=5; echo "rc $?"; declare -p a; }; f; declare -r b[1]=2; declare -p b
(set -e; h() { local -r i[1]=2; echo in; }; h || echo or; echo out); echo "rc $?"

### read with a backslash and another delimiter
read -d : x y <<< '\'; echo "$? [$x][$y]"; printf 'a\\\nb:c' | { read -d : x; echo "$? [$x]"; }; printf 'a\\:b:c' | { read -d : x; echo "$? [$x]"; }; printf 'a\\:b:c' | { read -r -d : x; echo "$? [$x]"; }

### break in $( ) counts the loops around it
for i in $(while :; do break 2; done; echo x); do echo $i; done
for j in 1 2; do for i in $(while :; do break 2; echo n; done; echo x) y; do echo $i; done; x=$(break; echo c); echo "[$x]"; (while :; do break 2; done; echo d); done

### trap -p lists the parent's traps
trap '' TERM; trap 'echo e' ERR; trap 'echo d >&2' DEBUG; trap 'echo r' RETURN; (trap -p); trap -p | cat; x=$(trap -p); echo "$x"; (trap - ERR; trap -p)

### ! in front of break, and twice
for x in 1; do ! break; done; echo $?; for x in 1 2; do ! continue; done; echo $?; while :; do false; ! break; done; echo $?; for x in 1; do ! ! break; done; echo $?
trap 'echo err' ERR; ! ! false; echo $?; ! ! true; echo $?; ! ! ! false; echo $?; ! ! false | false; echo $?; if ! ! false; then echo a; fi
set -e; ! ! true; echo 1; ! true; echo 2; ! ! false; echo no

### BASH_SUBSHELL in the words of a pipeline's commands
echo $BASH_SUBSHELL | cat; true | echo $BASH_SUBSHELL; true | echo $BASH_SUBSHELL | cat; /bin/echo $BASH_SUBSHELL | cat; true | /bin/echo $BASH_SUBSHELL; (echo $BASH_SUBSHELL | cat); f() { echo $BASH_SUBSHELL $1; }; f $BASH_SUBSHELL | cat; true | f $BASH_SUBSHELL; true | f $BASH_SUBSHELL | cat; echo $BASH_SUBSHELL & wait; f $BASH_SUBSHELL & wait
cat <<< $BASH_SUBSHELL | cat; eval echo $BASH_SUBSHELL '$BASH_SUBSHELL' | cat; for i in $BASH_SUBSHELL; do echo $i; done | cat; echo $(echo $BASH_SUBSHELL) | cat; echo $(echo $(echo $BASH_SUBSHELL; (echo $BASH_SUBSHELL))) | cat; { echo $BASH_SUBSHELL $(echo $BASH_SUBSHELL); } | cat; echo $BASH_SUBSHELL
coproc f $BASH_SUBSHELL; cat <&${COPROC[0]}; wait

### ++ on both sides
c=1 n=2; echo $((--c+++n))
echo $((++c--))
echo $((--c ++))
a=(1 2); echo $((++a[1]--))
c=1 n=2; echo $((c++ + ++n)) $((c+++n)) $((-c++)) $((- -c)) $((++c - --n))

### names in an empty IFS
arr=(x y z); declare -A m=([k]=1); p() { printf '<%s>' "$@"; echo; }; v1=1 v2=2; IFS=; p ${!arr[*]}; p ${!arr[@]}; p a${!arr[*]}b; p ${!m[*]}; p ${!v*}; p ${!v@}; for i in ${!arr[*]}; do echo "[$i]"; done; x=${!arr[*]}; p "$x"

### arrays that have become empty
f() { local arr[1]=x; unset 'arr[-1]'; declare -p arr; }; f; a[1]=1; unset 'a[1]'; declare -p a; declare -A m; declare -p m; m[a]=1; unset 'm[a]'; declare -p m

### programs that can't start, in pipelines and in the background
echo 'echo script $0 $# "$1"; cat' >plain; printf 'a\0b\n' >bin; echo '#!/nowhere/x' >noint; echo 'echo no' >noexec; mkdir dir; chmod +x plain bin noint
for p in ./plain ./bin ./noint ./noexec ./dir ./gone; do $p 'a b' </dev/null | cat; echo "${PIPESTATUS[@]}"; echo in | $p x; echo $?; echo in | $p 'c d' | cat; echo "${PIPESTATUS[*]:1}"; done 2>&1
for p in ./plain ./bin ./noint ./noexec ./dir ./gone; do $p 'a b' 2>&1 & wait $!; echo $?; $p x >out 2>&1 & wait $!; echo $?; cat out; done
nosuch | cat; echo "${PIPESTATUS[@]}"; nosuch & wait $!; echo $?

### many programs side by side
for i in 1 2 3 4 5 6 7 8 9 10; do for j in 1 2 3 4 5 6 7 8 9 10; do /bin/echo $i $j >>o$i & p[i*10+j]=$!; done; done; for k in "${p[@]}"; do wait $k || echo bad; done; cat o? o?? | sort -u | wc -l; rm o*
for i in 1 2 3; do echo $i | /bin/cat | /bin/cat | /bin/cat | /bin/cat | /bin/cat; done; A=x /usr/bin/env | grep '^A='; A=y /usr/bin/env >e & wait; grep '^A=' e; rm e; big=$(printf '%070000d' 5); /bin/echo $big | wc -c; export big; /usr/bin/env | grep -c '^big='; /bin/echo $big >g & wait; wc -c <g

### signals and descriptors of programs that start side by side
trap 'echo usr' USR1; trap '' HUP; sh -c 'kill -HUP $$; echo lives; kill -USR1 $$; echo no' | cat; echo "${PIPESTATUS[@]}"; trap - HUP; sh -c 'kill -INT $$; echo ignored' & wait $!; echo $?; exec 5>five; /bin/sh -c 'echo x >&5' | cat; cat five; /bin/sh -c 'echo y >&2' 2>&1 >/dev/null | cat; (cd /; /bin/pwd | cat; /bin/pwd & wait); kill -USR1 $$; sleep 0.05 & wait $!; echo $?

### the word about a program that was killed
sh -c 'kill -9 $$'; sh -c 'kill -15 $$'; echo a | sh -c 'kill -9 $$'
sh -c 'exit 3' | sh -c 'kill -9 $$'; sh -c 'kill -9 $$' | cat; sh -c 'kill -9 $$' | sh -c 'kill -15 $$'
x=$(sh -c 'kill -9 $$'; true); trap 'echo u' USR1; sh -c 'kill -USR1 $$'; set -o pipefail; sh -c 'kill -9 $$' | cat; echo $?

### a script without a first line as the last command
echo 'echo "$0 $1"' >p; chmod +x p; (./p a); ./p b | cat; q=./p; $q c | cat; bash -c './p d'; exec ./p e

### exec gives a script its whole path
printf '#!/bin/sh\necho "$0 $1"\n' >r; echo 'echo "$0 $1"' >p; mkdir d; chmod +x r p; cp r p d; (exec ./r a); (exec ./p a); (exec d/../p b); (cd d; exec ../r c); PATH=$PWD/d:$PATH; (exec r d); r e; (exec -a name /bin/sh -c 'echo $0'); (exec ./gone); echo $?; (exec ./d); echo $?; echo x >n; (exec ./n); echo $?; echo '#!/nowhere' >m; chmod +x m; (exec ./m); echo $?; exec ./p f

### local and a variable that is set before the call
e() { env | grep '^v='; }; s() { echo "[${v-unset}] $(declare -p v 2>&1 | sed 's/.*: //') $(e)"; }
f() { local v; s; v=2; s; unset v; s; }; v=g; v=1 f; s; f() { local v=3; s; unset v; s; }; v=1 f; s
f() { local v; s; }; h() { f; s; }; v=1 h; s; h() { local v; f; }; v=1 h; h() { local v=5; f; }; v=1 h; h() { v=6; f; s; }; v=1 h; s
f() { declare v; s; declare -i v; s; }; v=1 f; f() { typeset -a v; echo "${#v[@]}"; }; v=1 f; f() { local -i v; s; }; v=3 f; f() { local v+=2; s; }; v=1 f; v=1 eval f; v=1 eval 'f; s'; s
f() { local IFS; echo "[$IFS]"; x=a:b; echo $x; }; IFS=: f; echo a:b; f() { local -A v; v[a]=1; declare -p v; }; v=1 f; f() { local v=(1 2); declare -p v; }; v=1 f; f() { local v; v[2]=1; declare -p v; }; v=1 f
x=1; f() { local x; echo "$x"; }; x=2; f; (x=3 f); shopt -s localvar_inherit; f; x=4 f; shopt -u localvar_inherit; f() { for x in 1 2; do :; done; local x; echo "[$x]"; }; x=9 f; echo $x; f() { local x=$x; echo $x; }; x=9 f; echo $x

### unset uncovers what is below
u() { unset -v "$1"; }; s() { echo "[${v-unset}]"; }
f() { local v=l; u v; s; u v; s; u v; s; }; v=g; v=t f; s; f() { u v; s; u v; s; }; v=g; v=t f; s
f() { local v=l; h; s; }; h() { u v; s; local v=m; u v; s; }; v=g; v=t f; s; v=g; f; s
f() { local v=1; v=2 h; s; }; h() { local v; s; u v; s; u v; s; }; v=g; f; s; f() { local v=1; v=2 eval 'local v=3; s; u v; s; u v; s'; s; }; v=g; f; s
f() { unset v; s; }; v=g; v=t f; s; f() { local v; unset v; s; unset v; s; }; v=t f; s
f() { local v; unset v; declare -p v; unset v; echo ${v-u}; v=5; echo $v; }; v=g; f; echo $v; (f; echo $v); f() { local v=3; unset v; v=4; g; echo $v; }; g() { unset v; echo ${v-u}; }; v=g; f; echo $v

### variables are set although a file can't be opened
abc=def > /does/not/exist1; echo "$? abc=$abc"; a=1 b=$(echo 2) >/no/x; echo "$? $a $b"; a=3 < /no/y || echo or $a; a[2]=5 >/no/z; echo "$? ${a[2]}"; readonly r=1; r=2 >/no/z; echo $?
set -e; a=9 >/no/x; echo no

### the name of an unset variable behind !
hs=pre; set -u; (echo ${!hs}); (echo ${!hs-x}); (echo "${!hs}"); (hs='a[1]'; echo ${!hs}); (set -- nope; echo ${!1}); (echo ${!nope}); (echo ${!hs:1}); (echo ${!hs#a}); (echo ${nope#a})

### patterns that end in ordinary characters
shopt -s extglob; m() { [[ $1 == $2 ]] && echo y || echo n; }
for t in a.c .c c a.c.c a.cc 'é.c' '' 'a*c' 'a+c' a@c ac; do for q in '*.c' '*c' 'a*c' '*.c*c' '?*.c' '*é.c' '*\.c' '*@c' '*+c' 'a+c' 'a@c' 'a\*c' '*[c]' '*!c' '+(a).c' '*+(c)' '*a.c' '' '*'; do m "$t" "$q"; done; done | tr -d '\n'; echo
shopt -s nocasematch; m a.C '*.c'; m A.C 'a.c'; shopt -u nocasematch; x=/a/b.c/d.txt; echo ${x##*/} ${x%/*} ${x%.txt} ${x#*b.c} ${x%%/*} ${x##*b} ${x/%txt/q} ${x//b.c/z}
mkdir -p d/e; touch d/a.c d/e/b.c z.c; echo *.c */*.c */*/*.c */.c; LC_ALL=C; m $'\xc3\xa9' $'*\xa9'; LC_ALL=C.UTF-8; m $'\xc3\xa9' $'*\xa9'; m $'\xa9' $'*\xa9'

### an expansion that fails in a subscript assigns nothing
x=abc; a=(1 2); declare -A m=([k]=v); a[${x:1:-9}]=3
echo $? "${a[@]}"; m[${x:1:-9}]=3
echo $? "${!m[@]}"; a=([${x:1:-9}]=3)
echo $? "${a[@]}"; m=([${x:1:-9}]=3)
echo $? "${!m[@]}"; m=(z ${x:1:-9})
echo $? "${!m[@]}"; a[$((1/0))]=7
echo $? "${a[@]}"; select i in ${x:1:-9}; do echo $i; break; done <<< 1
echo $?; y=$([[ a == ${x:1:-9} ]]; echo no); echo "[$y]"; y=a$(echo b; echo c${x:1:-9})d; echo "[$y]"; y=$(eval '[[ a == ${x:1:-9} ]]'; echo z); echo "[$y]"
f() { echo in; [[ a == ${x:1:-9} ]]; echo no; }; for i in "$(f)" t; do echo "<$i>"; done; echo ${u:1/0}. ${9:1:-9}. ${a[9]:1/0}. "${u:1:-9}".

### kill with nothing in the signal's place
trap 'echo TERM' TERM; e=; k() { "$@"; echo $?; }; k kill - $$; k kill -$e $$; k kill -s "$e" $$; k kill -n; k kill -9; k kill -s TERM; k kill; k kill --; k kill "$e"; k kill -0 "$e" $$; k kill -0 " $$ "; k kill -0 +$$; k kill -0 nope $$; k kill -0 nope; k kill -SIG $$; k kill -1x $$; echo end

### operators that don't exist
x=abc e= a=(1 2); set -- p q; (echo ${u@Z}; echo same); echo $?; (echo ${x@Z}; echo same); echo $?; (y=${e@Z}; echo same); echo $?; (echo ${a[@]@Z}; echo no); echo $?; (echo ${@@}; echo no); echo $?
echo ${x:}; echo no
echo ${u:}; echo no
echo $? ${x::}. ${x: }. ${x::2}. ${x:1:}. ${x@Z}; echo no
echo no

### the last argument and what can be done with it
last=val; set -- q last; echo ${!#} ${!#:-w} ${!#-w} ${!#+w} ${!#%t} ${!##l} ${!#/s/x} ${!#:1} ${!#:1:1} ${!#@Q} ${!?-w}; echo ${!#a}; echo no
echo ${!#^^}; echo no
echo ${!?a}; echo no
set -- last; echo ${!@} ${!*%l}; set -- a b; echo ${!@}

### how far an error in eval or a sourced file reaches
x=abc; B='echo ${x:1:-9}'; echo "$B; echo no" >f; eval "$B"; echo z $?; . ./f; echo z $?; (eval "$B"; echo z $?); echo y $?; y=$(eval "$B"; echo z); echo "[$y]" $?; (. ./f; echo z); echo y; { eval "$B"; echo z; } | cat; { eval "$B"; echo z; } & wait; cat <(eval "$B"; echo z)
f() { eval "$B"; echo z; }; f; y=$(f; echo w); echo "[$y]"; eval '(eval "$B"; echo z); echo w'; for i in 1 2; do eval "$B"; echo z$i; done; y=$(for i in 1 2; do eval "$B"; echo z$i; done 2>/dev/null); echo "[$y]"; y=$(if eval "$B"; then echo a; else echo b; fi); echo "[$y]"; (trap 'eval "$B"; echo t' EXIT; echo q) 2>/dev/null; (echo a; echo ${x:1:-9}; echo no); echo y $?

### subscripts that are empty
e=; a=(1 2); declare -A m=([k]=v); declare "a[]=1"; echo $? "${a[@]}"; declare "y[$e]=1"; echo $? ${y-u}; declare "m[]=1"; echo $? "${!m[@]}"; printf -v "a[]" x; echo $?; printf -v "m[]" x; echo $? "${a[@]}"; ((a[$e]=4)); echo $? "${a[@]}"; ((a[$e]++)) 2>/dev/null; echo "${a[@]}"
a=([$(echo)]=1 [1]=3); echo $? "${a[@]}"; a=([${e:-}]=1); echo $? "${a[@]}"; i=0; a=([$((i++))$(echo)]=x [${e:-2}]=y); echo $i "${!a[@]}"; a=([$(echo 1)]=x [${e:-$((i+=2))}]=y); echo $i "${!a[@]}"

### redirections of ( ) belong to the subshell
e=; (echo a) >${e:?bad}; echo $?; (echo a) >$((1/0)); echo same; (echo a) >${u:=o}; echo "[$u]"; (cat) <<< ${e:?bad}; echo $?; (exit 3) >/dev/null; echo $?; (cat) <<< $((y=5)); echo "[$y]"; if (echo a) >${e:?}; then echo t; else echo f; fi; (echo q; cat) <<< "$(echo b)" | cat; (cd /; pwd) >p; cat p; ls; trap 'echo err' ERR; (false) >/dev/null; set -e; (exit 4) >/dev/null; echo no

### ${!1} without arguments
echo ${!1} ${!1:-w} ${!1-w} ${!1+w}. ${!9%x}. ${!@}. ${!*:-w}.; f() { local y=${!1}; echo in; }; f; e=v v=5; set -- e; echo ${!1} ${!1:-w} ${!@}; echo ${!u:-w}; echo no

### SIGQUIT ends programs and subshells, not the shell
ulimit -c 0; kill -3 $$; echo alive; { kill -3 $BASHPID; echo alive; } & wait $!; echo $?; sh -c 'kill -3 $$; echo a' 2>/dev/null | cat; echo ${PIPESTATUS[0]}; x=$(sh -c 'kill -3 $$; echo a'); echo $? $x; x=$(kill -3 $BASHPID; echo b); echo $? $x; trap 'echo q' QUIT; kill -3 $$; trap - QUIT; kill -3 $$; echo alive; trap -p QUIT; sh -c 'kill -3 $$; echo a' & wait $!; echo $?
{ (exec sh -c 'kill -3 $$; echo no'); echo $?; } 2>/dev/null; trap '' QUIT; sh -c 'kill -3 $$; echo a'; trap -p; trap - QUIT; exec sh -c 'kill -3 $$; echo no'

### an error in the EXIT trap
(trap 'echo ${x?gone}' EXIT; exit 3); echo $?; (trap 'set -u; echo $x; echo b' EXIT; exit 3); echo $?; (trap 'false; echo b' EXIT; set -e; exit 3); echo $?; (trap 'exit 5' EXIT; exit 3); echo $?; trap 'echo a; echo ${x@Q} ${y?gone}; echo b' EXIT; exit 4

### patterns are worked out once for a whole list
a=(a b c); i=0; echo ${a[@]/$((i++))/b} $i; echo ${a[@]#$((i++))} $i; echo ${a[@]/a/$((i++))} $i; echo "${a[@]%$(echo run >&2)}"; echo ${a[@]/$(echo r1 >&2)/$(echo r2 >&2)}; set -- a b; echo ${@^^$(echo r3 >&2)}; echo ${*//b/$((i++))} $i; echo ${a[@]/${u:=b}/${v:=x}} $u $v; echo ${a[@]/[ab]/<&>} "${a[@]/#/${a[@]/b/q}-}" ${a[@]/%/"&"} ${a[@]//?/&&}

### keys with blanks in @K, and set -a with arrays
declare -A m=([k]=v); m["a b"]=-x; m['q"']=1; echo "${m[@]@K}"; a=(1 "2 3"); echo "${a[@]@K}"; set -a; m+=foo; declare -p m; a[1]=2; declare -p a; b=(1); declare -p b; c[2]=1; declare -p c

### functions of a large file are built when they are called
{ for i in {1..900}; do echo "f$i() {"; echo '  local a="$1" b=${2:-none}'; echo '  if [ -n "$a" ] && [ "$b" != none ]; then echo "$FUNCNAME: $a" "$LINENO"; for x in one two; do case $x in one) echo 1;; *) : $((v+=1));; esac; done; else return 3; fi'; echo '}'; done
cat <<'END'
g() { cat <<Y
here $1
Y
}
f1; echo $?; f2 a b; f900 c d; echo $v; f900 c d; x=$(f450 q r); echo "$x"; (f451 s t); echo $((v + $(f452 a b | wc -l) )); echo $((v + $(f452 a b | wc -l) )); type f3; declare -f f4 | head -3; g x; g y
f5() { echo new; }; f5; unset -f f6; f6; export -f f7; bash -c 'f7 x y'; eval 'f8 1 2'; f9 1 2 | cat; f10 1 2 & wait; trap 'f11 a b' USR1; kill -USR1 $$; f8 3 4
shopt -s extglob
h() { case $1 in @(a|b)) echo ab;; esac; }
shopt -u extglob; h a; h b
k() { k2() { echo inner; }; k2; }
k; k2
l() { caller; echo $LINENO; }
l
alias z='echo Z'; shopt -s expand_aliases
z1() { z 1; }
z2() { echo z; }
unalias z; z1; alias z=nope echo=nope; z2; unalias -a
f12 "$(f13 a b)" b
f14() { return 7; }
f14; echo $?; f15 a b >o; cat o
f16() { echo "$@"; } >o2
f16 r; cat o2
n() (echo sub)
n; r() { [ $1 -gt 0 ] && { echo $1; r $(($1-1)); }; }
r 3; readonly -f r; r() { :; }
r 1; declare -F f20; f21 1 2; set -x; f22 1; set +x; ${x+f23} a b; f24 $(f25 1 2; f24 5 6) 1
trap 'echo bye; f26 1 2' EXIT; set -e; f27; echo no
END
} >big; /proc/$$/exe ./big; echo $?

### lists behind local are worked out first
x="a b"; f() { local x=($x); declare -p x; }; f; x=(a "b c"); f() { local x=("${x[@]}" d); declare -p x; }; f; f() { local -a x=("${x[@]}"); declare -p x; }; f; f() { local y=1 x=("${x[@]}" $y); declare -p x; }; y=2; f; f() { local x+=("${x[1]}"); declare -p x; }; f
f() { declare x=("${x[@]}"); declare -p x; }; f; f() { declare -g x=("${x[@]}" c); }; f; declare -p x; f() { local -A x=([k]="${x[1]}" ["${x[0]}"]=1); echo "${!x[@]}" "${x[@]}"; }; f; f() { local x=([1]="${x[0]}" [0]="${x[1]}"); declare -p x; }; f; f() { local -r x=("${x[@]}"); declare -p x; }; f; f() { typeset x=("${x[@]}") z=("${x[1]}"); declare -p x z; }; f
x=(1 2); f() { local -i x=("${x[@]}" 3+4); declare -p x; }; f; f() { local x=("$(g)" "${x[@]}"); declare -p x; }; g() { local x=("${x[@]}" i); echo "${x[*]}"; }; f; f() { local IFS=, x=($s); declare -p x; }; s=a,b; f; x=(*); f() { local x=(* "${x[@]}"); echo "${#x[@]}"; }; touch p; f; f() { local a=("$@") b=("${@:2}"); shift; echo "${#a[@]} ${#b[@]} ${b[0]}"; }; f 1 "2 3" 4

### a list that can't be declared ends the line
declare -A m; declare -a a=(1); readonly r=(1); (readonly -a m=(1) n || echo or; echo z); echo $?; (declare -a m=(1) n=5 || echo or; echo z); echo $?; (declare -a m n=5 || echo or; echo z $n); (readonly r=(2) || echo or; echo z); echo $?; (declare r=(2); echo z); echo $?; (export r=(2); echo z); echo $?; (declare -A a=([k]=1); echo z); echo $?; f() { readonly new=(1); echo in; }; f
f; echo no
for i in 1 2; do readonly q=(1); echo $i; done; echo no
echo $?; readonly s=1; readonly s=2 || echo or

### a negative subscript of a text, and set -a with declare
x=abc; echo ${x[-1]}. ${x[0]} ${x[1]}.; f() { local x=q; echo ${x[-1]}. $((x[-1])); }; f; set -a; declare -n r=arr; declare -p r; arr=(1); declare -p arr; declare q; declare -p q; declare -i w; declare -p w; local_=1; declare -p local_; readonly k; declare -p k

### subscripts of lists behind local
i=1; f() { local i=0 x=([$i]=a); declare -p x; }; f; f() { local i=0 x=([i+1]=a [$((i+2))]=b); declare -p x; }; f; f() { local -A i=0 x=([$i]=a [i]=b); echo "${x[1]}" "${x[i]}"; }; f; j=0; f() { local x=([$((j++))]=a [$((j++))]=b c); declare -p x; echo $j; }; f; j=0; x=([j++]=a [j++]=b c); declare -p x; echo $j; j=0; f() { local x=([j++]=a [j++]=b c); declare -p x; echo $j; }; f; j=0; f() { local -A x+=([$((j++))]+=a); declare -p x; echo $j; }; f; f() { local x=([0]=a [-1]=b [5]=c d); declare -p x; }; f; x=(p q); f() { local x=([${#x[@]}]=n ["${x[1]}"0]=z); declare -p x; }; q0=7; f; f() { local -A x=(["$e"]=c [k]=1); declare -p x; }; f; f() { local x=([2]=b [$e]=c); declare -p x; }; f; f() { local x=([1/0]=a [2]=b); declare -p x; }; f; echo no

### a list is assigned as soon as it is reached
f() { local arr=(a b) n=${#arr[@]}; echo $n ${#arr[@]}; }; f; echo ${#arr[@]}; arr=(1 2 3); f; f() { local n=${#arr[@]} arr=(a b); echo $n; }; f; declare arr=(a b) n=${#arr[@]} m="${arr[*]}"; echo $n $m; f() { local -r a=(1 2) b=${a[1]}; declare -p a b; }; f; f() { declare a=(1) b=$(declare -p a); echo "$b"; }; f
f() { local a=(1) $x b=(2); declare -p a b c; }; x='c=3'; f; declare a=(1 2) b=("${a[@]}" 3) c=("${b[@]}" 4); declare -p c; f() { local a=($(g "$1")) c=${#a[@]}; echo $c; }; g() { local a=(x $1 y); echo "${a[@]}"; }; f q; declare -A m=([a]=1) k=${m[a]}; echo $k; f() { declare -g a=(5) n=${a[0]}; declare a=(7) n=${a[0]}; echo $n; }; f; echo ${a[0]}; f() { local a=($1); [ $1 -gt 0 ] && f $(($1-1)); echo ${a[0]}; }; f 2
declare -u u=(ab) v=${u[0]}x; echo $v ${u[0]}; readonly z=(1) z=(2); declare -p z; declare -z y=(1); echo $?; declare -p y; export -z e=(1) h=2; echo $?; declare -p e h; declare -n r=(1); echo $?; declare -p r; declare -f s=(1); echo $?; declare -p s; local t=(1); echo $?; declare -p t; export w=(1 2); typeset -x o=(3); declare -p w o

### the trace of lists
set -x; f() { local a=(1 "2 3") b=${#a[@]}; }; f; declare -a a=(1 "2 3"); a=(4); a+=(5); readonly b=(6)

### an anchor out of a variable
v=a#b%a; p='#'; echo "${v/$p/_}" "${v/"$p"/_}" "${v//$p/_}" "${v/\#/_}" "${v/'#'/_}"; p='%'; echo "${v/$p/_}" "${v/"$p"/_}" "${v//$p/_}" "${v/\%/_}"; v=foo#foo; p='#foo'; echo "${v/$p/_}" "${v/"$p"/_}" "${v//$p/_}" "${v/$p}"; v=foo%foo; p='%foo'; echo "${v/$p/_}" "${v//$p/_}"; a=(x#y '#z'); p='#'; echo "${a[@]/$p/_}" "${a[@]/$p}"; v=ab; p='#a'; q=; echo "${v/$q$p/_}" "${v/#$p/_}" "${v/$(echo '#a')/_}" "${v/${p}/<&>}"

### set -e in <( ), and lists into tables
(set -e; cat <(false; echo x); cat <(shift a; echo y); echo z); declare -A m=([k]=v); mapfile -t m <<< x; echo $?; read -a m <<< y; echo $?; declare -p m; trap 'echo R $?' RETURN; . ./nofile; echo $?

### a local list over a global table, and the other way round
declare -A m=([k]=v); a=(1 2); f() { local m=([2]=x [0]=b); declare -p m; local -A a=([k]=1 ["p q"]=2); echo "${a[k]}${a["p q"]}"; }; f; f() { local -A m=([a]=1); local m=([b]=2); declare -p m; m=([c]=3); declare -p m; }; f; f() { local m; m=([1]=q); declare -p m; }; f; f() { declare m+=([1]=q); declare -p m; }; f; v=1 f
r=([1]=q); echo "[${!r}]" ${!r:-w}; declare -a s; echo "[${!s}]"; export -n nosuch; declare -p nosuch

### functions that only the EXIT trap calls
{ for i in {1..900}; do echo "f$i() {"; echo '  local a="$1" b=${2:-none}'; echo '  if [ -n "$a" ] && [ "$b" != none ]; then echo "$FUNCNAME: $a" "$LINENO"; for x in one two; do case $x in one) echo 1;; *) : $((v+=1));; esac; done; else return 3; fi'; echo '}'; done
echo 'cleanup() { f5 a b; declare -f f6 | head -3; type f7 | head -2; caller; f8; echo $?; }'
echo 'trap cleanup EXIT; f1 c d; echo body'; } >big; /proc/$$/exe ./big; echo $?; { cat big; echo 'set -e; false'; } >big2; /proc/$$/exe ./big2; echo $?; { cat big; echo 'exit 4'; } >big3; /proc/$$/exe ./big3; echo $?; { cat big; echo 'trap "f9 x y; exit 5" TERM; kill $$; echo no'; } >big4; /proc/$$/exe ./big4; echo $?; { cat big; echo 'echo ${nope?gone}'; } >big5; /proc/$$/exe ./big5; echo $?; { cat big; echo 'if'; } >big6; /proc/$$/exe ./big6; echo $?; { cat big; echo '(trap "f10 q r" EXIT); eval "f11 s t"; . ./src; x=$(f12 u v); echo "$x"'; } >big7; echo 'f13 w x; g() { f14 y z; }; g' >src; /proc/$$/exe ./big7; echo $?; /proc/$$/exe <big; /proc/$$/exe -s <big7

### declare -f in the EXIT trap of a small script
echo 'f() { echo "$1"; }; g() { declare -f f; f hi; type g; }; trap g EXIT; echo body' >s1; /proc/$$/exe ./s1; echo $?

### functions of a large sourced file
{ for i in {1..900}; do echo "f$i() {"; echo '  local a="$1" b=${2:-none}'; echo '  if [ -n "$a" ] && [ "$b" != none ]; then echo "$FUNCNAME: $a" "$LINENO" "${BASH_SOURCE[0]}"; for x in one two; do case $x in one) echo 1;; *) : $((v+=1));; esac; done; else return 3; fi'; echo '}'; done; echo 'f1 a b; g() { cat <<X'; echo 'here $1'; echo X; echo '}'; echo 'g x; f3() { echo new; }; f3'; } >big; . ./big; f2 c d; f900 e f; f2 c d; g y; f3; declare -f f4 | head -4; type f5 | head -2; (f6 g h); x=$(f7 i j); echo "$x"; f8 k; echo $?; f9 l m | cat; export -f f10; bash -c 'f10 n o' | head -1; unset -f f11; f11; set -x; f12 1; set +x; . ./big >/dev/null; f2 p q; eval 'f13 r s'; trap 'f14 t u; f15 v' EXIT; caller; f16 w x & wait; set -m; f17 y z & wait; set +m; (exit 3); f900 q r

### an error in a line of a sourced file or eval, and the lines after it
printf 'x=abc; echo a\necho ${x:1:-9}; echo same\necho next $?\necho $((1/0))\necho ${a b}\nreadonly r=1; r=2\necho more $?\n' >s1; . ./s1; echo back $?; eval "$(cat s1)"; echo back $?; f() { . ./s1; echo in $?; }; f; (. ./s1; echo no); echo $?; x=$(. ./s1; echo no); echo "$x $?"; if . ./s1; then echo t; fi; for i in 1 2; do . ./s1 || echo or; done; g() { echo $((1/0)); echo no; }; printf 'g\necho after\n' >s2; . ./s2; echo $?; (set -e; . ./s1; echo z); echo $?

### a wrong token inside $( ) of a sourced file ends the shell
printf 'echo a\necho $(fi); echo same\necho next\n' >s1; (. ./s1; echo no); echo $?; (eval "$(cat s1)"; echo no); echo $?; printf 'echo a\ncat <(fi)\n' >s2; (. ./s2; echo no); echo $?; printf 'echo a\necho `fi`\necho on\n' >s3; . ./s3; echo $?; printf 'echo a\nfi\n' >s4; . ./s4; echo $?; . ./s1; echo no

### the exit code of a script that ends inside quotes
for p in true '(exit 4)' false; do for q in 'echo "a' "echo 'a" 'echo `a' 'echo $(a' 'echo ${a' 'echo $((1' '((1' '[[ a' 'if true' '(echo a' 'a=(1 2' 'a[1' '{ echo' 'x=$(echo "a' fi 'cat <' 'm=(["a b"=c)' 'echo "${#a[@}"'; do printf '%s\n%s\necho end\n' "$p" "$q" >s; /proc/$$/exe s 2>/dev/null; echo "$? $q"; done; done

### a here-document without an end
printf 'x=1; cat <<A; cat <<-"B"\none $x\nA\n\ttwo $x\nthree' >s; /proc/$$/exe s; printf 'cat <<A\none\n' >s; /proc/$$/exe s; . ./s; printf 'cat <<A; cat <<B\none\nB' >s; . ./s; x=$(printf 'cat <<X\nlast'); eval "$x"

### set looks at all letters first
set -e!; echo $-; false; set -eZ x; echo $- $#; set +e -u +Z; echo $-; set -e -Z y; echo $- $#; set -ue -o pipefail a b; echo $- $#

### a mistake inside a here-document is one of its command only
t() { printf '%s\n' "$@" >s; /proc/$$/exe s 2>/dev/null; echo "rc $?"; }
t 'cat <<X' 'a $(fi) b' X 'echo on $?'; t 'cat <<X >o1; echo same' 'a $(echo q' X 'echo on $?'; ls o1 2>/dev/null; t 'cat <<X' 'a $(echo "q) b' X 'echo on $?'; t 'cat <<X' 'a ${x b' X 'echo on $?'; t 'cat <<X' 'a `echo b' X 'echo on $?'; t 'cat <<X' 'a $((1 b' X 'echo on $?'; t 'f() { cat <<X; echo in $?; }' 'a $(fi) b' X f 'echo on $?'; t 'read a <<X' 'a $(fi) b' X 'echo on $? $a'; t '(cat <<X' 'a $(echo' X 'echo in)' 'echo on $?'; t "cat <<'X'" 'a $(fi) ${ `' X 'echo on $?'

### $(( that is something else
t() { printf '%s\n' "$@" >s; /proc/$$/exe s 2>/dev/null; echo "rc $?"; }; t 'echo a $((x * (2 + 3))' fi ') b' 'echo on $?'; t 'echo $(()echo a)' 'echo on $?'; t 'echo $((echo a) ; fi)' 'echo on $?'; t 'echo $((echo a); echo b)' 'echo on $?'; t '((1' 'echo a' '))' 'echo on'; t '((1 + '; t 'echo a' '((a) ; (b'

### quotes in subscripts that never close
t() { printf '%s\n' "$@" >s; /proc/$$/exe s 2>/dev/null; echo "rc $?"; }; t 'a=(["x`"]=1)' 'echo on'; t 'a["x`"]=1' 'echo on'; t 'echo ${a["x`"]}' 'echo on'; t 'a=([$(]=1)' 'echo on'; t 'echo ${#a[@} x' 'echo on $?'; t 'echo "${a[1}"' 'echo on $?'; t 'a=(1 "2' 'echo on'; t 'false' 'a=(1 "2' 'echo on'; for i in 'y=$(})' 'y=$(fi)' 'fi' 'echo "a' '(exit 3)
echo "a'; do /proc/$$/exe -c "$i" 2>/dev/null; echo $?; done

### errors in subscripts end sourced text and -c
printf 'a=(1 2 3); echo ${a[1 2]}; echo same\necho on $?\n' >s1; . ./s1; echo same $?
echo back $?; eval "$(cat s1)"; echo same
echo back $?; f() { . ./s1; echo in; }; f; echo same
echo back $?; for q in 'a[1 2]=3' '((a[1 2]++))' 'declare -i z="1 2"' 'b=([1 2]=3)' 'unset "a[1 2]"' 'printf -v "a[1 2]" q' 'let "a[1 2]=1"' 'echo $((1/0))' 'echo ${a[-9]}' 'for ((a[1 2]=1;;)); do :; done' '[[ -v a[1/0] ]]'; do printf 'a=(1 2)\n%s\necho on $?\n' "$q" >s2; /proc/$$/exe s2; echo "file $?"; /proc/$$/exe -c "$(cat s2)"; echo "-c $?"; printf '. ./s2; echo same\necho back $?\n' >s3; /proc/$$/exe s3; echo "sourced $?"; done 2>/dev/null

### here-documents and the end of $( )
exec 2>/dev/null
y=$(cat <<E)
body $((1+1))
E
echo "[$y]"; y="$(cat <<E
one
E)"; echo "[$y]"; y=$(cat <<-E
	two
	E ); echo "[$y]"; cat <(cat <<E
three
E); y=$(cat <<A; cat <<B)
a
A
b
B
echo "[$y]"; y=$(cat <<E
E) x
E
); echo no

### wrong names in for, wrong braces, a last backslash
x=q; for $x in 1; do echo no; done; echo $?; for $((1)) in 1; do echo no; done; echo $?; for "x" in 1; do echo no; done; echo $?; for x$x; do echo no; done; echo $?; select $x in 1; do echo no; done; echo $?; for x in 1; do echo $x; done
echo ${f g { a; } b; echo no
echo $?; echo "${f { }"; echo no
printf 'echo a \\' >s; /proc/$$/exe s; printf 'echo b\\\\' >s; /proc/$$/exe s; /proc/$$/exe -c 'echo c \'; printf 'echo d\\' >s; . ./s

### a brace that is missing stops the script before that line
t() { printf 'a=(1 2)\n%s\necho on\n' "$1" >s; /proc/$$/exe s 2>/dev/null; echo "$?"; }; t 'echo "${#a[@] ${a[1]}"'; t 'echo ${#a[@] ${a[1]}'; t 'echo "${${#a[@]} ${a[1]}"'; t 'echo "}${m${a b]}"'; t 'echo "${`a[@]}"'; t 'echo "${#a[@"} ${a[1]}"'; t 'echo "${f g { a; } b"'; t 'echo "${a b $(echo }) }"'; t 'echo ${a '"'}'"' b}'; t 'echo "${a[@] b}"'; t 'echo ${a b'

### the EXIT trap sees the function that exits
cat >s <<'X'
f() { local tmp=made; trap 'echo "rm $tmp $# ${FUNCNAME[*]}"' EXIT; "$@"; echo no; }
tmp=out; f $1 $2
X
/proc/$$/exe s exit 3; echo $?; /proc/$$/exe s eval 'exit 4'; echo $?; /proc/$$/exe s kill -TERM; /proc/$$/exe s nosuch 2>/dev/null; echo $?; (f() { local v=in; exit 2; }; v=out; trap 'echo $v' EXIT; f); x=$(f() { local v=in; exit 2; }; v=out; trap 'echo $v' EXIT; f); echo "$x"
/proc/$$/exe -c 'f() { local v=in; false; }; v=out; trap "echo \$v \$#" EXIT; set -e; f a b' ; echo $?; (f() { local v=in; false; }; v=out; trap 'echo $v $#' EXIT; set -e; f a b); echo $?; x=$(f() { local v=in; false; }; v=out; w=1; trap 'echo $v $w $#' EXIT; set -e; w=2; f a b); echo "$x"
/proc/$$/exe -c 'f() { local v=in; exit; }; v=out; trap "echo \$v" EXIT; f > s2; echo no'; cat s2

### the EXIT trap runs before a signal ends the shell
exec 2>/dev/null
for s in HUP INT TERM PIPE USR1 ALRM ABRT SEGV KILL PROF; do /proc/$$/exe -c "trap 'echo end \$?' EXIT; (exit 3); kill -$s \$\$; echo no"; echo "$s $?"; done
/proc/$$/exe -c 'trap "echo e; exit 9" EXIT; kill -TERM $$'; echo $?; /proc/$$/exe -c 'trap "echo e; kill -HUP \$\$; echo no" EXIT; kill -TERM $$'; echo $?; /proc/$$/exe -c 'trap "echo t; kill -HUP \$\$; echo no" TERM; trap "echo e" EXIT; kill -TERM $$'; echo $?
/proc/$$/exe -c 'trap "echo e" EXIT; trap "echo t" TERM; trap - TERM; kill -TERM $$'; echo $?; /proc/$$/exe -c 'trap "echo e" EXIT; trap - EXIT; kill -TERM $$'; echo $?; /proc/$$/exe -c 'trap "" TERM; trap "echo e" EXIT; kill -TERM $$; echo on'; echo $?
/proc/$$/exe -c '(sleep 0.1; kill -TERM $$) & trap "echo e" EXIT; sleep 5'; echo $?; /proc/$$/exe -c '(sleep 0.1; kill -TERM $$) & trap "echo e" EXIT; x=$(sleep 5; echo no); echo no'; echo $?; /proc/$$/exe -c '(sleep 0.1; kill -TERM $$) & trap "echo e" EXIT; sleep 5 | cat; echo no'; echo $?; /proc/$$/exe -c '(sleep 0.1; kill -TERM $$) & trap "echo e" EXIT; sleep 5 & wait; echo no'; echo $?; mkfifo ff; /proc/$$/exe -c '(sleep 0.1; kill -TERM $$) & trap "echo e" EXIT; echo x >ff; echo no'; echo $?; /proc/$$/exe -c '(sleep 0.1; kill -TERM $$) & trap "echo e" EXIT; read x < <(sleep 5); echo no'; echo $?; /proc/$$/exe -c '(sleep 0.1; kill -TERM $$) & trap "echo e" EXIT; while ((1)); do ((n++)); done; echo no'; echo $?

### Ctrl+C belongs to the program that runs
exec 2>/dev/null
printf 'sleep 0.05; kill -INT $PPID; sleep 0.1; exit $1\n' >takes; printf 'sleep 0.05; kill -INT $PPID; sleep 0.1; kill -INT $$\n' >dies
/proc/$$/exe -c 'sh takes 0; echo "on $?"; sh takes 130; echo "on $?"; sh dies; echo no'; echo $?; /proc/$$/exe -c 'trap "echo e \$?" EXIT; sh dies; echo no'; echo $?; /proc/$$/exe -c 'trap "echo i" INT; sh dies; echo "on $?"'; echo $?; /proc/$$/exe -c 'for i in 1 2; do sh dies || echo no; done; echo no'; echo $?; /proc/$$/exe -c 'sh -c "kill -INT \$\$"; echo "on $?"'; echo $?; /proc/$$/exe -c 'kill -INT $$; echo no'; echo $?
/proc/$$/exe -c '(sh -c "kill -INT \$\$; echo no"; echo "in $?"; kill -INT $BASHPID; echo on) & wait $!; echo $?'; /proc/$$/exe -c 'sh -c "kill -INT \$\$; echo on" | cat & wait $!; echo $?'

### exec that fails, and its options
exec 2>/dev/null
/proc/$$/exe -c 'trap "echo e" EXIT; exec nosuch; echo no'; echo $?; /proc/$$/exe -c 'trap "echo e" EXIT; exec /nope/x; echo no'; echo $?; /proc/$$/exe -c 'trap "echo e" EXIT; exec /tmp; echo no'; echo $?; /proc/$$/exe -c 'shopt -s execfail; trap "echo e" EXIT; trap "echo t" TERM; exec /nope/x; echo "on $?"; kill -TERM $$; echo on'; echo $?
exec -z; echo $?; exec -a; echo $?; (exec -ahello sh -c 'echo $0'); (exec -la hello sh -c 'echo $0'); (exec -c /usr/bin/env)

### ERR and RETURN traps that call functions
/proc/$$/exe -c 'set -eE; end() { echo "in $1"; false; echo no; }; trap "end err" ERR; trap "end exit" EXIT; false; echo no'; echo $?; /proc/$$/exe -c 'trap "echo err; exit 3" ERR; trap "echo e; false; echo f" EXIT; false; echo no'; echo $?
set -T; end() { echo "r ${FUNCNAME[*]}"; }; f() { :; }; printf ':\n' >s; trap end RETURN; f; . ./s; trap - RETURN; set +T

### which programs in the background Ctrl+C doesn't reach
s=/proc/$$/exe; t() { echo "== $1"; $s -c "$1" $s 2>/dev/null; }
for c in '"$0" -c trap' '/bin/sh -c "kill -INT \$\$; echo on"' 'x=1 "$0" -c trap' '"$0" -c trap | cat' 'echo a | "$0" -c trap' 'command "$0" -c trap' '{ "$0" -c trap; }' '("$0" -c trap)' '("$0" -c trap & wait)' 'f() { "$0" -c trap; }; f' 'true && "$0" -c trap' '! "$0" -c trap' 'eval "$0 -c trap"' 'exec "$0" -c trap' 'if true; then "$0" -c trap; fi' 'x=$("$0" -c trap & wait); echo "$x"'; do t "$c & wait"; done

### a wrong subscript in a list
t() { printf 'a=(one two three)\n%s\necho "$? [${a[*]}] ${!a[*]} [${b[*]}]"\n' "$1" >s; /proc/$$/exe s 2>&1; }; t 'a=([a b]=1 [2]=2); echo no'; t 'a=(x y [a b]=1 z); echo no'; t 'a+=(x [1/0]=1 z); echo no'; t 'declare -a a=(x [a b]=1 z); echo no'; t 'a=(x $((1/0)) z); echo no'; t 'b=(x [a b]+=1); echo no'; t 'eval "a=(x [a b]=1); echo no"; echo no'; t '(a=(x [a b]=1); echo no); echo on'
t 'a=(x [-9]=1 z); echo on'; t 'n=-7; a=(x [$n]=1 [n]+=2 z); echo on'; t 'a+=(x [-1]=1 [-9]=2 z); echo on'; t 'declare -a a=([5]=a [-1]=b [-7]=c d); echo on'

### checkhash looks for a program again when it has gone
mkdir p q; printf '#!/bin/sh\necho p\n' >p/t1; printf '#!/bin/sh\necho q\n' >q/t1; chmod +x p/t1 q/t1; PATH=$PWD/p:$PWD/q:$PATH; hash rm chmod
shopt -s checkhash; echo $?; shopt checkhash; t1; chmod -x p/t1; t1; rm p/t1; t1; hash -r; mv q/t1 p; t1; mv p/t1 q; (t1); x=$(t1); echo "$x"; t1 | cat; t1 & wait; rm q/t1; t1 2>/dev/null; echo $?; shopt -u checkhash; shopt -p checkhash
s=/proc/$$/exe; $s -c '{ test -d /tmp && \builtin shopt -s checkhash; } 2>/dev/null || :; { eval '"'echo a; false'"' </dev/null && pwd >| f1; }'; echo $?; ls f1 2>/dev/null

### cdable_vars, varredir_close and cdspell
mkdir dir; d=$PWD/dir; cd d 2>/dev/null; echo $?; shopt -s cdable_vars cdspell varredir_close; cd d >/dev/null; echo $? "${PWD##*/}"; cd ..; cd nope 2>/dev/null; echo $?; cd ./d 2>/dev/null; echo $?; cd dri 2>/dev/null; echo $?
echo a {fd}>o1; { echo b >&$fd; } 2>/dev/null; echo $?; { echo c >&$fd; } {fd}>o1; cat o1; exec {fd}>o2; echo d >&$fd; cat o2; exec {fd}>&-; shopt -u varredir_close; : {fd}>o3; echo e >&$fd; cat o3

### the word of >& runs once, and its quotes go twice
n=0; echo a >& "f$((n++))$(echo x >>c)"; /bin/echo b >& "g$((n++))$(echo x >>c)"; { echo c; } >& "h$((n++))$(echo x >>c)"; f() { echo d; }; f >& "i$((n++))"; cat f0 g1 h2 i3; echo "$n" $(wc -l <c); echo e >& "it's"; echo f >& 'd "q"'; echo g >& 'x\q'; echo h >& "k-"; echo i &> "m'n"; printf '<%s>\n' *

### too many arguments end the whole text
for c in 'return 1 2' 'exit 1 2' 'break 1 2' 'shift 1 2'; do eval "f() { for i in 1 2; do $c; echo no; done; }
f
echo no"; echo "no"; done 2>/dev/null
echo "on $?"; printf 'shift 1 2\necho no\n' >s; . ./s 2>/dev/null; echo no
echo "on $?"

### exit in a sourced text first leaves its redirections
printf 'while :; do exit 6; done >made\n' >l1; printf '{ echo a; false; } >made\n' >l2; printf 'f() { echo a; exit 6; }; f >made\n' >l3; printf 'exit 6 >made\n' >l4
for l in l1 l2 l3 l4; do for how in '. ./L' '. ./L >over' 'eval "$(cat L)"' 'g() { . ./L; }; g' '{ . ./L; } >over'; do /proc/$$/exe -c "trap 'echo trap' EXIT; set -e; ${how//L/$l}; echo no" 2>/dev/null; echo "$l $how $? $(cat made) $(cat over 2>/dev/null)"; rm -f made over; done; done

### the ERR trap and the one command of a stage
set -E; trap 'echo err' ERR; f() { false; }; false | cat; echo 1; f | cat; echo 2; true | f; echo 3; true | false; echo 4; eval false | cat; echo 5; command false | cat; echo 6; { false; } | cat; echo 7; false & wait; echo 8; f & wait; echo 9; x=$(false) | cat; echo 10

### brackets that never close, and lists of tables that begin with a word
for c in 'declare -A m=([k<(]=v)' 'a[k<(]=v' 'echo ${a[k<(]}' 'echo ${a[k$(]}' 'a=([1>(]=v)' 'a=(1 $x$('; do printf '%s\necho no\n)\necho no\n' "$c" >s; /proc/$$/exe s 2>/dev/null; echo $?; done
declare -A m=( w [k]=v ["a b"]=c); declare -p m; m=(a [k]=v x y); declare -p m; m=(a [k]+=v); declare -p m; m+=(z [1]=2); declare -p m

### exit codes of expansions that end the shell, with -c and in a file
for e in '${y?}' '$n' '${1@Z}'; do for c in 'echo E' '(echo E); echo $?' 'x=$(echo E; echo no); echo $?' 'echo E | cat; echo ${PIPESTATUS[0]}' '{ echo E; } | cat; echo ${PIPESTATUS[0]}' 'true | echo E; echo $?' 'true | (echo E); echo $?' '/bin/echo E & wait $!; echo $?' '{ echo E; } & wait $!; echo $?' 'f() { echo E; }; f | cat; echo ${PIPESTATUS[0]}; (f); echo $?' 'x=$(echo E | cat; echo ${PIPESTATUS[0]}); echo $x' 'eval "echo E"; echo no'; do /proc/$$/exe -c "set -u; ${c//E/$e}" 2>/dev/null; echo "-c $?"; echo "set -u; ${c//E/$e}" >s; /proc/$$/exe s 2>/dev/null; echo "file $?"; done; done; /proc/$$/exe -c 'echo ${x@}; echo $?'; /proc/$$/exe -c 'x=1; echo ${x@}' 2>/dev/null; echo $?

### in POSIX mode a script takes the word behind > as one name
set -o posix; v='a b' w='*' e=; echo 1 >$v; /bin/echo 2 >$w; { echo 3; } >$v.$w; echo 4 >$e; echo 5 >"$e"; echo 6 >& $v; set -- c d; echo 7 >$@; echo 8 >$(echo e f); cat <$v; echo $? 2>/dev/null; set +o posix; printf '<%s>\n' *; cat 'c d' 'e f'

### a plain variable as an array, cut
w=keep e=; declare -n r=w; for c in '"${w[@]:1}"' '${w[@]:1:2}' '"${w[*]:1}"' '"${w[@]: -2}"' '"${w[@]:9}"' '"${w[@]:4}"' '"${w[@]:0:0}"' '"${e[@]:1}"' '"${e[@]:0}"' '"${r[@]:1}"' '"${nope[@]:1}"' '"${w[@]: -9}"'; do eval "set -- $c"; echo "$c $# <$1>"; done

### an unset name in front of a mistake in a formula
for c in 'v="k o"; echo $((v + 1))' 'v="k o"; ((v))' 'echo $((k +))' 'k=1; echo $((k z))' '[[ "k 1" -eq 1 ]]' 'echo $((k = 3 4))' 'echo $((1 ; k))' 'echo $((k ; 1))' 'echo $((0 && k +))' 'v="1/0"; echo $((v +))' 'a=(1); echo $((a[k] +))' 'echo $((k + 1/0))'; do for h in 'set -u; ' '' 'set -eu; '; do /proc/$$/exe -c "$h$c; echo on" 2>&1 | sed 's/^[^ ]*exe: //'; echo "$h$c ${PIPESTATUS[0]}"; done; done

### a redirection that fails ends the program, not the script
for r in '$u' '${u?x}' '$((1/0))' '${a[1/0]}' '"$u"/x'; do for c in '/bin/echo a > R' 'nosuch > R' 'command cat > R' 'command echo a > R' 'echo a > R' '(echo a) > R' '{ echo a; } > R' 'x=1 > R' 'x=1 < R' '< R' '/bin/cat < R || echo or' 'if /bin/cat <<< R; then echo y; else echo n; fi' '/bin/echo a >ok >R >ok2'; do for h in 'set -u' 'set -eu'; do /proc/$$/exe -c "$h; ${c//R/$r}; echo on \$?" 2>/dev/null; echo "-c $?"; echo "$h; ${c//R/$r}; echo on \$?" >s; /proc/$$/exe s 2>/dev/null; echo "file $? $(ls)"; rm -f ok ok2; done; done; done

### POSIX mode: what ends a script
echo fi >bad; for c in 'echo $((1/0))' 'x=$((1 +))' 'echo ${x!}' 'r=2' 'r=2 echo x' 'r=2 /bin/echo x' 'r=2 :' 'r=2 f' 'z=1 r=2 cd /' 'for r in 1; do echo no; done' 'f2() { for r in 1; do :; done; echo in; }; f2' 'r=2 || echo or' 'readonly r=3' 'export r=3' 'command export r=3' 'export -Z' 'command export -Z' 'builtin set -Z' 'set -Z' 'set -o nope' 'unset -Z' 'trap -Z' 'exec -Z' '. -Z' 'eval -Z' 'times -Z' 'return x' 'break x' '. ./nofile' 'command . ./nofile' '. ./bad' 'eval "("' 'command eval "(" ' 'eval "false" || echo or' 'shift 9' 'getopts a r -a' 'echo $((r=2))' '[[ 1/0 -eq 1 ]]' '((1/0))' 'echo ${x:1/0}'; do for h in 'set -o posix; ' ''; do t="f() { echo in; }; readonly r=1; $h$c"; /proc/$$/exe -c "$t; echo on \$?" 2>/dev/null; echo "-c $?"; echo "$t; echo same
echo on \$?" >s; /proc/$$/exe s 2>/dev/null; echo "$h$c $?"; done; done

### set -u and the length of what isn't an array
for v in : 'a=()' 'declare -a a' 'declare -A a' 'a=x' 'a=(1)' 'a=(1); unset "a[0]"' 'declare -n a=b' 'declare -A a=([k]=v)'; do for x in '${#a[@]}' '${#a[*]}' '${#a[3]}' '${#a}' '$((a[3]))' '${a[@]}' '${!a}'; do /proc/$$/exe -c "set -u; $v; echo \"<$x>\"
echo on \$?" 2>/dev/null; echo "$v $x $?"; done; done; /proc/$$/exe -c 'set -u; if [ ${#a[@]} -gt 0 ]; then echo y; else echo n; fi' 2>/dev/null; echo $?

### the name behind >& is looked at twice
touch f1 g1 g2; for v in 'f*' 'g*' 'n*' '{a,b}' 'x{1..2}' '[f]1' 'a b' '~/x' '"3"' '#x' 'a|b' 'a\'; do HOME=$PWD/h; mkdir -p h; echo out >& "$v"; echo "<$v> $?"; for f in * h/*; do [ -s "$f" ] && echo "$f $(cat "$f")"; done; rm -f -- * h/* 2>/dev/null; touch f1 g1 g2; done 2>/dev/null

### a last backslash on standard input
printf 'echo a \\' | /proc/$$/exe; printf 'echo b\\\\' >s; /proc/$$/exe <s; printf 'echo c\necho d\\' | /proc/$$/exe; printf '\\' | /proc/$$/exe; echo $?; printf 'echo e \\\n' >s; /proc/$$/exe <s

### shift with nothing left
set --; shift; echo $?; set -o posix; shift; echo $?; shift 2; echo $?; set +o posix; shopt -s shift_verbose; shift; echo $?; shift 3; echo $?; shift -- 1; echo $?; f() { shift; echo $? $#; }; f; f 1; set -- a; shift 2; echo $? $#

### functions written out: a here-document in front of a connector
f1() { cat <<'EOF' | tr a-z A-Z
body $x
EOF
}
f2() { cat <<EOF && echo yes || echo no
b
EOF
echo after; }
f3() { cat <<EOF | {
b
EOF
cat; }; }
f4() { cat <<EOF |& sort
b
EOF
}
f5() { if cat <<A | grep a && cat <<B; then
a
A
b
B
echo y; fi; x=$(cat <<EOF | sort
q
EOF
); echo "$x"; }
f6() { cat <<EOF & wait
bg
EOF
}
for f in f1 f2 f3 f4 f5 f6; do declare -f $f; $f; eval "$(declare -f $f)"; $f; declare -f $f | cksum; done

### functions written out: a here-document behind the brace
g() { cat <<X; }
a $1 \
b
X
h() { cat <<-Y; cat <<'Z'; }; k() (cat <<K)
	b
	Y
c $1
Z
k
K
if true; then m() { cat <<M | tr m n; } 2>&1; fi
mm
M
for f in g h k m; do $f 1; declare -f $f; eval "$(declare -f $f)"; $f 2; done; export -f g; bash -c 'g 3'

### functions written out: joined lines and coproc
j() { [ -n "$1" ]\
 && echo a\
b "c\
d" 'e\
f' $((1 +\
 2)); ((1 +\
 1)); }
j x; declare -f j; c() { coproc cat </dev/null; wait; }; c; d() { coproc X while read l; do echo "<$l>"; done; echo hi >&${X[1]}; read -r y <&${X[0]}; echo "$y"; kill $X_PID; }; d 2>/dev/null; declare -f d

### the letters of functions
a() { :; }; b() { :; }; t() { :; }; export -f a; readonly -f b; declare -ft t; declare -F; declare -F -x; declare -Fr; declare -Ft; export -fp; readonly -f; declare -f; declare -fp a; declare -f a; declare -F a; declare -F -p a b; export -nf a; declare -F; set | grep -c 'declare -f'

### options that are only remembered
for o in histappend hostcomplete histreedit histverify lithist checkjobs huponexit mailwarn progcomp promptvars autocd checkwinsize cmdhist extquote gnu_errfmt direxpand dirspell compat32 globasciiranges sourcepath; do shopt -s $o; shopt $o; shopt -u $o; shopt -p $o; done; shopt -s histappend checkjobs; echo $BASHOPTS; (shopt -u histappend); shopt histappend; shopt -s compat31 compat44; shopt | grep compat; /proc/$$/exe -l -c 'shopt -p login_shell' 2>/dev/null; shopt login_shell
mkdir d; echo 'echo found' >d/lib; PATH=$PWD/d:$PATH; . lib; shopt -u sourcepath; . lib 2>/dev/null; echo $?; echo 'echo here' >lib; . lib; shopt -s sourcepath; . lib

### bind without a line editor
bind '"\e[A": history-search-backward'; echo $?; bind 'set bell-style none' 2>/dev/null; echo $?; bind; echo $?; bind -x '"\C-l": clear' 2>/dev/null; echo $?; bind -Z; echo $?

### a DEBUG trap that forbids commands
shopt -s extdebug; echo $-; trap '[[ $BASH_COMMAND != rm* ]]' DEBUG
touch x1 x2 x3 x4 x5 x6 x7 x8 x9; rm x1; rm x2 | cat; echo | rm x3; (rm x4); y=$(rm x5); rm x6 & wait; { rm x7; }; f() { rm x8; }; f; eval 'rm x9'; true && rm x1; if rm x1; then echo gone; fi; for i in x1; do rm $i; done; ls
t() { [[ $BASH_COMMAND == 'echo in2' ]] && return 2; return 0; }; trap t DEBUG; f() { echo in; echo in2; echo in3; }; f; echo $?; trap - DEBUG; shopt -u extdebug; echo $-; f; declare -F f; set -T; trap 'echo "D $BASH_COMMAND"' DEBUG; f; echo a | cat; trap - DEBUG

### what comes from the environment, and SHLVL
s=/proc/$$/exe; HOSTNAME=abc HOSTTYPE=x OSTYPE=y MACHTYPE=z PS4='_ ' $s -c 'echo $HOSTNAME $HOSTTYPE $OSTYPE $MACHTYPE "$PS4"; declare -p HOSTNAME PS4'; HOSTNAME= $s -c 'echo "[$HOSTNAME]"'; env -u TERM $s -c 'echo $TERM; declare -p TERM OPTIND'; OPTIND=1+1; echo $OPTIND
export SHLVL=3; for c in env 'true && env' 'env; true' '(env)' 'x=$(env); echo "$x"' 'exec env' 'f() { env; }; f' '{ env; }' 'env & wait' 'x=1 env' 'command env' 'eval env' 'env >o; grep SHLVL o; rm o' 'env | cat' '(true; env)' 'SHLVL=7; env' '(exec env)'; do echo "$c: $($s -c "$c" | grep SHLVL)"; echo "$c" >f; $s f | grep SHLVL; done; for l in 0 -1 5x '' 998 999 1000; do SHLVL=$l $s -c 'echo $SHLVL' 2>/dev/null; SHLVL=$l $s -c env 2>/dev/null | grep SHLVL; done
