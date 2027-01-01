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
sh -c 'kill -9 $$'; sh -c 'kill -15 $$'; echo a | sh -c 'read x; kill -9 $$'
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

### empty hash listings and deletions before the first entry
hash
hash -l >listing
echo "$?"
hash -d absent other 2>diag
echo "$?"
hash -t absent
echo "$?"
hash -r
PATH=$PATH
set -e
hash -d absent
echo reached
hash

### hash after reset, deleting the last entry and changing PATH
hash -p /bin/true pick
hash -r
hash -l
hash -d pick
echo "$?"
hash -p /bin/true pick
hash -d pick
hash -l
hash -d pick
echo "$?"
hash -p /bin/true pick
PATH=$PATH
hash -l
hash -d pick
echo "$?"
hash

### hash deletion processes mixed names even after a miss
hash -p /bin/true pick other
hash -d absent pick ./other
echo "$?"
hash -l
hash -dt other
echo "$?"
hash -d other other absent
echo "$?"
hash -l
hash

### temporary PATH and subshells leave the parent hash table fresh
PATH=/usr/bin:/bin cat /dev/null
hash -d cat
echo "$?"
(hash -p /bin/true pick; hash -d pick; hash -d pick)
echo "$?"
hash -d pick
echo "$?"
hash -l
hash

### disabled hashing bypasses old entries and leaves the hash table alone
mkdir a b
ln -s /bin/echo a/pick
ln -s /bin/true b/pick
PATH=a:b
hash -p /bin/true pick
set +h
type pick
command -v pick
pick selected >out
(pick sub)
echo "$(pick substitution)"
set -h
pick hidden
hash
hash -r
set +o hashall
pick first
/bin/mv a/pick a/old
pick second
echo "$?"
set -o hashall
hash

### hash by name refreshes PATH and discards failures
mkdir bin
ln -s /bin/echo bin/pick
printf 'plain\n' >bin/blocked
PATH=bin
hash -p /bin/true pick
(hash pick; pick local; hash)
pick hidden
hash pick
hash
pick refreshed
hash -p /bin/true gone
hash gone
echo "$?"
hash blocked
echo "$?"
hash

### a stale hash entry is forgotten after a failed lookup
mkdir bin
ln -s /bin/echo bin/pick
PATH=bin
pick first
/bin/mv bin/pick bin/old
shopt -s checkhash
pick missing >out
echo "$?"
hash
hash -p /missing/pick pick
shopt -u checkhash
set -o posix
/bin/mv bin/old bin/pick
pick restored
hash

### cached relative programs use the current directory without rewriting the table
mkdir bin
ln -s /bin/echo bin/pick
PATH=bin
hash pick
hash -t pick
hash -lt pick
type pick
command -v pick
hash -l
hash
/bin/mv bin/pick bin/old
hash -t pick
hash

### program lookup precedes redirection even when the input cannot open
mkdir bin
ln -s /bin/echo bin/pick
PATH=bin
pick first <missing
echo "$?"
hash
pick second 2>diag <$(hash >during; echo missing)
echo "$?"
hash
pick third <$(/bin/mv bin/pick bin/old; echo /dev/null)
echo "$?"
hash

### temporary program PATH selects the executable but redirects see the old cache
mkdir a b
ln -s /bin/echo a/pick
ln -s /bin/true b/pick
PATH=b
x=old
hash -p b/pick pick
hash
PATH=a x=new pick selected <$(echo "$PATH $x" >during; hash >>during; echo /dev/null)
echo "$? $PATH $x"
hash
hash -d pick
echo "$?"
pick restored
hash

### temporary program PATH clears the cache after a failed redirect
mkdir a b
ln -s /bin/echo a/pick
ln -s /bin/true b/pick
PATH=b
hash pick
hash
PATH=a pick skipped 2>diag <$(echo "$PATH" >during; hash >>during; echo missing)
echo "$? $PATH"
hash
hash -d pick
echo "$?"

### temporary program PATH and permanent changes in a subshell
mkdir a b
ln -s /bin/echo a/pick
ln -s /bin/true b/pick
PATH=b
hash pick
(
  PATH=b PATH=a pick temporary <$(hash >during; echo /dev/null)
  echo "$? $PATH"
  hash
  PATH=a
  pick permanent <$(hash >changed; echo /dev/null)
  echo "$? $PATH"
  hash
)
echo "$? $PATH"
hash
x=new pick original <$(hash >ordinary; echo /dev/null)
hash

### temporary program PATH is exported while redirection uses the original variables
mkdir a
ln -s /usr/bin/printenv a/show
PATH=b
x=old
hash -p /bin/false show
PATH=a x=$PATH show PATH x <$(echo "$PATH $x" >during; hash >>during; echo /dev/null)
echo "$? $PATH $x"
hash

### temporary program PATH leaves inherited hits local to redirect substitutions
mkdir a b
ln -s /bin/echo a/pick
ln -s /bin/true b/pick
PATH=b
hash pick
(
  pick
  hash
  PATH=a pick selected <$(pick; hash >during; hash -t pick >>during; hash >>during; echo /dev/null) 2>diag
  echo "$?"
  hash
)
hash
PATH=a x=$(echo value; hash >prefix) pick selected <$(pick; hash >again; echo /dev/null)
hash

### temporary PATH before echo clears the cache before expanding its redirect
PATH=b
hash -p b/pick pick
set -x
PATH=a echo hi <$(hash >during; echo /dev/null)
echo "$? $PATH"
hash
hash -d pick

### temporary PATH before command clears the cache but still finds the program
mkdir a
ln -s /bin/echo a/pick
PATH=b
hash -p /usr/bin/false pick
PATH=a command pick arg <$(hash >during; echo /dev/null)
echo "$? $PATH"
hash
hash -d pick

### temporary PATH before a function clears the cache even if the redirect fails
f() { echo "$PATH"; hash; }
PATH=b
hash -p b/pick pick
PATH=a f <$(hash >during; echo missing)
echo "$? $PATH"
hash
hash -d pick

### temporary PATH expands before a function redirect that still sees the old values
f() { echo "$PATH $x"; hash; }
PATH=b
x=old
hash -p /usr/bin/false pick
PATH=$(hash >before; echo a) x=new f <$(echo "$PATH $x" >during; hash >>during; echo /dev/null)
echo "$? $PATH $x"
hash
hash -d pick

### temporary PATH in a subshell leaves the outer cache and unrelated redirects alone
PATH=b
hash -p /usr/bin/false pick
(
  x=new PATH=a echo hi 3>out <$(hash >during; echo /dev/null)
  echo "$? $PATH"
  hash
  hash -d pick
)
echo "$? $PATH"
x=new echo ok <$(hash >after; echo /dev/null)
hash
hash -d pick

### command counts a cached lookup before the redirect even when it fails
mkdir b
ln -s /bin/true b/pick
PATH=b
x=old
hash pick
x=new command pick <$(echo "$x" >during; hash >>during; echo /dev/null)
echo "$? $x"
hash
x=new command pick 2>diag <$(hash >again; echo missing)
echo "$? $x"
hash
hash -d pick

### command keeps the cache when a readonly PATH rejects the assignment
PATH=b
readonly PATH
hash -p /bin/true pick
PATH=a command pick <$(hash >during; echo missing)
echo "$? $PATH"
hash
hash -d pick

### later assignment lists the original cache and sees PATH restored
mkdir a b
ln -s /usr/bin/printenv a/show
ln -s /bin/true b/pick
PATH=b
hash pick
PATH=a x=$(hash >prefix; echo "$PATH") show PATH x
echo "$? $PATH"
hash
hash -d pick
echo "$?"

### later assignment restores temporary variables after the first command
mkdir a b
ln -s /usr/bin/printenv a/show
PATH=b
q=old
hash -p /bin/false show
PATH=a q=new x=$(echo "$PATH $q" >"$q"; hash >prefix; echo "$PATH $q") show PATH q x
echo "$? $PATH $q"
hash
PATH=a q=new x=$(q=changed; echo "$PATH $q") show PATH q x
echo "$? $PATH $q"
PATH=a q=new x=$(echo "$PATH $q" | /bin/cat; echo "$PATH $q") show PATH q x
echo "$? $PATH $q"

### later assignment searches temporary PATH once then uses the original PATH
mkdir a b
ln -s /usr/bin/printenv a/show
ln -s /bin/echo a/pick
ln -s /bin/true b/pick
PATH=b
hash pick
PATH=a x=$(pick first; hash >prefix; pick second; hash >>prefix; echo "$PATH") show PATH x <$(hash >during; echo /dev/null)
echo "$? $PATH"
hash

### later assignment substitutions each inherit the prefix even if input fails
mkdir a b
ln -s /usr/bin/printenv a/show
PATH=b
hash -p /bin/true pick
PATH=a x=$(hash >first; echo "$PATH") y=$(hash >second; echo "$PATH") show PATH x y 2>diag <$(hash >during; echo missing)
echo "$? $PATH"
hash

### later assignment lookup and hits stay inside the substitution
mkdir a b
ln -s /usr/bin/printenv a/show
ln -s /bin/true b/pick
PATH=b
hash pick
(
  PATH=a x=$(hash -t pick; echo "$? $PATH"; hash >prefix) show PATH x
  echo "$? $PATH"
  hash
)
hash

### missing cached launch writes to redirected stderr until the path is refreshed
mkdir a b
ln -s /bin/true a/pick
ln -s /bin/echo b/pick
PATH=a:b
hash pick
/bin/mv a/pick a/old
pick >out 2>diag
echo "$?"
hash
pick 2>&1 >separate
echo "$?"
pick >combined 2>&1
echo "$?"
shopt -s checkhash
pick restored >result 2>again
echo "$?"
hash
echo after >&2

### missing cached launch in the current directory retries PATH before redirection
mkdir bin
ln -s /bin/true pick
ln -s /bin/echo bin/pick
PATH=.:bin
hash pick
/bin/mv pick old
pick replacement >out 2>diag
echo "$?"
hash
/bin/mv bin/pick bin/old
hash -p ./pick pick
pick 2>missing
echo "$?"
hash

### failed launch through a symlink appends errors and respects closed stderr
mkdir bin
printf 'plain\n' >bin/blocked
ln -s blocked bin/link
ln -s saved diag
echo keep >saved
PATH=bin
blocked 2>>diag >out
echo "$?"
link 2>>diag
echo "$?"
blocked 2>unused 2>&-
echo "$?"
blocked 2>&- 2>reopened
echo "$?"
blocked 2>early <missing
echo "$?"
blocked <missing 2>late
echo "$?"
echo after >&2

### failed launch follows descriptor copies in their original order
echo plain >blocked
./blocked 9>first 8>&9 2>&8 9>&- 8>&-
echo "$?"
./blocked 2>saved 8>&2 2>other 2>&8
echo "$?"
./blocked 8>early 2>&8 <missing
echo "$?"
./blocked 8>bad 2>&8 1>&9
echo "$?"
exec 8>outer
./blocked 2>&8
echo "$?"
echo after >&8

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

### set -n 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -n; echo no; rm -f a

### set -n 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
true; set -n; false

### set -n 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
false; set -n; true

### set -n 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo bye' EXIT; set -n; echo x

### set -n 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo bye' EXIT; (exit 3); set -n

### set -n 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while :; do set -n; done; echo end

### set -n 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
until false; do set -n; done; echo end

### set -n 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for i in 1 2; do set -n; echo $i; done

### set -n 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for ((i=0;i<3;i++)); do set -n; done

### set -n 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { set -n; echo x; }; f; echo y

### set -n 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(set -n; echo x; rm -f a); echo "[$x]$?"

### set -n 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(false; set -n; true); echo $?

### set -n 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(set -n; exit 3); echo $?

### set -n 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
true | { set -n; rm -f a; }; echo $?

### set -n 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ set -n; rm -f a; } | cat; echo $?

### set -n 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ set -n; rm -f a; } & wait $!; echo $?

### set -n 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'set -n; rm -f a'; rm -f b

### set -n 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -n && rm -f a || rm -f b

### set -n 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
if set -n; then rm -f a; else rm -f b; fi

### set -n 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
case x in x) set -n; rm -f a;; esac

### set -n 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
! set -n; rm -f a

### set -n 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ set -n; set +n; rm -f a; }

### set -n 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -n; set +n; rm -f a

### set -n 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -n; rm -f a
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### set -n 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -n; rm -f a
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### set -n 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'set -n; rm -f a' USR1; kill -USR1 $$; rm -f b

### set -n 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; set -n; false; rm -f a

### set -n 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -n; [[ a == a ]] && ((1)); rm -f a

### set -n 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
select x in a; do set -n; rm -f a; done <<<1

### a read-only name 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; r=2 || echo c; rm -f a

### a read-only name 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; if r=2; then :; fi; rm -f a

### a read-only name 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; r=2 : || echo c; rm -f a

### a read-only name 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; r=2 true || echo c; rm -f a

### a read-only name 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; r=2 /bin/true || echo c; rm -f a

### a read-only name 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; read r <<<2 || echo c$?; rm -f a

### a read-only name 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; read -a r <<<2 || echo c$?; rm -f a

### a read-only name 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; printf -v r x || echo c$?; rm -f a

### a read-only name 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; mapfile r <<<x || echo c$?; rm -f a

### a read-only name 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; getopts a r -a || echo c$?; rm -f a

### a read-only name 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; ((r=2)) || echo c$?; rm -f a

### a read-only name 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; let r=2 || echo c$?; rm -f a

### a read-only name 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; : $((r=2)) || echo c$?; rm -f a

### a read-only name 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; : $((r++)) || echo c$?; rm -f a

### a read-only name 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; unset r || echo c$?; rm -f a

### a read-only name 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; declare r=2 || echo c$?; rm -f a

### a read-only name 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; export r=2 || echo c$?; rm -f a

### a read-only name 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; readonly r=2 || echo c$?; rm -f a

### a read-only name 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; f() { local r=2; echo in; }; f || echo c$?; rm -f a

### a read-only name 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; for r in a; do :; done || echo c$?; rm -f a

### a read-only name 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; for ((r=0;r<2;r++)); do break; done || echo c$?; rm -f a

### a read-only name 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; select r in a; do break; done <<<1 || echo c$?; rm -f a

### a read-only name 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly PWD; cd dir || echo c$?; rm -f x

### a read-only name 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly OLDPWD; cd dir || echo c$?; rm -f x

### a read-only name 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly PWD; pushd dir || echo c$?; rm -f x

### a read-only name 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly -a r=(1); r[0]=2 || echo c$?; rm -f a

### a read-only name 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly -a r=(1); r=(2) || echo c$?; rm -f a

### a read-only name 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly -a r=(1); r+=(2) || echo c$?; rm -f a

### a read-only name 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; r+=2 || echo c$?; rm -f a

### a read-only name 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=; : ${r:=2} || echo c$?; rm -f a

### a read-only name 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; f() { :; }; readonly -f f; f() { echo n; } || echo c$?; rm -f a

### a read-only name 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; f() { :; }; readonly -f f; unset -f f || echo c$?; rm -f a

### a read-only name 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly REPLY; read <<<x || echo c$?; rm -f a

### a read-only name 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly OPTIND; getopts a o -a || echo c$?; rm -f a

### a read-only name 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly BASH_REMATCH; [[ a =~ a ]] || echo c$?; rm -f a

### a read-only name 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly w=1; true & wait -n -p w || echo c$?; rm -f a

### a read-only name 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; exec {r}>f || echo c$?; rm -f a

### a read-only name 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; : {r}>f || echo c$?; rm -f a

### a read-only name 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; (r=2) || echo c$?; rm -f a

### a read-only name 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; x=$(r=2; echo in) || echo c$?; rm -f a

### a read-only name 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly r=1; r=2 || echo c; rm -f a

### a read-only name 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly r=1; read r <<<2; echo $?; for r in a; do echo in; done; echo $?; printf -v r x; echo $?; mapfile r <<<x; echo $?; getopts a r -a; echo $?

### a read-only name 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { :; }; readonly -f f; f() { :; }; echo $?; unset -f f; echo $?; declare -f f

### a read-only name 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo E$?' ERR; readonly r=1; for r in a; do :; done; echo $?

### a read-only name 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo X$?' EXIT; set -e; readonly r=1; for r in a; do :; done || echo c; echo n

### a read-only name 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo E$?' ERR; set -e; readonly r=1; for r in a; do :; done; echo n

### a read-only name 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly r=1; exec {r}>f; echo $?; ls f

### local - 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -u; shopt -s nullglob; echo $-; }; f; echo $-; shopt nullglob

### local - 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -ef; g; echo $-; }; g() { set +f; echo $-; }; f; echo $-

### local - 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; local -; set -f; }; f; echo $-

### local - 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local - x=1; set -f; echo $x; }; f; echo $-

### local - 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -f; return 3; }; f; echo $? $-

### local - 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -e; false; echo no; }; f; echo after

### local - 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -e; false; echo no; }; f || echo after; echo $-

### local - 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() ( local -; set -f; echo $- ); f; echo $-

### local - 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; (set -f; echo $-); echo $-; x=$(set -u; echo $-); echo $x $-; }; f

### local - 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -o posix; }; f; set -o | grep posix

### local - 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -C; echo x > a; }; f; echo y > a; cat a

### local - 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -x; :; }; f; :

### local - 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -- 1 2; echo $#; }; f; echo $#

### local - 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
local -; echo $?

### local - 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -; echo $?

### local - 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { declare -; echo $?; }; f

### local - 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -p; local x=1; local -p; }; f

### local - 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; local -p; }; f

### local - 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -o pipefail -o noclobber; }; f; set -o | grep -E 'pipefail|noclob'

### local - 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; g; echo $-; }; g() { local -; set -f; }; f

### local - 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -=x; echo $?; }; f

### local - 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -a; y=1; }; f; z=2; env | grep -E '^[yz]='

### local - 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; shopt -so noglob; echo *; }; f; echo *

### local - 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; set -f; h; }; h() { echo $-; }; f; echo *

### descriptors 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; shopt expand_aliases; set +o posix; shopt expand_aliases

### descriptors 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt > s1; set -o posix; shopt > s2; diff s1 s2; set +o posix; shopt | diff s1 -; rm s1 s2

### descriptors 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o > s1; set -o posix; set -o | diff s1 -; rm s1

### descriptors 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
POSIXLY_CORRECT=1; shopt expand_aliases; unset POSIXLY_CORRECT; shopt expand_aliases

### descriptors 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases; set -o posix; set +o posix; shopt expand_aliases

### descriptors 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo oops >&10; } > f; echo $?

### descriptors 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { echo oops >&11; } 2>g; } > f; echo $?

### descriptors 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ ( echo oops >&10 ); } > f; echo $?

### descriptors 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ x=$( echo oops >&10 ); echo "$?$x"; } > f; echo $?

### descriptors 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ true | echo oops >&10; } > f; echo $?

### descriptors 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ /bin/echo oops >&10; } > f; echo $?

### descriptors 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 10>&-; echo in; } > f; echo out

### descriptors 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 10>g; echo in; echo t >&10; } > f; echo out; echo u >&10

### descriptors 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec {v}>g; echo $v; } > f; echo out; echo u >&$v

### descriptors 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo x; } 10>g > f; echo $?

### descriptors 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo x >&10; } 10>g > f; echo $?

### descriptors 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo x >&10; } > f 10>g; echo $?

### descriptors 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
/bin/echo x 11>f 10>g; ls f g

### descriptors 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
sh -c 'echo A >&11; echo B >&10' 11>f 10>g

### descriptors 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
sh -c 'echo A >&3; echo B >&4' 4>g 3>f

### descriptors 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
true | echo hi >&3

### descriptors 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
true | { echo hi >&3; }

### descriptors 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
true | { echo hi >&4; } 3>f

### descriptors 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x 2>f >&3

### descriptors 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(cd dir; echo hi >&3)

### descriptors 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(cd dir; { echo hi >&3; } 3>f; cd ..; echo *); echo *

### descriptors 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(cd dir; exec 3>f; echo hi >&3; cd ..); echo *

### descriptors 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(echo hi >/dev/stdout); echo "[$x]"

### descriptors 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(echo hi >/dev/fd/1); echo "[$x]"

### descriptors 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(echo hi >/proc/self/fd/1); echo "[$x]"

### descriptors 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(echo hi >/dev/stderr); echo "[$x]"

### descriptors 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(echo hi 2>/dev/null >/dev/stderr); echo "[$x]"

### descriptors 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo hi >f 2>/dev/stdout; cat f

### descriptors 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo hi 2>f >/dev/stderr; cat f

### descriptors 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo hi >/dev/stdout; } > f; cat f

### descriptors 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[ -s /dev/stdin ] < a; echo $?; [ -f /dev/stdin ] < a; echo $?; [ -p /dev/stdin ] < a; echo $?; test -s /dev/fd/0 < a; echo $?; [[ -s /dev/stdin ]] < a; echo $?

### descriptors 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$([ -p /dev/stdout ] && echo pipe || echo no); echo $x; x=$([[ -p /dev/fd/1 ]] && echo pipe || echo no); echo $x; [ -p /dev/stdout ]; echo $?

### descriptors 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x | [ -p /dev/stdin ]; echo $?; echo x | { [ -p /dev/stdin ]; echo $?; }

### descriptors 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[ -t 0 ] < a; echo $?; x=$([ -t 1 ]; echo $?); echo $x

### descriptors 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
read x < /dev/stdin < a; echo $x; . /dev/stdin <<<'echo sourced'; echo $?

### descriptors 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
source /dev/stdin < a; echo $?; exec < a; read x < /dev/stdin; echo $x

### descriptors 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat < a > f 2>/dev/stdout; cat f; cd /dev/fd/9 9<dir 2>&1; echo $?

### descriptors 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for i in 3 4 5 6 7 8 9 10 11 12; do eval "exec $i>&-"; done > f; echo out

### descriptors 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 10>g; echo t >&10; } > f; echo out

### descriptors 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (exec 10>g; echo t >&10); echo u >&10; } > f; echo out

### descriptors 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( { exec 10>g; echo t >&10; } > f; echo u >&10 ); echo out

### descriptors 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { exec 10>g; echo t >&10; }; f > f; echo u >&10

### descriptors 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 11>g; echo t >&11; } > f; echo u >&11

### descriptors 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 12>g; echo t >&12; } > f 2>h; echo u >&12

### descriptors 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { exec 10>g; echo t >&10; }; echo v >&10; } > f; echo u >&10

### descriptors 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while read -r l; do exec 10<b 11<b; echo "$l"; done < a; echo after; cat <&10

### descriptors 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while read -r l; do exec 10<b; read m <&10; echo "$l$m"; done < a; read m <&10; echo $?

### descriptors 55
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 10>&1; echo t >&10; } > f; echo u >&10

### descriptors 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 10>&-; echo t >&10; } > f; echo u >&10

### descriptors 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 10>&- 10>g; echo t >&10; } > f; echo u >&10

### descriptors 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 10>&-; exec 10>g; echo t >&10; } > f; echo u >&10

### descriptors 59
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { exec 200>g; echo t >&200; }; f > f; echo u >&200

### descriptors 60
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { echo x; } 10>g; echo y >&10; } > f; echo z

### descriptors 61
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { echo x >&10; } 10>g; echo y >&10; } > f; echo z

### descriptors 62
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ /bin/echo x 10>g; echo y >&10; } > f; echo z

### descriptors 63
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo x 10>g >&10; echo y >&10; } > f; echo z

### descriptors 64
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 10>g; /bin/echo t >&10; } > f; echo out

### descriptors 65
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 10>g; { echo t >&10; } > h; } > f; echo out

### descriptors 66
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 5000>f; echo $?

### descriptors 67
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x 5000>f; echo $?

### descriptors 68
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec >&-; echo x; read y < a; echo $y >&2; cat a > f; x=$(echo hi); echo "$x" >&2

### descriptors 69
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec <&-; x=$(cat <<<hi); echo $x; echo q | { read z; echo $z; }; read w; echo $?; cat <(echo ps)

### descriptors 70
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec <&- >&- 2>f; echo hi; x=$(echo in; echo er >&2); echo "$x" >&2; echo a | cat >&2

### descriptors 71
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 0<&- 1>&-; echo a | { read x; echo "$x" >&2; }; for i in 1 2; do read y < a; echo $y >&2; done

### descriptors 72
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec >&-; read x; echo $x >&2; } < a; echo back

### descriptors 73
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec {v}<a; read x <&$v; echo $x; exec {v}<&-; read x <&$v; echo $?

### descriptors 74
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec {v}>&9; echo $?; exec 5>&1 {w}>&5-; echo hi >&$w; echo no >&5

### descriptors 75
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec >&-; sleep 1; } | { cat; echo done; }

### descriptors 76
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf 'l1\nl2\nl3\nl4\n' | { read x; exec 3>&1; read y; echo got $x $y; read z; echo $z >&3; }

### descriptors 77
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf 'l1\nl2\nl3\nl4\n' | { read x; exec 3>&- 4>&-; read y; echo $x $y; exec 3<&0; read z <&3; read w; echo $z $w; }

### descriptors 78
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf 'l1\nl2\nl3\nl4\n' | { read x; (read y; echo sub $y); read z; echo $x $z; { read p; echo bg $p; } <&0 & wait; cat; }

### descriptors 79
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf 'l1\nl2\nl3\nl4\n' > n; exec 3<n; read x <&3; (read y <&3; echo $y); read z <&3; echo $x $z; head -c3 <&3

### descriptors 80
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mapfile -u 9 q; echo $?; read -u 9 q; echo $?; mapfile q <&9; echo $?

### what a subshell puts back 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ ( echo oops >&10 ); } > f; echo $?

### what a subshell puts back 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ x=$( echo oops >&10 ); echo "$?$x"; } > f; echo $?

### what a subshell puts back 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ true | echo oops >&10; } > f; echo $?

### what a subshell puts back 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ true | { echo oops >&10; }; } > f; echo $?

### what a subshell puts back 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (echo oops >&10; echo $?); } > f; echo $?

### what a subshell puts back 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (/bin/echo oops >&10; echo $?); } > f; echo $?

### what a subshell puts back 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (exec 10>g; echo in); echo oops >&10; } > f; echo $?

### what a subshell puts back 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( { echo oops >&10; } > f; echo $? )

### what a subshell puts back 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo oops >&10; }; f > f; (f > g)

### what a subshell puts back 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( echo x; echo oops >&10 ) > f; echo $?

### what a subshell puts back 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( echo x; { echo oops >&11; } 2>h ) > f; echo $?

### what a subshell puts back 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ read x <&10; } < a; echo $? $x

### what a subshell puts back 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ ( read x <&10; echo $? $x ); } < a

### what a subshell puts back 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo q | { { read x <&10; } < a; echo $? $x; }

### what a subshell puts back 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(BASH_ARGV0=x; echo $0); echo ${0##*/}

### what a subshell puts back 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
SECONDS=50; (SECONDS=5; echo $SECONDS); echo $SECONDS

### what a subshell puts back 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo old; }; (readonly -f f); f() { echo new; }; f

### what a subshell puts back 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo old; }; x=$(export -f f); env | grep -c BASH_FUNC

### what a subshell puts back 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo old; }; (declare -ft f); declare -F f; declare -pF f

### what a subshell puts back 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(shopt -s execfail); shopt execfail; (shopt -u globskipdots); shopt globskipdots

### what a subshell puts back 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
pushd dir >/dev/null; (dirs -c); dirs; x=$(dirs -c); dirs

### what a subshell puts back 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(OPTIND=7); echo $OPTIND; set -- -ab; getopts ab o; (getopts ab o; echo $o); getopts ab o; echo $o

### what a subshell puts back 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(LC_ALL=C; x=é; echo ${#x}); x=é; echo ${#x}

### what a subshell puts back 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
false | true; x=$(true | false | true); echo ${PIPESTATUS[@]}; (true | false); echo ${PIPESTATUS[@]}

### what a subshell puts back 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -a; (z=1); env | grep -c ^z=; (set +a; y=1; env | grep -c ^y=)

### what a subshell puts back 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" USR1; (trap); (trap - USR1; trap); trap

### what a subshell puts back 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(set -o posix; x=1 :; echo $x); echo "[$x]"; (POSIXLY_CORRECT=1); set -o | grep posix

### what a subshell puts back 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(IFS=:; x=a:b; printf "<%s>" $x); x="a:b c"; printf "<%s>" $x

### what a subshell puts back 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(PATH=/nonexist; ls); ls dir; x=$(PATH=; type ls); type -t ls

### what a subshell puts back 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exec 5>f; echo hi >&5); echo no >&5; cat f

### what a subshell puts back 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(cd dir; (cd ..; (cd dir); pwd); pwd) | sed "s,.*/w,w,"; pwd | sed "s,.*/w,w,"

### what a subshell puts back 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(cd dir; y=$(cd ..; pwd); echo ${y##*/} ${PWD##*/}); echo $x ${PWD##*/}; echo *

### what a subshell puts back 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
true | (cd dir; true | (cd ..; echo *); echo *); echo *

### what a subshell puts back 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(cd dir; f() { (cd ..; echo *); }; f; echo *); echo *

### what a subshell puts back 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m=([a]=1); (m[b]=2; unset "m[a]"); declare -p m; a=(1 2); (a+=(3); unset "a[0]"); declare -p a

### scripts on standard input, sourcing, /dev/stdin 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly r=1; select r in a; do echo in; break; done <<<1; echo $?

### scripts on standard input, sourcing, /dev/stdin 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; for ((i=1/0;;)); do break; done || echo c; echo n

### scripts on standard input, sourcing, /dev/stdin 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; for ((i=1/0;;)); do break; done; echo n

### scripts on standard input, sourcing, /dev/stdin 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; for 1x in a; do :; done || echo c; echo n

### scripts on standard input, sourcing, /dev/stdin 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; f() { :; }; readonly -f f; f() { echo n; }; echo n

### scripts on standard input, sourcing, /dev/stdin 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; f() { :; }; readonly -f f; unset -f f; echo n

### scripts on standard input, sourcing, /dev/stdin 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local b=1 -  a=2; local -p; }; f

### scripts on standard input, sourcing, /dev/stdin 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -; local; }; f

### scripts on standard input, sourcing, /dev/stdin 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { typeset -; echo $?; }; f

### scripts on standard input, sourcing, /dev/stdin 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly r=1; f() { local r; echo $?; local r=2; echo $?; declare r=3; echo $?; local -a r=(1); echo in; }; f; echo $?

### scripts on standard input, sourcing, /dev/stdin 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly r=1; f() { local a=1 r=2 b=3; echo $? $a $b; }; f

### scripts on standard input, sourcing, /dev/stdin 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly w=1; true & wait -n -p w; echo $?

### scripts on standard input, sourcing, /dev/stdin 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; . lib

### scripts on standard input, sourcing, /dev/stdin 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; . lib || echo c; echo n

### scripts on standard input, sourcing, /dev/stdin 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; . ./nolib || echo c; echo n

### scripts on standard input, sourcing, /dev/stdin 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; command . lib; echo $?

### scripts on standard input, sourcing, /dev/stdin 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; . dir; echo $?

### scripts on standard input, sourcing, /dev/stdin 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
. dir; echo $?; . nolib; echo $?

### scripts on standard input, sourcing, /dev/stdin 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'echo cwd' > lib; . lib; shopt -u sourcepath; . lib

### scripts on standard input, sourcing, /dev/stdin 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'echo cwd' > lib; chmod 000 lib; . lib; echo $?

### scripts on standard input, sourcing, /dev/stdin 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir p; echo 'echo path' > p/lib; echo 'echo cwd' > lib; PATH=$PWD/p; . lib; set -o posix; . lib

### scripts on standard input, sourcing, /dev/stdin 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir -p p/lib; echo 'echo cwd' > lib; PATH=$PWD/p; . lib; echo $?

### scripts on standard input, sourcing, /dev/stdin 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo 'echo cwd' > lib; PATH=$PATH:.; . lib
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo 'echo cwd' > lib; PATH=$PATH:; . lib
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
shopt -s expand_aliases
alias e='echo hi'
e there
e
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
shopt -s expand_aliases
alias o='if true; then'
o
echo in
fi
echo out
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
shopt -s expand_aliases
alias m='echo a
echo b
echo c'
m x
echo d
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
shopt -s expand_aliases
alias r='read x; echo got $x'
r
the line
echo after
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
shopt -s expand_aliases
alias c='cat'
c
these
lines
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
shopt -s expand_aliases
alias ls='ls -d'
ls dir
alias a='b ' b='echo '
a a b
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
shopt -s expand_aliases
alias h='cat <<E'
h
text
E
echo x
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -t
rm -f a
rm -f b
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -t; rm -f a
rm -f b
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo a; set -v
echo b
set +v
echo c
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
x=1/0
echo $((x))
echo after
set -e
echo $((x))
echo no
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -e
readonly r=1
r=2
rm -f a
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
cat <<E
text
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
f() {
echo in
}
f
return 3
echo $?
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval "alias z='echo z'"
shopt -s expand_aliases
z
set -o posix
alias q='echo q'
q
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo ${x?no}
echo after
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -u
echo $nope
echo after
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo "a
b"
if
echo no
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
declare a=(1 2
echo x
echo y
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo bye' EXIT
exit 3
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
exec < a
echo no
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
exec 0<&-
echo no
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
while read l; do echo "<$l>"; done
1
2
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo one \
two
echo a\
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### scripts on standard input, sourcing, /dev/stdin 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
alias o='if true; then'
o
echo in
fi

### scripts on standard input, sourcing, /dev/stdin 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
alias e='echo hi'; e
e
eval e
f() { e; }; f
$(echo e); \e; 'e'; x=$(e); echo $x; (e)

### scripts on standard input, sourcing, /dev/stdin 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
alias e='echo hi'
e; unalias e
e

### scripts on standard input, sourcing, /dev/stdin 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; set +o posix
alias e='echo hi'
e

### scripts on standard input, sourcing, /dev/stdin 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo hi > /dev/stdout 2>&1; x=/dev/stderr; y=$(echo hi > $x 2>/dev/null); echo "[$y]"; z=$(echo hi 2>&1 > $x); echo "[$z]"

### scripts on standard input, sourcing, /dev/stdin 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
sh -c 'echo o; echo e >&2' 2>f >/dev/stderr; cat f; sh -c 'echo o; echo e >&2' >f 2>/dev/stdout; cat f

### scripts on standard input, sourcing, /dev/stdin 55
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(sh -c 'echo o; echo e >&2' 2>/dev/stdout); echo "[$x]"; x=$( { echo o; echo e >&2; } 2>/dev/stdout); echo "[$x]"

### scripts on standard input, sourcing, /dev/stdin 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(cat /dev/stdin <<<hi); echo $x; x=$(cat < /dev/stdin <<<hi); echo $x; echo p | { x=$(</dev/stdin); echo $x; }

### scripts on standard input, sourcing, /dev/stdin 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
read x < /dev/fd/0 <<< q; echo $x; exec 5<a; read x </dev/fd/5; echo $x; read x < /dev/fd/7; echo $?

### scripts on standard input, sourcing, /dev/stdin 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo a; echo b >/dev/stdout; echo c; } > f; cat f; { echo a; echo b >>/dev/stdout; echo c; } > f; cat f

### scripts on standard input, sourcing, /dev/stdin 59
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x | tee /dev/stderr 2>f >g; cat f g; [ /dev/stdin -ef a ] < a; echo $?; [ a -nt /dev/stdin ] < b; echo $?

### scripts on standard input, sourcing, /dev/stdin 60
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[ -r /dev/fd/5 ] 5<a; echo $?; [ -t 1 ]; echo $?; [ -e /dev/fd/9 ]; echo $?; x=$([ -e /dev/stdout ]; echo $?); echo $x; test -c /dev/stdin; echo $?

### scripts on standard input, sourcing, /dev/stdin 61
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <&0 & wait; (cat; echo e) <&0 & wait

### signals and named pipes 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' USR1; mkfifo p; exec 3<>p; (sleep .3; kill -USR1 $$; sleep .4; echo v >&3) & read x <&3; echo "$? $x"

### signals and named pipes 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t; exit 5' USR1; mkfifo p; exec 3<>p; (sleep .3; kill -USR1 $$) & read x <&3; echo "$? $x"

### signals and named pipes 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' USR1; mkfifo p; exec 3<>p; (sleep .3; kill -USR1 $$) & read -t 0.8 x <&3; echo "$? $x"

### signals and named pipes 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' USR1; mkfifo p; exec 3<>p; (printf ab >&3; sleep .3; kill -USR1 $$; sleep .2; echo c >&3) & read x <&3; echo "$? $x"

### signals and named pipes 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' USR1; mkfifo p; exec 3<>p; (printf ab >&3; sleep .3; kill -USR1 $$; sleep .2; printf cd >&3) & read -n 4 x <&3; echo "$? $x"

### signals and named pipes 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' USR1; mkfifo p; exec 3<>p; (printf ab >&3; sleep .3; kill -USR1 $$; sleep .2; echo c >&3) & read -t 2 x <&3; echo "$? $x"

### signals and named pipes 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' USR1; (sleep .3; kill -USR1 $$; sleep .3; echo v) | read x; echo "$? $x"

### signals and named pipes 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' USR1; (sleep .3; kill -USR1 $$; sleep .3; echo v) | while read x; do echo "$? $x"; done; echo end

### signals and named pipes 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' USR1; (sleep .3; kill -USR1 $$; sleep .3; echo v; echo w) | { mapfile m; echo "${#m[@]}"; }; echo end

### signals and named pipes 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' USR1; mkfifo p; (sleep .3; kill -USR1 $$; sleep .3; echo v > p) & read x < p; echo "$? $x"

### signals and named pipes 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' USR1; mkfifo p; (sleep .3; kill -USR1 $$; sleep .3; echo v > p) & cat < p; echo "$?"

### signals and named pipes 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & sleep .8; echo "$?"

### signals and named pipes 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & (sleep .8; rm -f a; echo in); echo "$?"

### signals and named pipes 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & x=$(sleep .8; rm -f a; echo in); echo "$? $x"

### signals and named pipes 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & true | { sleep .8; rm -f a; echo in; }; echo "$?"

### signals and named pipes 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & f() ( sleep .8; rm -f a; echo in ); f; echo "$?"

### signals and named pipes 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & ( ( sleep .8; rm -f a ); echo in $?); echo "$?"

### signals and named pipes 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & ( x=$( sleep .8; rm -f a ); echo in $?); echo "$?"

### signals and named pipes 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & ( sleep .8 ) || { echo no $?; exit 9; }; rm -f a

### signals and named pipes 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & ( f() { sleep .8; echo f; }; f; echo in ); echo $?

### signals and named pipes 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & ( cd dir; sleep .8; rm -f x ); echo $?

### signals and named pipes 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & ( sleep .8 | cat; rm -f a ); echo $?

### signals and named pipes 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & ( read -t 1 x <> <(:); rm -f a ); echo $?

### signals and named pipes 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & ( mkfifo p; read x < p; rm -f a ); echo $?

### signals and named pipes 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & ( mkfifo p; cat < p; rm -f a ); echo $?

### signals and named pipes 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & cat <(sleep .8; echo ps; rm -f a); echo $?; sleep .7

### signals and named pipes 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' TERM; (sleep .3; kill -TERM $$) & ( sleep .8; rm -f a; echo in ); echo "$?"

### signals and named pipes 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' TERM; (sleep .3; kill -TERM $$) & x=$( sleep .8; rm -f a; echo in ); echo "$? $x"

### signals and named pipes 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t; exit 3' TERM; (sleep .3; kill -TERM $$) & while :; do :; done

### signals and named pipes 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t; exit 3' TERM; (sleep .3; kill -TERM $$) & while sleep .1; do :; done

### signals and named pipes 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t; exit 3' TERM; (sleep .3; kill -TERM $$) & select x in a b; do echo $x; done < <(sleep 2)

### signals and named pipes 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' TERM; trap 'echo X' EXIT; (sleep .3; kill -TERM 0) & ( sleep .8; rm -f a ); echo $?

### signals and named pipes 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' INT; (sleep .3; kill -INT 0) & ( sleep .8; rm -f a; echo in ); echo $?

### signals and named pipes 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; (sleep .3; kill -INT 0) & ( trap 'echo inner' INT; sleep .8; echo in $? ); echo $?

### signals and named pipes 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; set -e; (sleep .3; kill -INT 0) & ( sleep .8; : ); rm -f a

### signals and named pipes 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' CHLD; (exit 1); /bin/true; ( /bin/true; /bin/true ); echo end

### signals and named pipes 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' WINCH; kill -WINCH $$; x=$(kill -WINCH $$; echo in); echo $x; (kill -WINCH $$; echo sub)

### signals and named pipes 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'x=1; echo t' USR1; (kill -USR1 $$; echo sub); echo $x; y=$(kill -USR1 $$; echo sub); echo $x $y

### signals and named pipes 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; cat <f >o & echo x >f; wait; cat o

### signals and named pipes 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; { cat; } <f >o & echo x >f; wait; cat o

### signals and named pipes 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; cat f >o & echo x >f; wait; cat o

### signals and named pipes 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; cat <f | tr x y & echo x >f; wait

### signals and named pipes 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; echo x | cat >f & cat f; wait

### signals and named pipes 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; /bin/echo x >f & cat <f; wait

### signals and named pipes 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; A=1 cat <f >o & echo x >f; wait; cat o

### signals and named pipes 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f g; cat <f >g & echo x >f & cat <g; wait

### signals and named pipes 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; tr a b <f & exec 3>f; echo a >&3; exec 3>&-; wait

### signals and named pipes 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; (sleep .2; echo x >f) & cat <f; echo $?; x=$(echo y >f & cat <f); echo $x

### signals and named pipes 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; (sleep .2; echo x >f) & x=$(cat <f; echo $?); echo $x; echo z >f & x=$(cat <f); echo $x

### signals and named pipes 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; (sleep .2; echo x >f) & cat <f | tr x y; echo ${PIPESTATUS[@]}

### signals and named pipes 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; cat <f 2>&1 >o & echo x >f; wait; cat o; jobs; echo $?

### signals and named pipes 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; f=f; cat <$f >o & echo x >$f; wait; cat o; cat <$(echo f; echo e >> log) & echo x >f; wait; cat log

### signals and named pipes 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; set -C; cat <f >|o & echo x >f; wait; cat o

### signals and named pipes 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo f; exec 5<>f; cat <&5 & p=$!; echo x >&5; sleep .2; kill $p; wait $p 2>/dev/null; echo $?

### names, brackets and folders 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 11>&-; echo in; } > f 2>g; echo out; echo err >&2

### names, brackets and folders 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 10>&-; echo in; } > f 2>g; echo out; echo err >&2

### names, brackets and folders 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec 10>&-; echo in; } 2>g < a; echo out; read x; echo $x

### names, brackets and folders 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { export x; }; x=t f; echo ${x-u}; env | grep ^x=

### names, brackets and folders 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { export x=n; }; x=t f; echo ${x-u}; env | grep ^x=

### names, brackets and folders 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { export x; x=q; }; x=t f; echo ${x-u}

### names, brackets and folders 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { readonly x; }; x=t f; echo ${x-u}; x=z; echo $x

### names, brackets and folders 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { declare -x x; }; x=t f; echo ${x-u}

### names, brackets and folders 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { declare -g x; }; x=t f; echo ${x-u}

### names, brackets and folders 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { declare -g x=in; echo $x; }; x=t f; echo ${x-u}

### names, brackets and folders 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { declare -gx x; }; x=t f; echo ${x-u}

### names, brackets and folders 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { typeset -g x+=1; echo $x; }; x=t f; echo ${x-u}

### names, brackets and folders 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { local x; export x; }; x=t f; echo ${x-u}

### names, brackets and folders 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { g; }; g() { export x; }; x=t f; echo ${x-u}

### names, brackets and folders 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { unset x; echo ${x-u}; export x; }; x=t f; echo ${x-u}

### names, brackets and folders 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; x=t export x; echo $x; y=t readonly y; echo $y; x=1 eval 'export x'; echo $x

### names, brackets and folders 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 3>f; n=3; echo hi >&$n-; ls; echo no >&3; cat f

### names, brackets and folders 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 3>f; n=3-; echo hi >&$n; ls; echo yes >&3; cat f 3-

### names, brackets and folders 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 3<a; n=3-; cat <&$n; echo $?; cat <&3-; echo $?; cat <&3

### names, brackets and folders 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s nullglob; printf '<%s>' [] []a] [!] [a/b] a[/b] x[a]b '[a]' \[a] [a\] [ a] [[ ]] [[:alpha:]; echo

### names, brackets and folders 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s failglob; echo a[; echo $?; echo [z]; echo $?

### names, brackets and folders 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cd dir; mv ../dir ../d2; pwd -P | sed 's,.*/,,'; pwd | sed 's,.*/,,'; cd .; echo $?; pwd | sed 's,.*/,,'

### names, brackets and folders 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
ln -s dir l; cd l; rm ../l; pwd -P | sed 's,.*/,,'; cd ..; pwd -P | sed 's,.*/w,w,'

### names, brackets and folders 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
ln -s dir l; cd l; (cd ..; rm l; mkdir l); pwd -P | sed 's,.*/,,'; echo *

### names, brackets and folders 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir x; cd x; rmdir ../x; cd ../dir; echo $? ${PWD##*/}; cd ../x/../dir; echo $?; cd ../a/..; echo $?; cd ../nope/..; echo $?

### names, brackets and folders 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
unset t; readonly t; : ${t:=dir}
echo $?

### names, brackets and folders 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly t=; : ${t:=dir}
echo $?; x=${t:=d}
echo $?; echo "${t:=d}"
echo $?

### names, brackets and folders 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -ai a; i=0; echo ${a[i++]:=1+1} $i ${a[
]}; declare -A m; echo ${m[k]:=v} ${m[k]}; declare -u u; echo ${u:=abc} $u

### names, brackets and folders 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m=([x]=1); k=; echo "[${m[$k]}]" $?; echo "${m[$k]-d}"; m[$k]=1; echo $?; echo "${#m[$k]}"; unset "m[$k]"; echo $?

### names, brackets and folders 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a=(1 2); x='a[$(echo 1; echo r >&2)]'; test -v "$x"; echo $?; [[ -v $x ]]; echo $?; [ -v 'a[7]' ]; echo $?; declare -A m=([k]=1); k=k; test -v 'm[$k]'; echo $?; test -v 'm[k]'; echo $?; printf -v 'a[$(echo 1)]' z; echo ${a[1]}

### names, brackets and folders 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s compat31; [[ abc =~ 'a.c' ]]; echo $?; [[ abc =~ a'.'c ]]; echo $?; [[ abc == 'a?c' ]]; echo $?; shopt -u compat31; [[ abc =~ 'a.c' ]]; echo $?

### names, brackets and folders 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -l; trap -l; echo $?

### names, brackets and folders 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
kill -l; trap -l; kill -l 9 137 34 50
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### names, brackets and folders 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -l RTMIN rtmin+3 SIGRTMAX-2 RTMAX 40 49 50 64 32 33 65; kill -l SIGHUP hup 1 EXIT 0 ERR DEBUG

### names, brackets and folders 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo rt' RTMIN SIGRTMIN+2 40; trap -p; kill -RTMIN $$; kill -s RTMIN+2 $$; kill -40 $$; trap - RTMIN; trap

### names, brackets and folders 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 9>t; BASH_XTRACEFD=9; set -x; echo hi; x=1; [[ a ]]; set +x; unset BASH_XTRACEFD; echo no >&9; cat t

### names, brackets and folders 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 9>t; BASH_XTRACEFD=9; set -x; (echo sub); BASH_XTRACEFD=; echo z; set +x; cat t; echo q >&9

### names, brackets and folders 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
BASH_XTRACEFD=77; set -x; echo hi; BASH_XTRACEFD=x; echo b

### names, brackets and folders 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; (cd dir && true) && echo b; (echo c); (echo d; (echo e)); x=$(echo f; (echo g)); eval 'echo h; (echo i)'; . /dev/stdin <<<'echo j'

### names, brackets and folders 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
GLOBIGNORE=x; GLOBIGNORE=; touch .h; echo *; shopt dotglob; GLOBIGNORE=x; shopt dotglob; unset GLOBIGNORE; shopt dotglob; echo *

### names, brackets and folders 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
touch .h; f() { local GLOBIGNORE=x; echo *; }; f; echo *; (GLOBIGNORE=x; echo *); echo *; shopt dotglob

### names, brackets and folders 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
ln -s nowhere d; set -C; echo x > d; echo $?; mkfifo p; exec 3<>p; echo x > p; echo $?; echo y > /dev/null; echo y > dir; echo $?

### names, brackets and folders 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
TZ=Asia/Tokyo; printf '%(%H)T\n' 0; export TZ; printf '%(%H)T\n' 0; unset TZ; printf '%(%H)T\n' 0; f() { local TZ=Asia/Tokyo; printf '%(%H)T\n' 0; }; f; TZ=Asia/Tokyo printf '%(%H)T\n' 0

### names, brackets and folders 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf '%a|%A|%.2a|%.0a|%20a|%-12a|%+a|% a|%#a|%08a\n' 1.5 1 3.14159 2.5 0.1 1 1 1 1 1; printf '%a %a %a\n' 0 -0.0 inf

### joining and splitting 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; p() { printf '<%s>' "$@"; echo; }; p ${e-$@}; p ${e-$*}; p ${e-${a[@]}}; p ${e-${a[*]}}; p x${e-$@}y; p "${e-$@}"; p "${e-$*}"

### joining and splitting 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; p() { printf '<%s>' "$@"; echo; }; p ${e-"$@"}; p ${e-"$*"}; p ${e-"${a[@]}"}; p ${e:-$@z}; p ${e:-z$@}; f=1; p ${f+$@}; p ${f:+$*}; p ${f+"$@"}

### joining and splitting 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; p() { printf '<%s>' "$@"; echo; }; p ${e:=$@}; p $e; unset e; p ${e:=$*}; unset e; p "${e:=$@}"; x=${e-$@}; unset e; x=${e-$@}; p "$x"; x=${e-$*}; p "$x"; x=${e-"$@"}; p "$x"

### joining and splitting 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; p() { printf '<%s>' "$@"; echo; }; p ${a[@]#p}; p ${a[*]#p}; p "${a[@]#p}"; p "${a[*]#p}"; x=${a[@]#p}; p "$x"; x=${a[*]#p}; p "$x"; x=${@%b}; p "$x"; x=${*%b}; p "$x"

### joining and splitting 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; p() { printf '<%s>' "$@"; echo; }; x=${a[@]}; p "$x"; x=${a[*]}; p "$x"; x=$@; p "$x"; x=$*; p "$x"; x="$@"; p "$x"; x="${a[@]}"; p "$x"; x=${a[@]:1}; p "$x"; x=${a[*]:1:2}; p "$x"; x=${@:2}; p "$x"

### joining and splitting 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; p() { printf '<%s>' "$@"; echo; }; x=${a[@]/p/P}; p "$x"; x=${a[*]/p/P}; p "$x"; x=${a[@]^}; p "$x"; x=${a[@]^^}; p "$x"; x=${a[@],}; p "$x"; x=${a[@]@Q}; p "$x"; x=${a[@]@U}; p "$x"; x=${a[*]@U}; p "$x"; x=${@@Q}; p "$x"; x=${a[@]@E}; p "$x"; x=${@/p/P}; p "$x"

### joining and splitting 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; p() { printf '<%s>' "$@"; echo; }; cat <<< ${a[@]#p}; cat <<< ${a[@]}; cat <<< $@; cat <<< ${a[@]@U}; cat <<<"${a[@]@U}"; case ${a[@]@U} in *:*) echo colon;; *) echo no;; esac; [[ ${a[@]#p} == *:*:* ]]; echo $?; cat <<E
${a[@]#p} $@ ${e-$@} ${a[@]@U}
E

### joining and splitting 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; p() { printf '<%s>' "$@"; echo; }; p ${!a[@]}; p ${!a[*]}; p "${!a[*]}"; x=${!a[@]}; p "$x"; x=${!a[*]}; p "$x"; declare -A m=([k]='v w' ['a b']=c); p ${m[@]@k}; p "${m[@]@k}"; p ${m[*]@k}; p "${m[*]@k}"; x=${m[@]@k}; p "$x"; p "${m[@]@K}"; p ${m[@]@K}; p "${a[@]@k}"; p "${a[@]@K}"; p "${a[@]@a}"; p "${m[@]@A}"

### joining and splitting 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=$'\n'; p() { printf '<%s>' "$@"; echo; }; p ${e-$@}; p ${e-$*}; p ${e-${a[@]}}; p ${e-${a[*]}}; p x${e-$@}y; p "${e-$@}"; p "${e-$*}"

### joining and splitting 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=$'\n'; p() { printf '<%s>' "$@"; echo; }; p ${e-"$@"}; p ${e-"$*"}; p ${e-"${a[@]}"}; p ${e:-$@z}; p ${e:-z$@}; f=1; p ${f+$@}; p ${f:+$*}; p ${f+"$@"}

### joining and splitting 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=$'\n'; p() { printf '<%s>' "$@"; echo; }; p ${e:=$@}; p $e; unset e; p ${e:=$*}; unset e; p "${e:=$@}"; x=${e-$@}; unset e; x=${e-$@}; p "$x"; x=${e-$*}; p "$x"; x=${e-"$@"}; p "$x"

### joining and splitting 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=$'\n'; p() { printf '<%s>' "$@"; echo; }; p ${a[@]#p}; p ${a[*]#p}; p "${a[@]#p}"; p "${a[*]#p}"; x=${a[@]#p}; p "$x"; x=${a[*]#p}; p "$x"; x=${@%b}; p "$x"; x=${*%b}; p "$x"

### joining and splitting 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=$'\n'; p() { printf '<%s>' "$@"; echo; }; x=${a[@]}; p "$x"; x=${a[*]}; p "$x"; x=$@; p "$x"; x=$*; p "$x"; x="$@"; p "$x"; x="${a[@]}"; p "$x"; x=${a[@]:1}; p "$x"; x=${a[*]:1:2}; p "$x"; x=${@:2}; p "$x"

### joining and splitting 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=$'\n'; p() { printf '<%s>' "$@"; echo; }; x=${a[@]/p/P}; p "$x"; x=${a[*]/p/P}; p "$x"; x=${a[@]^}; p "$x"; x=${a[@]^^}; p "$x"; x=${a[@],}; p "$x"; x=${a[@]@Q}; p "$x"; x=${a[@]@U}; p "$x"; x=${a[*]@U}; p "$x"; x=${@@Q}; p "$x"; x=${a[@]@E}; p "$x"; x=${@/p/P}; p "$x"

### joining and splitting 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=$'\n'; p() { printf '<%s>' "$@"; echo; }; cat <<< ${a[@]#p}; cat <<< ${a[@]}; cat <<< $@; cat <<< ${a[@]@U}; cat <<<"${a[@]@U}"; case ${a[@]@U} in *:*) echo colon;; *) echo no;; esac; [[ ${a[@]#p} == *:*:* ]]; echo $?; cat <<E
${a[@]#p} $@ ${e-$@} ${a[@]@U}
E

### joining and splitting 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=$'\n'; p() { printf '<%s>' "$@"; echo; }; p ${!a[@]}; p ${!a[*]}; p "${!a[*]}"; x=${!a[@]}; p "$x"; x=${!a[*]}; p "$x"; declare -A m=([k]='v w' ['a b']=c); p ${m[@]@k}; p "${m[@]@k}"; p ${m[*]@k}; p "${m[*]@k}"; x=${m[@]@k}; p "$x"; p "${m[@]@K}"; p ${m[@]@K}; p "${a[@]@k}"; p "${a[@]@K}"; p "${a[@]@a}"; p "${m[@]@A}"

### joining and splitting 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=x; p() { printf '<%s>' "$@"; echo; }; p ${e-$@}; p ${e-$*}; p ${e-${a[@]}}; p ${e-${a[*]}}; p x${e-$@}y; p "${e-$@}"; p "${e-$*}"

### joining and splitting 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=x; p() { printf '<%s>' "$@"; echo; }; p ${e-"$@"}; p ${e-"$*"}; p ${e-"${a[@]}"}; p ${e:-$@z}; p ${e:-z$@}; f=1; p ${f+$@}; p ${f:+$*}; p ${f+"$@"}

### joining and splitting 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=x; p() { printf '<%s>' "$@"; echo; }; p ${e:=$@}; p $e; unset e; p ${e:=$*}; unset e; p "${e:=$@}"; x=${e-$@}; unset e; x=${e-$@}; p "$x"; x=${e-$*}; p "$x"; x=${e-"$@"}; p "$x"

### joining and splitting 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=x; p() { printf '<%s>' "$@"; echo; }; p ${a[@]#p}; p ${a[*]#p}; p "${a[@]#p}"; p "${a[*]#p}"; x=${a[@]#p}; p "$x"; x=${a[*]#p}; p "$x"; x=${@%b}; p "$x"; x=${*%b}; p "$x"

### joining and splitting 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=x; p() { printf '<%s>' "$@"; echo; }; x=${a[@]}; p "$x"; x=${a[*]}; p "$x"; x=$@; p "$x"; x=$*; p "$x"; x="$@"; p "$x"; x="${a[@]}"; p "$x"; x=${a[@]:1}; p "$x"; x=${a[*]:1:2}; p "$x"; x=${@:2}; p "$x"

### joining and splitting 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=x; p() { printf '<%s>' "$@"; echo; }; x=${a[@]/p/P}; p "$x"; x=${a[*]/p/P}; p "$x"; x=${a[@]^}; p "$x"; x=${a[@]^^}; p "$x"; x=${a[@],}; p "$x"; x=${a[@]@Q}; p "$x"; x=${a[@]@U}; p "$x"; x=${a[*]@U}; p "$x"; x=${@@Q}; p "$x"; x=${a[@]@E}; p "$x"; x=${@/p/P}; p "$x"

### joining and splitting 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=x; p() { printf '<%s>' "$@"; echo; }; cat <<< ${a[@]#p}; cat <<< ${a[@]}; cat <<< $@; cat <<< ${a[@]@U}; cat <<<"${a[@]@U}"; case ${a[@]@U} in *:*) echo colon;; *) echo no;; esac; [[ ${a[@]#p} == *:*:* ]]; echo $?; cat <<E
${a[@]#p} $@ ${e-$@} ${a[@]@U}
E

### joining and splitting 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=x; p() { printf '<%s>' "$@"; echo; }; p ${!a[@]}; p ${!a[*]}; p "${!a[*]}"; x=${!a[@]}; p "$x"; x=${!a[*]}; p "$x"; declare -A m=([k]='v w' ['a b']=c); p ${m[@]@k}; p "${m[@]@k}"; p ${m[*]@k}; p "${m[*]@k}"; x=${m[@]@k}; p "$x"; p "${m[@]@K}"; p ${m[@]@K}; p "${a[@]@k}"; p "${a[@]@K}"; p "${a[@]@a}"; p "${m[@]@A}"

### joining and splitting 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=:; p() { printf '<%s>' "$@"; echo; }; p ${e-$@}; p ${e-$*}; p ${e-${a[@]}}; p ${e-${a[*]}}; p x${e-$@}y; p "${e-$@}"; p "${e-$*}"

### joining and splitting 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=:; p() { printf '<%s>' "$@"; echo; }; p ${e-"$@"}; p ${e-"$*"}; p ${e-"${a[@]}"}; p ${e:-$@z}; p ${e:-z$@}; f=1; p ${f+$@}; p ${f:+$*}; p ${f+"$@"}

### joining and splitting 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=:; p() { printf '<%s>' "$@"; echo; }; p ${e:=$@}; p $e; unset e; p ${e:=$*}; unset e; p "${e:=$@}"; x=${e-$@}; unset e; x=${e-$@}; p "$x"; x=${e-$*}; p "$x"; x=${e-"$@"}; p "$x"

### joining and splitting 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=:; p() { printf '<%s>' "$@"; echo; }; p ${a[@]#p}; p ${a[*]#p}; p "${a[@]#p}"; p "${a[*]#p}"; x=${a[@]#p}; p "$x"; x=${a[*]#p}; p "$x"; x=${@%b}; p "$x"; x=${*%b}; p "$x"

### joining and splitting 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=:; p() { printf '<%s>' "$@"; echo; }; x=${a[@]}; p "$x"; x=${a[*]}; p "$x"; x=$@; p "$x"; x=$*; p "$x"; x="$@"; p "$x"; x="${a[@]}"; p "$x"; x=${a[@]:1}; p "$x"; x=${a[*]:1:2}; p "$x"; x=${@:2}; p "$x"

### joining and splitting 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=:; p() { printf '<%s>' "$@"; echo; }; x=${a[@]/p/P}; p "$x"; x=${a[*]/p/P}; p "$x"; x=${a[@]^}; p "$x"; x=${a[@]^^}; p "$x"; x=${a[@],}; p "$x"; x=${a[@]@Q}; p "$x"; x=${a[@]@U}; p "$x"; x=${a[*]@U}; p "$x"; x=${@@Q}; p "$x"; x=${a[@]@E}; p "$x"; x=${@/p/P}; p "$x"

### joining and splitting 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=:; p() { printf '<%s>' "$@"; echo; }; p ${!a[@]}; p ${!a[*]}; p "${!a[*]}"; x=${!a[@]}; p "$x"; x=${!a[*]}; p "$x"; declare -A m=([k]='v w' ['a b']=c); p ${m[@]@k}; p "${m[@]@k}"; p ${m[*]@k}; p "${m[*]@k}"; x=${m[@]@k}; p "$x"; p "${m[@]@K}"; p ${m[@]@K}; p "${a[@]@k}"; p "${a[@]@K}"; p "${a[@]@a}"; p "${m[@]@A}"

### joining and splitting 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=; p() { printf '<%s>' "$@"; echo; }; p ${e-$@}; p ${e-$*}; p ${e-${a[@]}}; p ${e-${a[*]}}; p x${e-$@}y; p "${e-$@}"; p "${e-$*}"

### joining and splitting 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=; p() { printf '<%s>' "$@"; echo; }; p ${e-"$@"}; p ${e-"$*"}; p ${e-"${a[@]}"}; p ${e:-$@z}; p ${e:-z$@}; f=1; p ${f+$@}; p ${f:+$*}; p ${f+"$@"}

### joining and splitting 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=; p() { printf '<%s>' "$@"; echo; }; x=${a[@]}; p "$x"; x=${a[*]}; p "$x"; x=$@; p "$x"; x=$*; p "$x"; x="$@"; p "$x"; x="${a[@]}"; p "$x"; x=${a[@]:1}; p "$x"; x=${a[*]:1:2}; p "$x"; x=${@:2}; p "$x"

### joining and splitting 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=; p() { printf '<%s>' "$@"; echo; }; x=${a[@]/p/P}; p "$x"; x=${a[*]/p/P}; p "$x"; x=${a[@]^}; p "$x"; x=${a[@]^^}; p "$x"; x=${a[@],}; p "$x"; x=${a[@]@Q}; p "$x"; x=${a[@]@U}; p "$x"; x=${a[*]@U}; p "$x"; x=${@@Q}; p "$x"; x=${a[@]@E}; p "$x"; x=${@/p/P}; p "$x"

### joining and splitting 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=; p() { printf '<%s>' "$@"; echo; }; p ${!a[@]}; p ${!a[*]}; p "${!a[*]}"; x=${!a[@]}; p "$x"; x=${!a[*]}; p "$x"; declare -A m=([k]='v w' ['a b']=c); p ${m[@]@k}; p "${m[@]@k}"; p ${m[*]@k}; p "${m[*]@k}"; x=${m[@]@k}; p "$x"; p "${m[@]@K}"; p ${m[@]@K}; p "${a[@]@k}"; p "${a[@]@K}"; p "${a[@]@a}"; p "${m[@]@A}"

### joining and splitting 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS='x '; p() { printf '<%s>' "$@"; echo; }; p ${e-$@}; p ${e-$*}; p ${e-${a[@]}}; p ${e-${a[*]}}; p x${e-$@}y; p "${e-$@}"; p "${e-$*}"

### joining and splitting 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS='x '; p() { printf '<%s>' "$@"; echo; }; p ${e-"$@"}; p ${e-"$*"}; p ${e-"${a[@]}"}; p ${e:-$@z}; p ${e:-z$@}; f=1; p ${f+$@}; p ${f:+$*}; p ${f+"$@"}

### joining and splitting 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS='x '; p() { printf '<%s>' "$@"; echo; }; p ${e:=$@}; p $e; unset e; p ${e:=$*}; unset e; p "${e:=$@}"; x=${e-$@}; unset e; x=${e-$@}; p "$x"; x=${e-$*}; p "$x"; x=${e-"$@"}; p "$x"

### joining and splitting 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS='x '; p() { printf '<%s>' "$@"; echo; }; p ${a[@]#p}; p ${a[*]#p}; p "${a[@]#p}"; p "${a[*]#p}"; x=${a[@]#p}; p "$x"; x=${a[*]#p}; p "$x"; x=${@%b}; p "$x"; x=${*%b}; p "$x"

### joining and splitting 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS='x '; p() { printf '<%s>' "$@"; echo; }; x=${a[@]}; p "$x"; x=${a[*]}; p "$x"; x=$@; p "$x"; x=$*; p "$x"; x="$@"; p "$x"; x="${a[@]}"; p "$x"; x=${a[@]:1}; p "$x"; x=${a[*]:1:2}; p "$x"; x=${@:2}; p "$x"

### joining and splitting 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS='x '; p() { printf '<%s>' "$@"; echo; }; x=${a[@]/p/P}; p "$x"; x=${a[*]/p/P}; p "$x"; x=${a[@]^}; p "$x"; x=${a[@]^^}; p "$x"; x=${a[@],}; p "$x"; x=${a[@]@Q}; p "$x"; x=${a[@]@U}; p "$x"; x=${a[*]@U}; p "$x"; x=${@@Q}; p "$x"; x=${a[@]@E}; p "$x"; x=${@/p/P}; p "$x"

### joining and splitting 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS='x '; p() { printf '<%s>' "$@"; echo; }; cat <<< ${a[@]#p}; cat <<< ${a[@]}; cat <<< $@; cat <<< ${a[@]@U}; cat <<<"${a[@]@U}"; case ${a[@]@U} in *:*) echo colon;; *) echo no;; esac; [[ ${a[@]#p} == *:*:* ]]; echo $?; cat <<E
${a[@]#p} $@ ${e-$@} ${a[@]@U}
E

### joining and splitting 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS='x '; p() { printf '<%s>' "$@"; echo; }; p ${!a[@]}; p ${!a[*]}; p "${!a[*]}"; x=${!a[@]}; p "$x"; x=${!a[*]}; p "$x"; declare -A m=([k]='v w' ['a b']=c); p ${m[@]@k}; p "${m[@]@k}"; p ${m[*]@k}; p "${m[*]@k}"; x=${m[@]@k}; p "$x"; p "${m[@]@K}"; p ${m[@]@K}; p "${a[@]@k}"; p "${a[@]@K}"; p "${a[@]@a}"; p "${m[@]@A}"

### joining and splitting 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=' x'; p() { printf '<%s>' "$@"; echo; }; p ${e-$@}; p ${e-$*}; p ${e-${a[@]}}; p ${e-${a[*]}}; p x${e-$@}y; p "${e-$@}"; p "${e-$*}"

### joining and splitting 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=' x'; p() { printf '<%s>' "$@"; echo; }; p ${e-"$@"}; p ${e-"$*"}; p ${e-"${a[@]}"}; p ${e:-$@z}; p ${e:-z$@}; f=1; p ${f+$@}; p ${f:+$*}; p ${f+"$@"}

### joining and splitting 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=' x'; p() { printf '<%s>' "$@"; echo; }; p ${e:=$@}; p $e; unset e; p ${e:=$*}; unset e; p "${e:=$@}"; x=${e-$@}; unset e; x=${e-$@}; p "$x"; x=${e-$*}; p "$x"; x=${e-"$@"}; p "$x"

### joining and splitting 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=' x'; p() { printf '<%s>' "$@"; echo; }; p ${a[@]#p}; p ${a[*]#p}; p "${a[@]#p}"; p "${a[*]#p}"; x=${a[@]#p}; p "$x"; x=${a[*]#p}; p "$x"; x=${@%b}; p "$x"; x=${*%b}; p "$x"

### joining and splitting 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=' x'; p() { printf '<%s>' "$@"; echo; }; x=${a[@]}; p "$x"; x=${a[*]}; p "$x"; x=$@; p "$x"; x=$*; p "$x"; x="$@"; p "$x"; x="${a[@]}"; p "$x"; x=${a[@]:1}; p "$x"; x=${a[*]:1:2}; p "$x"; x=${@:2}; p "$x"

### joining and splitting 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=' x'; p() { printf '<%s>' "$@"; echo; }; x=${a[@]/p/P}; p "$x"; x=${a[*]/p/P}; p "$x"; x=${a[@]^}; p "$x"; x=${a[@]^^}; p "$x"; x=${a[@],}; p "$x"; x=${a[@]@Q}; p "$x"; x=${a[@]@U}; p "$x"; x=${a[*]@U}; p "$x"; x=${@@Q}; p "$x"; x=${a[@]@E}; p "$x"; x=${@/p/P}; p "$x"

### joining and splitting 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=' x'; p() { printf '<%s>' "$@"; echo; }; cat <<< ${a[@]#p}; cat <<< ${a[@]}; cat <<< $@; cat <<< ${a[@]@U}; cat <<<"${a[@]@U}"; case ${a[@]@U} in *:*) echo colon;; *) echo no;; esac; [[ ${a[@]#p} == *:*:* ]]; echo $?; cat <<E
${a[@]#p} $@ ${e-$@} ${a[@]@U}
E

### joining and splitting 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- 'p q' '' 'r:s' 'axb'; a=('p q' '' 'r:s' 'axb'); unset e; IFS=' x'; p() { printf '<%s>' "$@"; echo; }; p ${!a[@]}; p ${!a[*]}; p "${!a[*]}"; x=${!a[@]}; p "$x"; x=${!a[*]}; p "$x"; declare -A m=([k]='v w' ['a b']=c); p ${m[@]@k}; p "${m[@]@k}"; p ${m[*]@k}; p "${m[*]@k}"; x=${m[@]@k}; p "$x"; p "${m[@]@K}"; p ${m[@]@K}; p "${a[@]@k}"; p "${a[@]@K}"; p "${a[@]@a}"; p "${m[@]@A}"

### joining and splitting 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo $-; echo $0 $#
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### joining and splitting 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo $-; exit 3
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### joining and splitting 55
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo $-; set -o | grep -c on
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### joining and splitting 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo D' DEBUG; set -x; echo a; f() { echo in; }; f; trap 'echo E' ERR; false

### joining and splitting 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; trap 'echo x' EXIT; f() { eval "echo $1"; }; f y; x=$(eval 'echo z'); cat <(echo ps); (eval 'echo s')

### joining and splitting 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "D $BASH_COMMAND"' DEBUG; for i in a b; do :; done; for ((i=0;i<1;i++)); do :; done; while false; do :; done; case x in x) ;; esac; [[ a ]]; ((1)); (:); x=1; if true; then :; fi; select y in q; do break; done <<<1; f() { :; }; f; :|:; { :; }; declare z=1; echo "a  b" >/dev/null; until true; do :; done

### joining and splitting 59
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo "$BASH_COMMAND"; }; f a b; eval 'echo "$BASH_COMMAND"'; x=$(echo "$BASH_COMMAND"); echo "$x"; echo "$BASH_COMMAND" | cat; trap 'echo "[$BASH_COMMAND]"' EXIT; [[ a ]]

### joining and splitting 60
mkdir dir; for f in a b dir/x; do echo $f > $f; done
LC_ALL=en_US.UTF-8; printf "%'d %'d %'.2f %'10d|%-'10d|%'i %'u %'x %'s\n" 1234567 -1234 1234567.891 12345 12345 999 1000 65535 abcdef; LC_ALL=C.UTF-8 printf "%'d\n" 1234567; printf "%'d\n" 1000

### joining and splitting 61
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=ß; [[ $x == [[:lower:]] ]]; echo $?; for c in ½ ² ３ ٣ 　 € あ 中 ĸ ª — “ '­' ﬁ Ǆ ǅ ǆ; do r=; for k in alpha upper lower digit alnum space punct print graph blank cntrl; do [[ $c == [[:$k:]] ]] && r+=" $k"; done; echo "$c$r"; done

### joining and splitting 62
mkdir dir; for f in a b dir/x; do echo $f > $f; done
unset t; f() { : ${t:=x}; echo in $?; }; readonly t; f; echo $?

### joining and splitting 63
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=1; export x; }; f; echo ${x-u}; x=o; f() { x=n; export x; }; x=t f; echo $x; f() { typeset -x x; x=k; }; x=t f; echo $x

### joining and splitting 64
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { local x=l; export x; g; }; g() { echo $x; }; x=t f; echo $x; f() { declare -r x; }; x=t f; echo $x; (x=1); echo $?

### joining and splitting 65
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cd dir; set -- 'x*' 'p q' ''; a=('x*' 'p q'); unset e; p() { printf '<%s>' "$@"; echo; }; p ${e-$@}; p ${e-${a[@]}}; p ${e-$*}; p ${e-$1}; p ${e-a $@ b}; p ${e-a$@b}; p ${e-${a[@]#p}}; p ${1+$@}; p ${1:+$@ $1}; p ${e-$2 $@}; p ${e-${a[@]:0}}; p ${e:=$@}

### joining and splitting 66
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cd dir; set -- 'x*' 'p q' ''; a=('x*' 'p q'); unset e; p() { printf '<%s>' "$@"; echo; }; IFS=$'\n'; p ${e-$@}; p ${e-${a[@]}}; p ${e-$*}; p ${e-$1}; p ${e-a $@ b}; p ${e-a$@b}; p ${e-${a[@]#p}}; p ${1+$@}; p ${1:+$@ $1}; p ${e-$2 $@}; p ${e-${a[@]:0}}; p ${e:=$@}

### joining and splitting 67
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cd dir; set -- 'x*' 'p q' ''; a=('x*' 'p q'); unset e; p() { printf '<%s>' "$@"; echo; }; IFS='x '; p ${e-$@}; p ${e-${a[@]}}; p ${e-$*}; p ${e-$1}; p ${e-a $@ b}; p ${e-a$@b}; p ${e-${a[@]#p}}; p ${1+$@}; p ${1:+$@ $1}; p ${e-$2 $@}; p ${e-${a[@]:0}}; p ${e:=$@}

### regular expressions 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s nocasematch; [[ É =~ é ]]; echo $?; [[ ABC =~ ^a[b]c$ ]]; echo $?; [[ aA =~ ^(a)\1$ ]]; echo $? ${BASH_REMATCH[1]}; [[ straße =~ STRASSE ]]; echo $?

### regular expressions 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
LC_ALL=C; [[ é =~ ^(.)$ ]]; echo $?; [[ é =~ ^(..)$ ]]; echo $? ${#BASH_REMATCH[1]}; LC_ALL=C.UTF-8; [[ é =~ ^(.)$ ]]; echo $? ${#BASH_REMATCH[1]}

### regular expressions 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x='a.b'; [[ aXb =~ $x ]]; echo $?; [[ aXb =~ "$x" ]]; echo $?; [[ 'a.b' =~ a"."b ]]; echo $?; [[ 'a]b' =~ [']'] ]]; echo $? $BASH_REMATCH; [[ 'a\b' =~ a\\b ]]; echo $?; [[ 'a b' =~ a\ b ]]; echo $?; [[ aab =~ (a)'\1'b ]]; echo $?; re='(a)\1'; [[ aab =~ $re ]]; echo $? ${BASH_REMATCH[@]}

### functions defined again, here-documents in $( ) 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
kill -l; trap -l; kill -l 9 137 34 50
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### functions defined again, here-documents in $( ) 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(echo in; kill -TERM $BASHPID); echo $?; x=$(echo in; kill -TERM $BASHPID); echo $? $x

### functions defined again, here-documents in $( ) 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo $-
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### functions defined again, here-documents in $( ) 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo $-
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### functions defined again, here-documents in $( ) 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
f() {
echo a
}; f
f() { echo b; }
f; unset -f f; f
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### functions defined again, here-documents in $( ) 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for i in {1..3000}; do eval "f() { echo $i; g() { echo g$i; }; g; }"; f >/dev/null; done; f; declare -f f g

### functions defined again, here-documents in $( ) 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { eval 'f() { echo new; }'; for i in {1..60000}; do eval "h$((i%7)) () { :; }"; done; echo old; }; f; f

### functions defined again, here-documents in $( ) 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for i in {1..70000}; do eval "k() { [ \$1 = 0 ] || k \$((\$1-1)); }"; done; k 5; echo $?; type k

### functions defined again, here-documents in $( ) 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { echo g; }; for i in {1..90000}; do eval 'f() { :; }'; done; g; declare -f g; export -f g; bash -c g

### functions defined again, here-documents in $( ) 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=$(for i in {1..90000}; do eval 'q() { :; }'; done; g); echo "$x"; }; g() { echo ok; }; f; q

### functions defined again, here-documents in $( ) 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo bye' EXIT; for i in {1..200}; do trap "echo $i" USR1; done; trap -p; trap - USR1; trap 'echo h' HUP; trap -p

### functions defined again, here-documents in $( ) 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
alias a=b; for i in {1..50}; do alias z=$i y$i=$i; unalias y$i; done; alias

### functions defined again, here-documents in $( ) 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf 'x() { echo x; }\nx\n' > l; for i in 1 2 3; do . ./l; done; echo "${BASH_SOURCE[@]}"; x() { echo ${BASH_SOURCE[0]}; }; x

### functions defined again, here-documents in $( ) 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <<E | cat
a
E

### functions defined again, here-documents in $( ) 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(cat <<E
hi
E)
echo "[$x]"

### functions defined again, here-documents in $( ) 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(cat <<E
hi
E )
echo "[$x]"

### functions defined again, here-documents in $( ) 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=`cat <<E
hi
E`
echo "[$x]"

### regular expressions in many forms
for p in '^(.)' '\w+' '\W' '\s' '\S+' '\bfoo\b' 'fo\B' '\<foo' 'foo\>' '(a)\1' '(a)(b)\2\1' '\d' '\t' 'a{2}' 'a{,2}' 'a{2,}' 'a{x' '}' 'a}' '*a' 'a**' '(*a)' '(|a)' '()' 'a||b' '[a' 'a]' '[]a]' '[^]a]' '[a-]' '[z-a]' '[[:foo:]]' '[[=a=]]' '[[.a.]]' '(' 'a)' '\(' '\{' '\+' '\|' '\/' '\-' '^*' '^+' 'a^b' 'a$b' '(^a)' '(a$)' '\`a' 'a{1}{2}' '(a|ab)(c|bcd)(d*)' '(a*)*' '(a*)+' '[é]' 'é' '^.{3}$' '[[:upper:]]' 'É' '[^a-z]' '\é'; do for s in 'aabb foo' 'é' 'abcd' 'a{x}' '' $'a\tb' 'abba' 'ÉÉ' 'a^b$'; do [[ $s =~ $p ]]; r=$?; [ $r = 0 ] && r="0:${#BASH_REMATCH[@]}:$(printf '<%s>' "${BASH_REMATCH[@]}")"; printf '%s ' "$r"; done; echo "$p"; done

### set -e and syntax errors, order of names 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e
echo a
fi
echo b

### set -e and syntax errors, order of names 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e
echo a; a=(1 2 3|" $x)
echo b

### set -e and syntax errors, order of names 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -e
echo a; fi
echo b
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### set -e and syntax errors, order of names 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'a=(1|2)
echo in' || echo c; echo d

### set -e and syntax errors, order of names 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf 'echo 1\na=(1|2)\necho 2\n' > l; . ./l || echo c; echo d

### set -e and syntax errors, order of names 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; x=$(eval 'fi'); echo d

### set -e and syntax errors, order of names 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; (eval 'fi'); echo d

### set -e and syntax errors, order of names 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -e
echo a
fi
echo b
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### set -e and syntax errors, order of names 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo a
fi
echo b
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### set -e and syntax errors, order of names 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; trap 'echo X$?' EXIT; eval 'fi'; echo d

### set -e and syntax errors, order of names 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; if eval '('; then echo y; else echo n; fi; echo d

### set -e and syntax errors, order of names 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo T' DEBUG; printf 'echo in\necho in2\n' > l; . ./l; echo out; set -T; . ./l

### set -e and syntax errors, order of names 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf 'trap "echo T" DEBUG\necho in\n' > l; . ./l; echo out

### set -e and syntax errors, order of names 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo E' ERR; printf 'false\necho in\n' > l; . ./l; echo out; f() { false; }; f

### set -e and syntax errors, order of names 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' USR1; x=$(read x <<< hi; echo "$? $x"); echo "[$x]"; (read x <<< hi; echo "$? $x") > f; cat f; y=$(cd dir 2>&1; echo $?; read z < x; echo $z); echo "$y"

### set -e and syntax errors, order of names 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' USR1; x=$(read x < <(echo hi) 2>/dev/null; echo "$x"; /bin/echo e >&2; echo f) 2>&1; echo "[$x]"; echo a | (read y; echo $y; read z <<< q 2>&1; echo $z) | cat

### set -e and syntax errors, order of names 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
LC_ALL=en_US.UTF-8; touch é e f É z ça cb Zoë zoe 'a b' a-b ab; echo *; [[ é < f ]]; echo $?; [[ z < é ]]; echo $?; [ É \> e ]; echo $?; printf '%s\n' *

### set -e and syntax errors, order of names 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
LC_ALL=C.UTF-8; touch é e z; echo *; [[ é > z ]]; echo $?

### line numbers 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'zz1
zz2'
zz3
eval "
zz4"; zz5

### line numbers 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'echo $LINENO
echo $LINENO'; echo $LINENO
echo $LINENO

### line numbers 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() {
eval 'zz1
zz2
echo $LINENO'
zz3
}
f; f
eval 'zz4
zz5'

### line numbers 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a; eval 'zz1
fi'; eval 'zz2

fi'
eval 'x=$(zz3
zz4)
zz5'

### line numbers 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() {
eval 'zz1
fi'
}
f
echo; f

### line numbers 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
if true; then
eval 'zz1
zz2'
zz3
fi
{ eval 'zz4
fi'
}

### line numbers 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'cat <<E
a $(zz1)
$(zz2
zz3)
E
zz4'

### line numbers 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <<E
a $(zz1)
$(zz2
zz3) `zz4`
E
zz5

### line numbers 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() {
cat <<E
$(zz1)
E
}
f; x="a
$(zz2)
$(zz3)"
zz4

### line numbers 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(zz1
zz2
echo $LINENO); echo "$x" $LINENO
y=`zz3
zz4`
(zz5
zz6)
{ zz7
zz8; }

### line numbers 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'zz1
zz2' EXIT
eval 'eval "zz3

### line numbers 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf 'zz1\neval "zz2\nzz3"\nfi\n' > l; . ./l
eval '. ./l'
zz4

### line numbers 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'zz1
zz2'
zz3
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### line numbers 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'zz1
zz2'
zz3
cat <<E
$(zz4)
E
zz5
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### line numbers 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'for i in 1; do
zz1
done
while zz2; do :; done
case x in
x) zz3
esac'

### line numbers 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[[ -f a &&
-f b
]]
echo $?

### line numbers 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
zz1 "a
b"
zz2 \
a \
b
echo "x
y" $LINENO
echo $LINENO "x
y"
echo $LINENO

### line numbers 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a "$(zz1
zz2)" "$(
zz3)" b "
" "$(zz4)" $LINENO

### line numbers 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo \
$(zz1) \
$(
zz2) \
$LINENO
echo $LINENO

### line numbers 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
if zz1 "a
b"; then :; fi; for i in "$(zz2
zz3)" "a
$(zz4)"; do :; done
case "$(zz5
zz6)" in "a
") ;; $(zz7)) ;; esac
echo $LINENO

### line numbers 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[[ -n "$(zz1
zz2)" && $(zz3) = "
" ]]
((x = $(zz4
zz5) 1))
zz6
[[ a = "
" ]] || zz7

### line numbers 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { zz1 "$1
$(zz2)"; echo $LINENO; }; f "a
b"
f
echo $LINENO "$(echo $LINENO
echo $LINENO)"

### line numbers 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare a=("$(zz1)"
"$(zz2)"
$(zz3
zz4))
echo $LINENO; b=("1
2" $LINENO
$LINENO); echo ${b[*]:1}

### line numbers 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
$(zz1
zz2) zz3
"$(echo zz4)" "
"
zz5 $(( $(zz6) + $(zz7
echo 1) ))

### line numbers 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo $LINENO' EXIT
echo "a
b"
g() {
return "1
"
}
g
false "a
b" || echo $LINENO

### line numbers 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo `echo $LINENO
echo $LINENO` $LINENO
echo "`zz1
zz2`"
cat <(zz3
zz4) "/dev/null"

### line numbers 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x="a
$(zz1)" y=$(zz2
zz3)
read x <<< "$(zz4
zz5)"; { zz6; } <<<"$(zz7
zz8)"
zz9

### line numbers 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; echo "a
b" "$(echo $LINENO
echo c)"; PS4='+$LINENO '; echo "
" $(echo x); : "
"

### subshells, traps and errors 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$( set -u ) 2>/dev/null; echo "= $?"

### subshells, traps and errors 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$( set -u ); echo "= $?"

### subshells, traps and errors 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$( : ) 2>/dev/null; echo "= $?"

### subshells, traps and errors 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1 2>/dev/null; echo "= $?"

### subshells, traps and errors 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
false; x=1 2>/dev/null; echo "= $?"

### subshells, traps and errors 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
false; x=$( : ) 2>/dev/null; echo "= $?"

### subshells, traps and errors 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
false; x=$( set -u ); echo "= $?"

### subshells, traps and errors 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo hi; false; x=$( set -u ) 2>/dev/null; echo "= $?"

### subshells, traps and errors 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo hup' HUP; x=$( set -u ) 2>/dev/null; echo "= $?"

### subshells, traps and errors 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo hup' HUP; x=$( : ); echo "= $?"

### subshells, traps and errors 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo hup' HUP; x=$( cd / ) ; echo "= $?"

### subshells, traps and errors 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 5>five; x=$( set -u ) 2>/dev/null; echo "= $?"

### subshells, traps and errors 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$( cd / 2>/dev/null ) 2>/dev/null; echo "= $?"; x=$( : ) 2>/dev/null; echo "= $?"

### subshells, traps and errors 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exit 3); x=$(exit 4) 2>/dev/null; echo "= $?"; x=$(:) y=$(false) 2>/dev/null; echo "= $?"

### subshells, traps and errors 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exit 3); x=2 2>/nodir/x; echo "= $?"; (exit 3); x=$(:) 2>/nodir/x; echo "= $?"

### subshells, traps and errors 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exit 3); > f; echo "= $?"; (exit 3); > $(exit 4)f; echo "= $?"; (exit 3); $(:) > f; echo "= $?"

### subshells, traps and errors 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo l | { trap "echo e" EXIT; }; echo "= $?"

### subshells, traps and errors 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo l | { trap "echo e" EXIT; } 2>/dev/null; echo "= $?"

### subshells, traps and errors 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo l | for i in 1; do trap "echo e" EXIT; done; echo "= $?"

### subshells, traps and errors 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo l | while read -r l; do trap "echo e" EXIT; exit 3; done; echo "= $?"

### subshells, traps and errors 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while :; do trap "echo e" EXIT; break; done | cat; echo "= $?"

### subshells, traps and errors 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while :; do trap "echo e" EXIT; break; done & wait; echo "= $?"

### subshells, traps and errors 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap "echo e" EXIT; }; f | cat; echo "= $?"

### subshells, traps and errors 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo e" EXIT | cat; echo "= $?"

### subshells, traps and errors 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo l | while read -r l; do trap "echo e" EXIT; /bin/true; done; echo "= $?"

### subshells, traps and errors 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo l | until ! read -r l; do trap "echo e" EXIT; done; echo "= $?"

### subshells, traps and errors 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(while read -r l; do trap "echo e" EXIT; done <<< l); echo "= $? $x"

### subshells, traps and errors 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo l | while read -r l; do (trap "echo e" EXIT); trap "echo f" EXIT; done; echo "= $?"

### subshells, traps and errors 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b > b; x=$(exit 4) <&0; echo "= $? $x"; x=$(exit 4) <&-; echo "= $?"; x=$(exit 4) 0<>b; echo "= $?"; x=$(exit 4) <<< a; echo "= $?"; x=$(exit 4) 3<b; echo "= $?"; x=$(exit 4) 3<&0; echo "= $?"

### subshells, traps and errors 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b > b; x=5 {v}>f; echo "= $? x=$x v=$v"; x=6 {v}<b; echo "= $? x=$x v=$v"; x=7 {v}>&1; echo "= $? x=$x v=$v"; {v}>&-; echo "$v"

### subshells, traps and errors 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b > b; {v}<b; echo "$? $v"; < b; echo $?; < nofile; echo $?; x=3 < nofile; echo "$? $x"; ${n:=4} < b; echo "$? $n"

### subshells, traps and errors 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(T() { trap "echo e" EXIT; }; T && :) & wait; { trap "echo e" EXIT; } && : & wait; echo "= $?"

### subshells, traps and errors 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo e" EXIT && : & wait; echo "= $?"

### subshells, traps and errors 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo e" EXIT && { :; } | cat; echo "= $?"

### subshells, traps and errors 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[[ -n ${x:=$(trap "echo e" EXIT)} ]] & wait; echo "= $?"

### subshells, traps and errors 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(while :; do trap "echo e" EXIT; break; done); echo "= $?"

### subshells, traps and errors 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(trap "echo e" EXIT; :); x=$(if :; then trap "echo e" EXIT; fi); echo "= $? $x"

### subshells, traps and errors 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | while :; do trap "echo e" EXIT; set -e; false; done; echo "= $?"

### subshells, traps and errors 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | while :; do trap "echo e >&2" EXIT; ( trap "echo in" EXIT ); x=$(trap "echo s" EXIT); echo $x; break; done; echo "= $?"

### subshells, traps and errors 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s lastpipe; echo 1 | while read -r x; do trap "echo e" EXIT; done; echo "= $?"

### subshells, traps and errors 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo main" EXIT; echo 1 | while read -r x; do echo $x; done; echo "= $?"

### subshells, traps and errors 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo main" EXIT; echo 1 | while read -r x; do exit 4; done; echo "= $?"

### subshells, traps and errors 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo main" EXIT; if :; then echo a; exit 3; fi | cat; for i in 1; do exit 5; done & wait $!; echo "= $?"

### subshells, traps and errors 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b > b; x=$(exit 4) <&3; echo "= $?"; exec 3<b; x=$(exit 4) <&3; echo "= $?"; x=$(exit 4) <&3-; echo "= $?"; x=$(exit 4) >&0; echo "= $?"; x=$(exit 4) 0>&1; echo "= $?"; n=0; x=$(exit 4) <&$n; echo "= $?"; x=$(exit 4) 0>f; echo "= $?"; x=$(exit 4) 0>>f; echo "= $?"

### subshells, traps and errors 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(exit 4) <<E
$(echo a)

### subshells, traps and errors 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{v}>&-; echo "= $? $v"; v=abc; {v}>&-; echo "= $?"; v=50; {v}>&-; echo "= $?"

### subshells, traps and errors 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec {v}>&-; echo "= $? $v"

### subshells, traps and errors 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo hi {v}>&-; echo "= $?"

### subshells, traps and errors 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
/bin/echo hi {v}<&-; echo "= $?"

### subshells, traps and errors 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo f; }; f {v}>&-; echo "= $?"

### subshells, traps and errors 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo g; } {v}>&-; echo "= $?"

### subshells, traps and errors 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=abc; exec {v}<&-; echo "= $? $v"

### subshells, traps and errors 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=70; exec {v}<&-; echo "= $? $v"

### subshells, traps and errors 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=-1; exec {v}<&-; echo "= $? $v"; v=" 5"; exec {v}<&-; echo "= $?"; v=0x5;  exec {v}<&-; echo "= $?"

### subshells, traps and errors 55
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=9; exec 9>f; echo a >&9; exec {v}>&-; echo b >&9; echo "= $?"; cat f

### subshells, traps and errors 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec {v}>f; echo a >&$v; { echo b >&$v; } {v}>&-; echo "= $?"; echo c >&$v; cat f

### subshells, traps and errors 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(exit 4) <<E
$(echo a)
E
echo "= $?"; x=$(exit 4) 3<>b; echo "= $?"; x=$(exit 4) 3<&-; echo "= $?"; x=$(exit 4) &>f; echo "= $?"; x=$(exit 4) 0>&-; echo "= $?"; n=1;  x=$(exit 4) 0>&$n; echo "= $?"; x=$(exit 4) <&"-"; echo "= $?"; x=$(exit 4) 0>|f; echo "= $?"

### subshells, traps and errors 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$((n=5)) < b; echo "$x $n"; x=$((n=6)) 3< b; echo "$x $n"; x=$((n=7)) <> b; echo "$x $n"; x=$((n=8)) {v}< b; echo "$x $n $v"; x=8 < $((n=9)); echo $n; x=8 3< $((n=9)); echo $n; echo a > 9;  x=8 < $((n=9)); echo $n; x=8 3< $((n=10)); echo $n;x=8 3< ${n:=a}; echo $n; unset n; x=8 < ${n:=a}; echo $n; x=8 > ${n:=a}; echo $n

### subshells, traps and errors 59
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | while :; do trap "echo e" EXIT; echo ${zz?}; done; echo "= $?"

### subshells, traps and errors 60
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | while :; do trap "echo e" EXIT; set -u; echo $zz; done; echo "= $?"

### subshells, traps and errors 61
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | while :; do trap "echo e" EXIT; exec /bin/true; done; echo "= $?"

### subshells, traps and errors 62
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while :; do trap "echo e" EXIT; exec /bin/nosuch; done | cat; echo "= $?"

### subshells, traps and errors 63
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while :; do trap "echo e" EXIT; exit; done | cat; echo "= $?"

### subshells, traps and errors 64
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while :; do trap "echo e; trap - EXIT" EXIT; trap; break; done | cat; echo "= $?"

### subshells, traps and errors 65
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while :; do trap "echo t" TERM; trap "echo e" EXIT; kill -TERM $BASHPID; break; done | cat; echo "= $?"

### subshells, traps and errors 66
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { while :; do trap "echo e" EXIT; return; done; }; f | cat; f & wait

### subshells, traps and errors 67
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo e" EXIT; { :; } | cat; for i in 1; do trap; done | cat; for i in 1; do trap "echo n" EXIT; trap; done | cat

### subshells, traps and errors 68
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=abc; echo hi | { exec {v}<&-; read x; echo "$? $x"; }; v=; echo hi | { exec {v}<&-; read x; echo "$? $x"; }

### subshells, traps and errors 69
mkdir dir; for f in a b dir/x; do echo $f > $f; done
abc=5; v=abc; exec 5>f; exec {v}>&-; (echo a >&5) 2>/dev/null; echo "$?"

### subshells, traps and errors 70
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 5>f; v=5; exec {v}>&1; echo "$v"; exec {v}>&5-; echo $v; echo a >&5; echo b >&$v; cat f

### subshells, traps and errors 71
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | (trap "echo e" EXIT) > f; echo; cat f

### subshells, traps and errors 72
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap "echo e" EXIT; }; f > g | cat; echo "=="; cat g

### subshells, traps and errors 73
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | eval 'trap "echo e" EXIT' > g; echo "=="; cat g

### subshells, traps and errors 74
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ trap "echo e" EXIT; } > g & wait; echo "=="; cat g

### subshells, traps and errors 75
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( { trap "echo e" EXIT; } > g; ); echo "=="; cat g

### subshells, traps and errors 76
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { { trap "echo e" EXIT; }; } > g;  f | cat; echo "=="; cat g

### subshells, traps and errors 77
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ trap "echo e" EXIT; exit; } > g

### subshells, traps and errors 78
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ trap "echo e >&2" EXIT; } 2> g | cat; echo "=="; cat g

### subshells, traps and errors 79
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t >&2" TERM; echo 1 | { trap "echo e" EXIT; cat; } 2>&1 > g; echo "=="; cat g

### subshells, traps and errors 80
mkdir dir; for f in a b dir/x; do echo $f > $f; done
/bin/echo hi {v}>o1; echo "= $? [$v]"; ls

### subshells, traps and errors 81
mkdir dir; for f in a b dir/x; do echo $f > $f; done
/bin/sh -c 'ls /proc/self/fd | wc -l' {v}>o1; echo "= $? [$v]"; v=7; /bin/echo hi {v}>o1; echo "$v"

### subshells, traps and errors 82
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=5; exec 5>f; /bin/sh -c 'echo x >&5' {v}>&-; echo "= $? [$v]"; echo y >&5; cat f

### subshells, traps and errors 83
mkdir dir; for f in a b dir/x; do echo $f > $f; done
/bin/sh -c 'echo x >&10' {v}>f; echo "= $? [$v]"; cat f; /bin/echo k {v}>f 1>&$v; echo "= $? $v"

### subshells, traps and errors 84
mkdir dir; for f in a b dir/x; do echo $f > $f; done
nosuch {v}>f; echo "= $? [$v]"; /bin/cat {v}<b <&$v; echo "= $?"; ls b {v}>&1; echo "$v"

### subshells, traps and errors 85
mkdir dir; for f in a b dir/x; do echo $f > $f; done
/bin/echo a {v}>f | cat; echo "$v"; /bin/echo a {v}>f & wait; echo "$v"; x=$(/bin/echo a {v}>f); echo "$x $v"

### subshells, traps and errors 86
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly v; /bin/echo a {v}>f; echo "= $?"; : {v}>f; echo "= $?"; exec {v}>f; echo "= $?"

### subshells, traps and errors 87
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a {v}>f; echo "[$v]"; { echo b; } {v}>f; echo "[$v]"; echo c >&$v; cat f; declare -i w; : {w}>f; echo "$w"; echo d >&$w; cat f

### subshells, traps and errors 88
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo a; kill -USR2 $$; echo a2' USR1; trap 'echo b' USR2; kill -USR1 $$; echo end

### subshells, traps and errors 89
mkdir dir; for f in a b dir/x; do echo $f > $f; done
n=0; trap 'n=$((n+1)); echo a$n; [ $n -lt 3 ] && kill -USR1 $$; echo x$n' USR1; kill -USR1 $$; echo end

### subshells, traps and errors 90
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'f' USR1; f() { echo a; kill -USR2 $$; echo a2; }; trap 'echo b' USR2; kill -USR1 $$; echo end

### subshells, traps and errors 91
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo a; kill -USR2 $$; return 4' USR1; trap 'echo b' USR2; f() { kill -USR1 $$; echo no; }; f; echo "end $?"

### subshells, traps and errors 92
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo a; read -t .4 x < <(sleep .3); echo r$?' USR1; trap 'echo b' USR2; (sleep .1; kill -USR2 $$) & kill -USR1 $$; echo end

### subshells, traps and errors 93
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo dbg; ' DEBUG; trap 'echo b' USR2; kill -USR2 $$; echo end

### subshells, traps and errors 94
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo a; kill -INT $$; echo a2' USR1; trap 'echo int' INT; kill -USR1 $$; echo end

### subshells, traps and errors 95
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo a; x=$(kill -USR2 $$; echo s); echo a2 $x' USR1; trap 'echo b' USR2; kill -USR1 $$; echo end

### subshells, traps and errors 96
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
f() { x=$(z 1); y=`z 2`; echo $x $y; }
alias z='echo Y'
f
unalias z
f

### subshells, traps and errors 97
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
{ alias e='echo '; alias z=Z; x=$(e z); echo $x; x=$(e e z); echo $x; }

### subshells, traps and errors 98
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
{ alias if=echo; x=$(if); echo $? $x; }

### subshells, traps and errors 99
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
{ alias z='while'; x=$(z false; do :; done); echo $? $x; }

### subshells, traps and errors 100
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
f() { ls2 $(nn); }; alias ls2='echo LS'; alias nn='echo NN'; f

### subshells, traps and errors 101
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
{ alias z='echo Z'; eval 'x=$(z 1)'; echo $x; g() { $(z 1); }; g; }; declare -f g

### subshells, traps and errors 102
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
f() { cat <<E
$(z 1) `z 2`
E
}
alias z='echo Y'
f

### subshells, traps and errors 103
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
f() { echo $((1+$(z 1))); [[ $(z 2) ]] ; case $(z 3) in 3) echo ok;; esac; a=($(z 4)); echo ${a[0]} ${b:-$(z 5)}; }
alias z='echo'
f

### subshells, traps and errors 104
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
set -o posix
f() { x=$(z 1); y=`z 2`; echo $x $y; }
alias z='echo Y'
f

### subshells, traps and errors 105
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
f() { x=$(z 1
z 2); echo $x $LINENO; }
alias z='echo $LINENO'
f

### subshells, traps and errors 106
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s expand_aliases
f() { x=$(shopt -u expand_aliases
z 2); echo $x; }
alias z='echo k'
f

### subshells, traps and errors 107
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=$(z 1); y=`z 2`; echo $x $y; }; shopt -s expand_aliases
alias z='echo Y'
f
shopt -u expand_aliases; f

### subshells, traps and errors 108
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=$(z 1); echo $x; }; alias z='echo Y'; shopt -s expand_aliases
f

### subshells, traps and errors 109
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -o nope || echo n; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 110
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
while export -x; do :; done; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 111
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
f() { set -o nope; echo in; }; f; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 112
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
if . ./nofile; then :; else echo n; fi; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 113
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
if readonly q=1 && export q=2; then :; else echo n; fi; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 114
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
if eval 'echo )'; then :; else echo n; fi; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 115
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
if set -Z; then :; else echo n; fi; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 116
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
if trap x NOSIG; then :; else echo n; fi; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 117
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -o nope && echo y; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 118
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
readonly q=1; q=2 || echo n; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 119
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
break x || echo n; for i in 1; do break x || echo n; done; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 120
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
for 1x in a; do :; done || echo n; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 121
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -e; export 1x || echo n; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 122
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -e; . ./nofile || echo n; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 123
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -e; : > /nodir/x || echo n; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 124
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
a.b() { echo x; }; a.b; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 125
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
1x() { :; } || echo n; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 126
mkdir dir; for f in a b dir/x; do echo $f > $f; done
foo-bar() { echo x; }; set -o posix; foo-bar; declare -F; echo go

### subshells, traps and errors 127
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
return || echo n; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 128
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -a; f() { local q; declare w; declare -i e; local r=1; declare t=2; declare -p q w e r t; env | grep "^[qwert]="; }; f; declare u; declare -p u; (declare y; declare -p y)

### subshells, traps and errors 129
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$( readonly t=; t=5; echo k ); echo "$? $x"; x=$( readonly t=; echo ${nn?x} ); echo "$? $x"; x=$(echo $((1/0)); echo k); echo "$? $x"; x=$(set -u; echo $nn); echo $?

### subshells, traps and errors 130
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; (declare -A m; k=; echo "${m[$k]}"; echo go) || echo "no $?"; if (echo ${nn?x}; echo go); then echo y; else echo n; fi; (echo $((1/0)); echo go) || echo "no $?"

### subshells, traps and errors 131
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(declare -A m; k=; echo "${m[$k]}"; echo go
echo next) || echo "no $?"; (echo $((1/0)); echo go
echo next) || echo "no $?"; { echo $((1/0)); echo go
echo next; } || echo "no $?"
echo last

### subshells, traps and errors 132
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; (declare -A m; k=; echo "${m[$k]}"; echo go
echo next) || echo "no $?"; (echo $((1/0)); echo go
echo next) || echo "no $?"
echo last

### subshells, traps and errors 133
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; { echo $((1/0)); echo go
echo next; } || echo "no $?"
echo last

### subshells, traps and errors 134
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; f() { echo $((1/0)); echo go
echo next; }; f || echo "no $?"
echo last

### subshells, traps and errors 135
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
cat < $(/bin/echo b)
echo "end $?"

### subshells, traps and errors 136
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
{ cat; cat dir/x; } <<E
$(/bin/echo group)
E
echo "end $?"

### subshells, traps and errors 137
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
cat <<E &
$(/bin/echo bg)
E
wait
echo "end $?"

### subshells, traps and errors 138
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
mkfifo p; (echo ff > p) & cat <<E
$(read v < p; echo "v=$v")
E
wait
echo "end $?"

### subshells, traps and errors 139
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
cat <<E
$(cd dir; /bin/pwd | sed s,.*/,,; cat x)
E
ls x 2>/dev/null; echo "$?"
echo "end $?"

### subshells, traps and errors 140
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap 'echo t' TERM
/bin/echo hi > $(/bin/echo out); cat out
echo "end $?"

### subshells, traps and errors 141
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap 'echo t' TERM
while read -r l; do echo "l=$l"; done <<E
$(/bin/cat dir/x; /bin/echo w)
E
echo "end $?"

### subshells, traps and errors 142
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap 'echo t' TERM
(cat <<E
$(/bin/echo sub)
E
)
echo "end $?"

### subshells, traps and errors 143
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap 'echo t' TERM
cat <<E
$(/bin/false) x
E
echo $?
echo "end $?"

### subshells, traps and errors 144
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap 'echo t' TERM
cat <<E
$(exec /bin/echo ex) $(exit 4)$?
E
echo "end $?"

### subshells, traps and errors 145
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap 'echo t' HUP; trap 'echo bye' EXIT
cat <<E > o2
$(/bin/echo x | cat | tr x y)
E
cat o2
echo "end $?"

### subshells, traps and errors 146
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap 'echo t' HUP; trap 'echo bye' EXIT
f() { cat; }; f <<E
$(/bin/echo fun)
E
echo "end $?"

### subshells, traps and errors 147
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap 'echo t' HUP; trap 'echo bye' EXIT
mkfifo p; (sleep 0.1; echo ff > p) & cat <<E
$(cat < p) $(/bin/echo after)
E
wait
echo "end $?"

### subshells, traps and errors 148
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap 'echo t' HUP; trap 'echo bye' EXIT
cat <<E
$(nosuch) x
E
echo $?
echo "end $?"

### subshells, traps and errors 149
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap '' INT; trap 'echo d >/dev/null' DEBUG
cat <<E
$(date +ok; echo two) $(echo three)
E
echo "end $?"

### subshells, traps and errors 150
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap '' INT; trap 'echo d >/dev/null' DEBUG
cat <<E
${n:=$(/bin/echo set)} $n
E
echo "n=$n"
echo "end $?"

### subshells, traps and errors 151
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap '' INT; trap 'echo d >/dev/null' DEBUG
cat <<E
$(cat <(/bin/echo proc))
E
echo "end $?"

### subshells, traps and errors 152
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap '' INT; trap 'echo d >/dev/null' DEBUG
mkfifo p; (echo ff > p) & cat < p 3< $(/bin/echo b); wait
echo "end $?"

### subshells, traps and errors 153
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
trap '' INT; trap 'echo d >/dev/null' DEBUG
cat 2>&1 <<E
$(nosuch; /bin/echo k) x
E
echo "end $?"

### subshells, traps and errors 154
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
set -e; trap 'echo err' ERR USR1
cat <<E
a $(cat <<F
$(cat dir/x; /bin/echo deep)
F
) b
E
echo "end $?"

### subshells, traps and errors 155
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
set -e; trap 'echo err' ERR USR1
cat <<E
$( (cat dir/x; exit 3) ) $?
E
echo $?
echo "end $?"

### subshells, traps and errors 156
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
set -e; trap 'echo err' ERR USR1
cat < <(/bin/echo $(/bin/echo psub))
echo "end $?"

### subshells, traps and errors 157
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
set -e; trap 'echo err' ERR USR1
mkfifo p q; (echo ff > p; echo gg > q) & cat <<E 3<q
$(cat p)
E
wait
echo "end $?"

### subshells, traps and errors 158
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b
set -e; trap 'echo err' ERR USR1
cat <<E
$(eval "/bin/echo e; /bin/echo f")
E
echo "end $?"

### subshells, traps and errors 159
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; x=$(echo 1) < nofile
echo "= $? x=$x"; ls

### subshells, traps and errors 160
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; false; x=$(echo 1) {v}>f
echo "= $? x=$x"; ls

### subshells, traps and errors 161
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; set -e; x=$(exit 4) 2>&1
echo "= $? x=$x"; ls

### subshells, traps and errors 162
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; x=1 < b
echo "= $? x=$x"; ls

### subshells, traps and errors 163
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; false; x=1 <<E
$(exit 6)
E
echo "= $? x=$x"; ls

### subshells, traps and errors 164
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; set -e; x=$(exit 3) y=2 > $(echo f; exit 9)
echo "= $? x=$x"; ls

### subshells, traps and errors 165
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; $(:) >> f 2>&1
echo "= $? x=$x"; ls

### subshells, traps and errors 166
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; false; $(:) > f$?
echo "= $? x=$x"; ls

### subshells, traps and errors 167
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; set -e; $(exit 5) > /nodir/f
echo "= $? x=$x"; ls

### subshells, traps and errors 168
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b;  > f
echo "= $? x=$x"; ls

### subshells, traps and errors 169
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; false;  <<< $(exit 8)
echo "= $? x=$x"; ls

### subshells, traps and errors 170
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; set -e; x=$(exit 4) y=$(:) < nofile
echo "= $? x=$x"; ls

### subshells, traps and errors 171
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; (exit 7) 2>/dev/null
echo "= $? x=$x"; ls

### subshells, traps and errors 172
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; false; (exit 7) 3>&9
echo "= $? x=$x"; ls

### subshells, traps and errors 173
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; set -e; { x=$(exit 4); } < b
echo "= $? x=$x"; ls

### subshells, traps and errors 174
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; { x=$(exit 4); } {v}>f
echo "= $? x=$x"; ls

### subshells, traps and errors 175
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; false; x=${n:-$(exit 6)} 2>&1
echo "= $? x=$x"; ls

### subshells, traps and errors 176
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; set -e; x=`exit 2` >> f 2>&1
echo "= $? x=$x"; ls

### subshells, traps and errors 177
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; x=`exit 2` <<E
$(exit 6)
E
echo "= $? x=$x"; ls

### subshells, traps and errors 178
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; false; a=($(exit 4)) > $(echo f; exit 9)
echo "= $? x=$x"; ls

### subshells, traps and errors 179
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; set -e; x+=$(false) > f
echo "= $? x=$x"; ls

### subshells, traps and errors 180
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; x+=$(false) > f$?
echo "= $? x=$x"; ls

### subshells, traps and errors 181
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; false; x=$((1+1)) > /nodir/f
echo "= $? x=$x"; ls

### subshells, traps and errors 182
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; set -e; x=<(:) 2>/dev/null
echo "= $? x=$x"; ls

### subshells, traps and errors 183
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; x=<(:) <<< $(exit 8)
echo "= $? x=$x"; ls

### subshells, traps and errors 184
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo a; while :; do trap "echo e" EXIT; /bin/true; break; done; } | cat 2>/dev/null; echo "= $?"

### subshells, traps and errors 185
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo a; until trap "echo e" EXIT; kill -TERM $BASHPID; do :; done; } | cat 2>/dev/null; echo "= $?"

### subshells, traps and errors 186
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | while trap "echo e" EXIT && false; do :; done > f; cat f 2>/dev/null; echo "= $?"

### subshells, traps and errors 187
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | for i in 1; do trap "echo e" EXIT; exit 3; done > f; cat f 2>/dev/null; echo "= $?"

### subshells, traps and errors 188
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | for ((i=0;i<1;i++)); do trap "echo e" EXIT; /bin/true; done > f; cat f 2>/dev/null; echo "= $?"

### subshells, traps and errors 189
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | if trap "echo e" EXIT; kill -TERM $BASHPID; then :; fi > f; cat f 2>/dev/null; echo "= $?"

### subshells, traps and errors 190
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(if false; then :; else trap "echo e" EXIT; fi) 2>/dev/null; echo "= $?"

### subshells, traps and errors 191
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(case a in a) trap "echo e" EXIT; exit 3;; esac) 2>/dev/null; echo "= $?"

### subshells, traps and errors 192
mkdir dir; for f in a b dir/x; do echo $f > $f; done
({ trap "echo e" EXIT; /bin/true; }) 2>/dev/null; echo "= $?"

### subshells, traps and errors 193
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(( trap "echo e" EXIT; kill -TERM $BASHPID )) 2>/dev/null; echo "= $?"

### subshells, traps and errors 194
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap "echo e" EXIT; }; x=$(f); echo "$x" 2>/dev/null; echo "= $?"

### subshells, traps and errors 195
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() ( trap "echo e" EXIT; exit 3 ); x=$(f); echo "$x" 2>/dev/null; echo "= $?"

### subshells, traps and errors 196
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$({ while :; do trap "echo e" EXIT; /bin/true; break; done; }); echo "$x" 2>/dev/null; echo "= $?"

### subshells, traps and errors 198
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for i in 1; do eval 'trap "echo e" EXIT; exit 3'; done | cat 2>/dev/null; echo "= $?"

### subshells, traps and errors 199
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'for i in 1; do trap "echo e" EXIT; /bin/true; done' | cat 2>/dev/null; echo "= $?"

### subshells, traps and errors 200
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 1 | { trap "echo e" EXIT; kill -TERM $BASHPID && :; } 2>/dev/null; echo "= $?"

### subshells, traps and errors 201
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ trap "echo e" EXIT; :; } & wait 2>/dev/null; echo "= $?"

### subshells, traps and errors 202
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { while :; do trap "echo e" EXIT; exit 3; break; done; }; { echo a; f; } | cat 2>/dev/null; echo "= $?"

### subshells, traps and errors 203
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo a; while :; do f() { trap "echo e" EXIT; /bin/true; }; f; break; done; } | cat 2>/dev/null; echo "= $?"

### subshells, traps and errors 204
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(if :; then ( trap "echo e" EXIT ); fi) 2>/dev/null; echo "= $?"

### subshells, traps and errors 205
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(for i in 1; do x=$( trap "echo e" EXIT; exit 3 ); echo "[$x]"; done) 2>/dev/null; echo "= $?"

### subshells, traps and errors 206
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'trap "echo e" EXIT; /bin/true' > inc; (. ./inc) 2>/dev/null; echo "= $?"

### subshells, traps and errors 207
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' TERM; ! cat $(/bin/echo b); echo "= $?"

### subshells, traps and errors 208
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' TERM; v=$(/bin/echo 5) env | grep ^v=; echo "= $?"

### subshells, traps and errors 209
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' TERM; x=$(cat < $(/bin/echo b)); echo "$x"; echo "= $?"

### subshells, traps and errors 210
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' TERM; if ls "$(/bin/echo b)"; then echo y; else echo n; fi; echo "= $?"

### subshells, traps and errors 211
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' TERM; /bin/echo `echo q` & wait; echo "[$?]"; echo "= $?"

### subshells, traps and errors 212
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' TERM; (/bin/echo $((1+$(/bin/echo 2)))); echo "= $?"

### subshells, traps and errors 213
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' TERM; x=$(echo i | /bin/echo "${a[$(/bin/echo 1)]}"); echo "$x"; echo "= $?"

### subshells, traps and errors 214
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' TERM; cat <(/bin/echo ps) & wait $!; echo "[$?]"; echo "= $?"

### subshells, traps and errors 215
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' TERM; (/bin/echo $(sleep .1; echo s)) & wait; echo "= $?"

### subshells, traps and errors 216
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' TERM; nosuch $(/bin/echo b) & nosuch $(/bin/echo b) & wait; echo "= $?"

### subshells, traps and errors 217
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' TERM; $(/bin/echo /bin/echo) dyn | cat; echo "= $?"

### subshells, traps and errors 218
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' EXIT; trap : USR1; { cat $(/bin/echo b); } 2>&1 | cat; echo "= $?"

### subshells, traps and errors 219
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' EXIT; trap : USR1; set -m; /bin/sh -c "sleep .1; echo z" $(/bin/echo a) & wait; echo "= $?"

### subshells, traps and errors 220
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' EXIT; trap : USR1; echo i | cat < $(/bin/echo b); echo "[${PIPESTATUS[*]}]"; echo "= $?"

### subshells, traps and errors 221
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' EXIT; trap : USR1; echo i | { ls "$(/bin/echo b)"; echo l; } & wait; echo "= $?"

### subshells, traps and errors 222
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' EXIT; trap : USR1; for i in 1 2; do /bin/echo ${n:-$(/bin/echo d)}; done | cat; echo "= $?"

### subshells, traps and errors 223
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' EXIT; trap : USR1; echo i | /bin/echo $((1+$(/bin/echo 2))) | cat; echo "[${PIPESTATUS[*]}]"; echo "= $?"

### subshells, traps and errors 224
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' EXIT; trap : USR1; ! /bin/echo "${a[$(/bin/echo 1)]}"; echo "= $?"

### subshells, traps and errors 225
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' EXIT; trap : USR1; cat <(/bin/echo ps); echo "= $?"

### subshells, traps and errors 226
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' EXIT; trap : USR1; x=$(/bin/echo $(sleep .1; echo s)); echo "$x"; echo "= $?"

### subshells, traps and errors 227
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' EXIT; trap : USR1; if nosuch $(/bin/echo b); then echo y; else echo n; fi; echo "= $?"

### subshells, traps and errors 228
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo b1 > b; a=(8 9); trap 'echo t' EXIT; trap : USR1; $(/bin/echo /bin/echo) dyn & wait; echo "[$?]"; echo "= $?"

### subshells, traps and errors 229
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"' USR1; trap 'echo u2' USR2
set -e; { sh -c 'kill -USR1 $PPID; exit 3'; } > g
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 230
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"' USR1; trap 'echo u2' USR2
{ sh -c 'kill -USR1 $PPID'; } | cat
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 231
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"' USR1; trap 'echo u2' USR2
trap 'echo err$?' ERR; sh -c 'kill -USR1 $PPID; exit 2'; echo k
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 232
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"; exit 7' USR1; trap 'echo u2' USR2
set -e; sh -c 'kill -USR1 $PPID; exit 3'
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 233
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"; exit 7' USR1; trap 'echo u2' USR2
sh -c 'kill -USR1 $PPID' | cat
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 234
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"; exit 7' USR1; trap 'echo u2' USR2
trap 'echo dbg' DEBUG; sh -c 'kill -USR1 $PPID'; echo k
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 235
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"; return 6 2>/dev/null' USR1; trap 'echo u2' USR2
f() { sh -c 'kill -USR1 $PPID'; } > g; f
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 236
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"; return 6 2>/dev/null' USR1; trap 'echo u2' USR2
sh -c 'kill -USR1 $PPID' > g
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 237
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"; return 6 2>/dev/null' USR1; trap 'echo u2' USR2
eval "sh -c 'kill -USR1 \$PPID'" > g
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 238
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'v=new; false' USR1; trap 'echo u2' USR2
f() { local v=in; sh -c 'kill -USR1 $PPID'; }; f
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 239
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'v=new; false' USR1; trap 'echo u2' USR2
v=5 sh -c 'kill -USR1 $PPID'
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 240
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'v=new; false' USR1; trap 'echo u2' USR2
f() { sh -c 'kill -USR1 $PPID'; }; v=9 f; echo $?
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 241
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"; break 2>/dev/null' USR1; trap 'echo u2' USR2
{ sh -c 'kill -USR1 $PPID'; } > g
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 242
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"; break 2>/dev/null' USR1; trap 'echo u2' USR2
for v in 1 2; do sh -c 'kill -USR1 $PPID'; done
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 243
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; trap 'echo "t$? v=$v"; break 2>/dev/null' USR1; trap 'echo u2' USR2
f() { sh -c 'kill -USR1 $PPID'; return 4; }; f; echo $?
echo "end $? $v"; cat g 2>/dev/null

### subshells, traps and errors 244
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; (trap 'echo "t$? v=$v"' USR1; trap 'echo u2' USR2
if sh -c 'kill -USR1 $PPID; exit 3'; then :; else echo e$?; fi
echo "end $? $v"); cat g 2>/dev/null

### subshells, traps and errors 245
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; (trap 'echo "t$? v=$v"' USR1; trap 'echo u2' USR2
{ sh -c 'kill -USR1 $PPID'; } 2>&1 >g
echo "end $? $v"); cat g 2>/dev/null

### subshells, traps and errors 246
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; (trap 'echo "t$? v=$v"' USR1; trap 'echo u2' USR2
f() { local v=q; kill -USR1 $BASHPID; }; f
echo "end $? $v"); cat g 2>/dev/null

### subshells, traps and errors 247
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; (trap 'echo "t$? v=$v"; exit 7' USR1; trap 'echo u2' USR2
sh -c 'kill -USR1 $PPID; exit 3' || echo no $?
echo "end $? $v"); cat g 2>/dev/null

### subshells, traps and errors 248
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; (trap 'echo "t$? v=$v"; exit 7' USR1; trap 'echo u2' USR2
(sh -c 'kill -USR1 $PPID')
echo "end $? $v"); cat g 2>/dev/null

### subshells, traps and errors 249
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; (trap 'echo "t$? v=$v"; exit 7' USR1; trap 'echo u2' USR2
{ kill -USR1 $BASHPID; } > g
echo "end $? $v"); cat g 2>/dev/null

### subshells, traps and errors 250
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; (trap 'echo "t$? v=$v"; return 6 2>/dev/null' USR1; trap 'echo u2' USR2
{ sh -c 'kill -USR1 $PPID; exit 3'; } > g; echo $?
echo "end $? $v"); cat g 2>/dev/null

### subshells, traps and errors 251
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; (trap 'echo "t$? v=$v"; return 6 2>/dev/null' USR1; trap 'echo u2' USR2
x=$(sh -c 'kill -USR1 $PPID'; echo k); echo "[$x]"
echo "end $? $v"); cat g 2>/dev/null

### subshells, traps and errors 252
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=out; (trap 'echo "t$? v=$v"; return 6 2>/dev/null' USR1; trap 'echo u2' USR2
sh -c 'kill -USR1 $PPID; kill -USR2 $PPID' && echo k
echo "end $? $v"); cat g 2>/dev/null

### subshells, traps and errors 253
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; /bin/true; }; x=$({ f; }); echo "[$x]"; echo "= $?"

### subshells, traps and errors 254
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; /bin/echo k; }; cat <(f); echo "= $?"

### subshells, traps and errors 255
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; :; }; f; echo "= $?"

### subshells, traps and errors 256
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; if :; then /bin/true; fi; }; x=`f`; echo "[$x]"; echo "= $?"

### subshells, traps and errors 257
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; for i in 1; do /bin/true; done; }; x=$(f a b); echo "[$x]"; echo "= $?"

### subshells, traps and errors 258
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; { /bin/true; }; }; x=$(f 2>&1); echo "[$x]"; echo "= $?"

### subshells, traps and errors 259
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; : && /bin/true; }; (:; f); echo "= $?"

### subshells, traps and errors 260
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; (/bin/true); }; x=$(v=1 f); echo "[$x]"; echo "= $?"

### subshells, traps and errors 261
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; /bin/true > g; }; x=$(f); echo "[$x]"; echo "= $?"

### subshells, traps and errors 262
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; return 3; }; x=$(f; :); echo "[$x]"; echo "= $?"

### subshells, traps and errors 263
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; exit 3; }; x=$(:; f); echo "[$x]"; echo "= $?"

### subshells, traps and errors 264
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; g; }; (f); echo "= $?"

### subshells, traps and errors 265
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; eval /bin/true; }; f | cat; echo "= $?"

### subshells, traps and errors 266
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; exec /bin/true; }; echo 1 | f; echo "= $?"

### subshells, traps and errors 267
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; v=1 /bin/true; }; f & wait; echo "= $?"

### subshells, traps and errors 268
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; ! /bin/true; }; x=$( (f) ); echo "[$x]"; echo "= $?"

### subshells, traps and errors 269
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { /bin/true; }; f() { trap "echo e" EXIT; /bin/true;:; }; x=$({ f; }); echo "[$x]"; echo "= $?"

### subshells, traps and errors 270
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'trap "echo e" EXIT; kill -TERM $BASHPID; echo no' > inc; f() { trap "echo e" EXIT; kill -TERM $BASHPID; echo no; }; f & wait; echo "= $?"

### subshells, traps and errors 271
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'trap "echo e" EXIT; sh -c "kill -TERM $BASHPID"; echo no' > inc; f() { trap "echo e" EXIT; sh -c "kill -TERM $BASHPID"; echo no; }; f & wait; echo "= $?"

### subshells, traps and errors 272
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local v=1; trap 'echo e $v' EXIT; kill -TERM $BASHPID; }; f & wait; echo "= $?"

### subshells, traps and errors 273
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local v=1; trap 'echo e $v' EXIT; set -e; false; }; { f; } | cat; echo "= $?"

### subshells, traps and errors 274
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; sh -c "kill -TERM $BASHPID"; :; }; set -- p q; f; echo "= $?"

### subshells, traps and errors 275
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; /bin/true; }; set -- p q; { f; } | cat; echo "= $?"

### subshells, traps and errors 276
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; kill -TERM $BASHPID; :; }; set -- p q; f & wait; echo "= $?"

### subshells, traps and errors 277
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; :; }; set -- p q; (f); echo "= $?"

### subshells, traps and errors 278
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; return 2; }; set -- p q; x=$(f; :); echo "[$x]"; echo "= $?"

### subshells, traps and errors 279
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; set -u; echo $nn; }; set -- p q; echo 1 | f; echo "= $?"

### subshells, traps and errors 280
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; exec /bin/nosuch; }; set -- p q; echo 1 | { f; }; echo "= $?"

### subshells, traps and errors 281
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; set -e; /bin/false; :; }; set -- p q; f > o | cat; cat o; echo "= $?"

### subshells, traps and errors 282
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; trap "echo u; exit 5" USR1; kill -USR1 $BASHPID; :; }; set -- p q; echo 1 | f > o; cat o; echo "= $?"

### subshells, traps and errors 283
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; set -e; false; :; }; set -- p q; (f) > o; cat o; echo "= $?"

### subshells, traps and errors 284
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; exit 4; }; set -- p q; x=$(f > o); cat o; echo "= $?"

### subshells, traps and errors 285
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; sh -c "kill -TERM $BASHPID"; :; }; set -- p q; h | cat; echo "= $?"

### subshells, traps and errors 286
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; /bin/true; }; set -- p q; (h); echo "= $?"

### subshells, traps and errors 287
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; kill -TERM $BASHPID; :; }; set -- p q; { h; } | cat; echo "= $?"

### subshells, traps and errors 288
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; :; }; set -- p q; v=3 f; echo "= $?"

### subshells, traps and errors 289
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; echo ${nn?msg}; }; set -- p q; v=3 f | cat; echo "= $?"

### subshells, traps and errors 290
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; return 2; }; set -- p q; if f; then :; fi | cat; echo "= $?"

### subshells, traps and errors 291
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; set -u; echo $nn; }; set -- p q; eval f | cat; echo "= $?"

### subshells, traps and errors 292
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; exec /bin/nosuch; }; set -- p q; eval f; echo "= $?"

### subshells, traps and errors 293
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; set -e; /bin/false; :; }; set -- p q; . ./inc | cat; echo "= $?"

### subshells, traps and errors 294
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; trap "echo u; exit 5" USR1; kill -USR1 $BASHPID; :; }; set -- p q; (. ./inc); echo "= $?"

### subshells, traps and errors 295
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=0; echo f > inc; h() { local v=2; f; }; f() { local v=1 w=5; trap 'echo e $v $w $FUNCNAME $# $1' EXIT; set -e; false; :; }; set -- p q; bash -c "v=0; $(declare -f f); f | cat"; echo "= $?"

### subshells, traps and errors 296
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; echo "[${m[$k]-d}]"; echo go$?

### subshells, traps and errors 297
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; if m[$k]=1; then echo y; else echo n; fi; echo go

### subshells, traps and errors 298
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); a[-9]=1
echo go$?; echo ko

### subshells, traps and errors 299
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; echo $((a[-9]))
echo go

### subshells, traps and errors 300
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); ([[ ${m[$k]} ]]; echo in); echo go$?

### subshells, traps and errors 301
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); (case ${m[$k]} in x) ;; esac
echo in); echo go$?

### subshells, traps and errors 302
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); f() { declare -A n=([$k]=1); echo in; }; f; echo go$?

### subshells, traps and errors 303
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; f() { read "m[$k]" <<< x; echo in; }; f || echo no$?; echo go

### subshells, traps and errors 304
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); trap "echo E\$?" ERR; echo ${a[${m[$k]}]}; echo go

### subshells, traps and errors 305
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); { cat <<< "${m[$k]}"; echo in; } > f; echo go$?; cat f

### subshells, traps and errors 306
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; trap "echo X\$?" EXIT; { test -v "m[$k]"; echo in; } > f; echo go

### subshells, traps and errors 307
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); ! { readonly r; r=1; }; echo go$?

### subshells, traps and errors 308
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); while { readonly r; echo ${r:=5}; }; do echo in; break; done; echo go$?

### subshells, traps and errors 309
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; readonly r; ((r=1)); echo go$?

### subshells, traps and errors 310
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; { readonly r; unset r; } || echo no$?; echo go

### subshells, traps and errors 311
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; if { declare -i i; i=1+; }; then echo y; else echo n; fi; echo go

### subshells, traps and errors 312
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); let 1+
echo go$?; echo ko

### subshells, traps and errors 313
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); f() { set -u; x=$nn; echo in; }; f; echo go$?

### subshells, traps and errors 314
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; { set -u; echo ${a[7]}; } || echo no$?; echo go

### subshells, traps and errors 315
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); if { q=; echo ${!q}; }; then echo y; else echo n; fi; echo go

### subshells, traps and errors 316
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; (declare -n r="1 2"; echo in) || echo no$?; echo go

### subshells, traps and errors 317
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
declare -A m; k=; a=(1 2); { declare -A a; echo in; }; echo go$?
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### subshells, traps and errors 318
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); (export 1x=2; echo in); echo go$?

### subshells, traps and errors 319
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); x=$(printf %d x; echo in); echo "$x go$?"

### subshells, traps and errors 320
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; echo {x
echo go

### subshells, traps and errors 321
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); { shopt -s nope; echo in; } | cat; echo go$?

### subshells, traps and errors 322
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); eval "echo )"
echo go$?; echo ko

### subshells, traps and errors 323
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); trap "echo X\$?" EXIT; { let; echo in; } > f; echo go

### subshells, traps and errors 324
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -e; if [ a -eq b ]; then echo y; else echo n; fi; echo go
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 325
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); f() { umask 9; echo in; }; f; echo go$?

### subshells, traps and errors 326
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
declare -A m; k=; a=(1 2); { command -v nope; echo in; }; echo go$?
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### subshells, traps and errors 327
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); x=$(wait %9; echo in); echo "$x go$?"

### subshells, traps and errors 328
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; { declare -Z; } || echo no$?; echo go

### subshells, traps and errors 329
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; trap "echo X\$?" EXIT; { break; echo in; } > f; echo go

### subshells, traps and errors 330
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
popd; echo go$?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 331
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
declare -A m; k=; a=(1 2); set -e; i=08; ((i)); echo go
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### subshells, traps and errors 332
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
declare -A m; k=; a=(1 2); { echo `(`; echo in; }; echo go$?
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### subshells, traps and errors 333
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo ${nn?$((1/0))}; echo go$?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### subshells, traps and errors 334
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); set -e; f() { x=$(exit 3); echo in; }; f || echo no$?; echo go

### subshells, traps and errors 335
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); readonly q=1; q=2 /bin/true
echo go$?; echo ko

### subshells, traps and errors 336
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); if { readonly q=1; getopts a q; }; then echo y; else echo n; fi; echo go

### subshells, traps and errors 337
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); trap "echo X\$?" EXIT; { readonly PWD; cd dir; echo in; } > f; echo go

### subshells, traps and errors 338
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; k=; a=(1 2); (readonly q=1; exec {q}>f; echo in); echo go$?

### subshells, traps and errors 339
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; x=$(h3() { v=h3; }; f() { m[k]=n
cat <(:)
m[k]=n; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1); echo "$x"
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 340
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; x=$(h3() { v=h3; }; f() { printf -v v pf
/bin/true
printf -v v pf; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1); echo "$x"
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 341
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; x=$(h3() { v=h3; }; f() { eval "v=ev"
umask 022
eval "v=ev"; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1); echo "$x"
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 342
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; (h3() { v=h3; }; f() { unset -f g
trap "echo q" USR1
unset -f g; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1)
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 343
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; echo l | { h3() { v=h3; }; f() { v=new
cat <(:)
v=new; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 344
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; echo l | { h3() { v=h3; }; f() { readonly v
/bin/true
:; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 345
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; echo l | { h3() { v=h3; }; f() { for v in 1 2; do :; done
umask 022
for v in 1 2; do :; done; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 346
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; { h3() { v=h3; }; f() { h2() { v=h2; unset a; }; h2
sleep 0 &
wait
h2() { v=h2; unset a; }; h2; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; } | cat
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 347
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; x=$( ( h3() { v=h3; }; f() { declare -g v=dg
/bin/true
declare -g v=dg; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1 ) ); echo "$x"
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 348
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; x=$( ( h3() { v=h3; }; f() { IFS=:
umask 022
IFS=:; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1 ) ); echo "$x"
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 349
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; x=$( ( h3() { v=h3; }; f() { $(:); v=cs
exec 9</dev/null
$(:); v=cs; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1 ) ); echo "$x"
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 350
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; x=$(h3() { v=h3; }; f() { local v=loc
cat <(:)
local v=loc; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1); echo "$x"
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 351
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; x=$(h3() { v=h3; }; f() { mapfile a <<< mm
/bin/true
mapfile a <<< mm; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1); echo "$x"
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 352
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; (h3() { v=h3; }; f() { unset v
/bin/true & wait
unset v; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1)
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 353
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; echo l | { h3() { v=h3; }; f() { a[0]=z
cat <(:)
a[0]=z; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 354
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; echo l | { h3() { v=h3; }; f() { declare -i v=4
/bin/true
declare -i v=4; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 355
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; echo l | { h3() { v=h3; }; f() { alias q=w
umask 022
alias q=w; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 356
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; { h3() { v=h3; }; f() { v=t eval :
BASH_ARGV0=n
v=t eval :; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; } | cat
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 357
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; { h3() { v=h3; }; f() { set -- 1 2 3
sleep 0 &
wait
set -- 1 2 3; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; } | cat
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 358
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; x=$( ( h3() { v=h3; }; f() { local v=loc; v=l2
/bin/true
local v=loc; v=l2; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1 ) ); echo "$x"
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### subshells, traps and errors 359
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; v=old; a=(1 2); declare -A m=([k]=o); g() { echo old; }; x=$( ( h3() { v=h3; }; f() { OPTIND=3
umask 022
OPTIND=3; }; k() { f a b; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; }; k p q r; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1; v=last; f a; echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1 ) ); echo "$x"
echo "$v ${a[*]} ${m[k]} $# $- ${PWD##*/} ${IFS@Q} $OPTIND"; g; declare -p v a 2>&1

### values, tracing and waiting 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; x="1 2"; for i in $x; do :; done; f() { for i in $x "$@"; do :; done; }; f a; y=$(f b); eval "f c"; for i in "$x" $((1+1)); do :; done

### values, tracing and waiting 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; for i; do :; done; set -- a b; for i; do :; done; for i do :; done

### values, tracing and waiting 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; for i in a   'b c' \
 d "$(echo x)" `echo y` {1,2} *; do :; done

### values, tracing and waiting 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; for i in; do :; done; for i in $nix; do :; done; for x in 1 2; do for y in $x; do :; done; done

### values, tracing and waiting 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
PS4='$i> '; set -x; for i in a b; do :; done; case $i in b) ;; esac; [[ $i == b ]]; ((1)); for ((j=0;j<1;j++)); do :; done

### values, tracing and waiting 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_COMMAND"' DEBUG; for i in $((1+1)) "b"; do :; done

### values, tracing and waiting 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; x=$(f() { eval 'f() { echo new; }'; for i in {1..60000}; do eval "h$((i%7)) () { :; }"; done; echo old; }; f; f); echo "$x"

### values, tracing and waiting 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; (f() { eval 'f() { echo new; }'; /bin/true; echo old; }; f; f)

### values, tracing and waiting 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; (echo $BASH_SUBSHELL | cat)

### values, tracing and waiting 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; echo $BASH_SUBSHELL | cat; true | echo $BASH_SUBSHELL; true | echo $BASH_SUBSHELL | cat; /bin/echo $BASH_SUBSHELL | cat; true | /bin/echo $BASH_SUBSHELL; echo -; (echo $BASH_SUBSHELL | cat); f() { echo $BASH_SUBSHELL $1; }; f $BASH_SUBSHELL; f $BASH_SUBSHELL | cat; echo -; true | f $BASH_SUBSHELL; (f $BASH_SUBSHELL | cat)

### values, tracing and waiting 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; f() { echo a; }; true | f; f | cat; true | f | cat; (f | cat); (true | f); x=$(true | f); echo "$x"

### values, tracing and waiting 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(y=1; IFS=; echo $*); echo "$x"

### values, tracing and waiting 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(y=$z; IFS=; echo $*); echo "$x"

### values, tracing and waiting 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(y=$z; IFS=; echo $*; w=$*; echo $*); echo "$x"

### values, tracing and waiting 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=$nix; echo $*); echo "$x"

### values, tracing and waiting 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=''; echo $*); echo "$x"

### values, tracing and waiting 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=""; y="$(:)"; echo $*); echo "$x"

### values, tracing and waiting 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; y=1 z=2; echo $*); echo "$x"

### values, tracing and waiting 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; y=$*; echo $*); echo "$x"

### values, tracing and waiting 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; y=~; echo $*); echo "$x"

### values, tracing and waiting 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; declare y=$z; echo $*); echo "$x"

### values, tracing and waiting 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; cat <<< $z; echo $*); echo "$x"

### values, tracing and waiting 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; cat <<< z; echo $*); echo "$x"

### values, tracing and waiting 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; [[ $z ]]; echo $*); echo "$x"

### values, tracing and waiting 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; case $z in x) ;; esac; echo $*); echo "$x"

### values, tracing and waiting 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; y=$z :; echo $*); echo "$x"

### values, tracing and waiting 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; for i in $z; do :; done; echo $*); echo "$x"

### values, tracing and waiting 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; y=${z:-1}; echo $*); echo "$x"

### values, tracing and waiting 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; q=(1 $z); echo $*); echo "$x"

### values, tracing and waiting 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(IFS=; q=(1); q[1]=$z; echo $*); echo "$x"

### values, tracing and waiting 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; IFS=; declare x=$(echo $*); echo "$x"; x=$(echo $*); echo "$x"

### values, tracing and waiting 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; IFS=; f() { local x=$(echo $*); echo "$x"; }; f a b

### values, tracing and waiting 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; IFS=; case $(echo $*) in ab) echo y;; *) echo n;; esac; [[ $(echo $*) == ab ]]; echo $?; z=($(echo $*)); echo "${z[*]@Q}"; z=([0]=$(echo $*)); echo "${z[*]@Q}"

### values, tracing and waiting 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; IFS=; x=$(echo ${a[@]} $@ $*); echo "$x"; x=$(printf '<%s>' $@); echo "$x"

### values, tracing and waiting 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; IFS=; cat <<E
$(echo $*)

### values, tracing and waiting 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : CHLD; sleep .1 & sleep .3 & wait; echo $?

### values, tracing and waiting 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo c' CHLD; sleep .1 & sleep .3 & wait; echo $?

### values, tracing and waiting 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo c' CHLD; sleep .1 & sleep .3 & wait $!; echo $?

### values, tracing and waiting 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo c' CHLD; sleep .1 & p=$!; sleep .3 & wait $p $!; echo $?

### values, tracing and waiting 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo c' CHLD; (exit 3) & sleep .3 & wait -n; echo $?; wait; echo $?

### values, tracing and waiting 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo c' CHLD; sleep .1 & sleep .3 & wait; echo $?; wait; echo $?

### values, tracing and waiting 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo c' CHLD; sleep .1 & wait; echo $?

### values, tracing and waiting 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo $(/bin/echo hi); }; f | cat; echo "= $?"

### values, tracing and waiting 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo ${n:=$(/bin/echo s)} | cat; echo "= $?"

### values, tracing and waiting 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf -v v x | wc -c; echo "${PIPESTATUS[*]}"; echo "= $?"

### values, tracing and waiting 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo ${nn?} | { read x; echo "r$x"; }; echo "= $?"

### values, tracing and waiting 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo $(for i in {1..3000}; do echo $i; done | tail -1) |& cat; echo "= $?"

### values, tracing and waiting 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(echo <(:) | wc -l | cat); echo "= $?"

### values, tracing and waiting 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo i | echo $(kill -TERM $BASHPID; echo k) | cat; echo "= $?"

### values, tracing and waiting 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; echo $(/bin/echo hi) | cat > f; cat f; echo "= $?"

### values, tracing and waiting 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; while read -r l; do printf "%s\n" $(/bin/echo hi; exit 3) | cat; done <<< 1; echo "= $?"

### values, tracing and waiting 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; { printf -v v x; } | cat; echo "= $?"

### values, tracing and waiting 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; echo ${nn?} | cat | cat; echo "= $?"

### values, tracing and waiting 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; set -o pipefail; echo $(for i in {1..3000}; do echo $i; done | tail -1) | cat; echo "p$?"; echo "= $?"

### values, tracing and waiting 55
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; x=$(echo <(:) | wc -l | cat); echo "$x"; echo "= $?"

### values, tracing and waiting 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" TERM; ! echo $(kill -TERM $BASHPID; echo k) | cat; echo "= $?"

### values, tracing and waiting 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" EXIT; trap : CHLD USR1; echo $(/bin/echo hi) | cat & wait; echo "= $?"

### values, tracing and waiting 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" EXIT; trap : CHLD USR1; printf "%s\n" $(/bin/echo hi; exit 3) | printf "%s\n" $(/bin/echo hi; exit 3) | cat; echo "= $?"

### values, tracing and waiting 59
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" EXIT; trap : CHLD USR1; f() { printf -v v x; }; f | cat; echo "= $?"

### values, tracing and waiting 60
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" EXIT; trap : CHLD USR1; echo $(for i in {1..3000}; do echo $i; done | tail -1) | wc -c; echo "${PIPESTATUS[*]}"; echo "= $?"

### values, tracing and waiting 61
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" EXIT; trap : CHLD USR1; echo <(:) | wc -l | { read x; echo "r$x"; }; echo "= $?"

### values, tracing and waiting 62
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap "echo t" EXIT; trap : CHLD USR1; echo $(kill -TERM $BASHPID; echo k) |& cat; echo "= $?"

### values, tracing and waiting 63
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); x=$(IFS=; p ${a[*]:0:2}); echo "$x"

### values, tracing and waiting 64
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); p "$(IFS=; cat <<< $*)"

### values, tracing and waiting 65
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); x=`IFS=; p $*`; echo "$x"

### values, tracing and waiting 66
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); z[1]=$(IFS=; y=$*; p "$y"); echo "${z[1]}"

### values, tracing and waiting 67
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); cat <<< "$(IFS=; echo ${a[@]})"

### values, tracing and waiting 68
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); f() { local x=$(IFS=; p $@); echo "$x"; }; f a b

### values, tracing and waiting 69
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); x=$(echo $(IFS=; echo 5$*)); echo "$x"

### values, tracing and waiting 70
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); x=$(IFS=:; p ${*/a/z}); echo "$x"

### values, tracing and waiting 71
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); p "$(IFS=:; p `echo $*`)"

### values, tracing and waiting 72
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); x=`IFS=:; p ${a[*]}`; echo "$x"

### values, tracing and waiting 73
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); z[1]=$(IFS=:; for i in $*; do p $i; done); echo "${z[1]}"

### values, tracing and waiting 74
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); cat <<< "$(IFS=:; echo "$*")"

### values, tracing and waiting 75
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); f() { local x=$(IFS=:; p ${*@Q}); echo "$x"; }; f a b

### values, tracing and waiting 76
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); x=$(echo $(IFS=:; echo ${*:-m})); echo "$x"

### values, tracing and waiting 77
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); echo "$(unset IFS; echo 5$*)"

### values, tracing and waiting 78
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); x=$( (unset IFS; p ${*:1}) ); echo "$x"

### values, tracing and waiting 79
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); cat <<< $(IFS=" "; echo ${*:-m})

### values, tracing and waiting 80
mkdir dir; for f in a b dir/x; do echo $f > $f; done
p() { printf "<%s>" "$@"; echo; }; set -- a b; a=(a b); x=`IFS=$"\n"; p ${*:1}`; echo "$x"

### traps of functions, and braces 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap ': d' DEBUG; trap ': e' ERR; trap ': r' RETURN; trap ': u' USR1; f() { trap -p; }; f; echo -; (trap -p); echo -; trap -p; x=$(f); echo "[$x]"; x=$(trap -p); echo "[$x]"

### traps of functions, and braces 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -T; trap ': d' DEBUG; trap ': e' ERR; trap ': r' RETURN; f() { trap -p; }; f; (trap -p)

### traps of functions, and braces 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap ': d' DEBUG; trap ': e' ERR; f() { trap ': e2' ERR; trap ': d2' DEBUG; trap -p; }; f; trap -p

### traps of functions, and braces 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap ': e' ERR; f() { trap - ERR; }; f; trap -p; f() { trap ': n' ERR; g; }; g() { trap -p; }; f; trap -p

### traps of functions, and braces 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; f() { y=$(trap -p ERR); echo "[$y]"; trap - ERR; false; eval "$y"; false; }; f; false; trap -p

### traps of functions, and braces 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; f() { false; trap 'echo n' ERR; false; }; f; false; trap -p

### traps of functions, and braces 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; f() { trap - ERR; false; :; }; f; false; echo end

### traps of functions, and braces 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; f() { trap '' ERR; false; :; }; f; false; trap -p; echo end

### traps of functions, and braces 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; f() { trap - ERR; false; :; }; f; false; trap -p; echo end

### traps of functions, and braces 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; f() { (trap -p; false; :); x=$(false; trap -p); echo "[$x]"; }; f; g() { f; trap -p; }; g; echo end

### traps of functions, and braces 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo d' DEBUG; f() { trap - DEBUG; :; }; f; :; trap -p; echo end

### traps of functions, and braces 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo d' DEBUG; f() { trap 'echo n' DEBUG; :; }; f; :; trap -p; echo end

### traps of functions, and braces 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo r' RETURN; f() { trap - RETURN; :; }; f; trap -p; f() { trap 'echo n' RETURN; :; }; f; trap -p; g() { :; }; g; echo end

### traps of functions, and braces 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; declare -t f; f() { trap -p; false; :; }; declare -ft f; f; echo end

### traps of functions, and braces 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; echo 'trap - ERR; false; :' > s; . ./s; false; trap -p; echo end

### traps of functions, and braces 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; f() { trap 'echo n' ERR; trap - ERR; }; f; false; trap -p; echo end

### traps of functions, and braces 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; f() { g; false; :; }; g() { trap 'echo g' ERR; false; :; }; f; false; trap -p; echo end

### traps of functions, and braces 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; f() { return 3; }; f; echo $?; f() { trap - ERR; return 3; }; f; echo $?; f() { trap - ERR; exit 3; }; (f); echo $?

### traps of functions, and braces 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; trap 'echo e' ERR; f() { trap - ERR; false; :; }; f; echo no

### traps of functions, and braces 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; f() { trap - ERR; }; (f; false; trap -p); x=$(f; false; trap -p); echo "[$x]"; f | cat; { f; false; } | cat; echo end

### traps of functions, and braces 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat ${x-<(echo b)}; cat ${x:-<(echo c)}; x=1; cat ${x+<(echo d)}

### traps of functions, and braces 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo ${x-a<(echo b)c} | sed 's/[0-9]*//g'; y=${x-<(echo b)}; cat $y 2>&1 | sed 's/[0-9]*//g'; echo "${x-<(echo b)}"

### traps of functions, and braces 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=abc; echo ${x#<(echo a)} | sed 's/[0-9]*//g'; echo ${x/b/<(echo q)} | sed 's/[0-9]*//g'; echo ${x/<(echo b)/z} | sed 's/[0-9]*//g'

### traps of functions, and braces 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x='/dev/fd/63y'; echo ${x#<(:)}; echo ${x%y}

### traps of functions, and braces 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo ok ${x->(cat)} | sed 's/[0-9]*//g'; echo hi | tee ${x->(cat >f)} >/dev/null; sleep .1; cat f

### traps of functions, and braces 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo ${x-a<b} ${x-a>b} ${x-<} ${x-(a)} ${x-a(b)c}

### traps of functions, and braces 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo ${x-'<(echo b)'} ${x-"<(echo b)"} ${x-\<(echo b)}

### traps of functions, and braces 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; echo ${x-<(echo b)} | sed 's/[0-9]*//g'

### traps of functions, and braces 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo ${x-<(echo b)} | sed 's/[0-9]*//g'
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### traps of functions, and braces 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <<E
${x-<(echo b)}

### traps of functions, and braces 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
%; echo $?; eval '%'; echo $?; %%; echo $?; % x; echo $?; "%"; echo $?; %-; echo $?

### traps of functions, and braces 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m=([k]=v); readonly -a m; m[z]=1; echo $?; declare -p m; a=(1); readonly -A a; a[1]=2; echo $?; declare -p a

### traps of functions, and braces 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m=([k]=v); readonly -a r m=x s; declare -p r m s

### traps of functions, and braces 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo one; echo "${x<(echo a)}"; echo two

### traps of functions, and braces 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo one
echo "${x<}"; echo two

### traps of functions, and braces 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo one
echo "${x-<(}"; echo two

### traps of functions, and braces 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo one
echo "${x-a(}"; echo two

### traps of functions, and braces 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo one
echo "${x-<(echo b)}"; echo two; echo ${x-<(echo b)} | cut -c1-7

### traps of functions, and braces 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo one
echo "${x#<(}"; echo ${x%>(}; echo two

### traps of functions, and braces 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo one
echo "${x(}"; echo two; echo "${x((}"; echo ${x)}; echo three

### input of background commands, and more 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ cat & wait; } < a

### input of background commands, and more 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(cat & wait) < a

### input of background commands, and more 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p | (cat & wait)

### input of background commands, and more 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p | { { cat & wait; }; echo z; }

### input of background commands, and more 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p | { if :; then cat & wait; fi; }

### input of background commands, and more 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p | for i in 1; do cat & wait; done

### input of background commands, and more 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { cat & wait; }; f < a; echo -; echo p | f; echo -; { f; } < a; echo -; (f) < a; echo -; f < a | cat

### input of background commands, and more 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
if :; then cat & wait; fi < a

### input of background commands, and more 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while :; do cat & wait; break; done < a

### input of background commands, and more 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while :; do (cat & wait); break; done < a

### input of background commands, and more 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat; } & wait; } < a

### input of background commands, and more 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ cat | cat & wait; } < a

### input of background commands, and more 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { read x; echo "[$x]"; } & wait; } < a

### input of background commands, and more 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
. ./b2 < a

### input of background commands, and more 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(cat & wait) < a; echo "[$x]"; { x=$(cat & wait); echo "[$x]"; } < a; x=$(cat & wait; echo k) <<< q; echo "$x"

### input of background commands, and more 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec < a; { cat & wait; } <&0

### input of background commands, and more 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 3<a; { cat & wait; } <&3

### input of background commands, and more 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ cat & wait; } < a > o; cat o; { cat & } < a; wait

### input of background commands, and more 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf '1\n2\n' > d; while read -r l; do echo "l$l"; head -n1 & wait; done < d

### input of background commands, and more 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ v=1 cat & wait; } < a; { command cat & wait; } < a; { eval cat & wait; } < a

### input of background commands, and more 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat & wait; } & wait; } < a

### input of background commands, and more 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo x | { cat & wait; }; } < a

### input of background commands, and more 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat & wait; } </dev/null; cat & wait; } < a

### input of background commands, and more 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ exec < b; cat & wait; } < a

### input of background commands, and more 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec < a; echo q | (:; cat & wait)

### input of background commands, and more 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( ( cat & wait ) < a )

### input of background commands, and more 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ cat & wait; } <> a

### input of background commands, and more 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for i in 1 2; do cat & wait; done < a

### input of background commands, and more 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s lastpipe; echo p | { cat & wait; }; echo p | cat & wait

### input of background commands, and more 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p | (cat & wait; (cat & wait); { cat & wait; })

### input of background commands, and more 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ bash -c 'cat & wait'; } < a

### input of background commands, and more 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ while read -r l; do echo "$l"; done & wait; } < a

### input of background commands, and more 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p | { read -t 1 x & wait; cat; }

### input of background commands, and more 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat & wait; } > o; } < a; cat o

### input of background commands, and more 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat & wait; } 3> o; } < a; cat o

### input of background commands, and more 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat & wait; } 2>&1; } < a

### input of background commands, and more 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ while :; do cat & wait; break; done > o; } < a; cat o

### input of background commands, and more 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p | { cat & wait; } > o; cat o

### input of background commands, and more 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p | (cat & wait) > o; cat o

### input of background commands, and more 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { cat & wait; }; { f > o; } < a; cat o; echo -; echo p | f > o; cat o; echo -; echo p | { f 2>&1; }

### input of background commands, and more 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat & wait; } > o | :; } < a; cat o

### input of background commands, and more 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ : > o; cat & wait; } < a

### input of background commands, and more 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ cat & wait; } < a 2>&1

### input of background commands, and more 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { cat & wait; }; (f) < a; f < a | cat

### input of background commands, and more 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exec < b; { cat & wait; } < a; cat & wait)

### input of background commands, and more 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ cat & wait; } < a & wait

### input of background commands, and more 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ cat & wait; } < a | cat

### input of background commands, and more 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat & wait; } < a; } | cat

### input of background commands, and more 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while :; do cat & wait; break; done < a | cat

### input of background commands, and more 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { cat & wait; } < a; f | cat; f & wait

### input of background commands, and more 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p | { cat & wait; } < a

### input of background commands, and more 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(q=(x y); IFS=; echo $*); echo "$x"

### input of background commands, and more 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(q=([1]=y); IFS=; echo $*); echo "$x"

### input of background commands, and more 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(declare q=1; IFS=; echo $*); echo "$x"

### input of background commands, and more 55
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(p() { echo; }; IFS=; echo $*); echo "$x"

### input of background commands, and more 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; x=$(p() { echo "$@"; }; v1=1 v2=2; IFS=; p $*); echo "$x"

### input of background commands, and more 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a=(x y z); x=$(p() { printf "<%s>" "$@"; }; IFS=; p ${!a[*]}; p a${!a[*]}b; p ${a[*]}); echo "$x"

### input of background commands, and more 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(a=(x y z); p() { printf "<%s>" "$@"; }; IFS=; p ${!a[*]}; p a${!a[*]}b; p ${a[*]}); echo "$x"

### input of background commands, and more 59
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(a=(x y z); IFS=; echo ${a[*]}); echo "$x"

### input of background commands, and more 60
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(set -- a b; IFS=; echo ${e-$*}; echo ${e-${a[*]}}; echo ${e:-x$*y}; echo ${1+$*}); echo "$x"

### input of background commands, and more 61
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a=(p q); x=$(IFS=; echo ${e-${a[*]}}; echo ${e-"$*"}; echo ${a[*]:-m}); echo "$x"

### input of background commands, and more 62
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- "" ""; x=$(IFS=; echo 1${*:-m}; echo 2${*:+p}; echo 3${*-m}; echo 4${*+p}; echo 5"${*:-m}"); echo "$x"

### input of background commands, and more 63
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- "" b; x=$(IFS=; echo 1${*:-m}; echo 2${*:+p}; echo 3${*-m}; echo 4${*+p}); echo "$x"

### input of background commands, and more 64
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(shopt -s expand_aliases
alias e='echo hi'
e; $(e); `e`
f() { e; }; f; unalias e
e 2>/dev/null; echo $?); echo "$x"

### input of background commands, and more 65
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(shopt -s expand_aliases; alias e='echo hi'; e 2>&1); echo "$x"

### input of background commands, and more 66
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(
shopt -s expand_aliases; alias e='echo hi'
(e); { e; }
if :; then e; fi); echo "$x"

### input of background commands, and more 67
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; x=$(alias e='echo hi'
e); echo "$x"

### input of background commands, and more 68
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='x=$(exit 4) y=1'; echo "$C" > inc; set -e; x=$(exit 4) y=1
echo "end $?"

### input of background commands, and more 69
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='fz() ( false ); fz'; echo "$C" > inc; set -e; fz() ( false ); fz
echo "end $?"

### input of background commands, and more 70
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='exec 3</nodir/x'; echo "$C" > inc; set -e; f() { exec 3</nodir/x; echo in; }; f
echo "end $?"

### input of background commands, and more 71
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='{ case a in a) false;; esac; }'; echo "$C" > inc; set -e; if { case a in a) false;; esac; }; then echo y; else echo n$?; fi
echo "end $?"

### input of background commands, and more 72
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='local q=$(false)'; echo "$C" > inc; set -e; local q=$(false) || echo n$?
echo "end $?"

### input of background commands, and more 73
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='! true'; echo "$C" > inc; set -e; echo "[$(! true; echo in)]"
echo "end $?"

### input of background commands, and more 74
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='false >f'; echo "$C" > inc; set -e; echo "[$(false >f; echo in)]"
echo "end $?"

### input of background commands, and more 75
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='set -o pipefail; false | true'; echo "$C" > inc; set -e; for j in 1 2; do set -o pipefail; false | true; echo in; done
echo "end $?"

### input of background commands, and more 76
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='false & wait $!'; echo "$C" > inc; set -e; eval "$C"; echo in
echo "end $?"

### input of background commands, and more 77
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='false || false'; echo "$C" > inc; set -e; (eval "$C"; echo in)
echo "end $?"

### input of background commands, and more 78
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='. ./bad'; echo "$C" > inc; set -e; trap "echo E\$?" ERR; . ./bad
echo "end $?"

### input of background commands, and more 79
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='false'; echo "$C" > inc; set -e; set -o posix; x=$(false; echo in); echo "[$x]"
echo "end $?"

### input of background commands, and more 80
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='type nosuch'; echo "$C" > inc; set -e; set -o posix; x=$(type nosuch; echo in); echo "[$x]"
echo "end $?"

### input of background commands, and more 81
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='printf %d x'; echo "$C" > inc; set -e; (set +e; printf %d x; echo in); echo o$?
echo "end $?"

### input of background commands, and more 82
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f1() { false; echo f1in; }; f2() { false; echo f2in; }; echo 'false; echo badin' > bad; C='until true; do :; done'; echo "$C" > inc; set -e; f() { local -; set +e; until true; do :; done; echo in; }; f; false
echo "end $?"

### input of background commands, and more 83
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "read a" > rd; printf "one 1\ntwo x2\nthree 3\nfour x4\nfive 5\nsix 6\n" > d; exec 0<d; read -r a < <(echo p); echo "$a"; x=$(read a; echo "$a"); echo "x=$x"; read -N3 a; echo "N=$a"

### input of background commands, and more 84
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo "read a" > rd
{ read a; echo "g=$a"; } | cat
read a; echo "a=$a"
read -t 1 a; echo "t=$a"
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### input of background commands, and more 85
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "read a" > rd; printf "one 1\ntwo x2\nthree 3\nfour x4\nfive 5\nsix 6\n" > d; while (read a; echo "s=$a"); { read a; } <&0; echo "$a"; read -a z; echo "${z[1]}"; do break; done < d

### input of background commands, and more 87
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "read a" > rd; printf "one 1\ntwo x2\nthree 3\nfour x4\nfive 5\nsix 6\n" > d; { read a b; echo "$a/$b"; sh -c "read a; echo \"c=\$a\""; { read a; echo "g=$a"; } | cat; } < d

### input of background commands, and more 88
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "read a" > rd; printf "one 1\ntwo x2\nthree 3\nfour x4\nfive 5\nsix 6\n" > d; { read -d x a; echo "d=$a"; x=$(head -c4); echo "x=$x"; mapfile -n2 m; echo "${m[@]}"; } < d | cat

### input of background commands, and more 89
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "read a" > rd; printf "one 1\ntwo x2\nthree 3\nfour x4\nfive 5\nsix 6\n" > d; (x=$(read a; echo "$a"); echo "x=$x"; head -n1 & wait; while read -r l; do head -n1 >/dev/null; echo "l=$l"; done) < d

### input of background commands, and more 90
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "read a" > rd; printf "one 1\ntwo x2\nthree 3\nfour x4\nfive 5\nsix 6\n" | { read a b; echo "$a/$b"; read -N3 a; echo "N=$a"; read -d x a; echo "d=$a"; }

### input of background commands, and more 91
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "read a" > rd; mkfifo p; printf "one 1\ntwo x2\nthree 3\nfour x4\nfive 5\nsix 6\n" > p & { x=$(read a; echo "$a"); echo "x=$x"; sed -n 1p; read -r a < <(echo p); echo "$a"; } < p

### input of background commands, and more 92
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "read a" > rd; printf "one 1\ntwo x2\nthree 3\nfour x4\nfive 5\nsix 6\n" > d; ff() { eval "read a"; echo "e=$a"; while read -r l; do head -n1 >/dev/null; echo "l=$l"; done; read a <<< h; echo "$a"; }; ff < d

### input of background commands, and more 93
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "read a" > rd; { . ./rd; echo "$a"; while read -r l; do head -n1 >/dev/null; echo "l=$l"; done; x=$(head -c4); echo "x=$x"; } <<E
one 1
two x2
three 3
four x4
five 5
six 6
E

### input of background commands, and more 94
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo "read a" > rd
read -N3 a; echo "N=$a"
{ read a; } <&0; echo "$a"
cat | head -n1
one 1
two x2
three 3
four x4
five 5
six 6
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### numbers in front of redirections 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x 2>&1> f; cat f; echo y >&2> g; cat g

### numbers in front of redirections 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <&0<a; cat <&0< a; echo x 2>&1>&2

### numbers in front of redirections 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x 2>&1>>f 3>&1<a; cat f

### numbers in front of redirections 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x >&2>f; cat f; echo 1>&2 2>&1>f; cat f

### numbers in front of redirections 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x 2>&1| cat; echo x 2>&1& wait; echo x 2>&1; echo x 2>&1&& echo y

### numbers in front of redirections 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x 2>&12>f; cat f

### numbers in front of redirections 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x 2>&1-; echo x 2>&1->f; ls

### numbers in front of redirections 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a<a>f; ls; echo a1>f; ls; echo a 1>f; echo 1 >f; echo 1>f; cat f

### numbers in front of redirections 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x >& 1> f; cat f; echo x 2>& 1 >f; cat f

### numbers in front of redirections 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
n=1; echo x 2>&$n>f; cat f; echo x 2>&"1">f; cat f

### numbers in front of redirections 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo a; echo b >&2; } 2>&1>f; cat f; (echo c) 2>&1>f; cat f; f1() { echo d; } 2>&1>f; f1; cat f

### numbers in front of redirections 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 3>&1>f; echo x; echo y >&3; exec 1>&3; cat f

### numbers in front of redirections 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo {v}>&1>f; cat f; echo z {v}>&1>f; cat f

### numbers in front of redirections 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x 3<&0<a 3<&-; read y <&0<a; echo $y

### numbers in front of redirections 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 12>f; cat f; echo a12>f; cat f; echo a 12>f; cat f; echo 1a>f; cat f; echo "1">f; cat f; echo \1>f; cat f

### a backslash between single quotes inside braces 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "${v-'a\'}"; echo two

### a backslash between single quotes inside braces 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "${v-'a\'b}"; echo "${v:-x'\'y}"; echo two

### a backslash between single quotes inside braces 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "${v-'\\'}" "${v-'\$x'}" "${v-'\"'}"; echo two

### a backslash between single quotes inside braces 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "${v-\'a}"; echo "${v-'a\}'}"; echo two

### a backslash between single quotes inside braces 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=1; echo "${v+'a\'}" "${v:+'}\'}"; echo two

### a backslash between single quotes inside braces 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "${v-'$HOME\'}" | wc -l; echo "${v-'`echo a`\'}"; echo two

### a backslash between single quotes inside braces 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "${v-'a
\'}"; echo two

### a backslash between single quotes inside braces 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <<E
${v-'a\'}
E
echo two

### a backslash between single quotes inside braces 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <<E
${v-'a\'b'}'}
E
echo two

### a backslash between single quotes inside braces 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "${v-'"'}"; echo two

### a backslash between single quotes inside braces 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "${v-'a"b'}"; echo two

### a backslash between single quotes inside braces 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "${v-'$(echo ')')'}"; echo two

### a backslash between single quotes inside braces 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "${v-'${w-}'}"; echo "${v-'${w-a}b'}"; echo two

### a backslash between single quotes inside braces 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo "${v-'a\'}"; echo two
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### a backslash between single quotes inside braces 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x="a'b}c"; echo "${x#'a\'}" "${x#a\'}" "${x%'}c'}" "${x/'\'/z}"; echo two

### what one line leaves for the next 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die' EXIT
q() { :; }
( echo One && echo Two && echo Three ) | q >CR
g() { for s; do :; done; }; g a b
echo end

### what one line leaves for the next 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die' EXIT
q() { :; }
echo a | q
g() { :; }
g
g a
g a b
g a b c
echo end

### what one line leaves for the next 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e
q() { false; }
echo a | q || :
false
echo no

### what one line leaves for the next 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e
echo a | cat
false
echo no

### what one line leaves for the next 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; q() { :; }
echo a | q
(exit 3)
echo no

### what one line leaves for the next 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
q() { :; }
echo a | q
trap 'echo e$?' ERR
false
(exit 2)
echo end

### what one line leaves for the next 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(trap 'echo die' EXIT; q() { :; }
eval 'echo a | q'
eval 'g() { :; }'
eval 'g'
eval 'g a'
eval 'g a b'
echo end)

### what one line leaves for the next 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
q() { :; }
echo a | q
trap 'echo e$?' ERR
for i in 1 2 3; do eval 'false'; eval 'false x'; eval 'false x y'; done
echo end

### what one line leaves for the next 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; q() { :; }
echo a | q
eval 'echo a | q'
eval 'false' || echo t
eval 'false'
echo no

### what one line leaves for the next 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "d $BASH_COMMAND"' DEBUG
echo a | cat
echo b
/bin/echo c | cat
echo d
sleep 0 &
wait
echo f

### what one line leaves for the next 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(y=$(echo a); sh -c 'echo $SHLVL'); echo "$x"
(sh -c 'echo $SHLVL')
sh -c 'echo $SHLVL'
x=$(sh -c 'echo $SHLVL')
sh -c 'echo $SHLVL'
echo "$x"

### what one line leaves for the next 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s lastpipe; set -e; trap 'echo die' EXIT; q() { :; }
echo a | q
echo b | { echo c | q; echo in; }
q a
false
echo no

### what one line leaves for the next 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; x=$(sh -c 'echo $SHLVL'); echo $x; (sh -c 'echo $SHLVL'); sh -c 'echo $SHLVL'; { sh -c 'echo $SHLVL'; } | cat; echo a | sh -c 'echo $SHLVL'

### what one line leaves for the next 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : EXIT; x=$(sh -c 'echo $SHLVL'); echo $x; (sh -c 'echo $SHLVL'); (:; sh -c 'echo $SHLVL'); (sh -c 'echo $SHLVL'; :)

### what one line leaves for the next 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : ERR; x=$(sh -c 'echo $SHLVL'); echo $x; (sh -c 'echo $SHLVL')

### what one line leaves for the next 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap : ERR; x=$(sh -c 'echo $SHLVL'); echo $x; (sh -c 'echo $SHLVL')

### what one line leaves for the next 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -T; trap : DEBUG; x=$(sh -c 'echo $SHLVL'); echo $x; (sh -c 'echo $SHLVL')

### what one line leaves for the next 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -T; trap : RETURN; x=$(sh -c 'echo $SHLVL'); echo $x; (sh -c 'echo $SHLVL')

### what one line leaves for the next 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' USR1; x=$(sh -c 'echo $SHLVL'); echo $x; (sh -c 'echo $SHLVL')

### what one line leaves for the next 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(trap : USR1; sh -c 'echo $SHLVL'); echo $x; (trap : EXIT; sh -c 'echo $SHLVL')

### what one line leaves for the next 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; f() { trap 'echo e' EXIT; /bin/echo k; }; x=$(f); echo "$x"; cat <(f); (f)

### what one line leaves for the next 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' USR1; f() { trap 'echo e' EXIT; /bin/echo k; }; x=$(f); echo "$x"

### what one line leaves for the next 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
sh -c 'echo $SHLVL'
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### what one line leaves for the next 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap : EXIT; sh -c 'echo $SHLVL'
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### what one line leaves for the next 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; exec sh -c 'echo $SHLVL'

### what one line leaves for the next 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "d $BASH_COMMAND"' DEBUG; trap 'echo ret' RETURN; echo 'echo lib' > l; . ./l; echo end

### what one line leaves for the next 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "d $BASH_COMMAND"' DEBUG; trap 'echo ret; echo ret2' RETURN; echo 'echo lib' > l; . ./l; f() { echo f; }; f; echo end

### what one line leaves for the next 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -T; trap 'echo "d $BASH_COMMAND"' DEBUG; trap 'echo ret' RETURN; f() { echo f; }; f; echo 'echo lib' > l; . ./l; echo end

### what one line leaves for the next 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "d $BASH_COMMAND"' DEBUG; trap 'echo err' ERR; false; trap 'echo u' USR1; kill -USR1 $$; trap 'echo x' EXIT

### what one line leaves for the next 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap 'echo ret' RETURN; trap 'echo "d $BASH_COMMAND"' DEBUG; echo f; }; f; echo end

### what one line leaves for the next 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -T; trap 'echo "d $BASH_COMMAND"' DEBUG; x=$(echo a); echo $x; (echo b); echo c | cat

### a deadly signal and the next command 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -USR1 $$; { echo b; } > f2
echo end

### a deadly signal and the next command 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -USR1 $$
case $(echo x >f3) in *) echo c;; esac
echo end

### a deadly signal and the next command 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -USR1 $$; ((x=1)); echo $x
echo end

### a deadly signal and the next command 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -USR1 $$
> f3
echo end

### a deadly signal and the next command 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -USR1 $$; eval "echo ev >f3"
echo end

### a deadly signal and the next command 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -TERM $$
for i in 1 2; do echo $i; done
echo end

### a deadly signal and the next command 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -TERM $$; if :; then echo i; fi
echo end

### a deadly signal and the next command 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -TERM $$
(echo s >f3)
echo end

### a deadly signal and the next command 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -TERM $$; exec 3>f3
echo end

### a deadly signal and the next command 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -TERM $$
{ rm -f a; } 2>/dev/null
echo end

### a deadly signal and the next command 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -HUP $BASHPID; for i in $(echo x >f3; echo 1); do echo $i; done
echo end

### a deadly signal and the next command 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -HUP $BASHPID
f() { echo f; }; f
echo end

### a deadly signal and the next command 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -HUP $BASHPID; echo a | cat >f3
echo end

### a deadly signal and the next command 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -HUP $BASHPID
/bin/echo p
echo end

### a deadly signal and the next command 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
kill -HUP $BASHPID; rm -f a &
wait
echo end

### a deadly signal and the next command 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -USR1 $$
until false; do echo w; break; done
echo end

### a deadly signal and the next command 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -USR1 $$; x=$(echo x >f3)
echo end

### a deadly signal and the next command 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -USR1 $$; echo e
echo end

### a deadly signal and the next command 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -TERM $$
{ echo b; } > f2
echo end

### a deadly signal and the next command 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -TERM $$; case a in a) echo c;; esac
echo end

### a deadly signal and the next command 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -TERM $$
((x=1)); echo $x
echo end

### a deadly signal and the next command 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -TERM $$; ! echo n
echo end

### a deadly signal and the next command 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -TERM $$
eval "echo ev >f3"
echo end

### a deadly signal and the next command 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -HUP $BASHPID; { echo b; } & wait
echo end

### a deadly signal and the next command 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -HUP $BASHPID
if :; then echo i; fi
echo end

### a deadly signal and the next command 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -HUP $BASHPID; [[ a ]]; echo t
echo end

### a deadly signal and the next command 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -HUP $BASHPID
exec 3>f3
echo end

### a deadly signal and the next command 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -HUP $BASHPID; rm -f a
echo end

### a deadly signal and the next command 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' TERM
trap 'echo die$?' EXIT
trap - TERM
kill -TERM $$
while :; do echo w; break; done
echo end

### a deadly signal and the next command 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
trap 'echo u' USR1
trap - USR1
kill -USR1 $$
echo b & wait
echo end

### a deadly signal and the next command 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
trap 'echo u' TERM
trap - TERM
kill -TERM $$
rm -f a &
wait
echo end

### a deadly signal and the next command 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die$?' EXIT
echo 'kill -TERM $$' > s1
. ./s1; { echo b; } >f2
echo end

### a deadly signal and the next command 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'kill -TERM $$' > s1
for i in 1 2; do kill -TERM $BASHPID; echo b & done; wait
echo end

### a deadly signal and the next command 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' USR1; trap 'echo die$?' EXIT; trap - USR1; kill -USR1 $$; echo no

### a deadly signal and the next command 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' USR1; trap 'echo die' EXIT; trap - EXIT; trap - USR1; trap 'echo die2' EXIT; kill -USR1 $$; echo no

### a deadly signal and the next command 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' USR1; trap - USR1; trap 'echo die' EXIT; kill -USR1 $$; echo no

### a deadly signal and the next command 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die' EXIT; trap 'echo u' USR1; trap 'echo die2' EXIT; trap - USR1; kill -USR1 $$; echo no

### a deadly signal and the next command 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' USR1; trap 'echo die' EXIT; trap - USR1; kill -TERM $$; echo no

### a deadly signal and the next command 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' USR1; (trap 'echo die' EXIT; kill -USR1 $BASHPID; echo no); echo $?

### a deadly signal and the next command 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' USR1; trap 'echo m' EXIT; (trap 'echo die' EXIT; kill -USR1 $BASHPID; echo no); echo $?

### a deadly signal and the next command 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die' EXIT; trap '' TERM; trap - TERM; kill -TERM $$; echo no

### a deadly signal and the next command 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' INT; trap 'echo die' EXIT; trap - INT; kill -INT $$; echo no

### a deadly signal and the next command 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u; trap - USR1; kill -USR1 $$' USR1; trap 'echo die' EXIT; kill -USR1 $$; echo no

### a deadly signal and the next command 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die' EXIT; trap 'echo u; trap - TERM; kill -TERM $$' TERM; kill -TERM $$; echo no

### a deadly signal and the next command 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u; trap - TERM; kill -TERM $$' TERM; trap 'echo die' EXIT; kill -TERM $$; echo no

### a deadly signal and the next command 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(trap 'echo u' TERM; trap 'echo die' EXIT; trap - TERM; kill -TERM $BASHPID; echo no); echo "$? $x"

### one copy of the shell goes on 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1
cat <<< "$(:)x"
: < <(:)
echo once >> log; cat log

### one copy of the shell goes on 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : TERM
cat <<< "$(:)"
read x < <(echo v)
mv a a.bak && echo moved; ls

### one copy of the shell goes on 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : INT
cat <<E
$(echo in)
E
while read -r l; do echo "l$l"; done < <(echo 1; echo 2)
echo once

### one copy of the shell goes on 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; mkfifo p
cat <<< "$(:)x"
(echo f > p) &
read y < p; echo "y$y"; wait
echo once

### one copy of the shell goes on 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; mkfifo p
cat < $(echo a)
(cat p > o) &
echo q > p; wait; cat o
echo once

### one copy of the shell goes on 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; f() { cat <<< "$(echo $1)"; }
f 1 | cat; x=$(f 2); echo "$x"; (f 3)
mapfile m < <(f 4); echo "${m[@]}"
echo once

### one copy of the shell goes on 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo p; (echo a1 > p) &
cat < p
: < <(:)
echo once

### one copy of the shell goes on 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkfifo p; (echo a1 > p) &
cat 3<nofile < p; cat < p 3<nofile
: < <(:)
wait; echo once

### one copy of the shell goes on 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1
nosuch <<< "$(echo x)"
: < <(:)
/bin/cat <<< "$(echo ${nn?})"
echo mid
: < <(:)
echo once

### one copy of the shell goes on 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1
v=1 /bin/cat <<< "$(echo x)" > >(cat)
sleep .1; exec 3< <(echo z); read z <&3; echo "$z"
echo once

### an exported variable behind a local one 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local x=2; sh -c 'echo "[$x]"'; }; f; sh -c 'echo "[$x]"'

### an exported variable behind a local one 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local x; sh -c 'echo "[${x-u}]"'; x=5; sh -c 'echo "[$x]"'; }; f; sh -c 'echo "[$x]"'

### an exported variable behind a local one 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local PATH=/tmp:$PATH HOME=/h; sh -c 'echo "${PATH%%:*} $HOME"'; }; f; echo "${PATH%%:*}"

### an exported variable behind a local one 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local x=2; g; }; g() { local x=3; sh -c 'echo "[$x]"'; declare -p x; }; f; declare -p x

### an exported variable behind a local one 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; f() { local -x x=2; g; }; g() { local x=3; sh -c 'echo "[$x]"'; declare -p x; }; f; declare -p x

### an exported variable behind a local one 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local x=2; export -n x; g; sh -c 'echo "[$x]"'; }; g() { local x=3; sh -c 'echo "[$x]"'; }; f; sh -c 'echo "[$x]"'

### an exported variable behind a local one 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local x=2; unset x; sh -c 'echo "[$x]"'; x=4; sh -c 'echo "[$x]"'; }; f; sh -c 'echo "[$x]"'

### an exported variable behind a local one 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local -a x; declare -p x; x=(1 2); sh -c 'echo "[$x]"'; }; f; declare -p x

### an exported variable behind a local one 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local -A x=([k]=v); declare -p x; }; f; f() { local -i x=1+1; declare -p x; sh -c 'echo "[$x]"'; }; f

### an exported variable behind a local one 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local -r x=2; declare -p x; sh -c 'echo "[$x]"'; }; f; f() { local -u x=ab; sh -c 'echo "[$x]"'; }; f

### an exported variable behind a local one 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local +x x=2; declare -p x; sh -c 'echo "[$x]"'; }; f; f() { declare +x x=3; declare -p x; sh -c 'echo "[$x]"'; }; f; declare -p x

### an exported variable behind a local one 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=y y=1; f() { local -n x=y; declare -p x; sh -c 'echo "[$x][$y]"'; x=5; sh -c 'echo "[$x][$y]"'; }; f; declare -p x y

### an exported variable behind a local one 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1 y=2; f() { local x y; declare -p x y; }; x=t f; x=t y=u eval f; export y; f

### an exported variable behind a local one 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=2; sh -c 'echo "[$x]"'; declare -p x; }; x=t f; f() { local x; sh -c 'echo "[$x]"'; declare -p x; }; x=t f

### an exported variable behind a local one 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly r=1; export r; f() { local r=2; echo no; }; f; echo $?; readonly -a ra=(1); export ra; f() { local ra; }; f

### an exported variable behind a local one 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s localvar_inherit; export x=1; f() { local x; sh -c 'echo "[$x]"'; declare -p x; }; f; declare -i n=3; f() { local n; declare -p n; }; f

### an exported variable behind a local one 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { declare x=2; typeset z=3; declare -g x=9; sh -c 'echo "[$x][$z]"'; }; f; sh -c 'echo "[$x]"'

### an exported variable behind a local one 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; (f() { local x=2; sh -c 'echo "[$x]"'; }; f); y=$(f() { local x=2; sh -c 'echo "[$x]"'; }; f); echo "$y"; f() { local x=2; sh -c 'echo "[$x]"'; }; f | cat; f & wait

### an exported variable behind a local one 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export IFS LANG=C; f() { local IFS=, LC_ALL=C; set -- a b; sh -c 'echo "[$IFS][$LANG][$LC_ALL]"'; echo "$*"; }; f; f() { local LANG=en; sh -c 'echo "[$LANG]"'; }; f

### an exported variable behind a local one 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -a; x=1; f() { local x; declare -p x; local q; declare -p q; local w=1; declare -p w; }; f; set +a; g() { local x=2; declare -p x; }; g

### an exported variable behind a local one 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local x=2; f2() { x=3; sh -c 'echo "[$x]"'; }; f2; }; f; env | grep ^x=; f() { local x=2; env x=7 sh -c 'echo "[$x]"'; x=8 sh -c 'echo "[$x]"'; sh -c 'echo "[$x]"'; }; f

### an exported variable behind a local one 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
unset e; export e; f() { local e=2; sh -c 'echo "[$e]"'; declare -p e; }; f; declare -p e

### an exported variable behind a local one 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { for x in a b; do sh -c 'echo "[$x]"'; done; local x; for x in c; do sh -c 'echo "[$x]"'; done; read x <<< d; sh -c 'echo "[$x]"'; }; f

### the input of a background command 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; { cat & wait; } < a & wait

### the input of a background command 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; { cat & wait; } < a | cat

### the input of a background command 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; while :; do cat & wait; break; done < a & wait

### the input of a background command 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; (cat & wait) < a & wait

### the input of a background command 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; shopt -s lastpipe; echo p | { cat & wait; }

### the input of a background command 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; shopt -s lastpipe; echo p | while :; do cat & wait; break; done

### the input of a background command 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; echo p | { cat & wait; }

### the input of a background command 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; exec < a; cat & wait

### the input of a background command 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; exec < a; { cat & wait; }

### the input of a background command 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; exec < a; { cat & wait; } & wait

### the input of a background command 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; exec < a; { cat & wait; } | cat

### the input of a background command 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; exec < a; while :; do cat & wait; break; done

### the input of a background command 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; exec < a; f() { cat & wait; }; f

### the input of a background command 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; exec < a; f() { cat & wait; }; f & wait

### the input of a background command 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; exec < a; (cat & wait)

### the input of a background command 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; exec < a; x=$(cat & wait); echo "$x"

### the input of a background command 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; exec < a; if :; then cat & wait; fi

### the input of a background command 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; { :; }; exec < a; cat & wait

### the input of a background command 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; for i in 1; do :; done; exec < a; cat & wait

### the input of a background command 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; (:); exec < a; cat & wait

### the input of a background command 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; : | :; exec < a; cat & wait

### the input of a background command 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; f() { :; }; f; exec < a; cat & wait

### the input of a background command 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; : & wait; exec < a; cat & wait

### the input of a background command 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat & wait; } < a & wait; } < b

### the input of a background command 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat & wait; } & wait; } < a

### the input of a background command 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ while :; do cat & wait; break; done & wait; } < a

### the input of a background command 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat & wait; } >&1 & wait; } < a

### the input of a background command 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { cat & wait; } < a; } & wait

### the input of a background command 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; { { cat & wait; } < a; } & wait

### the input of a background command 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ { { cat & wait; } < a; } & wait; } < b

### the input of a background command 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; export x=a y="b c"; declare z=1; readonly r=2; export x=$(echo a
echo b)

### the input of a background command 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; x="a
b"; export x="a
b" y=; export y; declare x="c
d"

### the input of a background command 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { local x; export x; }; x=t f; declare -p x

### the input of a background command 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=o; f() { export x; }; x=t f; declare -p x; g() { local x; declare -p x; }; g

### the input of a background command 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; export x; declare -p x; }; x=t f; declare -p x; x=1; f; declare -p x

### the input of a background command 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=1; export x; }; f; declare -p x; x=2; f; declare -p x; f() { local -x x=1; }; f; declare -p x

### the input of a background command 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo ${a[
0]}; echo $LINENO; echo "${a[1+
1]}"; echo $LINENO; a[
1]=2; echo $LINENO; echo $((1+
2)); echo $LINENO

### processes of redirections 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
sh -c "echo i" > o$((BASHPID*0)); echo $?; ls

### processes of redirections 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo hi > o$((BASHPID*0)); echo $?; ls

### processes of redirections 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat a > o$((BASHPID>1)); echo $?

### processes of redirections 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > o$((x=5)) < a; echo $x

### processes of redirections 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(cat a > o$((BASHPID*0))); echo $?

### processes of redirections 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat a > o$((BASHPID*0)) & wait; echo $?

### processes of redirections 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat a | cat > o$((BASHPID*0)); echo $?

### processes of redirections 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ sleep .3; } $BASHPID 2>/dev/null; sleep 0.3$((BASHPID*0)) & echo first; wait

### processes of redirections 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
yes $((BASHPID*0)) | head -n1; echo ok

### processes of redirections 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(sleep 0.3$((BASHPID*0)) & echo first; wait)

### processes of redirections 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(sleep 0.3$((BASHPID*0)) & echo first; wait); echo $x

### processes of redirections 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
sleep .2 > >(cat); echo $!; wait $!; echo $?

### processes of redirections 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p > >(cat > o; exit 3); wait $!; echo $?

### processes of redirections 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p > >(cat > o; exit 3); sleep .2; wait $!; echo $?

### processes of redirections 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat a > >(cat > o; exit 3); wait $!; echo $?

### processes of redirections 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo p; } > >(cat > o; exit 3); wait $!; echo $?

### processes of redirections 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 3> >(cat > o; exit 3); exec 3>&-; wait $!; echo $?

### processes of redirections 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(echo a; exit 3); wait $!; echo $?; wait; echo $?

### processes of redirections 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
sleep .2 & p=$!; cat <(echo a; exit 3); [ $p = $! ] && echo same

### processes of redirections 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo p > >(sleep .2; echo late); wait; echo done

### processes of redirections 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
q() { :; }; q <(exit 4); wait $!; echo $?

### processes of redirections 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s lastpipe; echo z | { cat <(echo p); wait $!; echo $?; }

### processes of redirections 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( trap : TERM; shopt -s lastpipe; false | { echo $((BASHPID*0)); }; echo "${PIPESTATUS[*]}" )

### processes of redirections 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( trap : TERM; shopt -s lastpipe; (exit 3) | (exit 4) | { : $BASHPID; (exit 5); }; echo "$? ${PIPESTATUS[*]}" )

### processes of redirections 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( set -m; shopt -s lastpipe; (exit 3) | { : $BASHPID; (exit 5); }; echo "$? ${PIPESTATUS[*]}" )

### processes of redirections 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( set -o pipefail; shopt -s lastpipe; false | : $BASHPID; echo "$? ${PIPESTATUS[*]}" )

### processes of redirections 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(cat a > /dev/stdout); echo $x; y=/dev/stdout; x=$(cat a > "$y"); echo $x; x=$(cat a > ${y}$((0*1)) 2>&1); echo $x

### processes of redirections 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
n=BASHPID; cat a > o$((${!n}*0)); cat o0; cat a > o$((n*0)); cat o0

### processes of redirections 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
sleep 0.01 {v}>&1 & wait; echo $v

### processes of redirections 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(sleep .1; exit 3); wait -n; echo $?

### processes of redirections 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(exit 3) <(exit 4); p=$!; wait $p; echo $?; wait $p; echo $?

### processes of redirections 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(cat <(exit 3); wait $!; echo $?); echo $x; (: <(exit 5); wait $!; echo $?)

### processes of redirections 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(sleep .1; exit 5); trap 'echo t' USR1; (sleep .03; kill -USR1 $$) & wait $!; echo $?

### processes of redirections 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(sleep .2; exit 5); trap 'echo t' USR1; p=$!; (sleep .05; kill -USR1 $$) & wait $p; echo $?

### processes of redirections 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(sleep .2; exit 5); wait -p v $!; echo $? $((v==$!))

### processes of redirections 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(kill -TERM $BASHPID); wait $!; echo $?

### processes of redirections 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(kill -KILL $BASHPID); wait $!; echo $?

### processes of redirections 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for i in 1 2 3; do read x < <(echo $i; exit $i); wait $!; echo $? $x; done

### processes of redirections 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(sleep .1; exit 5); jobs; jobs -p; wait %1; echo $?; kill -0 $! && echo alive

### processes of redirections 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; x=$(cat "$1"); echo "$x"; }; f <(echo p; exit 6); wait $!; echo $?

### processes of redirections 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x | cat <(echo a; exit 3) -; echo "[$!]"

### processes of redirections 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(echo a; exit 3) & wait $!; echo $?

### processes of redirections 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ cat <(echo a; exit 3); wait $!; echo $?; } | cat

### processes of redirections 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mapfile m < <(printf '%s\n' a b; exit 9); wait $!; echo $? ${#m[@]}

### processes of redirections 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while read x; do echo $x; done < <(echo a; exit 9); wait "$!"; echo $?

### processes of redirections 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -m; mapfile m < <(exit 9); wait "$!"; echo $?

### processes of redirections 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 3< <(echo a; exit 9); cat <&3; wait "$!"; echo $?

### processes of redirections 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
sleep .1 & a=$!; : <(exit 7); b=$!; wait $a $b; echo $?; wait $b $a; echo $?

### processes of redirections 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(sleep .1; echo x > o); wait; cat o

### processes of redirections 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(sleep .1; echo x > o); /bin/true & wait; cat o; sleep .2

### processes of redirections 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(sleep .1; echo x > o) <(:); wait; cat o; sleep .2

### processes of redirections 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(sleep .1; echo x > o); :; : <(:); :; wait; cat o; sleep .2

### processes of redirections 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(sleep .1; echo x > o); wait $!; : <(sleep .1; echo y > o); /bin/true & wait $!; cat o; sleep .2

### processes of redirections 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: <(exit 3); p=$!; : <(exit 4); wait $p; echo $?; wait $p; echo $?

### processes of redirections 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; : <(sleep .1; echo x > o); wait; cat o

### processes of redirections 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(cat a > o$((BASHPID*0))) & wait; cat o0; bash -c 'cat a > o$((BASHPID*0))'; cat o0

### processes of redirections 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(cat a > o$((BASHPID*0+nn+${nn?bad}))); echo $?; echo z | cat a > o$((BASHPID*0+${nn?bad})); echo $?

### processes of redirections 59
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo err$?' ERR; (exit 3); /bin/echo x > o$((BASHPID*0)); cat o0

### processes of redirections 60
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo err$?' ERR; (exit 3); (/bin/echo x > o$((BASHPID*0))); cat o0; f() { /bin/echo y > o$((BASHPID*0)); }; set -E; f; cat o0

### processes of redirections 61
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo bye' EXIT; /bin/echo x > o$((BASHPID*0)); cat o0

### processes of redirections 62
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s localvar_inherit; x=1; f(){ local -a x; declare -p x; }; f; g() { local -A x; declare -p x; }; g; declare -A m=([k]=v); h() { local m; declare -p m; local -a m; }; h

### processes of redirections 63
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s localvar_inherit; export x=1; f(){ local -a x; declare -p x; x+=(2); declare -p x; }; f

### processes of redirections 64
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; shopt -s lastpipe; echo p | while :; do cat & wait; break; done

### processes of redirections 65
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ :; } < b; shopt -s lastpipe; echo p | while :; do cat & wait; break; done; { cat & wait; }

### variables before a program 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1 cat <<< "$x"

### variables before a program 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1 cat <<< "$(:)$x"

### variables before a program 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1 cat <<< "$(echo $x)"

### variables before a program 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat <<< "$x"

### variables before a program 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat <<< "$(:)$x"

### variables before a program 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat <<< "$(echo $x)"

### variables before a program 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; trap : USR1; x=1 cat <<< "$(:)$x"

### variables before a program 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; trap : USR1; x=1 cat <<< "$x"

### variables before a program 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat > "o$x"; ls

### variables before a program 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat a > "o$(:)$x"; ls

### variables before a program 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat a > "o$((x))"; ls

### variables before a program 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; : $BASHPID; x=1 cat a > "o$((x))"; ls

### variables before a program 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; q() { cat; }; x=1 q <<< "$x"; x=1 q <<< "$(:)$x"

### variables before a program 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 read y <<< "$x"; echo $y; x=1 read y <<< "$(:)$x"; echo $y

### variables before a program 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat <<E
$x $(echo $x)

### variables before a program 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
IFS=: ; v=a:b; IFS=, cat <<< $v; IFS=, cat <<< "${v[*]}"; set -- 1 2; IFS=, cat <<< "$*"

### variables before a program 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 command cat > "o$x"; ls; x=1 command cat <<< $x

### variables before a program 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 x=2 cat <<< $x; echo $x; x=1 y=$x cat <<< "$x$y"

### variables before a program 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly r=0; r=1 cat <<< $r; x=1 r=1 cat <<< "$x"; echo $x

### variables before a program 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 sh -c 'echo $x; cat' <<< "$x"; x=1 sh -c 'echo $x' > "o$x"; cat o0; echo $x

### variables before a program 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 sh -c 'echo $x; cat' <<< "$((x=5)) $x"; echo $x

### variables before a program 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 sh -c 'echo $x; cat' <<< "${y:=5} $y"; echo $y

### variables before a program 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 sh -c 'echo $x' {v}> "o$x"; ls; x=1 eval 'cat <<< $x'

### variables before a program 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=2; x=1 cat <<< "$x"; }; x=0; f; x=7 f

### variables before a program 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat <<< "$x" | cat; x=1 cat <<< "$x" & wait; echo z | x=1 cat - <<< "$x"

### variables before a program 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 nosuch <<< "$x" 2> "e$x"; ls; echo $x

### variables before a program 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat < "nofile$x"; echo $x

### variables before a program 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat <<< "${x?}${nn?bad}"; echo $? $x

### variables before a program 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=0; f() { local x; x=1 cat <<< "$(sh -c 'echo "[$x]"')"; }; f

### variables before a program 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 exec cat <<< "$x"

### variables before a program 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 exec > "o$x"; echo hi; cat o* >&2

### variables before a program 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; x=0; x=1 cat <<< "$x"

### variables before a program 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a=(1 2); a=5 cat <<< "${a[*]}"; echo "${a[*]}"

### variables before a program 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; trap 'echo err' ERR; x=1 cat < <(echo $x; sh -c 'echo "[$x]"')

### variables before a program 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat <<< "$BASHPID$x" | tail -c2; (x=1 cat <<< "$(($BASHPID*0))$x")

### variables before a program 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=0; x=1 cat 2>&1 >&3 3> "o$x"; ls

### variables before a program 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; x=1 cat a; x=1 y=2 cat a > o; x=1 cat <<< "$(echo $x)"; x=1 command cat a; q() { :; }; x=1 q; x=1 :; x=1 eval :

### variables before a program 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -xe; x=1 false; echo no

### variables before a program 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; n=cat; x=1 $n a; x=1 exec cat a

### variables before a program 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; x=1; f() { local x; declare -p x; }; x=t eval :; declare -p x; f; x=t :; f; unset x; x=u :; declare -p x; f

### variables before a program 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { local x; declare -p x; }; x=t eval f; f; g() { x=k :; declare -p x; f; }; g; declare -p x

### variables before a program 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; x=0; x=1 eval 'echo $x'; export x=1; shopt -s localvar_inherit; f() { local -a x; declare -p x; }; f; g() { local x; declare -p x; }; g

### variables before a program 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; (x=t :; f() { local x; declare -p x; }; f); echo $x; x=t export y=2; declare -p x y; f() { local x; echo "[$x]"; }; f

### variables before a program 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; x=a; x+=b :; echo $x; x+=c eval 'echo $x'; echo $x; IFS=: ; v=a:b; IFS=, :; echo $v; IFS=, eval 'echo $v'

### variables before a program 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { x=5 :; echo $x; }; x=1; f; echo $x; g() { local x=2; x=5 :; echo $x; }; g; echo $x; h() { x=9 return; }; h; echo $x

### braces 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for i in {1..5000}; do :; done; echo $i; x=({1..5000}); echo ${#x[@]} ${x[4999]}; echo a{1..5000}b | wc -c; echo {1..5000}{a,b} | cksum; echo {5000..1..3} | cksum

### braces 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=7; echo {1..5000}$v"q q"'$z'\ {x,y}~* | cksum; echo "a"{1..4097..1}* | cksum; echo {00001..5000} | cksum; echo {-5000..5000} | cksum

### braces 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo hi > {1..5000}; echo $?; cat {1..5000} 2>/dev/null; echo hi >&{1..5000}; ls | wc -l

### braces 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
case {1..5000} in '{1..5000}') echo lit;; esac; x={1..5000}; echo $x; [[ {1..5000} == '{1..5000}' ]] && echo lit; cat <<< {1..5000}; declare y={1..5000} z; echo ${y:0:30}

### braces 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set +B; echo {1..5000}; set -B; f() { echo {1..5000} | wc -w; }; f; declare -f f; if false; then echo {1..999999999}; fi; echo "{1..5000}" '{1..5000}' \{1..5000}

### braces 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- {1..5000}; echo $#; f() { echo $#; }; f {1..5000} x; select a in {1..5000}; do break; done < /dev/null 2>/dev/null; echo {1..5000}/{a..c} | wc -w; echo {a,{1..5000}}{,z} | cksum

### braces 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -u; echo {1..5000}$nn | wc -c; echo x; echo {1..5000}{1..2}${nn}; echo no

### braces 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -x; : {1..4097} 2>/dev/null

### braces 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do { { [ $f = a ] && continue; echo in $f; } | cat; } & wait; done; while :; do { break; echo x; } | cat; break; done

### braces 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { getopts abc o "$@"; echo $o $OPTIND; }; OPTIND=1; f -ab; OPTIND=1; f -ab; f -ab; (f -ab); f -ab; getopts abc o -cba; echo $o

### braces 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local OPTIND=1; getopts ab o -ab; g; getopts ab o -ab; echo f$o; }; g() { local OPTIND=1; getopts xy p -xy; echo g$p; }; f; f; getopts abc o -abc; f; getopts abc o -abc; echo $o

### braces 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while getopts ab o -ab -a; do echo $o; f() { while getopts xy p -xy; do echo $p; done; }; done; f() { local OPTIND; while getopts xy p -xy; do echo $p; done; }; OPTIND=1; while getopts ab o -ab -a; do echo $o; f; done

### braces 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare y={~,b}; echo $y; v="1 2"; declare y={$v,b$v}; echo "$y"; declare {a,b}=1; echo $a $b; declare {a,b}={c,d}; echo $a $b; command declare y={a,b}; echo $y; typeset -i n={1,2}+1; echo $n

### braces 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set +B; echo {a,b}; set -B; echo {a,b}

### braces 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set +B; echo {1..3} x{a,b}y > o{1,2}; ls; for i in {a,b}; do echo $i; done; a=({a,b}); echo ${#a[@]}

### braces 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set +o braceexpand; rm {a,b}; ls; set -o braceexpand; rm {a,b}; ls

### braces 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set +B
echo {a,b}; set -B; echo {a,b}

### braces 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(set +B; echo {a,b}); echo {a,b}; x=$(set +B; echo {a,b}); echo $x; f() { set +B; echo {a,b}; }; f; echo {a,b}

### braces 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set +B; echo {a,b} $- {}; echo {}; find . -name a -exec echo {} \;
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### braces 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set +B; echo {a,b}
END_OF_S
cat s | (exec -a bash "$BASH"); echo "= $?"; (exec -a bash "$BASH") < s; echo "= $?"; ls

### braces 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'set +B; echo {a,b}'; echo {a,b}

### braces 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo {a,b}; }; set +B; f; echo {a,b}

### braces 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ set +B; echo {a,b}; } | cat; echo {a,b}; set -eB; echo {a,b}; set +eB; echo {a,b}

### braces that leave nothing 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- {,}; echo $#; set -- {,a}; echo $#; set -- {a,}; echo $#; set -- {,}{,b}; echo $#; set -- {,,''}; echo $#; a=({,} x); echo ${#a[@]}; for i in {,} z; do echo "[$i]"; done; cat < {,}; cat <<< {,}; rm -f {,a}; ls; {,} echo hi; {echo,} yes

### braces that leave nothing 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set +B; set -B; set -- {,}; echo $#; set -- {,a}; echo $#; set -- {a,}; echo $#; set -- {,}{,b}; echo $#; set -- {,,''}; echo $#; a=({,} x); echo ${#a[@]}; for i in {,} z; do echo "[$i]"; done; cat < {,}; cat <<< {,}; rm -f {,a}; ls; {,} echo hi; {echo,} yes

### braces that leave nothing 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=; set -- {$x,$x}; echo $#; set -- "$x"{,}; echo $#; set -- {"",}; echo $#; cp a{,.bak}; mv b{,.old}; ls; echo a{,,}b; rm {,a}.bak; ls

### braces that leave nothing 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat < {a,}; cat < {,a}; echo x > {o,}; ls; echo y >> {,}; ls; echo z >& {,q}; ls

### braces that leave nothing 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set +B; set -B; cat < {a,}; cat < {,a}; echo x > {o,}; ls; echo y >> {,}; ls; echo z >& {,q}; ls

### braces that leave nothing 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x() { echo $#; }; x {,}; x {,} a; {,x} b; {,}; echo $?; false; {,}; echo $?; x=5 {,}; echo ${x-u}; [ {,} ] ; echo $?; [ -n {,} ]; echo $?; ( {,} ); {,} & wait; {,} | cat; {,} > o; ls; eval {,}; case {,} in '{,}') echo lit;; esac

### braces that leave nothing 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare {,} v={,}; echo "[$v]"; echo $({,}); if {,}; then echo t; fi; ! {,}; echo $?; select i in {,}; do echo x; break; done < a; echo $?

### what a loop, a mistake and an empty text leave 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
false; v=$(); echo $?

### what a loop, a mistake and an empty text leave 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
false; v=$( ); echo $?; false; v=`` ; echo $?; false; : $(); echo $?; false; $(); echo $?; false; v=a$()b; echo $?; false; v=$(#c
); echo $?

### what a loop, a mistake and an empty text leave 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { getopts abc o -abc; echo $o; }; f; f; f

### what a loop, a mistake and an empty text leave 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local OPTIND; getopts abc o -abc; echo $o $OPTIND; }; f; f; f

### what a loop, a mistake and an empty text leave 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { getopts abc o "$@"; echo $o $OPTIND; }; f -abc; f -abc; f -bca; f -a -b; f -a -b

### what a loop, a mistake and an empty text leave 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
getopts abc o -abc; echo $o; getopts abc o -abc; echo $o; getopts abc o -cba; echo $o; OPTIND=1; getopts abc o -abc; echo $o; getopts abc o -abc; echo $o $OPTIND

### what a loop, a mistake and an empty text leave 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { getopts abc o -abc; echo $o; }; g() { getopts abc p -cab; echo $p; }; f; g; f; g

### what a loop, a mistake and an empty text leave 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { while getopts ab:c o; do echo $o $OPTARG $OPTIND; done; }; f -abx -c; f -c; OPTIND=1; f -ca

### what a loop, a mistake and an empty text leave 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do { [ $f = a ] && continue; rm -f $f; echo removed; } | cat; done; ls

### what a loop, a mistake and an empty text leave 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do { [ $f = a ] && break; rm -f $f; echo removed; } | cat; echo after; done; ls

### what a loop, a mistake and an empty text leave 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do ( [ $f = a ] && continue; echo in $f ); echo $?; done

### what a loop, a mistake and an empty text leave 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do ( [ $f = a ] && continue; echo in $f ) | cat; done

### what a loop, a mistake and an empty text leave 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do echo x | { [ $f = a ] && continue; echo in $f; }; echo after; done

### what a loop, a mistake and an empty text leave 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do echo x | for i in 1 2; do break 2; echo no; done; echo $? after; done

### what a loop, a mistake and an empty text leave 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do x=$([ $f = a ] && continue; echo in $f); echo "[$x]"; done

### what a loop, a mistake and an empty text leave 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do { [ $f = a ] && continue; echo in $f; } & wait; echo $?; done

### what a loop, a mistake and an empty text leave 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do cat <([ $f = a ] && continue; echo in $f); done

### what a loop, a mistake and an empty text leave 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do { eval '[ $f = a ] && continue'; echo in $f; } | cat; done

### what a loop, a mistake and an empty text leave 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do continue | echo x; echo y; break | cat; echo z; continue & wait; echo w; done

### what a loop, a mistake and an empty text leave 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do { if [ $f = a ]; then continue; echo q; fi; echo in $f; } | cat; done

### what a loop, a mistake and an empty text leave 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do { while :; do break 2; done; echo in $f; } | cat; done

### what a loop, a mistake and an empty text leave 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for f in a b; do g() { continue; echo in g; }; { g; echo in $f; } | cat; done

### what a loop, a mistake and an empty text leave 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s lastpipe; for f in a b; do echo x | { continue; echo in $f; }; echo z; done

### what a loop, a mistake and an empty text leave 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
r() { eval "$1"; echo back $?; }; r 'echo a
)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'echo a
)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
r() { command eval "$1"; echo back $?; }; r 'echo a
)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
r() { eval "$1"; echo back $?; }; r ')'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
echo ')' > s; r() { . ./s; echo back $?; }; r; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
r() { eval 'if'; echo back $?; }; r; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
(eval ')'; echo in $?); echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
r() { eval 'echo ${x'; echo back $?; }; r; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
x=$(eval ')'; echo in $?); echo "$x" end; { eval ')'; echo in $?; } | cat
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
if eval ')'; then :; else echo no; fi; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -m; sleep 5 & kill -HUP %1; wait %1; echo $?; echo x

### what a loop, a mistake and an empty text leave 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -t; echo a; echo b
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -t
echo a
echo b
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'set -t
echo a
echo b'; echo c
echo d
END_OF_S
(exec -a bash "$BASH" -c "$(cat s)"); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -t; echo a
echo b

### what a loop, a mistake and an empty text leave 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'set -t; echo a
echo b'; echo c
echo d

### what a loop, a mistake and an empty text leave 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf 'set -t\necho a\necho b\n' > s; . ./s; echo c
echo d

### what a loop, a mistake and an empty text leave 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'echo out' > .bash_logout; bash -l -c 'echo hi; exit'; bash -l -c 'echo hi'; bash -lc 'exec true'; echo 'exit 3' | bash -l; echo $?

### what a loop, a mistake and an empty text leave 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'echo out' > .bash_logout; "$BASH" -l -c 'echo hi; exit'; "$BASH" -l -c 'echo hi'; "$BASH" -lc 'exec true'; echo 'exit 3' | "$BASH" -l; echo $?; echo 'echo k' | "$BASH" -l

### what a loop, a mistake and an empty text leave 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'echo out $?; exit 7' > .bash_logout; "$BASH" -l -c 'trap "echo bye" EXIT; exit 4'; echo $?; "$BASH" -l -c 'f() { exit 4; }; f'; echo $?; "$BASH" -l -c '(exit 4); echo $?'; "$BASH" -l -c 'set -e; false'; echo $?; "$BASH" --login -c 'exit 5' ; echo $?; "$BASH" -l -c 'logout 5'; echo $?; echo exit > s; "$BASH" -l s; "$BASH" -l -c 'set -o posix; exit'

### what a loop, a mistake and an empty text leave 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'x=1
)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'q() { :; }
)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval '/bin/true
)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval '(echo a)
)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval '{ echo a; }
)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'if :; then :; fi
)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval '[[ a ]]
)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'q
)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 55
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval '# c

)'; echo end
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval '"abc'; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'echo `a'; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'echo $((1'; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 59
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'if :; then'; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 60
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'echo a; "'; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 61
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
printf 'echo a\n)\n' > s; . ./s; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 62
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
printf 'echo a\n"\n' > s; . ./s; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 63
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
printf '"\n' > s; . ./s; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 64
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
printf ')\n' > s; . ./s; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 65
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'echo a >'; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 66
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'eval :
)'; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 67
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
eval 'eval "echo a
)"
echo b
)'; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### what a loop, a mistake and an empty text leave 68
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -- a; eval 'export x=1
)'; echo end $?
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### text that isn't UTF-8 behind =~ 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[[ $'a\xff' =~ ^..$ ]]; echo $?; [[ $'\xff' =~ . ]]; echo $?; [[ $'a\xffb' =~ a.b ]]; echo $?; [[ $'a\xffb' =~ b$ ]]; echo $?; [[ $'a\xffb' =~ ^a ]]; echo $?

### text that isn't UTF-8 behind =~ 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[[ $'a\xffb' =~ $'\xff' ]]; echo $?; [[ $'a\xffb' =~ $'a\xffb' ]]; echo $?; [[ $'a\xffb' =~ [^a] ]]; echo $?; [[ $'\xff' =~ [^a] ]]; echo $?; [[ $'\xff\xff' =~ .* ]]; echo $? ${#BASH_REMATCH}

### text that isn't UTF-8 behind =~ 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[[ $'é\xffé' =~ é.é ]]; echo $?; [[ $'é\xffé' =~ ^é ]]; echo $?; [[ $'é\xffz' =~ ^.(.*)z$ ]]; echo $?; [[ $'\xffé' =~ .$ ]]; echo $? "$BASH_REMATCH"; [[ $'\xffé' =~ ^[^x]é ]]; echo $?

### text that isn't UTF-8 behind =~ 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[[ $'ab\xffcd' =~ [a-z]+$ ]]; echo $? "$BASH_REMATCH"; [[ $'ab\xffcd' =~ [a-z]+ ]]; echo $? "$BASH_REMATCH"; [[ $'ab\xffcd' =~ .+ ]]; echo $? "$BASH_REMATCH"; [[ $'\xffab' =~ .+ ]]; echo $? "$BASH_REMATCH"

### text that isn't UTF-8 behind =~ 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s nocasematch; [[ $'A\xff' =~ a ]]; echo $?; [[ $'A\xffÉ' =~ é ]]; echo $?; [[ $'\xff' =~ $'\xfe|\xff' ]]; echo $?; [[ $'\xff' =~ (x|.)? ]]; echo $? ${#BASH_REMATCH}

### text that isn't UTF-8 behind =~ 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
LC_ALL=C; [[ $'a\xff' =~ ^..$ ]]; echo $?; [[ é =~ ^..$ ]]; echo $?; [[ $'\xff' =~ [^a] ]]; echo $?

### text that isn't UTF-8 behind =~ 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[[ $'a\xffb' =~ a[[:print:]]*b ]]; echo $?; [[ $'\xff' =~ [[:alpha:]] ]]; echo $?; [[ $'\xff' =~ ^[^[:alpha:]]$ ]]; echo $?; [[ $'\xff' =~ $'[\xff]' ]]; echo $?; [[ $'x\xff' =~ x\W ]]; echo $?; [[ $'x\xff' =~ x$ ]]; echo $?; [[ $'x\xff' =~ x\> ]]; echo $?

### text that isn't UTF-8 behind =~ 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
[[ $'\xffab\xffcab' =~ (c)(a.) ]]; echo $? "${BASH_REMATCH[@]}"; [[ $'ab\xff' =~ (^|x)$ ]]; echo $?; [[ $'\xff' =~ ^$ ]]; echo $?; [[ $'\xff' =~ $ ]]; echo $?; [[ $'\xffa' =~ ^a ]]; echo $?; [[ $'a\xff' =~ a$ ]]; echo $?; [[ $'éa\xffbb' =~ (.)\1 ]]; echo $? "$BASH_REMATCH"; r='('; [[ $'x\xff' =~ $r ]]; echo $?

### signals that are ignored 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; f() { trap 'echo e' EXIT; /bin/echo k; }; x=$(f); echo "$x"; cat <(f); (f)

### signals that are ignored 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' INT; trap 'echo die' EXIT; trap - INT; kill -INT $$; echo no

### signals that are ignored 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
/bin/true; echo $?; /bin/false; echo $?; sh -c 'exit 7'; echo $?; x=$(sh -c 'echo a; exit 3'); echo $? $x; (sh -c 'exit 5'); echo $?; (exit 6) | sh -c 'cat; exit 4'; echo $? ${PIPESTATUS[*]}

### signals that are ignored 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; /bin/true; echo a; rm -f a; if /bin/false; then echo no; else echo b; fi; /bin/false; echo no

### signals that are ignored 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
grep -i sigign /proc/self/status; trap; trap -p; (grep SigIgn /proc/self/status); x=$(grep SigIgn /proc/self/status); echo "$x"; grep SigIgn /proc/self/status | cat; grep SigIgn /proc/self/status & wait

### signals that are ignored 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
grep SigIgn /proc/$$/status | cut -c1-8; trap 'echo t' CHLD; /bin/true; sleep .05; trap - CHLD; grep SigIgn /proc/self/status; trap; /bin/false; echo $?

### signals that are ignored 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' CHLD; /bin/false; echo $?; sh -c 'exit 7' & wait $!; echo $?; grep SigIgn /proc/self/status; x=$(sh -c 'exit 5'); echo $?; trap; sh -c '/bin/false; echo $?'; trap - CHLD; /bin/false; echo $?

### signals that are ignored 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' CHLD; "$BASH" -c '/bin/false; echo $?; trap; trap - CHLD; /bin/false; echo $?; trap "echo c" CHLD; /bin/true; trap'

### signals that are ignored 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for s in HUP INT QUIT PIPE TERM CHLD USR1; do trap 'echo t' $s; done; trap; kill -USR1 $$; kill -HUP $$; kill -INT $$; kill -TERM $$; trap - HUP INT QUIT PIPE TERM CHLD USR1; grep SigIgn /proc/self/status; grep SigCgt /proc/self/status

### signals that are ignored 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die' EXIT; kill -HUP $$; echo a; kill -TERM $$; echo b

### signals that are ignored 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die' EXIT; trap 'echo u' HUP; trap - HUP; kill -HUP $$; echo no

### signals that are ignored 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' HUP; trap 'echo die' EXIT; trap - HUP; kill -HUP $$; echo no

### signals that are ignored 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' TERM USR1; trap 'echo die' EXIT; trap - TERM USR1; kill -USR1 $$; echo a; kill -TERM $$; echo no

### signals that are ignored 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap - INT; kill -INT $$; echo a; trap '' INT; trap - INT; trap; kill -INT $$; echo b

### signals that are ignored 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(kill -INT $BASHPID; echo in); echo $?; x=$(kill -USR1 $BASHPID; echo in); echo $? $x; { kill -TERM $BASHPID; echo in; } | cat

### signals that are ignored 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
sh -c 'kill -INT $$; echo a'; echo $?; sh -c 'kill -PIPE $$; echo a'; echo $?; yes 2>/dev/null | head -n1; echo ${PIPESTATUS[1]}

### signals that are ignored 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(sh -c 'echo $SHLVL'); echo $x; (sh -c 'echo $SHLVL'); sh -c 'echo $SHLVL' | cat; f() { sh -c 'echo $SHLVL'; }; x=$(f); echo $x; (f); (echo a; f); trap 'echo e' EXIT; (f)

### signals that are ignored 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap 'echo e' EXIT; /bin/echo k; }; x=$(f); echo "$x"; cat <(f); (f); f | cat; f & wait; f

### signals that are ignored 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(trap 'echo e' EXIT; /bin/echo k); x=$(trap 'echo e' EXIT; /bin/echo k); echo $x; trap 'echo e2' EXIT; (/bin/echo k); /bin/echo last

### signals that are ignored 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -m; sleep .05 & wait $!; echo $?; sh -c 'exit 4' & wait %1; echo $?; (exit 3); echo $?; sleep .1 & fg >/dev/null; echo $?

### signals that are ignored 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
read -t .05 x < <(sleep .2); echo $((n=$?, n>128)); sleep .05; echo done; timeout .1 sleep 1; echo $?

### signals that are ignored 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap - INT; trap; grep SigIgn /proc/self/status; sh -c 'kill -INT $$; echo a'; echo $?; (kill -INT $BASHPID; echo in); echo $?

### signals that are ignored 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' INT; trap; kill -INT $$; trap - INT; trap; grep SigIgn /proc/self/status; echo x

### signals that are ignored 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' INT; kill -INT $$; echo x; trap '' INT; kill -INT $$; trap 'echo v' INT; kill -INT $$; trap

### signals that are ignored 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' INT; grep SigIgn /proc/self/status; trap 'echo v' INT; kill -INT $$; sh -c 'kill -INT $$; echo a'

### signals that are ignored 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap - INT; kill -INT $BASHPID; echo in; }; (f); echo $?; x=$(f); echo $?; f | cat; echo end; f; echo no

### signals that are ignored 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap - HUP QUIT TERM PIPE CHLD USR1; trap; grep SigIgn /proc/self/status; kill -HUP $$; echo a

### signals that are ignored 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(trap - INT; grep SigIgn /proc/self/status; kill -INT $BASHPID; echo in); echo $?; grep SigIgn /proc/self/status; kill -INT $$; echo a

### signals that are ignored 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die' EXIT; trap - INT; kill -INT $$; echo no

### signals that are ignored 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo die' EXIT; (trap - INT; kill -INT $BASHPID; echo in); echo $?; trap '' INT; trap - INT; echo x; kill -INT $$; echo no

### signals that are ignored 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -m; sleep .1 & wait; trap 'echo c' CHLD; sleep .05 & wait; trap; trap - CHLD; sh -c 'exit 3' & wait $!; echo $?

### signals that are ignored 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' CHLD; (exit 3); echo $?; sh -c 'exit 4' | cat; echo ${PIPESTATUS[*]}; exec sh -c '/bin/false; echo $?; grep SigIgn /proc/self/status'

### signals that are ignored 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec "$BASH" -c '/bin/false; echo $?; grep SigIgn /proc/self/status; trap'

### signals that are ignored 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
"$BASH" -c 'trap; /bin/false; echo $?'; printf '%s\n' "/bin/false; echo \$?; trap" > s; chmod +x s; ./s; echo $?; . ./s

### signals that are ignored 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' CHLD; /bin/false; echo $?; sh -c 'exit 7' & wait $!; echo $?; grep SigIgn /proc/self/status; x=$(sh -c 'exit 5'); echo $?; trap; sh -c '/bin/false; echo $?'; trap - CHLD; /bin/false; echo $?

### signals that are ignored 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' USR1; f() { trap 'echo e' EXIT; /bin/echo k; }; cat <(f); (f); f | cat; f & wait

### signals that are ignored 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' USR1; f() { sh -c 'echo $SHLVL'; }; cat <(f); (f); f | cat; f & wait; x=$(f); echo $x; (sh -c 'echo $SHLVL')

### signals that are ignored 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; f() { sh -c 'echo $SHLVL'; }; cat <(f); (f); f | cat; f & wait; x=$(f); echo $x; (sh -c 'echo $SHLVL')

### signals that are ignored 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' CHLD; "$BASH" -c '/bin/false; echo $?; trap; trap - CHLD; /bin/false; echo $?; trap "echo c" CHLD; /bin/true; trap'

### signals that are ignored 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(trap '' USR1; sh -c 'echo $SHLVL'); cat <(trap '' USR1; f() { trap 'echo e' EXIT; /bin/echo k; }; f); (trap '' USR1; sh -c 'echo $SHLVL'); x=$(trap '' USR1; sh -c 'echo $SHLVL'); echo $x

### signals that are ignored 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' CHLD; set -e; /bin/true; echo a; (exit 0); echo b | cat; sleep .01 & wait $!; exec nosuch

### signals that are ignored 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap : USR1; f() { trap 'echo e' EXIT; /bin/echo k; }; x=$(f); echo "$x"; cat <(f); (f)
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap : USR1; f() { trap 'echo e' EXIT; /bin/echo k; }; x=$(f); echo "$x"; cat <(f); (f)
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap : USR1; f() { trap 'echo e' EXIT; /bin/echo k; }; x=$(f); echo "$x"; cat <(f); (f)
END_OF_S
(trap '' HUP; exec "$BASH" s); echo "= $?"

### signals that are ignored 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo u' INT; trap 'echo die' EXIT; trap - INT; kill -INT $$; echo no
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo u' INT; trap 'echo die' EXIT; trap - INT; kill -INT $$; echo no
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
/bin/true; echo $?; /bin/false; echo $?; sh -c 'exit 7'; echo $?; x=$(sh -c 'echo a; exit 3'); echo $? $x; (sh -c 'exit 5'); echo $?; (exit 6) | sh -c 'cat; exit 4'; echo $? ${PIPESTATUS[*]}
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
/bin/true; echo $?; /bin/false; echo $?; sh -c 'exit 7'; echo $?; x=$(sh -c 'echo a; exit 3'); echo $? $x; (sh -c 'exit 5'); echo $?; (exit 6) | sh -c 'cat; exit 4'; echo $? ${PIPESTATUS[*]}
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -e; /bin/true; echo a; rm -f a; if /bin/false; then echo no; else echo b; fi; /bin/false; echo no
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -e; /bin/true; echo a; rm -f a; if /bin/false; then echo no; else echo b; fi; /bin/false; echo no
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
grep -i sigign /proc/self/status; trap; trap -p; (grep SigIgn /proc/self/status); x=$(grep SigIgn /proc/self/status); echo "$x"; grep SigIgn /proc/self/status | cat; grep SigIgn /proc/self/status & wait
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
grep -i sigign /proc/self/status; trap; trap -p; (grep SigIgn /proc/self/status); x=$(grep SigIgn /proc/self/status); echo "$x"; grep SigIgn /proc/self/status | cat; grep SigIgn /proc/self/status & wait
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
grep SigIgn /proc/$$/status | cut -c1-8; trap 'echo t' CHLD; /bin/true; sleep .05; trap - CHLD; grep SigIgn /proc/self/status; trap; /bin/false; echo $?
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
grep SigIgn /proc/$$/status | cut -c1-8; trap 'echo t' CHLD; /bin/true; sleep .05; trap - CHLD; grep SigIgn /proc/self/status; trap; /bin/false; echo $?
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 55
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap '' CHLD; /bin/false; echo $?; sh -c 'exit 7' & wait $!; echo $?; grep SigIgn /proc/self/status; x=$(sh -c 'exit 5'); echo $?; trap; sh -c '/bin/false; echo $?'; trap - CHLD; /bin/false; echo $?
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap '' CHLD; /bin/false; echo $?; sh -c 'exit 7' & wait $!; echo $?; grep SigIgn /proc/self/status; x=$(sh -c 'exit 5'); echo $?; trap; sh -c '/bin/false; echo $?'; trap - CHLD; /bin/false; echo $?
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap '' CHLD; "$BASH" -c '/bin/false; echo $?; trap; trap - CHLD; /bin/false; echo $?; trap "echo c" CHLD; /bin/true; trap'
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap '' CHLD; "$BASH" -c '/bin/false; echo $?; trap; trap - CHLD; /bin/false; echo $?; trap "echo c" CHLD; /bin/true; trap'
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 59
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
for s in HUP INT QUIT PIPE TERM CHLD USR1; do trap 'echo t' $s; done; trap; kill -USR1 $$; kill -HUP $$; kill -INT $$; kill -TERM $$; trap - HUP INT QUIT PIPE TERM CHLD USR1; grep SigIgn /proc/self/status; grep SigCgt /proc/self/status
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 60
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
for s in HUP INT QUIT PIPE TERM CHLD USR1; do trap 'echo t' $s; done; trap; kill -USR1 $$; kill -HUP $$; kill -INT $$; kill -TERM $$; trap - HUP INT QUIT PIPE TERM CHLD USR1; grep SigIgn /proc/self/status; grep SigCgt /proc/self/status
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 61
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
for s in HUP INT QUIT PIPE TERM CHLD USR1; do trap 'echo t' $s; done; trap; kill -USR1 $$; kill -HUP $$; kill -INT $$; kill -TERM $$; trap - HUP INT QUIT PIPE TERM CHLD USR1; grep SigIgn /proc/self/status; grep SigCgt /proc/self/status
END_OF_S
(trap '' HUP; exec "$BASH" s); echo "= $?"

### signals that are ignored 62
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo die' EXIT; kill -HUP $$; echo a; kill -TERM $$; echo b
END_OF_S
(trap '' HUP; exec "$BASH" s); echo "= $?"

### signals that are ignored 63
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo die' EXIT; trap 'echo u' HUP; trap - HUP; kill -HUP $$; echo no
END_OF_S
(trap '' HUP; exec "$BASH" s); echo "= $?"

### signals that are ignored 64
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap - INT; kill -INT $$; echo a; trap '' INT; trap - INT; trap; kill -INT $$; echo b
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 65
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap - INT; kill -INT $$; echo a; trap '' INT; trap - INT; trap; kill -INT $$; echo b
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 66
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
(kill -INT $BASHPID; echo in); echo $?; x=$(kill -USR1 $BASHPID; echo in); echo $? $x; { kill -TERM $BASHPID; echo in; } | cat
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 67
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
(kill -INT $BASHPID; echo in); echo $?; x=$(kill -USR1 $BASHPID; echo in); echo $? $x; { kill -TERM $BASHPID; echo in; } | cat
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 68
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
sh -c 'kill -INT $$; echo a'; echo $?; sh -c 'kill -PIPE $$; echo a'; echo $?; yes 2>/dev/null | head -n1; echo ${PIPESTATUS[1]}
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 69
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
sh -c 'kill -INT $$; echo a'; echo $?; sh -c 'kill -PIPE $$; echo a'; echo $?; yes 2>/dev/null | head -n1; echo ${PIPESTATUS[1]}
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 70
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
x=$(sh -c 'echo $SHLVL'); echo $x; (sh -c 'echo $SHLVL'); sh -c 'echo $SHLVL' | cat; f() { sh -c 'echo $SHLVL'; }; x=$(f); echo $x; (f); (echo a; f); trap 'echo e' EXIT; (f)
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 71
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
x=$(sh -c 'echo $SHLVL'); echo $x; (sh -c 'echo $SHLVL'); sh -c 'echo $SHLVL' | cat; f() { sh -c 'echo $SHLVL'; }; x=$(f); echo $x; (f); (echo a; f); trap 'echo e' EXIT; (f)
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 72
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
f() { trap 'echo e' EXIT; /bin/echo k; }; x=$(f); echo "$x"; cat <(f); (f); f | cat; f & wait; f
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 73
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
f() { trap 'echo e' EXIT; /bin/echo k; }; x=$(f); echo "$x"; cat <(f); (f); f | cat; f & wait; f
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 74
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
f() { trap 'echo e' EXIT; /bin/echo k; }; x=$(f); echo "$x"; cat <(f); (f); f | cat; f & wait; f
END_OF_S
(trap '' HUP; exec "$BASH" s); echo "= $?"

### signals that are ignored 75
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
(trap 'echo e' EXIT; /bin/echo k); x=$(trap 'echo e' EXIT; /bin/echo k); echo $x; trap 'echo e2' EXIT; (/bin/echo k); /bin/echo last
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 76
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
(trap 'echo e' EXIT; /bin/echo k); x=$(trap 'echo e' EXIT; /bin/echo k); echo $x; trap 'echo e2' EXIT; (/bin/echo k); /bin/echo last
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 77
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -m; sleep .05 & wait $!; echo $?; sh -c 'exit 4' & wait %1; echo $?; (exit 3); echo $?; sleep .1 & fg >/dev/null; echo $?
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 78
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -m; sleep .05 & wait $!; echo $?; sh -c 'exit 4' & wait %1; echo $?; (exit 3); echo $?; sleep .1 & fg >/dev/null; echo $?
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 79
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
read -t .05 x < <(sleep .2); echo $((n=$?, n>128)); sleep .05; echo done; timeout .1 sleep 1; echo $?
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 80
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
read -t .05 x < <(sleep .2); echo $((n=$?, n>128)); sleep .05; echo done; timeout .1 sleep 1; echo $?
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 81
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap - INT; trap; grep SigIgn /proc/self/status; sh -c 'kill -INT $$; echo a'; echo $?; (kill -INT $BASHPID; echo in); echo $?
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 82
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap - INT; trap; grep SigIgn /proc/self/status; sh -c 'kill -INT $$; echo a'; echo $?; (kill -INT $BASHPID; echo in); echo $?
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 83
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo u' INT; trap; kill -INT $$; trap - INT; trap; grep SigIgn /proc/self/status; echo x
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 84
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo u' INT; trap; kill -INT $$; trap - INT; trap; grep SigIgn /proc/self/status; echo x
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 85
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo u' INT; kill -INT $$; echo x; trap '' INT; kill -INT $$; trap 'echo v' INT; kill -INT $$; trap
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 86
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo u' INT; kill -INT $$; echo x; trap '' INT; kill -INT $$; trap 'echo v' INT; kill -INT $$; trap
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 87
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap '' INT; grep SigIgn /proc/self/status; trap 'echo v' INT; kill -INT $$; sh -c 'kill -INT $$; echo a'
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 88
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap '' INT; grep SigIgn /proc/self/status; trap 'echo v' INT; kill -INT $$; sh -c 'kill -INT $$; echo a'
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 89
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
(trap - INT; grep SigIgn /proc/self/status; kill -INT $BASHPID; echo in); echo $?; grep SigIgn /proc/self/status; kill -INT $$; echo a
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 90
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
(trap - INT; grep SigIgn /proc/self/status; kill -INT $BASHPID; echo in); echo $?; grep SigIgn /proc/self/status; kill -INT $$; echo a
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 91
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo die' EXIT; trap - INT; kill -INT $$; echo no
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 92
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo die' EXIT; trap - INT; kill -INT $$; echo no
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 93
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo die' EXIT; (trap - INT; kill -INT $BASHPID; echo in); echo $?; trap '' INT; trap - INT; echo x; kill -INT $$; echo no
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 94
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap 'echo die' EXIT; (trap - INT; kill -INT $BASHPID; echo in); echo $?; trap '' INT; trap - INT; echo x; kill -INT $$; echo no
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 95
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -m; sleep .1 & wait; trap 'echo c' CHLD; sleep .05 & wait; trap; trap - CHLD; sh -c 'exit 3' & wait $!; echo $?
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 96
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -m; sleep .1 & wait; trap 'echo c' CHLD; sleep .05 & wait; trap; trap - CHLD; sh -c 'exit 3' & wait $!; echo $?
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 97
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap '' CHLD; (exit 3); echo $?; sh -c 'exit 4' | cat; echo ${PIPESTATUS[*]}; exec sh -c '/bin/false; echo $?; grep SigIgn /proc/self/status'
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 98
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
trap '' CHLD; (exit 3); echo $?; sh -c 'exit 4' | cat; echo ${PIPESTATUS[*]}; exec sh -c '/bin/false; echo $?; grep SigIgn /proc/self/status'
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored 99
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
exec "$BASH" -c '/bin/false; echo $?; grep SigIgn /proc/self/status; trap'
END_OF_S
(trap '' CHLD; exec "$BASH" s); echo "= $?"

### signals that are ignored 100
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
exec "$BASH" -c '/bin/false; echo $?; grep SigIgn /proc/self/status; trap'
END_OF_S
(trap '' INT; exec "$BASH" s); echo "= $?"

### signals that are ignored, once more 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' USR1; (trap 'echo "t$?"; exit 7' USR2; (sh -c 'kill -USR2 $PPID'); echo end); echo $?

### signals that are ignored, once more 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' CHLD; (trap 'echo "t$?"; exit 7' USR2; (sh -c 'kill -USR2 $PPID'); echo end); echo $?; x=$(sh -c 'echo $PPID'); [ $x = $$ ] && echo mine

### signals that are ignored, once more 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' HUP; sh -c 'kill -TERM $$' & wait $!; echo $?; sleep 5 & kill $!; wait $!; echo $?; "$BASH" -c 'trap "" HUP; sh -c "kill -TERM \$\$"'; echo $?

### Ctrl+C in a substitution 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(kill -INT $BASHPID; echo in); echo $? $x

### Ctrl+C in a substitution 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(trap - INT; kill -INT $BASHPID; echo in); echo $? $x

### Ctrl+C in a substitution 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(sh -c 'kill -INT $$'); echo $?; x=$(sh -c 'kill -INT $$'; echo in); echo $? $x

### Ctrl+C in a substitution 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap - INT; x=$(kill -INT $BASHPID; echo in); echo $? $x

### Ctrl+C in a substitution 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo $(kill -INT $BASHPID; echo in); echo $?

### Ctrl+C in a substitution 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <<< $(kill -INT $BASHPID); echo $?

### Ctrl+C in a substitution 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { kill -INT $BASHPID; }; x=$(f); echo $?; (f); echo $?; f | cat; echo $?; f & wait $!; echo $?

### Ctrl+C in a substitution 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; x=$(kill -INT $BASHPID; echo in); echo $? $x

### Ctrl+C in a substitution 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' EXIT; x=$(kill -INT $BASHPID; echo in); echo $? $x

### Ctrl+C in a substitution 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$( (kill -INT $BASHPID); echo in); echo $? $x; x=$(kill -TERM $BASHPID); echo $?

### Ctrl+C in a substitution 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=`kill -INT $BASHPID`; echo $?

### Ctrl+C in a substitution 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
"$BASH" -c 'x=$(kill -INT $BASHPID); echo $?'; echo $?; (x=$(kill -INT $BASHPID); echo $?); echo $?

### Ctrl+C in a substitution 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(sh -c 'kill -INT $$'; echo in); echo $? $x

### Ctrl+C in a substitution 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(echo a; sh -c 'kill -INT $$'); echo $? $x

### Ctrl+C in a substitution 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(true && sh -c 'kill -INT $$'); echo $? $x

### Ctrl+C in a substitution 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(sh -c 'kill -INT $$' | cat); echo $? $x

### Ctrl+C in a substitution 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(cat a | sh -c 'kill -INT $$'); echo $? $x

### Ctrl+C in a substitution 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$( (sh -c 'kill -INT $$') ); echo $? $x

### Ctrl+C in a substitution 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$({ sh -c 'kill -INT $$'; }); echo $? $x

### Ctrl+C in a substitution 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { sh -c 'kill -INT $$'; }; x=$(f); echo $? $x

### Ctrl+C in a substitution 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo a; sh -c 'kill -INT $$'; }; x=$(f); echo $? $x

### Ctrl+C in a substitution 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(if true; then sh -c 'kill -INT $$'; fi); echo $? $x

### Ctrl+C in a substitution 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(sh -c 'kill -INT $$' 2>&1); echo $? $x

### Ctrl+C in a substitution 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(y=1 sh -c 'kill -INT $$' > o); echo $? $x

### Ctrl+C in a substitution 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(exec sh -c 'kill -INT $$'); echo $? $x

### Ctrl+C in a substitution 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(eval "sh -c 'kill -INT \$\$'"); echo $? $x

### Ctrl+C in a substitution 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(trap 'echo e' EXIT; sh -c 'kill -INT $$'); echo $? $x

### Ctrl+C in a substitution 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(trap 'echo e' EXIT; kill -INT $BASHPID; echo in); echo $? $x

### Ctrl+C in a substitution 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(trap : USR1; sh -c 'kill -INT $$'); echo $? $x

### Ctrl+C in a substitution 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : USR1; x=$(sh -c 'kill -INT $$'); echo $? $x

### Ctrl+C in a substitution 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' INT; x=$(sh -c 'kill -INT $$'); echo $? $x; echo z

### Ctrl+C in a substitution 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t; exit 4' INT; x=$(sh -c 'kill -INT $$'); echo $? $x

### Ctrl+C in a substitution 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' INT; x=$(sh -c 'kill -INT $$; echo n'); echo $? $x

### Ctrl+C in a substitution 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(exit 130); echo $? $x

### Ctrl+C in a substitution 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(! sh -c 'kill -INT $$'); echo $? $x

### Ctrl+C in a substitution 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(sh -c 'kill -INT $$' ; ); echo $? $x

### Ctrl+C in a substitution 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=$(kill -INT $BASHPID); echo $?; }; f; echo b

### Ctrl+C in a substitution 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(x=$(kill -INT $BASHPID); echo in $?); echo $?

### Ctrl+C in a substitution 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ x=$(kill -INT $BASHPID); echo in $?; } | cat; echo ${PIPESTATUS[*]}

### Ctrl+C in a substitution 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(y=$(kill -INT $BASHPID); echo in $?); echo $? $x

### Ctrl+C in a substitution 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(sh -c 'kill -INT $$' &wait $!); echo $? $x

### Ctrl+C in a substitution 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(kill -INT $BASHPID); echo $?; for i in 1 2; do x=$(kill -INT $BASHPID); echo $i; done

### Ctrl+C in a substitution 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat a > "o$(kill -INT $BASHPID)"; echo $?; ls; q() { :; }; q > "p$(kill -INT $BASHPID)"; echo $?

### Ctrl+C in a substitution 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <<E
$(kill -INT $BASHPID)

### what a variable's kind means for programs 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i d; d=dir sh -c 'echo "$d/sub"'; d=1+1 sh -c 'echo $d'; f() { echo $d; declare -p d; sh -c 'echo $d'; }; d=1+1 f; d=dir f; d=2+2 eval 'echo $d; declare -p d'; echo "[$d]"; declare -p d

### what a variable's kind means for programs 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i d=5; d+=3 sh -c 'echo $d'; d+=3 eval 'echo $d'; f() { d=2+2; echo $d; declare -p d; }; d=1 f; echo $d; declare -u u=a; u+=b sh -c 'echo $u'; u+=b eval 'echo $u'

### what a variable's kind means for programs 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a a=(1 2); a=5 sh -c 'echo $a'; a+=6 sh -c 'echo $a'; declare -A m=([0]=z); m=q sh -c 'echo $m'; m+=q sh -c 'echo $m'; a=7 eval 'echo ${a[@]}; declare -p a'; f() { declare -p a; }; a=8 f; declare -p a m

### what a variable's kind means for programs 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n r=t; t=1; r=5 sh -c 'echo "$r $t"'; r=5 eval 'echo $r $t'; echo $r $t; f() { echo $r $t; }; r=6 f; echo $t

### what a variable's kind means for programs 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i d; set -x; d=dir sh -c 'echo $d'; d=1+2 sh -c 'echo $d'; d=1+2 :; d=1+2 eval :

### what a variable's kind means for programs 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; declare -i d; d=1+1 :; echo $d; declare -p d; d=3+3 eval 'echo $d'; declare -p d; d=9+1 export x=1; declare -p d

### what a variable's kind means for programs 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i d; d=1+1 read x <<< "$d"; d=7+1 command eval 'echo $d'; d=8+1 command sh -c 'echo $d'; d=1/0 sh -c 'echo $d'; echo $?; d=08 sh -c 'echo $d'; echo $?; d=9+1 exec sh -c 'echo $d'

### what a variable's kind means for programs 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -ir d=3; d=4 sh -c 'echo $d'; echo $?; declare -ix e=4; e=x+1 sh -c 'echo $e'; echo $e; export -n e; e=5+5 sh -c 'echo $e'; echo $e

### what a variable's kind means for programs 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -a; x+=b; env | grep ^x=; declare y=1; env | grep ^y=; declare +x z=1; env | grep ^z=; z=2; env | grep ^z=; declare -a a; declare -p a; a=(1); declare -p a; a[1]=2; declare -p a; declare -A m; declare -p m; m[k]=v; declare -p m

### what a variable's kind means for programs 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -a; read r <<< q; env | grep ^r=; for i in 7; do env | grep ^i=; done; printf -v p %s P; env | grep ^p=; ((n=4)); env | grep ^n=; : ${u:=U}; env | grep ^u=; let k=3; env | grep ^k=; mapfile -t mm <<< a; declare -p mm; getopts a o -a; env | grep '^o='; select s in A; do env | grep ^s=; break; done <<< 1 2>/dev/null

### what a variable's kind means for programs 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -a; f() { local l=1; declare -p l; local +x k=2; declare -p k; local j; declare -p j; j=3; declare -p j; local -a la=(1); declare -p la; declare -g gg=1; declare -p gg; }; f; declare -i i=3; declare -p i; readonly ro=1; declare -p ro; typeset -n nr=i; declare -p nr

### what a variable's kind means for programs 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -a; declare y; declare -p y; declare +x y; declare -p y; y=1; declare -p y; declare +x y; declare -p y; y+=1; declare -p y; y=5 :; unset y; declare -p y; export -n y=3; declare -p y; set +a; w=1; declare -p w; w+=2; declare -p w

### what a variable's kind means for programs 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export -a x=q; echo $?; declare -p x; export -A y=q; echo $?; declare -p y; export -a z; echo $?; declare -p z; readonly -a rr=q; declare -p rr; export -ap | tail -1; export -a k=(1 2); declare -p k; export -i j=1+1; echo $?; export -fa nof; echo $?; export -na x; declare -p x

### what a variable's kind means for programs 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
q() { echo $#; }; export -a x=1 y=2; declare -p x y; export -z x; echo $?; export -aA w=1; echo $?; readonly -A mm=x; declare -p mm; readonly -i ri=1; echo $?

### what a variable's kind means for programs 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -a; f() { echo "f$1"; }; bash -c 'f 1'; g() ( echo g ); (h() { echo h; }; bash -c h); set +a; k() { echo k; }; bash -c 'k; g' 2>/dev/null; f() { echo new; }; bash -c f; x=1; x+=2; env | grep -c ^x=; y=a; y="$y$y"; set -a; y="$y$y"; env | grep ^y=; unset -f f; bash -c f 2>/dev/null; echo $?

### what a variable's kind means for programs 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i d=1; f() { local d=2+2; echo $d; d+=1; echo $d; }; d=5 f; declare -u u; g() { local u; echo "$u"; u=xy; echo $u; declare -p u; }; u=ab g; u=ab; echo $u; h() { u=q; }; u=1 h; echo $u

### signals that are blocked 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
set -e; (sleep 0.2; echo One; rm -f a) | true; ls
END_OF_S
env --block-signal=PIPE "$BASH" s

### signals that are blocked 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
f() { sleep .1; echo x || return 3; rm -f b; }; f | true; echo ${PIPESTATUS[*]}; (sleep .1; echo x && rm -f a) | true; ls
END_OF_S
env --block-signal=PIPE "$BASH" s

### signals that are blocked 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
grep SigBlk /proc/self/status | cat; grep SigBlk /proc/self/status; grep SigBlk /proc/self/status & wait; x=$(grep SigBlk /proc/self/status); echo $x; (exec grep SigBlk /proc/self/status); trap 'echo c' CHLD; /bin/true; echo x
END_OF_S
env --block-signal=PIPE --block-signal=CHLD --block-signal=USR1 "$BASH" s

### a number of its own in a pipeline 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
/bin/echo dump-$BASHPID | tr -d 0-9 > backup; cat backup; /bin/echo x$BASHPID 2>&1 | wc -l; set -o pipefail; /bin/echo $BASHPID | grep -q .; echo $?

### a number of its own in a pipeline 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
/bin/echo "a$BASHPID" | tr -d 0-9; /bin/echo $BASHPID $$ | tr -d 0-9 | cat; true | /bin/echo b$BASHPID | tr -d 0-9; x=$(/bin/echo c$BASHPID | tr -d 0-9); echo $x; (/bin/echo d$BASHPID | tr -d 0-9)

### a number of its own in a pipeline 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n r=BASHPID; /bin/echo e$r | tr -d 0-9; n=BASHPID; /bin/echo f${!n} | tr -d 0-9; /bin/echo g$((r*0)) | cat; /bin/echo h$((n*0)) | cat

### a number of its own in a pipeline 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { /bin/echo k$BASHPID | tr -d 0-9; }; f; f | cat; x=1$BASHPID /bin/echo l | cat; y=$BASHPID sh -c 'echo ${y:+m}' | cat; /bin/echo n | cat - <(echo $BASHPID) | tr -d 0-9

### a number of its own in a pipeline 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set +B; v="a b"; declare x={$v,c}; echo "<$x>"; export y={$v,c}z q=$v; echo "<$y>$q"; f() { local x={$v,~}; echo "<$x>"; }; f; set -B; declare x={$v,c}; echo "<$x>"; readonly z={a,b} 2>/dev/null; echo $z

### a number of its own in a pipeline 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set +B; declare a[1]={x,y} b+={p,q}; echo "${a[1]} $b"; declare -a l=({a,b} c); echo ${#l[@]}; for i in 1 2; do declare w=$i{a,b}; echo $w; done; declare {a,b}=1; echo $?; set -B; declare {m,n}=1; echo $m$n

### variables that a command keeps 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
d=/safe; (d=/ export d); echo "rm -rf $d/x"; d=dir; (d=. export d; echo $d; sh -c 'echo $d'); echo "$d/sub"; declare -p d

### variables that a command keeps 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=keep; (x=new export x; unset x; echo ${x-u}); echo ${x-u}; (y=p readonly y; echo $y); y=2; echo $y; declare -p y

### variables that a command keeps 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=$(y=p export y; echo $y); echo $v ${y-u}; true | { y=p export y; echo $y; }; echo ${y-u}; f() ( y=p export y; echo $y ); f; echo ${y-u}

### variables that a command keeps 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; (x=2 export x; (x=3 export x; echo $x); echo $x); echo $x; z=$(x=4 export x; echo $(x=5 export x; echo $x) $x) ; echo $z $x

### variables that a command keeps 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; f() { x=2 export x; echo $x; }; (f; echo $x); echo $x; f; echo $x; g() { local x=3; x=4 export x; echo $x; declare -p x; }; (g; echo $x); g; echo $x

### variables that a command keeps 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; (x=2 declare -x x; echo $x); echo $x; (x=2 declare x; echo $x); echo $x; (x=2 declare -g x; echo $x); echo $x; (x=2 typeset -r x; echo $x); echo $x; x=9; echo $x

### variables that a command keeps 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { y=p local y; echo ${y-u}; declare -p y; }; f; echo ${y-u}; g() { PATH=/x:$PATH local PATH; echo ${PATH%%:*}; }; g; echo ${PATH%%:*} | cut -c1-2; y=q; f; echo $y; h() { y=p declare y; echo ${y-u}; }; h; echo $y

### variables that a command keeps 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local y=a; y=p local y; echo $y; }; f; g() { y=p local z=$y y; echo "$z $y"; }; g; y=o; g; (g); echo $y; k() { y=p export y; echo $y; local y; echo ${y-u}; }; k; echo $y

### variables that a command keeps 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -a; x=1; (x=2 export x); echo $x; set +a; a=(1 2); (a=5 export a; declare -p a); declare -p a; declare -i i=1; (i=2+2 export i; declare -p i); declare -p i; i=2+2 export i; declare -p i

### variables that a command keeps 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; d=1; (d=2 export d; d=3 :; echo $d); echo $d; (d=4 :); echo $d; f() { d=5 :; }; (f; echo $d); echo $d; x=$(d=6 eval :; echo $d); echo $x $d; true | d=7 :; echo $d

### variables that a command keeps 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; (x=2 export x y=3; echo $x $y); echo $x ${y-u}; (x=2 y=4 export y; echo $x $y); echo $x ${y-u}; (x=2 export -n x; declare -p x); declare -p x; (x=2 export x=5; echo $x); echo $x

### variables that a command keeps 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; (trap : USR1; x=2 export x; echo $x); echo $x; (x=2 export x; : $BASHPID; echo $x; x=3); echo $x; for i in 1 2; do (x=$i export x; echo $x); echo $x; done; (x=2 readonly x; x=3; echo no) 2>/dev/null; echo $x

### variables that a command keeps 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; x=2 export x; declare -p x; x=3 readonly x; declare -p x; x=4 export x; echo $x; readonly q=1; q=2 export q; echo $q; declare -u u=a; u=b export u; echo $u; (u=c export u; echo $u); echo $u

### variables that a command keeps 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; x=2 export y; echo $x ${y-u}; x=2 y=3 export y; echo $x $y; x=2 export x=7 y; echo $x; x=2 x=3 export x; echo $x; unset z; (z=1 export z; unset z; echo ${z-u}); echo ${z-u}; z=1 export z; unset z; echo ${z-u}

### variables that a command keeps 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
PATH=/x export PATH; echo $PATH; (PATH=/usr/bin:/bin export PATH; ls | wc -l); echo $PATH; IFS=: export IFS; a=1:2; set -- $a; echo $#; (IFS=, export IFS; a=1,2; set -- $a; echo $#); set -- $a; echo $#

### variables that a command keeps 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; x=1 y=2; (x=5 eval 'y=6; x=7'; echo $x $y); echo $x $y; (x=5 y=8 export z=3; echo $x $y $z); echo $x $y ${z-u}; (x=5 unset y; echo $x ${y-u}); echo $x $y; (x=5 set -- a; echo $x $1); echo $x $#; v=$(x=5 readonly x; echo $x); echo $v $x; x=9; echo $x

### variables that a command keeps 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { local l=1; l=2 :; echo $l; l=3 export l; echo $l; (l=4 :; echo $l); echo $l; }; f; echo ${l-u}; (f); echo ${l-u}; x=1; (x=2 x=3 :; echo $x); echo $x; x=2 x=3 :; echo $x; (x=4 . /dev/null; echo $x); echo $x; (x=5 trap - INT; echo $x); echo $x

### lists in POSIX mode 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
alias p=1 q='a b'; alias; alias p; alias -p; trap 'echo a' USR1 EXIT ERR DEBUG; trap; trap -p; trap -p USR1 SIGUSR1; trap - EXIT; x=$(trap); echo "$x"
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### lists in POSIX mode 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; alias p=1 q='a b'; alias; alias p; alias -p; trap 'echo a' USR1 EXIT; trap; trap -p; trap -p USR1; trap - EXIT; set +o posix; alias p; trap

### lists in POSIX mode 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo a' USR1; trap 'echo b' INT; trap 'echo c' ERR; trap -p USR1 INT ERR USR1; trap -p nosig; echo $?; trap -p TERM; echo $?; trap -p INT nosig ERR; echo $?

### lists in POSIX mode 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
f() { eval "$(export -p | grep ' v=')"; v=2; }; export v=1; f; echo $v; t=$(trap 'echo x' USR1; trap); echo "$t"; s=$(alias q=1; alias); echo "$s"; export -a l=(1 2); export -p | grep l=; f2() { :; }; export -f f2; export -f; readonly -f f2; readonly -f
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### lists in POSIX mode 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
alias p=1; alias p; command -V p; command -v p; type p; alias nope; echo $?; unalias p; trap '' HUP; trap; trap -p HUP TERM; trap - HUP; trap; trap 'a b' 34 64 35; trap
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### lists in POSIX mode 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
(trap a; echo x) 2>/dev/null; echo $?; trap a; echo x
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### patterns and joined lines 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; echo "${x:+$'a\tb'}" "${x+$'a\tb'}" "${y:-$'a\tb'}" "${y-$'a\tb'}" "${y:=$'a\tb'}" "${y}"; echo "${x:+$"l"}" "${z:-$"l"}" "${z-'q'}" "${z-"q"}" "${x:+'a b'}"

### patterns and joined lines 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(echo "${y:?$'a\tb'}"); (echo "${y?$'a\tb'}"); y=1; echo ${y:+$'a\tb'} ${y:+"$'a\tb'"}; z="${y:+$'a\tb'}"; echo "$z"; echo "${y:+"${y:+$'a\tb'}"}"; [[ "${y:+$'a'}" == a ]]; echo $?; a=("${y:+$'a\tb'}"); echo "${a[0]}"

### patterns and joined lines 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
y=1; echo "${y:+$'a\tb'}" "${n:-$'a\tb'}" "${n:-$"l"}" "${n:-'q'}"; echo "${y#$'1'}"
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### patterns and joined lines 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s nocasematch; case b in [^[:upper:]]) echo 1;; *) echo 0;; esac; case B in [[:lower:]]) echo 1;; *) echo 0;; esac; case B in [^[:lower:]]) echo 1;; *) echo 0;; esac; case b in [[:upper:]]) echo 1;; *) echo 0;; esac; for c in a A z Z 1; do for p in '[a-c]' '[A-C]' '[!a-c]' '[^A-C]' '[[:alpha:]]' '[![:alpha:]]' '[[:lower:]]' '[![:lower:]]' '[[:upper:]]' '[Aa]' '[!A]' '[!a]' '[[:upper:]1]' '[![:upper:]1]' '[[.a.]]' '[[=a=]]'; do case $c in $p) printf 1;; *) printf 0;; esac; done; echo; done

### patterns and joined lines 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s nocasematch; [[ b == [[:upper:]] ]]; echo $?; [[ B == [[:lower:]]* ]]; echo $?; [[ É == é ]]; echo $?; [[ É == [é] ]]; echo $?; [[ É == [[:lower:]] ]]; echo $?; [[ é == [[:upper:]] ]]; echo $?; [[ é == [!É] ]]; echo $?; x=Ab; echo ${x/[[:lower:]]/-} ${x/[[:upper:]]/-} ${x//a/-} ${x#a} ${x//[[:lower:]]} ; [[ b =~ [[:upper:]] ]]; echo $?; shopt -u nocasematch

### patterns and joined lines 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s nocaseglob; touch Ab aC; echo [[:upper:]]*; echo [[:lower:]]*; echo [A]*; echo [!a]*; echo [a-b]*; echo [![:upper:]]*

### patterns and joined lines 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for c in a A z e é = ] '[' .; do for p in '[[=a=]]' '[![=a=]]' '[!a[=a=]]' '[a[=a=]]' '[[=a=]z]' '[[=z=]a]' '[[.a.]]' '[![.a.]]' '[[.a.]z]' '[[=é=]]' '[[=e=]]' '[[.period.]]' '[[=a]' '[[=a=]' '[[=ab=]]' '[[.ab.]]' '[[==]]' '[[===]]' '[[.-.]]' '[x[=a=]-z]'; do case $c in $p) printf 1;; *) printf 0;; esac; done; echo; done

### patterns and joined lines 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
LC_ALL=C; for c in a z e =; do for p in '[[=a=]]' '[![=a=]]' '[!a[=a=]]' '[a[=a=]]' '[[=a=]z]' '[[.a.]]' '[![.a.]]' '[[=ab=]]'; do case $c in $p) printf 1;; *) printf 0;; esac; done; echo; done; touch a z; echo [[=a=]] [![=a=]]; x=aza; echo ${x//[[=a=]]/-}

### patterns and joined lines 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
LC_ALL=en_US.UTF-8; for c in a z e é à A; do for p in '[[=a=]]' '[![=a=]]' '[[=e=]]' '[[.a.]]'; do case $c in $p) printf 1;; *) printf 0;; esac; done; echo; done 2>/dev/null

### patterns and joined lines 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; for w in '[c' '[c)' x a '[' '[c]' 'c' '[a|[c' 'a|[c' ''; do for p in '@(a|[c)' '!(a|[c)' '?(a|[c)' '+(a|[c)' '*(a|[c)' '@([c|a)' '@(a|[)' '@(a|[c])' '@([)' '!([)' '@(a|\[c)' '@(a|"[c")' '@(a|[c)d' '@(a|[]c)' '@(a|[!c)' '[c' '[c@(a)' '@(a)[c'; do case $w in $p) printf 1;; *) printf 0;; esac; done; echo; done

### patterns and joined lines 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; touch '[c' x; echo @(a|[c); echo !(a|[c); v='a[c'; echo ${v#a@([c|b)} ${v%@([c)} ${v//@(a|[c)/-}; [[ '[c' == @(a|[c) ]]; echo $?

### patterns and joined lines 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s globstar; mkdir -p B/A C/D/E; touch B/f; for p in '?/**' '*/**' '*/./**' 'B/**' './**' '?/**/' '*/**/*' '**/A' '**/**' '[B]/**' 'B/./**' '*/**/A' '**/./A' '*/A/**' 'B/A/**' '**/*' '*//**' '?//**' '**' '**/' '*/**/.' 'C/**/E' '?/D/**' '?/D/**/' 'x*/**'; do echo "$p:" $p; done

### patterns and joined lines 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s globstar dotglob; mkdir -p B/.h/A .g; echo ?/** ; echo **; echo */.h/** ; echo .*/** ; shopt -s nullglob; echo */z/** z; ln -s B l; echo ?/** ; echo l/** ; echo l/**/ ; echo **/l/**

### patterns and joined lines 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
ln -s . l; GLOBIGNORE='a*'; echo */*/. ; echo */. ; echo *; echo l/*; echo */*; GLOBIGNORE='*l'; echo */*/. ; echo *; GLOBIGNORE='x'; echo */*/. ; echo .*; GLOBIGNORE='dir/*'; echo dir/* */x; GLOBIGNORE='*/.'; echo */. ; unset GLOBIGNORE; echo */*/. ; echo .*

### patterns and joined lines 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir -p dir/s; GLOBIGNORE='b'; echo */. ; echo */.. ; echo dir/. ; echo dir/*/. ; echo .*/ ; echo dir/.* ; GLOBIGNORE='b:a'; echo */*; echo * ; echo dir/./* ; shopt -s dotglob; echo */. ; echo dir/.*

### patterns and joined lines 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; cat <<<"$x"$x\
b
cat <<<$x\
b; cat <<<"$x\
b"; cat <<<a\
b$x; cat <<<"a"\
b; cat <<<"$x"\
b

### patterns and joined lines 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "a"$x\
b; x=1; echo "$x"$x\
b; cat <<< "$x"b\
c; cat <<< $x$x\
; cat <<< $x$x\
d e

### patterns and joined lines 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
w=$'é\xffÉ'; for v in "${w#?}" "${w%?}" "${w//?/-}" "${w/?/-}" "${w#??}" "${w%??}" "${w##*?}" "${w:1}" "${w:1:1}" "${#w}" "${w#é}" "${w%É}" "${w#*é}" "${w/é/-}" "${w//[^a]/-}" "${w%%?}" "${w: -1}" "${w^^}" "${w,,}" "${w/#?/-}" "${w/%?/-}"; do printf '%q ' "$v"; done; echo

### patterns and joined lines 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
w=$'a\xff'; for v in "${w#?}" "${w%?}" "${w//?/-}" "${w/?/-}" "${w#??}" "${w%??}" "${w:1}" "${#w}"; do printf '%q ' "$v"; done; w=$'\xc3é'; for v in "${w#?}" "${w%?}" "${w//?/-}" "${w/?/-}" "${w#??}" "${w%??}" "${w:1}" "${#w}"; do printf '%q ' "$v"; done; echo

### patterns and joined lines 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for c in é $'\xc3' $'\xc3abc' $'\xff' a $'a\xff' $'é\xff' ''; do for p in $'[!\xffa]' '[!aé]' '[^é]*' '[!é]' '?' '??' '*' '?*' $'\xff' $'*\xff' $'[\xff]' '[é]*' $'?\xff' $'[!a]\xff' '[[:alpha:]]*' '[![:alpha:]]*' $'[a-\xff]' 'é*' '*é' $'\xc3*'; do case $c in $p) printf 1;; *) printf 0;; esac; done; echo; done

### patterns and joined lines 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
LC_ALL=C; for c in é $'\xc3' $'\xff' a É; do for p in '[![:upper:]]*' '[[:upper:]]*' '[![:alpha:]]*' '[[:alpha:]]*' '[![:lower:]]*' '?' '??' '[!a]*' '[^é]*' '[é]*' '[[:print:]]*' '[![:print:]]*' '[![:cntrl:]]*' '[![:digit:]]?'; do case $c in $p) printf 1;; *) printf 0;; esac; done; echo; done

### patterns and joined lines 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
touch $'\xffa' $'\xc3' é; for p in '?' '??' '[!a]*' '[!é]*' $'\xff*' '*[!a]' '[[:alpha:]]*' '[![:alpha:]]*' 'é*' '[é]*' $'[\xff]*'; do printf '%q ' $p; echo; done

### patterns and joined lines 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir -p B/A B/C/A; echo *//A ; echo */.//A ; echo .//*/A ; echo *///[A]* ; echo B//*//A ; echo *// ; echo */// ; shopt -s globstar; echo *//** ; echo **//A ; echo B//** ; echo *//**/ ; echo */./** */.//**

### patterns and joined lines 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s globstar; mkdir -p B/A/B; ln -s B l; echo **/l ; echo **/B/** ; echo **/./** ; echo ./**/B/** ; echo **/l/** ; echo l/**/A ; echo **/A/ ; echo */../** ; echo "B"/** ; echo B/**/B ; echo **/no/** ; echo no/** ; echo b/** ; echo b/**/x ; echo **/b/** ; echo **/*b* ; echo **B ; echo B** ; echo a** ; echo ***

### patterns and joined lines 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; for w in ab aab abc aé é 'a|b' '(a)' '@(a' '@(a|b' '+(ab' x@y; do for p in '@(a' '@(a|b' '+(ab' '*(a|b' 'x@y' '?(a)*' '@(a|b)*' '!(a*)' '!(ab|x*)' '*(a|b)c' '@(aé|é)' '+(?)' '@(@(a|b)|c)*' '@(a|@(b)*' '\@(a' '*@(b' '*@(b)'; do case $w in $p) printf 1;; *) printf 0;; esac; done; echo; done

### patterns and joined lines 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for c in ' ' '!' '-' '.' '/' 0 9 '[' ']' '\' '^' _ '~' $'\t' a; do for p in '[[.space.]]' '[[.hyphen.]]' '[[.-.]]' '[[.period.]-[.slash.]]' '[[.zero.]-9]' '[[.left-square-bracket.]]' '[[.].]]' '[[.backslash.]]' '[[.circumflex.]]' '[[.tilde.]]' '[[.tab.]]' '[[.nosuch.]]' '[![.nosuch.]]' '[[.a.]' '[a[.' '[[:nosuch:]]' '[![:nosuch:]]' '[[:alpha:]' '[[:alpha]' '[a-]' '[]-a]' '[!]-a]' '[\]]' '[a\-z]' '[[]' '[]]' '[]' '[!]' '[^]'; do case "$c" in $p) printf 1;; *) printf 0;; esac; done; echo; done

### patterns and joined lines 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x='a/b/c.tar.gz'; echo ${x##*/} ${x%/*} ${x%%.*} ${x#*.} ${x//[.\/]/_} ${x/%gz/bz} ${x/#a/z}; y='äöü ÄÖÜ'; echo "${y#?}" "${y%?}" "${y//[äÄ]/-}" "${y//[[:upper:]]/-}" "${y##* }" "${y%% *}" "${y/ö*/-}" "${y//?/x}" "${y^^}" "${y:2:3}"

### patterns and joined lines 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s nocasematch; y='äöü ÄÖÜ'; echo "${y//Ä/-}" "${y//[Ä]/-}" "${y/#Ä/-}" "${y//Ö*Ä/-}" "${y#Ä}"; [[ ß == ẞ ]]; echo $?; [[ straße == STRAßE ]]; echo $?; [[ äb == Ä? ]]; echo $?; case Ω in ω) echo y;; esac; [[ $'\xc3' == $'\xc3' ]]; echo $?; [[ $'\xc3A' == $'\xc3a' ]]; echo $?; [[ é == $'\xc3'* ]]; echo $?

### patterns and joined lines 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; echo $x\
2 $\
x ${\
x} ${x\
} ${x:-a\
b} "${x\
:+c\
d}" "$x\
y"; xy=5; echo $x\
y ${x\
y} "${x\
y}" ${#x\
y} $x\
; echo $LINENO

### patterns and joined lines 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
true &\
& echo a |\
| echo b; echo c >\
> o; cat <\
<< d; echo e 2>\
&1; case x in x) echo f;\
; esac; (exit 3) |\
& cat; echo $? $LINENO; echo a &\
> o2; cat o2; cat < o

### patterns and joined lines 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=ab; echo "${x\
#a}" "${x#\
a}" "${x/a\
/c}" "$\
{x}" "$(echo \
hi)" ${x\
^^} "${!x\
}" ${x\
@Q}; echo $LINENO

### patterns and joined lines 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for c in '[' : a l p ']' x; do for p in '[[:alpha]' '[x[:alpha]' '[![:alpha]' '[[:]' '[[:a]' '[a[:]' '[[:a-z]' '[[:alpha]]' '[[:alpha:]x]'; do case "$c" in $p) printf 1;; *) printf 0;; esac; done; echo; done

### patterns and joined lines 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir -p B//A/C; shopt -s globstar; echo */A//** ; echo *//A/** ; echo */A//*/ ; echo B/*//C ; echo **//C ; echo ./*//A ; echo /*//nosuch ; echo */*//.. ; echo ?/A/./C ; echo ?//A//C//

### patterns and joined lines 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s nullglob globstar; mkdir -p d1/s d2/s; for f in */s/** ; do echo "$f"; done; for f in d[12]/s/** /nope/** nope*/** ; do echo "$f"; done; touch d1/s/f; echo d?/s/** ; echo **/f **/s ; echo d1/**/f d*/**/f

### patterns and joined lines 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; mkdir -p src/a src/b lib; touch src/a/x.c src/b/y.h lib/z.c; echo @(src|lib)/**/*.c ; echo !(lib) ; echo @(src|lib)/*.c ; echo */!(a) ; echo */@(a|b)/*.@(c|h) ; echo +(src)//*/x.c

### patterns and joined lines 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
GLOBIGNORE='*.o'; touch m.o m.c .h; echo * ; echo .* ; echo ./* ; echo ./.* ; unset GLOBIGNORE; echo * ; echo .* ; GLOBIGNORE='.*'; echo .* * ; GLOBIGNORE=; echo .* ; GLOBIGNORE='./m*'; echo ./* m* ; GLOBIGNORE='[!m]*:m.c'; echo *

### numbers that are too large 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for n in 99999999999 2147483648 2147483647 4294967297 99999999999999999999 -1 0 +2 010 1x '' ' 2'; do read -n "$n" y < a; echo "$n: $? $y"; read -N "$n" y < a; echo "$n: $? $y"; done

### numbers that are too large 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for n in 99999999999 2147483648 4294967295 99999999999999999999 -1 0 +1 1x '' .5 1. . 1.5.2 1e3 0.0000001; do read -t "$n" y < a; echo "$n: $? $y"; done

### numbers that are too large 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for n in 99999999999 2147483648 4294967297 99999999999999999999 -1 256 257 0x2 1x ''; do (exit "$n"); echo "exit $n: $?"; f() { return "$n"; }; f; echo "return $n: $?"; done

### numbers that are too large 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for n in 99999999999 2147483648 4294967297 99999999999999999999 -1 0 1x ''; do set -- a b c; shift "$n"; echo "shift $n: $? $#"; for i in 1 2; do break "$n"; echo in; done; echo "break $n: $?"; for i in 1 2; do continue "$n"; done; echo "continue $n: $?"; done

### numbers that are too large 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a >&99999999999; echo $?; echo a >&2147483648; echo $?; cat <&99999999999; echo $?; echo a >&4294967297; echo $?; n=99999999999; echo a >&$n; echo $?; exec 9999999999>&1; echo $?

### numbers that are too large 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap : 99999999999; echo $?; trap : 4294967297; echo $?; trap -p 99999999999; echo $?; fg %99999999999; echo $?; jobs %99999999999; echo $?; disown 99999999999; echo $?; umask 99999999999; echo $?; umask 1777; echo $?; umask; umask 8; echo $?

### numbers that are too large 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a=(1 2 3); echo "${a[99999999999]}" "${a[4294967296]}" "${a[-99999999999]}"; echo "${a[@]:99999999999}" "${a[@]:0:99999999999}" "${a[@]:4294967297}"; x=abc; echo "${x:99999999999}" "${x:0:99999999999}" "${x:4294967297}" "${x: -99999999999}" "${x:0:-99999999999}"; echo "${x:4294967296:1}"

### numbers that are too large 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- a b; echo "${99999999999}" "${4294967297}" "${@:99999999999}" "${@:4294967297:1}" "${@:0:99999999999}" | wc -c; x=${100000000}; echo $x; echo $99999999999; a[99999999999]=1; echo ${!a[@]}; a[9223372036854775807]=2; echo ${#a[@]}; a+=(3); echo $?; unset 'a[99999999999]'; echo ${#a[@]}

### numbers that are too large 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
read -u 1073741824 x; echo $?; BASH_XTRACEFD=1073741824; echo $?; [ -t 1073741824 ]; echo $?; cat /dev/fd/1073741824; echo $?; exec 5<a 6<b; read -u 5 x; read -u 06 y; echo $x $y; mapfile -t -u 5 m; echo ${#m[@]}; echo z >&005; echo $?

### numbers that are too large 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
umask 7777; umask; umask 1022; umask; umask 0022; umask; umask 10000; echo $?; umask -S; umask u=rwx,g=,o=; umask; umask 0; umask

### numbers of descriptors and processes 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
read -u 0 x < a; echo $? $x; mapfile -t -u 0 m < a; echo ${m[0]}; read -u 0 x <<< here; echo $x; echo pipe | { read -u 0 x; echo $x; }; echo pipe | { read -u 0 x < b; echo $x; read y; echo $y; }; { read -u 0 x; read y < b; echo $x $y; } < a; readarray -t -u 0 m <<< $'p\nq'; echo ${m[1]}

### numbers of descriptors and processes 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
while read -u 0 x; do echo "l$x"; done < a; f() { read -u 0 x; echo "f$x"; }; f < b; x=$(read -u 0 y < a; echo $y); echo $x; exec < b; read -u 0 x; echo $x; exec 5<a; read -u 5 x; echo $x; exec 0<&5; read -u 0 x; echo $?

### numbers of descriptors and processes 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ echo b >&1073741824; } 2>/dev/null; echo $?; { cat <&1073741824; } < a 2>/dev/null; echo $?; { read -u 1073741824 x; echo $?; } < a; { exec 7>&1073741825; } 2>/dev/null; echo $?; BASH_XTRACEFD=1073741824; [ -e /dev/fd/1073741824 ]; echo $?; { echo c 1>&1073741824-; } 2>/dev/null; echo $?; { [ -t 1073741824 ]; echo $?; } < a

### numbers of descriptors and processes 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ read -t 1 -u 0 x; echo $x; } < a; read -n 1 -u 0 x < b; echo $x; read -d '' -u 0 x < a; echo $? $x; IFS=, read -u 0 -a l <<< 1,2; echo ${#l[@]}; read -r -u 0 <<< ' r '; echo "[$REPLY]"; echo keep | while read x; do read -u 0 y < a; echo "$x $y"; done

### numbers of descriptors and processes 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
kill -0 99999999999; echo $?; kill -0 4294967297; echo $?; kill -0 -- -4294967297; echo $?; kill -0 2147483648; echo $?; kill -0 99999999999999999999; echo $?; kill -0 0; echo $?; kill -0 $$; echo $?; kill -0 -- -99999999999 $$; echo $?; kill -0 4194305; echo $?

### references with their own name 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 2>/dev/null; (f() { local -n x=x; x=1; (x=2; echo $x); echo $x; g; echo $x; }; g() { x=3; }; x=0; f; echo $x); x=9; f() { local -n x=x; x=1; }; (f; f; echo $x; x=4); echo $x; true | { f; echo $x; }; echo $x; y=$(f; echo $x; : $BASHPID; f; echo $x); echo $y $x; f & wait; echo $x

### references with their own name 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 2>/dev/null; f() { local -n a=$1; local -n b=$2; a+=1; b+=2; }; a=x b=y; f a b; echo $a $b; f b a; echo $a $b; (f a b; echo $a $b); echo $a $b; w() { local a=l; f a b; echo "w $a"; }; w; echo $a $b; readonly c=1; g() { local -n c=c; c=2; echo $c; }; g; echo $c; set -e; g; echo no

### references with their own name 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 2>/dev/null; k() { local -n r=r2 r2=r; r=1; echo "[$r]"; }; k; echo "$r ${r2-u}"; declare -n p=q q=p; p=1; echo "$? [$p]"; echo end; m() { local -n v=$1; local -n v=$1; v=2; }; v=1; m v; echo $v; unset v; m v; echo $v; n() { local -n v=$1; local v=3; echo $v; }; n v; echo $v; o() { local v=$1; local -n v; v=4; echo $v; }; o v; echo $v

### references with their own name 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 2>/dev/null; g() { local -n x=$1; x=new; echo $x; }; x=old; g x; echo $x; g x; x=o2; (g x; echo $x); echo $x; v=$(g x; echo $x); echo $v $x; g x | cat; echo $x; g y; echo $y ${x-u}

### references with their own name 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 2>/dev/null; add() { local -n n=$1; n+=("$2"); echo ${#n[@]}; }; n=(1 2); add n 3; echo ${n[@]}; add m a; add m b; echo ${m[@]}; add n 4; echo "${n[*]}"; (add n 5; echo ${n[@]}); echo ${n[@]}

### references with their own name 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 2>/dev/null; inner() { local -n x=$1; x="i$x"; }; outer() { local x=loc; inner x; echo "o $x"; }; x=glob; outer; echo $x; outer2() { local -n x=$1; inner x; echo "o2 $x"; }; outer2 x; echo $x; rec() { local -n x=x; [ $1 = 0 ] && return; x+=$1; rec $(($1-1)); }; rec 3; echo $x

### references with their own name 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 2>/dev/null; export x=1; f() { local -n x=x; sh -c 'echo "[$x]"'; x=2; sh -c 'echo "[$x]"'; }; f; sh -c 'echo "[$x]"'; echo $x; unset x; f; echo ${x-u}; declare -p x; g() { local -n x=x; unset x; }; g; echo ${x-u}; x=5; h() { local -n x=x; declare -g x=6; echo $x; }; h; echo $x

### references with their own name 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 2>/dev/null; k() { local -n x=x; for i in 1 2; do x=$i; done; read x <<< r; echo $x; printf -v x p; echo $x; ((x=7)); echo $x ${#x} ${x/7/8} ${x:-d}; x=(a b); echo ${x[1]}; local -n; }; k; echo ${x[@]}; declare -A t=([a]=1); m() { local -n t=$1; t[b]=2; echo ${#t[@]} ${!t[@]}; }; m t; echo ${#t[@]}

### references with their own name 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 2>/dev/null; f() { local -n x=x; x=in; return 3; }; x=1; f; echo $? $x; x=t f; echo $x; f() { local -n x=x; exit 4; }; (f); echo $? $x; set -u; f() { local -n q=q; echo "[${q-unset}]"; }; f; f() { trap 'echo $x' RETURN; local -n x=x; x=tr; }; f; echo $x; set | grep -c '^x='; compgen -v x

### references with their own name 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { declare +gx v; }; f; declare -p v; g() { declare +x w; declare -p w; }; g; declare -p w; h() { declare +g u=1; declare -p u; }; h; declare -p u; k() { declare +gx t=2; declare -p t; }; k; declare -p t

### references with their own name 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { declare -g +x v; }; f; declare -p v; g() { declare +x -g w=1; }; g; declare -p w; h() { declare +i -g n=1+1; }; h; declare -p n; declare +x top; declare -p top; declare +i top2; declare -p top2; declare +x e=1; declare -p e; k() { declare -x +g z=1; declare -p z; }; k; declare -p z

### references with their own name 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=1; export v; f() { declare +gx v; declare -p v; }; f; declare -p v; g() { declare -g +x v; declare -p v; }; g; declare -p v; h() { local v=2; declare +gx v; declare -p v; }; h; declare -p v

### lists behind a star 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; x='/usr/lib/foo.so.1'; echo ${x##*/} ${x%.so*} ${x//+([0-9])/N} ${x/%.+([0-9])/} "${x//?(.)so/_}" "${x//*([a-z])/w}"; y='  trim me  '; echo "[${y##*( )}]" "[${y%%*( )}]" "[${y//+( )/ }]" "[${y##+([[:space:]])}]"; z=a,b,,c; echo "${z//,/ }" "${z//+(,)/;}" "${z//*(,)/;}"

### lists behind a star 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob
case x in \\!(a|b)) echo 1;; *) echo 2;; esac; case '\x' in \\!(a|b)) echo 1;; *) echo 2;; esac; case '\a' in \\@(a|b)) echo 1;; *) echo 2;; esac; case '\a' in \\+(a|b)|z) echo 1;; esac; echo \\@(a|b) \\\\!(a); [[ '\x' == \\!(a) ]]; echo $?; [[ '\x' == \\\\!(a) ]]; echo $?; x='\ab'; echo ${x#\\@(a)}; case '!(a)' in \!\(a\)) echo q;; esac

### lists behind a star 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; for w in '' a ab - ab- x '[' '[a' 'x*' 'é' '*é' '[!b.' 'ab[!b.' '*' 'a[!b.' '(' ')' '[!b.)' 'a[!b.)'; do for p in '*?(\*|[a)' '*@(\*|[a)' '*(a|[b)' '*x?(a|[b)' '*!(*)[!b.)' '!(*)[!b.)' '@(a)[!b.)' '@(a)[!b.' '*@(a)[!b.' '?(a)[b' '*?(a)[b' '+(a)[' '*+(a)[' '!(a)[b' '*[!b.' '*[a' '?[a' '@(a)*[a'; do case $w in $p) printf 1;; *) printf 0;; esac; done; echo " $w"; done

### lists behind a star 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; for w in '' a - ab ab- x ab ba aa a- -- abc; do for p in '?!(?)' '*?!(?)-' '?!(?)-' '!(?)' '!(?)-' 'a!(?)' 'a!(*)' '*!(?)' '*!(*)' '*!(*)-' '?!(*)' '!(*)' '!()' '!(|a)' '!(a)!(b)' '*!(a)' '*!(a)b' '!(a)*' '!(*a)' '?!(a)' '!(a)?' '!(!(a))' '@(!(a))' '+(!(a))' '*(!(a))' '?(!(a))'; do case $w in $p) printf 1;; *) printf 0;; esac; done; echo " $w"; done

### lists behind a star 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; for w in '' 0 Z a aZ 0a . a. ab; do for p in '**!(0|**Z)' '*!(.)' '**!(.)' '*!(0|*Z)' '!(0|**Z)' '!(**)' '**!(**)' '**@(a)' '**?(a)' '**' '***' '*?*' '**a**' '*!()' '**!()' '*@()' '*?()' '**!(a)' '***!(a)' '*+(a)' '**+(a)' '**(a)' '**(a)*' '*?(a)' '**?(a|b)' '?*!(a)' '*?!(a)' '*!(a)*'; do case $w in $p) printf 1;; *) printf 0;; esac; done; echo " $w"; done

### lists behind a star 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; for w in '' a b ab '[' '[a[:bad:]b' '?|[a[:bad:]b'; do for p in '?(?|[a[:bad:]b)' '?([a[:bad:]b)' '?(a|[b)' '?([b)' '*([b)' '*(a|[b)' '+(a|[b)' '!(a|[b)' '!([b)' '@([b)' '?([[:alpha:]b)' '?([a-)' '?(a|b[)' '?(a)([b)' '@(|[b)' '?(\[b)' '?(a' '*(a' '!(a' 'x?(a' '*?(a' '*!(a' '**(a' '***(a'; do case $w in $p) printf 1;; *) printf 0;; esac; done; echo " $w"; done

### lists behind a star 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
ln -s . l; mkdir -p B/C; ln -s B k; shopt -s globstar dotglob; echo ./?/**/. ; echo ?/**/. ; echo ?/** ; echo l/** ; echo l/**/ ; echo l/**/. ; echo **/. ; echo **/l ; echo **/l/ ; echo ./**/. ; echo k/**/C ; echo ?/**/C ; echo **/C/. ; echo */l/** ; echo ?/**/.. ; echo ./?/**/B

### lists behind a star 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; for w in '' a b ab aab ba bab aba c abc cab '-' 'a-' 'b-'; do for p in '*?(a)b' '*?(a)-' '*?(a)' '**?(a)b' '*?(a|b)c' '**(a)b' '***(a)b' '*(a)b' '*+(a)b' '*@(a)b' '*!(a)b' '*!(b)' '*!(a)-' 'a*!(b)' 'a*!(b)c' '*?(a' '*?(ab' 'a*?(b' '*b?(a' '*?(a)?(b)' '*?(a)*' '*?(a)?' '*??(a)b' '*?*(a)b' '*?+(a)' '*?@(b)' '*?@(b)c' '*!(a|b)' '*!(a)!(b)' '*@(|a)' '*@(|a)b' '*+(|a)'; do case $w in $p) printf 1;; *) printf 0;; esac; done; echo " $w"; done

### lists behind a star 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; for w in ab '[' '[a' 'a]' ']' 'x]' ':' 'a:' '[:a' ')' 'a)' 'b' '@([[:a' '@([a)' '(a)'; do for p in '@([[:a])' '@([[:a:])' '@([[:a:]])' '@([[.a.]])' '@([[.a.])' '@([[=a=]b])' '@(a|[[:alpha:]])' '@(a|[[:alpha:]' '@([]a])' '@([!]a])' '@([a\])' '@([\]a])' '@([a)])' '@([(]a)' '@(a[)' '@(a\[)' '@("[a")' '@([a]' '@([a)' '@(@([a)' '@(@([a])'; do case $w in $p) printf 1;; *) printf 0;; esac; done; echo " $w"; done

### lists behind a star 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; x=aXbXc; for p in '*X' 'X*' '*!(X)' '*!(c)' '*?(c)' '!(*X*)' '@(a|c)' '*@()' '+([!X])' '*!(X)c' '?*!(c)'; do echo "$p ${x#$p}|${x##$p}|${x%$p}|${x%%$p}|${x/$p/-}|${x//$p/-}|${x/#$p/-}|${x/%$p/-}"; done

### lists behind a star 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; mkdir e; cd e; touch a ab abc b .a a.c; for p in '*!(a)' '*!(b)' '!(a)*' '*!(c)' 'a*!(b)' '*@()' '!(*.c)' '*!(.c)' '?!(?)' '*.!(c)' '*?!(a)' '.!(a)' '@(a|b)*!(c)' '**!(a)'; do echo "$p:" $p; done

### lists behind a star 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir -p B/C z/y; ln -s . B/m; ln -s ../z B/n; ln -s B k; shopt -s globstar; echo **/. ; echo **/ ; echo **/C ; echo **/y ; echo **/m ; echo **/m/ ; echo **/m/. ; echo B/**/. ; echo B/**/ ; echo B/**/C ; echo B/**/y ; echo ?/**/ ; echo ?/**/y ; echo ./**/ ; echo ./**/y ; echo k/** ; echo **/n/** ; echo **/n/**/ ; echo B/n/**/ ; echo **/n/y

### lists behind a star 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; x=abc; echo "${x//*(z)/-}" "${x/*(z)/-}" "${x//?(a)/-}" "${x//*(b)/-}" "${x/#*(z)/-}" "${x/%*(z)/-}" "${x//!(b)/-}" "${x//!(*b*)/-}" "${x//@(|b)/-}" "${x//*/-}"; x=; echo "${x//*(z)/-}" "${x/*(z)/-}" "${x//*/-}" "${x/#*/-}"; a=(ab '' c); echo "${a[@]//*(b)/-}"; set -- aXb XX; echo "${@//*(X)/_}"; x='a b'; echo "${x//*( )/}" "${x//+( )/}" "${x//*([[:space:]])/_}"

### assignments that stay, and arrays 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
a=(1 2 3); a=x a=y :; declare -p a; a+=z :; declare -p a; (a=s :; declare -p a; a+=(4)); declare -p a; v=$(a=c :; echo ${a[@]}; a=d :; echo ${a[@]}); echo $v; declare -p a; true | { a=p :; echo ${a[@]}; }; echo ${a[@]}; a=q : & wait; echo ${a[@]}; declare -i i; i=1 i=2+2 :; declare -p i
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### assignments that stay, and arrays 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
a=(1 2 3); f() { a=x :; echo ${a[@]}; a=y :; }; f; echo ${a[@]}; a=t f; echo ${a[@]}; g() { local a=(7 8); a=x :; (a=w :; echo ${a[@]}); echo ${a[@]}; }; g; echo ${a[@]}; declare -A m=([k]=v [l]=w); m=z :; echo ${#m[@]} ${m[0]} ${m[k]}; (m=y :; m[n]=1; echo ${#m[@]}); echo ${#m[@]} ${m[0]}
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### assignments that stay, and arrays 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
a=(1 2 3); a=x eval 'echo ${a[@]}; a[1]=e'; echo ${a[@]}; a=x eval 'a=(8 9)'; echo ${a[@]}; a=x unset a; echo ${a[@]-u}; a=(1 2); a=x . /dev/null; echo ${a[@]}; a=x : > /nodir/f; echo ${a[@]}; a=n exec 3>&1; echo ${a[@]}; a=(1 2); a=x command :; echo ${a[@]}; a=x true; echo ${a[@]}
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### assignments that stay, and arrays 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; declare -a y; y=p :; declare -p y; declare -a z=(1 2); z=q :; declare -p z; z+=r :; declare -p z; declare -A m=([k]=v); m=w :; declare -p m; declare -i n=1; n=2+3 :; declare -p n; declare -u u; u=ab :; declare -p u; w=1 :; declare -p w

### assignments that stay, and arrays 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; a=(1 2); a=x eval 'declare -p a'; declare -p a; a=(1 2); a=x export b; declare -p a; a=(1 2); a=x true; declare -p a; f() { declare -p a; }; a=x f; declare -p a; a=(1 2); a=x . /dev/null; declare -p a; a=(1 2); a=x set --; declare -p a

### assignments that stay, and arrays 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { local -a l=(1 2); l=x :; declare -p l; local -i i=1; i=1+1 :; declare -p i; }; f; declare -p l; g() { local y; y=1 :; declare -p y; }; y=(o); g; declare -p y; h() { y=in :; }; h; declare -p y; (y=sub :; declare -p y); declare -p y

### assignments that stay, and arrays 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; declare -a e; e+=p :; declare -p e; declare -A d; d=p :; declare -p d; declare -ai k=(1); k=2+2 :; declare -p k; readonly -a r=(1); (r=2 :; echo no); echo $?; declare -n ref=t; t=(a b); ref=c :; declare -p ref t

### assignments that stay, and arrays 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
a=(1 2); a=x :; declare -p a; env | grep '^a='; declare -a b; b=y export b; declare -p b; env | grep '^b='; unset a; a=x :; declare -p a
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### assignments that stay, and arrays 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a y; y=p :; declare -p y; y=p export y; declare -p y; a=(1 2); a=x eval 'declare -p a'; declare -p a; a=x declare -p a; declare -A m=([k]=v); m=w eval 'declare -p m'; declare -p m; f() { declare -p a; a=n; declare -p a; }; a=x f; declare -p a

### one change after another in a subshell 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
d=/safe; (d=/ unset d; d=/tmp/other); echo "rm -rf $d/x"; mkdir -p dir/sub sub; d=dir; (d=2 unset d; d=.); rm -rf "$d/sub"; ls -d sub dir/*

### one change after another in a subshell 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; (x=2 unset x; x=3); echo $x; (x=2 eval 'unset x'; x=3); echo $x; y=$(x=2 unset x; x=3; echo $x); echo $y $x; true | { x=2 unset x; x=3; }; echo $x; f() (x=2 unset x; x=3); f; echo $x; (x=2 unset x; export x); env | grep '^x='; (x=2 unset x; unset x); echo $x; ( (x=2 unset x; x=3); echo $x; x=4); echo $x

### one change after another in a subshell 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a=(1 2); (a=2 unset a; a[0]=9; a+=(5); echo ${a[@]}); echo ${a[@]}; g() { local a=(l m); (a=2 unset a; a[1]=q); echo ${a[@]}; }; g; echo ${a[@]}; h() { unset x; x=in; }; x=1; (x=2 h; echo $x); echo $x; (x=2 h; x=2 h; x=7); echo $x; (x=2 unset x; x=2 unset x; x=8; echo $x); echo $x; set -o posix; (x=2 unset x; x=3); echo $x

### one change after another in a subshell 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
k() { x=2; local x=3; unset x; x=4; }; w() { local x=l; ( k; x+=2 ); echo $x; }; x=1; w; echo $x

### one change after another in a subshell 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
nn() { local -n ref=$1; ref=nn; unset ref; }; w() { local x=$( nn x; nn x ); }; x=1; w; echo $x

### one change after another in a subshell 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { export x; e=g; }; w() { (export x; x=2 g); echo $x; }; x=1; x=t w; echo $x

### one change after another in a subshell 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
lx() { local x=2; export x; x=3; }; w() { local x=l; (lx; declare -g x=2); echo $x; }; x=1; w; echo $x

### one change after another in a subshell 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
gg() { local x=i; declare -g x=G; unset x; x=j; }; w() { local x=l; (gg); echo $x; }; x=1; w; echo $x; x=t w; echo $x

### one change after another in a subshell 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
w() { local x=l; (declare -g x=2); echo $x; }; x=1; w; echo $x; w() { local x=l; (declare -g x=2; echo $x; unset x; echo $x); echo $x; }; w; echo $x

### one change after another in a subshell 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
un() { unset x; x=v; }; w() { local x=l; (un); echo $x; }; x=1; w; echo $x; w() { local x=l; (un; un; echo $x; un); echo $x; }; w; echo $x; w() { local x=l; (un; un); (un); un; echo $x; }; w; echo $x

### one change after another in a subshell 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
un() { unset x; x=v; }; w() { (un); echo $x; un; echo $x; }; x=1; x=t w; echo $x; v() { local x=v; w; echo $x; }; x=1; v; echo $x; v() { local x=v; (w; un; echo $x); echo $x; }; v; echo $x

### one change after another in a subshell 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
w() { local x=$(x=5; pushd dir); }; x=1; w >/dev/null; echo $x; w() { local x=l; (unset x; un; x=5); echo $x; }; un() { unset x; }; w; echo $x; w() { local x=l; (un; (un; x=3); echo ${x-u}); echo $x; }; w; echo $x

### one change after another in a subshell 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
un() { unset x; x=v; }; w() { local x=l; (un; exit); echo $x; $(un); echo $x; true | { un; }; echo $x; }; x=1; w; echo $x; x=t w; echo $x

### one change after another in a subshell 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { export x; }; w() { x=2 g; echo $x; }; x=1; x=t w; echo $x; w() { x=2 g; export x; }; x=1; x=t w; echo $x; w() { (unset x; echo $x); export x; }; x=1; x=t w; echo $x; w() { (unset x); unset x; echo $x; }; x=1; x=t w; echo $x; g() { export x; }; x=1; x=2 x=3 g; echo $x

### one change after another in a subshell 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
exec 2>/dev/null; w() { local -n x=x; (declare -g x=5; echo $x); echo $x; }; x=1; w; echo $x; w() { local x=l; (declare -n x=x; x=5; echo $x); echo $x; unset x; x=6; }; w; echo $x; w() { local x=l; (local -n x=x; x=7); echo $x; }; w; echo $x; v() { local x=v; (nn x; echo $x); echo $x; }; nn() { local -n x=$1; x=nn; }; v; echo $x

### one change after another in a subshell 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a=(1 2); w() { local a=l; (declare -g a[1]=9; declare -ga b=(1)); echo $a; (declare -gx a; unset a); echo ${a[@]}; }; w; echo ${a[@]} ${b-u}; declare -p a; w() { local a; (un; a[0]=q; (un; a+=(z)); echo ${a[@]}); }; un() { unset a; }; w; echo ${a[@]}

### one change after another in a subshell 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
w() { local x=l; declare -a x; echo "${x-u}"; declare -p x; }; w; w() { local x=l; local -a x; declare -p x; }; w; w() { declare -a x; declare -p x; }; x=t w; w() { local x=l; declare -A x; declare -p x; }; w; x=1; declare -a x; declare -p x; w() { local x=l; declare -a x; x[1]=2; declare -p x; }; w

### one change after another in a subshell 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
w() { local x=l; declare -a x; x=2 f; echo ${x-u}; }; f() { :; }; w; w() { local x=l; ( declare -a x; echo ${x-u}; ); echo $x; }; w; w() { local x=l; ( declare -a x; f; echo ${x-u}; ); }; w; w() { local x=l; ( x=2 f; echo ${x-u}; ); }; w; w() { local x=l; ( declare -a x; x=2 f; echo ${x-u}; declare -p x; ); }; w

### one change after another in a subshell 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; w() { export x; unset x; echo ${x-u}; }; x=t w; echo ${x-u}; x=1; w() { g; unset x; echo ${x-u}; }; g() { export x; }; x=t w; echo ${x-u}; x=1; w() { x=2; unset x; echo ${x-u}; }; x=t w; echo ${x-u}; x=1; w() { (export x; unset x; echo ${x-u}); echo $x; }; x=t w; echo ${x-u}; x=1; w() { (g; unset x; echo ${x-u}); }; x=t w

### one change after another in a subshell 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; ex() { export x; x=e; unset x; x=E; }; x=2 ex; echo $x; declare -p x; ex() { export x; unset x; }; x=1; x=2 ex; declare -p x; ex() { export x; unset x; declare -p x; x=3; declare -p x; }; x=1; x=2 ex; declare -p x; ex() { unset x; x=3; }; x=1; x=2 ex; declare -p x

### one change after another in a subshell 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=(7 8); gg() { local x=i; declare -g x=G; echo $x; }; gg; declare -p x; x=(7 8); x=2 gg; declare -p x; x=1; x=2 gg; declare -p x; gg() { declare -g x=G; echo $x; }; x=1; x=2 gg; declare -p x; x=(7 8); x=2 gg; declare -p x; x=(7 8); gg; declare -p x; gg() { x=G; }; x=(7 8); x=2 gg; declare -p x

### one change after another in a subshell 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { export x; }; w() { x=2 g; export x; }; x=1; x=t w; echo $x; w() { x=2 g; echo $x; unset x; echo $x; }; x=1; x=t w; echo $x; w() { x=2 g; x=3; export x; }; x=1; x=t w; echo $x; w() { x=2 g; local x; echo $x; }; x=1; x=t w; echo $x; w() { x=2 g; readonly x; }; x=1; x=t w; echo $x

### one change after another in a subshell 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; w() { export x; local x; x=5; echo $x; }; x=t w; echo $x; w() { export x; local x=6; declare -p x; }; x=t w; echo $x; w() { local x; export x; x=7; }; x=t w; echo $x; w() { export x; x=8; }; x=t w; echo $x; w() { export x; declare x=9; }; x=t w; echo $x; w() { export x; declare -g x=G; echo $x; }; x=t w; echo $x; declare -p x

### one change after another in a subshell 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; w() { export x; v; echo $x; }; v() { unset x; echo ${x-u}; }; x=t w; echo ${x-u}; w() { export x; v; }; v() { local x=v; unset x; }; x=t w; echo $x; v() { x=v; }; x=t w; echo $x; v() { export x=vv; }; x=t w; echo $x; w() { x=2 v; echo $x; }; x=t w; echo $x; w() { export x; return 3; }; x=q w; echo $? $x

### one change after another in a subshell 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; w() { export x; exit; }; (x=t w); echo $x; y=$(x=t w; echo $x); echo $y $x; w() { export x; }; y=$(x=t w; echo $x); echo $y $x; (x=t w; echo $x; unset x; x=7); echo $x; v() { local x=v; (x=t w; echo $x); echo $x; x=r w; echo $x; }; v; echo $x; x=t w | cat; echo $x; true | x=t w; echo $x; x=t w & wait; echo $x

### one change after another in a subshell 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a=(1 2); w() { export a; }; a=t w; declare -p a; declare -i n=1; n=2+3 w; declare -p n; w() { export n; }; n=2+3 w; declare -p n; declare -u u=a; w() { readonly u; }; u=bc w; declare -p u; u=z 2>/dev/null; echo $u; set -a; x=1; w() { x=2; }; x=t w; echo $x; w() { declare -x x=3; }; x=t w; echo $x; w() { typeset -r q=1; }; q=2 w; echo ${q-u}

### one change after another in a subshell 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; w() { export x; trap 'echo r $x' RETURN; }; x=t w; echo $x; trap - RETURN; w() { export x; set -e; false; }; (x=t w; echo no); echo $x; w() { export x; (exit 1); }; if x=t w; then :; fi; echo $x; for i in 1 2; do x=l$i w; echo $x; done; w() { unset x; export x; }; x=t w; echo $x; w() { unset x; export x=n; }; x=t w; echo $x; env | grep ^x=

### one change after another in a subshell 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
w() { local x=l; local -a x+=(b); declare -p x; }; w; w() { local x=l; local -a x=(b); declare -p x; }; w; w() { local x; declare -a x; declare -p x; x+=(1); echo ${#x[@]}; }; w; w() { local -a x=(1 2); declare -a x; local -a x; declare -p x; }; w; w() { local x=; declare -a x; echo "${#x[@]}"; x[2]=c; declare -p x; }; w; w() { local x=l; declare -a x=b; declare -p x; }; w; w() { local m=1; local -A m; m[k]=v; declare -p m; }; w

### one change after another in a subshell 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
w() { local x=l; (declare -a x; echo ${#x[@]}; x+=(1); echo ${x[@]}); echo $x; y=$(local -a x; echo ${#x[@]}); echo $y $x; }; w; w() { local -i n=5; local -a n; declare -p n; n[0]=2+2; declare -p n; }; w; x=g; w() { declare -ga x; local x=1; declare -p x; }; w; declare -p x; w() { local x=l; declare -r -a x; declare -p x; }; w; w() { local x=l; typeset -a x y; declare -p x y; }; w

### one change after another in a subshell 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { export x; }; x=0; g() { local x=5; x=6 f; echo $x; }; g; echo $x; x=0; h() { local x=5; g2; echo h $x; }; g2() { local x=4; x=7 f; echo $x; }; h; echo $x; x=0; g() { local x=5; x=8 f; x=9; echo $x; }; g; echo $x; x=0; g() { local x=5; f; }; g; echo $x; x=0; g() { x=6 f; echo $x; }; x=t g; echo $x

### one change after another in a subshell 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { readonly x; }; x=0; g() { local x=5; x=6 f; echo $x; }; g; echo $x; f() { declare -x x; }; y=0; g() { local x=5; x=6 f; echo $x; }; g; echo ${x-u}

### one change after another in a subshell 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { export q; }; g() { local q=5; q=6 f; echo $q; }; g; echo ${q-u}; f() { export w=8; }; g() { local w=5; w=6 f; echo $w; }; g; echo ${w-u}; e() { local z; z=1 fe; }; fe() { export z; }; e; echo ${z-u}

### one change after another in a subshell 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=(7 8); g() { local x=i; declare -g x=G; echo $x; }; g; declare -p x; g() { local x=i; declare -g x; declare -ga x; echo $x; }; g; declare -p x; g() { local x=i; declare -ga x=(G); echo $x; }; g; declare -p x; g() { local x=i; declare -g x+=G; echo $x; }; g; declare -p x; g() { local x=i; declare -g x[1]=G; echo $x; }; g; declare -p x

### one change after another in a subshell 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A x=([k]=v); g() { local x=i; declare -g x=G; echo $x; }; g; declare -p x; g() { local x=i; declare -gx x=G; echo $x; }; g; declare -p x; g() { local -a x=(1 2); declare -g x=G; echo ${x[@]}; }; x=(); unset x; x=s; g; declare -p x; x=(3 4); g; declare -p x; (g; declare -p x); declare -p x; g() { declare -g x=G; }; g; declare -p x

### names with a dot, and GLOBIGNORE 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir .h; touch .f; shopt -u globskipdots; shopt -s dotglob; printf '<%s>' *; echo; printf '<%s>' */; echo; printf '<%s>' .*; echo; printf '<%s>' ?; echo; printf '<%s>' ??; echo; printf '<%s>' [.]*; echo; printf '<%s>' [!a]*; echo; printf '<%s>' */*; echo; printf '<%s>' ./*; echo; printf '<%s>' dir/*; echo; printf '<%s>' dir/.*; echo

### names with a dot, and GLOBIGNORE 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir .h; touch .f; shopt -u globskipdots; printf '<%s>' *; echo; printf '<%s>' .*; echo; printf '<%s>' .*/; echo; printf '<%s>' .?; echo; printf '<%s>' .; echo; printf '<%s>' ?.; echo; printf '<%s>' .[.]; echo; printf '<%s>' [.]; echo; printf '<%s>' */.*; echo; shopt -s extglob; printf '<%s>' @(.*); echo; printf '<%s>' !(a); echo; printf '<%s>' .!(f); echo; printf '<%s>' ?(.)*; echo; printf '<%s>' @(.|..); echo; printf '<%s>' +(.); echo; printf '<%s>' *(.); echo; printf '<%s>' !(.); echo; printf '<%s>' @(.|a); echo

### names with a dot, and GLOBIGNORE 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir .h; touch .f; shopt -u globskipdots; shopt -s dotglob extglob; for p in '@(.*)' '!(a)' '.!(f)' '?(.)*' '@(.|..)' '+(.)' '*(.)' '!(.)' '!(..)' '!(.|..)' '@(.|a)' '@(..|a)/' '!(a|b)/' '*!(a)' '@(*)' '+(*)' '?(*)' '*.' '*..' '?.' '**' '!(a)/!(x)'; do echo "$p:" $p; done

### names with a dot, and GLOBIGNORE 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir .h; touch .f; shopt -s dotglob extglob; for p in '*' '.*' '*/' '.*/' '@(.*)' '!(a)' '.!(f)' '?(.)*' '@(.|..)' '+(.)' '*(.)' '!(.)' '!(..)' '@(.|a)' '*!(a)' '*.' '?.' '**' '.' '..' './.' '.?' '.??' '[.]?'; do echo "$p:" $p; done; shopt -u dotglob; for p in '*' '.*' '*/' '.*/' '@(.*)' '!(a)' '.!(f)' '?(.)*' '@(.|..)' '+(.)' '*(.)' '!(.)' '!(..)' '@(.|a)' '.?' '[.]?'; do echo "$p:" $p; done

### names with a dot, and GLOBIGNORE 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir -p .h/i dir/.k; touch .f dir/.k/z; shopt -u globskipdots; shopt -s globstar; echo **; echo **/; echo **/.*; echo dir/**; echo .*/**; shopt -s dotglob; echo **; echo **/; echo dir/**; echo dir/**/; echo **/z; echo **/*; echo dir/**/.*

### names with a dot, and GLOBIGNORE 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir .h; touch .f; shopt -s extglob globstar; for g in '*' '**' '.*' '*/*' '?' '[a]' '!(a)' '' 'a' 'a:b' '*:a' 'dir/*' '.:..' '..'; do GLOBIGNORE=$g; echo "== $g"; for p in '*' '!(a)' '!(q)' '**' '**/' '**/x' 'dir/*' '.*' '*/' '?' './*' './!(a)' '@(a|b)' '*(a|b)' '[ab]' 'dir/!(q)' '*/x' './**'; do echo "$p:" $p; done; done

### names with a dot, and GLOBIGNORE 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir .h; touch .f; shopt -s extglob globstar; shopt -u globskipdots; for g in '*' '.*' 'a' '.:..'  '*/*'; do GLOBIGNORE=$g; echo "== $g"; for p in '*' '!(a)' '!(q)' '**' '.*' '*/' '.*/' './.*' '@(.|a)' 'dir/.*' ; do echo "$p:" $p; done; done; unset GLOBIGNORE; echo *; echo .*; GLOBIGNORE=; echo *

### names with a dot, and GLOBIGNORE 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; HOME=/h; OLDPWD=/o; PWD=/p; printf '%s ' ~+(a) ~-(a) ~(a) ~@(a) ~!(a) ~*(a) ~?(a) ~+ ~+/x ~+x ~- ~-/ ~+/+(a) ~/+(a) ~root+(a) x=~+(a) x=~+:~+(a); echo; case ~+(a) in /p*) echo exp;; *) echo not;; esac; y=~+(a); echo "$y"; y=~+; echo $y; [[ '~a' == ~+(a) ]]; echo $?; [[ '~aa' = ~+(a) ]]; echo $?; [[ /p == ~+ ]]; echo $?; case '~a' in ~+(a)) echo m;; *) echo n;; esac; for i in ~+(a) ~@(b); do echo $i; done

### names with a dot, and GLOBIGNORE 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; touch '~a' '~+'; HOME=$PWD; echo ~+(a) ~*(a) ~?(a) ~@(a) ~!(b) ~[a] ~* ~+*; a=(~+(a)); echo ${a[@]}; echo ${u:-~+(a)} "${u:-~+(a)}"; shopt -u extglob; echo ~+[a] ~-x; eval 'echo ~+(a)' 2>&1 | head -1

### names with a dot, and GLOBIGNORE 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir -p .h/i d/e; touch .f d/a d/.k; for g in '*' 'd*' 'd/*' '*a' '*/a' '?/a' 'd?a' 'd[/]a' './*' '*/' 'd/' '.' '..' './a' '[!a]*' 'd/?' '*/.*' '\*' 'a*:d*' '**'; do GLOBIGNORE=$g; echo "== $g"; for p in '*' 'd/*' '*/a' './*' '*/' 'd/.*' '.*'  '*/*' './a*' '*/?' './/a*' 'd//*'; do set -- $p; echo "$p: ${*#$PWD}"; done; done

### names with a dot, and GLOBIGNORE 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir -p .h/i d/e; touch .f d/a d/.k '[x' 'a]'; shopt -s extglob; for g in '@(a|b)' '!(a)' '!(*/*)' '?(d/)a' '+([!/])' '[[:alpha:]]' '*([a-z/])' '[x' '\[x' 'a]' 'é'; do GLOBIGNORE=$g; echo "== $g"; for p in '*' 'd/*' '*/a' './*' '*/' '.*' '*/*'; do echo "$p:" $p; done; done; shopt -s nocaseglob; GLOBIGNORE='A:D/*'; echo * ; echo d/*; shopt -u nocaseglob; shopt -s nocasematch; echo * ; echo d/*

### names with a dot, and GLOBIGNORE 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir .h; touch .f; shopt -u globskipdots; for d in '' 'shopt -s dotglob'; do $d; for p in '.*' '..*' '.?*' '.[!x]*' '\.*' '"."*' '[.]*' '?' '*' '.h/*' '.h/.*' '*/.*' './.*' '.*/.*' '../w/.*' '.*/*'; do eval "echo '$p:' $p"; done; done

### names with a dot, and GLOBIGNORE 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir .h; touch .f; shopt -s extglob; for s in -s -u; do shopt $s globskipdots; for d in -s -u; do shopt $d dotglob; echo "skip $s dot $d"; for p in '@(.*)' '@(*|.*)' '!(.*)' '!(.h)' '*(.*)' '?(.)?' '?(.)*' '?(.)h' '+(.|h)' '@(|.)h' '.@(h|f)' '.?(.)' '.*(.)' '.!(*)' '.!(.|h)' '!(*)' '@(?(.)h)' '?(.|..)' '@(.f|a)' '@(a|.f)' '[.]@(f)' '+(.)f'; do echo "$p:" $p; done; done; done

### names with a dot, and GLOBIGNORE 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
touch .f .h; shopt -s extglob globstar; for p in '@().f' '+(|.x).*' '@(|x).f' '?(x).f' '*(x).f' '@(.x|).f' '+(|x)f' '@(?|.).*'; do echo "$p:" $p; done; mkdir -p d/e/g; ln -s d l; touch d/a a; for p in '**//a' '**//*' '**/a' 'd/**//a' '**//g' '**//' 'd//**/g'; do echo "$p:" $p; done; for g in '*?' '*??' 'd*?' '?*' '*a'; do GLOBIGNORE=$g; echo "$g:" */* ./a* *; done

### replacing where nothing matches 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; for w in '' ab b a; do for p in '!(0)' '?(c)' '!(A)' '@(|a)' '?(*5)' '!(*Ac)*' '*(a)' '*' '**' '*(a)*' '?(a)*' '+(|a)' '*@(|a)' '*(a)@(|b)' '*(a)+(|b)' '*(a)?(b)' '*(a)!(b)' '@(|b)*' '@()' '+()' '?()' '!()' '*()' '*!(a)' '*?(a)' 'a*(b)' '*(a)b' '@(a|)' '@(a|b)' '?(b)?(a)' '*(b|a)' '!(b)' '!(ab)' '@(|ab)' '?(ab)' '*(ab)' '+(ab)' '*?(b)' '*@(b)' '@(*)' '?(*)' '!(*)' '+(*)' '*(*)'; do echo "$w $p [${w/#$p/-}] [${w/%$p/-}] [${w/$p/-}] [${w//$p/-}]"; done; done

### replacing where nothing matches 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for w in '' ab b a; do for p in '*' '**' '' 'a' '?' 'a*' '*b' '[a]' '*a' '#' '%' '***'; do echo "$w $p [${w/#$p/-}] [${w/%$p/-}] [${w/$p/-}] [${w//$p/-}]"; done; done; w=; echo "[${w/#/-}] [${w/%/-}] [${w//-}] [${w///-}]"; w=ab; echo "[${w/#/-}] [${w/%/-}] [${w//-}] [${w///-}]"; set -- '' ab ''; echo "${@/#/-}" "${@/%/-}" "${@/#*/-}" "${@/%*/-}"; a=('' x); echo "${a[@]/#/-}" "${a[*]/%/-}"

### replacing where nothing matches 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; set -- '' ab '' ba; for p in '?(a)' '*(a)' '@(|a)' '!(a)' '+(a)' '*(a)*' '@(|b)'; do printf '<%s>' "${@/#$p/-}" "${@/%$p/-}" "${@/$p/-}" "${@//$p/-}"; echo; done; x='a b '; echo "[${x/%*( )/}]" "[${x/#*( )/}]" "[${x/%+( )/}]" "[${x/%?( )/_}]"; y='  a'; echo "[${y/#*( )/_}]" "[${y/#+( )/_}]" "[${y/#@(| )/_}]"; z=a.txt; echo "${z/%?(.txt)/.md}" "${z/%@(.txt|)/.md}" "${z/%.@(txt|doc)/}"; z=a; echo "${z/%?(.txt)/.md}" "${z/%@(.txt|)/.md}" "${z/%*(.txt)/.md}" "${z/#?(b)/pre}" "${z/#@(b|)/pre}"

### replacing where nothing matches 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; for w in é aé éa ab; do for p in '!(?)' '@()' '?(b)' '@(|a)' '!(é)' '*!()a' '*!(*)' '+(|é)' '!(a)' '*(b)!(a)' '*!(a)'; do echo "$w $p [${w/#$p/-}] [${w/%$p/-}] [${w/$p/-}] [${w//$p/-}]"; done; done

### replacing where nothing matches 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; x=abc; echo "${x//*(z)/-}" "${x/*(z)/-}" "${x//?(a)/-}" "${x//*(b)/-}" "${x/#*(z)/-}" "${x/%*(z)/-}" "${x//!(b)/-}" "${x//!(*b*)/-}" "${x//@(|b)/-}" "${x//*/-}"; x=; echo "${x//*(z)/-}" "${x/*(z)/-}" "${x//*/-}" "${x/#*/-}"; a=(ab '' c); echo "${a[@]//*(b)/-}"; set -- aXb XX; echo "${@//*(X)/_}"; x='a b'; echo "${x//*( )/}" "${x//+( )/}" "${x//*([[:space:]])/_}"

### replacing where nothing matches, longer characters 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s extglob; for w in ab é aé xx; do for p in '@()' '!(ab)' '@(|é)' '@(é|)' '!(é)' '!(a|é)' '+(é|)' '+()é' '@(|a)@(|é)' '!(x)' '!(*)' '!(xx|é)' '*(é)!(xx)' '@(|[é])' '@(|[!é])' '?(é)@()' '\é' '@(|b)é' '!(xx)*(é)'; do echo "$w $p [${w/%$p/-}]"; done; done

### what a subshell leaves alone 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir p q; printf '#!/bin/sh\necho p\n' > p/zz; printf '#!/bin/sh\necho q\n' > q/zz; chmod +x p/zz q/zz; PATH=$PWD/q:$PATH; (PATH=$PWD/p:$PATH; zz); zz; x=$(PATH=$PWD/p:$PATH; zz); echo $x; zz; true | PATH=$PWD/p:$PATH zz; zz; hash -r; (zz); mv q/zz p/zy; zz 2>/dev/null; echo $?; PATH=$PWD/p:$PATH; zz

### what a subshell leaves alone 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a; (echo b); echo "$_"; echo a; x=$(echo b); echo "$_"; echo a; echo c | cat; echo "$_"; echo a; echo q | { echo r; read z; }; echo "$_"; echo a; (echo 1; echo 2) >/dev/null; echo "$_"; echo a; cat <(echo s) >/dev/null; echo "${_%%[0-9]*}"; echo a; : $(echo t); echo "[$_]"; echo a; true & wait; echo "$_"; f() (echo i); f k; echo "$_"; echo a; (exit 3); echo "$_"; echo a; [[ a = $(echo a) ]]; echo "$_"

### what a subshell leaves alone 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_COMMAND"' ERR; (false); (echo a; false); x=$(false); false | false; (true); echo $BASH_COMMAND $(echo $BASH_COMMAND); (echo $BASH_COMMAND); echo $BASH_COMMAND

### what a subshell leaves alone 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare b$(echo 1)=2 c=(1 $(echo 2)) d$(echo 3)=(4); echo ${c[@]} $b1; export k$(echo 1)=$(echo 5) l=$(echo 6); echo $k1 $l; f() { local x$(echo 9)=1 y=(3 $(echo 4)); echo $x9 ${y[@]}; }; f; declare -a z=($(echo 1; echo 2) [5]=$(echo 3)) w=$(echo 4); echo ${!z[@]} $w

### what a subshell leaves alone 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir p q; printf '#!/bin/sh\necho p\n' > p/zz; printf '#!/bin/sh\necho q\n' > q/zz; chmod +x p/zz q/zz; PATH=$PWD/q:$PATH; echo 1; true | PATH=$PWD/p:$PATH zz; echo 2; zz; echo 3; PATH=$PWD/p:$PATH zz; echo 4; zz; echo 5; hash -r; zz; echo 6; (PATH=$PWD/p:$PATH zz; zz); zz; echo 7; x=$(PATH=$PWD/p:$PATH zz; zz); echo $x; zz

### what a subshell leaves alone 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
n() { ls /proc/self/fd | wc -l; }; n; /bin/echo hi {v}>o; n; (: {v}>o1; echo x >&$v; n); n; cat o1; x=$(: {w}>o2; echo y >&$w; n); echo $x; n; true | : {z}>o3; n; f() (: {q}<a; read l <&$q; echo $l); f; n; /bin/cat {r}<b <&$r; n; for i in 1 2 3; do (: {s}<a); done; n; (exec {t}<a; n); n; ls b {u}>&1 | cat; n

### what a subshell leaves alone 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
s() { echo $((SECONDS >= 500 && SECONDS < 600)); }; SECONDS=500; (SECONDS=9; echo $SECONDS); s; x=$(SECONDS=5; echo $SECONDS); echo $x; s; true | SECONDS=7; s; (unset SECONDS); s; f() { local SECONDS=3; (SECONDS=4); echo $((SECONDS < 100)); }; f; s

### what a subshell leaves alone 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(x=${u?no}) 2>/dev/null; echo $((1/0)) 2>/dev/null; echo on; (set -u; echo $nope) 2>/dev/null; echo ${v?why} 2>/dev/null; echo end

### what a subshell leaves alone 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(echo $((1/0))) 2>/dev/null; readonly r=1; r=2; echo on $?; (r=3) 2>/dev/null; set -e; (readonly q=1; q=2; echo in) || echo caught; x=$( (r=4); echo k ) 2>/dev/null; echo last

### what a subshell leaves alone 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
e() { env | grep '^x='; echo "$1 $?"; }; export x=3; /bin/true; declare -a x; e a; unset x; export x=3; /bin/true; x=(1 2); e b; unset x; export x=3; /bin/true; x[1]=2; e c; unset x; export x=3; /bin/true; x+=(4); e d; unset x; export x=3; /bin/true; read -a x <<< 'a b'; e e; unset x; export x=3; /bin/true; mapfile x < a; e f; unset x; export x=3; /bin/true; declare -A x; e g; unset x; export x=3; /bin/true; printf -v x[2] 5; e h; unset x; export x=3; /bin/true; read x[1] <<< q; e i; unset x; export x=3; /bin/true; ((x[1]=4)); e j; unset x; export x=3; /bin/true; : ${x[1]:=9}; e k

### what a subshell leaves alone 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export e=1; a=(1 2); export a; env | grep ^a=; a=7; env | grep ^a=; unset a; a=8; env | grep ^a=; f() { export g=1; unset g; env | grep ^g=; }; f; set -a; b=1; env | grep ^b=; c=(1); env | grep ^c=; set +a; b=2; env | grep ^b=; f() { echo; }; export -f f; env | grep -c 'BASH_FUNC_f'; unset -f f; env | grep -c 'BASH_FUNC_f'; HOME=/x env | grep ^HOME; env -i /usr/bin/env; e=5 x=6 env | grep '^[ex]='; env | grep '^[ex]='

### what a subshell leaves alone 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "$0"; BASH_ARGV0=n sh -c 'echo i'; echo "$0"; (BASH_ARGV0=n sh -c 'echo i'; echo "$0"); echo "$0"; BASH_ARGV0=n :; echo "$0"; f() { echo "$0"; }; BASH_ARGV0=m f; echo "$0"; BASH_ARGV0=k; echo "$0"; BASH_ARGV0=n /bin/true; echo "$0"; x=$(BASH_ARGV0=n /bin/true; echo "$0"); echo "$x $0"; (BASH_ARGV0=z; echo "$0"); echo "$0"; unset BASH_ARGV0; echo "$0"; f() { local BASH_ARGV0=l; echo "$0"; }; f; echo "$0"

### what a subshell leaves alone 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
s() { echo $((SECONDS >= 500 && SECONDS < 600)); }; SECONDS=500; SECONDS=9 :; s; SECONDS=9 /bin/true; s; f() { local SECONDS; echo "[$SECONDS]"; }; f; s; f() { local SECONDS=50; echo $((SECONDS < 100)); }; f; s; f() { echo $((SECONDS < 100)); }; SECONDS=70 f; s; (unset SECONDS; echo "[$SECONDS]"); s; unset SECONDS; echo "[$SECONDS]"

### what a subshell leaves alone 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -- -a -b -c; getopts abc o; OPTIND=1 :; getopts abc o; echo $o $OPTIND; OPTIND=1 /bin/true; getopts abc o; echo $o $OPTIND; OPTIND=1; f() { local OPTIND; getopts abc o -b; echo $o $OPTIND; }; f; getopts abc o; echo $o $OPTIND; (getopts abc o; echo $o); getopts abc o; echo $o $OPTIND; f() { local OPTIND=1; getopts xy o -x; echo $o; }; f; getopts abc o; echo $o $OPTIND; x=$(OPTIND=1; getopts abc o; echo $o); echo $x $OPTIND

### what a subshell leaves alone 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
IFS=: :; x='a b:c'; echo $x; IFS=: /bin/true; echo $x; f() { local IFS=:; echo $x; }; f; echo $x; IFS=: f; echo $x; (IFS=:; echo $x); echo $x; IFS=: read p q <<< $x; echo "$p,$q" $x; LC_ALL=C /bin/true; echo ${#x}; y=é; LC_ALL=C :; echo ${#y}; f() { local LC_ALL=C; echo ${#y}; }; f; echo ${#y}; (LC_ALL=C; echo ${#y}); echo ${#y}; LC_ALL=C f; echo ${#y}; LANG=C; echo ${#y}

### what a subshell leaves alone 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local PATH=/nope; ls 2>/dev/null; echo $?; }; f; ls | head -1; PATH=/nope ls 2>/dev/null; echo $?; ls | head -1; (PATH=/nope; ls 2>/dev/null; echo $?); ls | head -1; GLOBIGNORE='a' :; echo *; shopt dotglob; f() { local GLOBIGNORE=a; echo *; }; f; echo *; shopt dotglob; (GLOBIGNORE=a; echo *); echo *; shopt dotglob; POSIXLY_CORRECT=1 :; shopt -o posix; f() { local POSIXLY_CORRECT=1; shopt -o posix; }; f; shopt -o posix; (POSIXLY_CORRECT=1; shopt -o posix); shopt -o posix

### what a subshell leaves alone 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(sh -c 'echo $SHLVL' $(echo)); (sh -c 'echo $SHLVL'); (sh -c 'echo $SHLVL' $(:) "$(echo b)"); x=$(sh -c 'echo $SHLVL' $(echo)); echo $x; echo a | sh -c 'echo $SHLVL' $(echo); (:; sh -c 'echo $SHLVL' $(echo a | cat)); (sh -c 'echo $SHLVL' $(echo); echo); sh -c 'echo $SHLVL' $(echo); (env -i /bin/sh -c 'echo $SHLVL' `echo`); (sh -c 'echo $SHLVL' <(:) $(echo)); (x=$(echo) sh -c 'echo $SHLVL'); bash -c 'sh -c "echo \$SHLVL" $(echo)'; bash -c 'sh -c "echo \$SHLVL"'

### a reference takes only a name 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; declare -n n; n=$(echo 'a b'); echo "$? ${#n}"

### a reference takes only a name 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; n='a b'; echo "$?"

### a reference takes only a name 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
y='a b'; declare -n n; n=$y; echo "$?"

### a reference takes only a name 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; n=$(echo x); echo "$? $n"; x=5; echo "$n"; n=6; echo $x; declare -p n

### a reference takes only a name 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -n r; r=$(echo 'a b'); echo "in $?"; }; f; echo "out $?"

### a reference takes only a name 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -n r; r=$1; echo "in $?"; }; f 'a b'; echo "out $?"

### a reference takes only a name 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; n=1a || echo or; echo on; if n=2b; then echo yes; else echo no; fi; echo end

### a reference takes only a name 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; n=; echo "$?"; n=$(:); echo "$?"; n=x; echo "$?"; declare -p n; x=1; echo $n

### a reference takes only a name 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; n=a[1]; echo "$?"; a=(1 2); echo $n; n=7; echo ${a[@]}; declare -n m; m=a[; echo "$?"

### a reference takes only a name 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; read n <<< 'a b'; echo "$?"; read n <<< x; echo "$?"; declare -p n

### a reference takes only a name 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; printf -v n %s 'a b'; echo "$?"; printf -v n %s x; echo "$?"; declare -p n

### a reference takes only a name 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; for n in 'a b' x; do echo "i $?"; done; echo "$?"; declare -p n

### a reference takes only a name 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; n+=x; echo "$?"; declare -p n; declare -n m; m+='a b'; echo "$?"

### a reference takes only a name 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; (n='a b'; echo in); echo "$?"; x=$(n='a b'; echo in); echo "$? $x"; true | n='a b'; echo "$?"; n='a b' & wait $!; echo "$?"

### a reference takes only a name 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; n='a b' true; echo "$?"; n='a b' /bin/true; echo "$?"; n='a b' :; echo "$?"; f() { echo f; }; n='a b' f; echo "$?"; n=x eval 'echo e'; echo "$?"

### a reference takes only a name 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; ((n=5)); echo "$?"; let n=5; echo "$?"; declare -p n; getopts a n -a; echo "$?"; declare -p n; mapfile -t n <<< q; echo "$?"

### a reference takes only a name 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; declare -n n; n='a b'; echo on

### a reference takes only a name 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; declare -n n; n='a b'; echo on

### a reference takes only a name 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; eval "n='a b'; echo in"; echo "out $?"; . /dev/stdin <<< "n='a b'; echo in"; echo "out $?"

### a reference takes only a name 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; a=1 n='a b' b=2; echo "$? $a $b"; export n='a b'; echo "$?"; readonly n='a b'; echo "$?"; declare n='a b'; echo "$?"; declare -n n='a b'; echo "$?"; f() { local n='a b'; echo "$? $n"; }; f

### a reference takes only a name 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo err' ERR; trap 'echo exit $?' EXIT; declare -n n; n='a b'; echo on

### a reference takes only a name 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; n=$(printf '%070000d' 0); echo "$?"; n=$(printf 'a%070000d' 0); echo "$? ${#n}"

### a reference takes only a name 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n
n='a b'; echo same
echo next $?
f() { n='a b'; echo in; }
f; echo same
echo after $?

### a reference takes only a name 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n
x=$(n='a b'; echo in
echo in2)
echo "$? $x"
eval "n='a b'
echo e2"
echo "$?"
(n=1
echo s2)
echo $?
a=1 n='a b'
echo "$? $a"

### a reference takes only a name 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; for i in 1 2; do n="$i"; echo in; done; echo out
echo next $?

### a reference takes only a name 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; trap 'echo t; n="a b"; echo t2' EXIT; echo x

### a reference takes only a name 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; n='a b' > o; ls; echo $?

### a reference takes only a name 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; ((n=5)); declare -p n; echo $((n=6)); declare -p n; let n=7; x[n=8]=1; declare -p n; echo $?

### a reference takes only a name 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; for n in 'a b'; do echo in; done; echo $?

### a reference takes only a name 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; getopts 'a:' n -a 'x'; echo $?; getopts ab n -b; declare -p n; select n in x; do echo $n; break; done <<< 1; echo $?

### a reference takes only a name 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n; read a n <<< 'x y z'; echo $? $a; mapfile -t n < a; echo $?; read -a n <<< 'a b'; echo $?; declare -p n

### a reference takes only a name 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n n=x; x=1; n='a b'; echo $x; unset -n n; declare -n n; n='x y' 2>/dev/null; echo no

### ends of scripts and subshells 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
v=((
rm -f a; echo ran

### ends of scripts and subshells 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=((
rm -f a; echo ran

### ends of scripts and subshells 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; eval 'v=(('; rm -f a; echo ran $?

### ends of scripts and subshells 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
eval 'v=(('
rm -f a; echo ran $?

### ends of scripts and subshells 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
v=(1 (2)
rm -f a; echo ran $?

### ends of scripts and subshells 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
v=(a;b)
rm -f a; echo ran $?

### ends of scripts and subshells 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
v=(a|b)
rm -f a; echo ran $?

### ends of scripts and subshells 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
v=(a &)
rm -f a; echo ran $?

### ends of scripts and subshells 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
declare v=((
rm -f a; echo ran $?

### ends of scripts and subshells 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
v+=((1))
rm -f a; echo ran $?

### ends of scripts and subshells 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
v=(<a)
rm -f a; echo ran $?

### ends of scripts and subshells 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
. ./nosuch; rm -f a; echo ran $?

### ends of scripts and subshells 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
echo 'v=((' > bad; . ./bad
rm -f a; echo ran $?

### ends of scripts and subshells 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
x=$(eval 'v=(('; echo in); echo "$? $x"
(eval 'v=(('; echo in2); echo $?

### ends of scripts and subshells 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
v=((
rm -f a; echo ran
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### ends of scripts and subshells 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat > s <<'END_OF_S'
v=(a;b)
rm -f a; echo ran
END_OF_S
(exec -a sh "$BASH" s); echo "= $?"; ls

### ends of scripts and subshells 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=(a;b)
rm -f a; echo ran $?

### ends of scripts and subshells 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=(a;b); echo same
echo next $?

### ends of scripts and subshells 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'v=(a;b)'; echo same $?
echo next $?

### ends of scripts and subshells 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { v=(a;b); }
rm -f a; echo ran $?

### ends of scripts and subshells 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
for i in 1; do v=((; done
rm -f a; echo ran $?

### ends of scripts and subshells 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
echo )
rm -f a; echo ran $?

### ends of scripts and subshells 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo exit $?' EXIT
v=((
rm -f a

### ends of scripts and subshells 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e
v=((
rm -f a; echo ran $?

### ends of scripts and subshells 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(kill $$; echo x >made)

### ends of scripts and subshells 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(kill $$; echo x >made)

### ends of scripts and subshells 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a | { kill $$; echo x >made; }

### ends of scripts and subshells 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a | { kill $$; echo x >made; } | cat

### ends of scripts and subshells 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
die() { kill $$; rm -f a; exit 1; }; (die)

### ends of scripts and subshells 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
die() { kill $$; rm -f a; exit 1; }; x=$(die); echo no

### ends of scripts and subshells 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
die() { kill $$; rm -f a; exit 1; }; die; echo no

### ends of scripts and subshells 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
die() { kill -TERM $$; rm -f a; exit 1; }; echo b | die; echo no

### ends of scripts and subshells 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(kill -HUP $$; echo x >made); echo on

### ends of scripts and subshells 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(kill -KILL $$; echo x >made); echo on

### ends of scripts and subshells 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(kill -PIPE $$; echo x >made); echo on

### ends of scripts and subshells 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(kill -USR1 $$; echo x >made); echo on

### ends of scripts and subshells 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' TERM; (kill $$; echo x >made); echo on

### ends of scripts and subshells 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' TERM; (kill $$; echo x >made); echo on

### ends of scripts and subshells 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' EXIT; (kill $$; echo x >made); echo on

### ends of scripts and subshells 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( (kill $$; echo x >made); echo y >made2); echo on

### ends of scripts and subshells 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(kill $$; /bin/echo x >made); echo on

### ends of scripts and subshells 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(kill $$; sleep .1; echo x >made); echo on

### ends of scripts and subshells 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(kill $BASHPID; echo x >made); echo on $?

### ends of scripts and subshells 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(kill 0; echo x >made); echo on

### ends of scripts and subshells 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( command kill $$; echo x >made); echo on

### ends of scripts and subshells 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( builtin kill $$ || echo no; echo x >made); echo on

### ends of scripts and subshells 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( kill -s TERM $$ && echo x >made); echo on

### ends of scripts and subshells 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( kill -- $$; echo x >made); echo on

### ends of scripts and subshells 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( kill $$ $$; echo x >made); echo on

### ends of scripts and subshells 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( /bin/kill $$; echo x >made); echo on

### ends of scripts and subshells 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( sh -c 'kill $PPID'; echo x >made); echo on $?

### ends of scripts and subshells 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( kill -0 $$; echo x >made); echo on

### ends of scripts and subshells 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() ( kill $$; echo x >made ); f; echo on

### ends of scripts and subshells 55
mkdir dir; for f in a b dir/x; do echo $f > $f; done
y=$( ( kill $$; echo x >made ); echo z > made2 ); echo on

### ends of scripts and subshells 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(kill $$; echo x >made); echo on

### ends of scripts and subshells 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ kill $$; echo x >made; } & wait; echo on

### ends of scripts and subshells 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(p=$$; kill $p; echo x >made); echo on

### ends of scripts and subshells 59
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( kill %1 $$ 2>/dev/null; echo x >made); echo on

### ends of scripts and subshells 60
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( (( 1 )) && kill $$; echo x >made) > o; echo on

### ends of scripts and subshells 61
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "$(kill $$; echo x >made)" a; echo on

### ends of scripts and subshells 62
mkdir dir; for f in a b dir/x; do echo $f > $f; done
if (kill $$; echo x >made); then echo on; fi

### ends of scripts and subshells 63
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(trap 'echo in; echo q >made2' TERM; kill $$; echo x >made); echo on

### ends of scripts and subshells 64
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; (kill $$; echo x >made); echo on

### ends of scripts and subshells 65
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo err$?' ERR; q(){ :;}; ( q ) && ( nosuch ) 2>/dev/null; echo $?

### ends of scripts and subshells 66
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo err$?' ERR; q() { :; }; ( q ) && ( nosuch ) 2>/dev/null; ( nosuch ) 2>/dev/null; ( false ); (true) && (false); q && (false); { q; } && ( exit 3 ); (q; exit 4); (q) && (q; exit 5)

### ends of scripts and subshells 67
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo err$?' ERR; q(){ :;}; q && ( nosuch ) 2>/dev/null; ( q ) ; ( nosuch ) 2>/dev/null; ( q ) && ( exit 2 ); ( q ) && ( q; false ); ( q ) || ( false ); ( ! q ) && ( false ); ( q ) && { false; }; if ( q ); then ( false ); fi; while ( q ); do ( false ); break; done; ( q ) && ( ( false ) )

### ends of scripts and subshells 68
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e$? $BASH_SUBSHELL >&2' ERR; echo A >&2; x=$(nosuch); echo B >&2; x=$(/bin/false); echo C >&2; x=$(:; nosuch); echo D >&2; x=$(:; /bin/false); echo E >&2; true | nosuch; echo F >&2; true | /bin/false; echo G >&2; nosuch | cat; echo H >&2; true | { nosuch; }; echo I >&2; true | { /bin/false; }; echo J >&2; f() { nosuch; }; f; echo K >&2; (f); echo L >&2; g() { /bin/false; }; (g); echo M >&2; x=$(g); echo N >&2; true | g; echo O >&2; h() ( nosuch ); h; echo P >&2; h() ( /bin/false ); h; echo Q >&2; nosuch & wait $!; echo R >&2; { nosuch; } & wait $!

### ends of scripts and subshells 69
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e$? $BASH_SUBSHELL' ERR; q() { :; }; echo A; ( q ) && ( nosuch ) 2>/dev/null; echo B; ( q ) && ( /bin/false ); echo C; q && ( nosuch ) 2>/dev/null; echo D; ( nosuch >/dev/null ) 2>/dev/null; echo E; ( /bin/false >/dev/null ); echo F; ( x=1 nosuch ) 2>/dev/null; echo G; ( x=1 /bin/false ); echo H; ( ./nope ) 2>/dev/null; echo I; ( ./a ) 2>/dev/null; echo J; ( /bin/sh -c 'exit 3' ); echo K; ( eval nosuch ) 2>/dev/null; echo L; ( eval /bin/false ); echo M; ( command nosuch ) 2>/dev/null; echo N; ( command /bin/false ); echo O; ( exec nosuch ) 2>/dev/null

### ends of scripts and subshells 70
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e$? $BASH_SUBSHELL' ERR; ( trap 'echo in$?' ERR; nosuch ) 2>/dev/null; ( trap 'echo in$?' ERR; /bin/false ); ( trap 'echo x' EXIT; nosuch ) 2>/dev/null; set -E; ( trap 'echo x' EXIT; nosuch ) 2>/dev/null; ( trap 'echo x' EXIT; /bin/false ); (trap - ERR; nosuch) 2>/dev/null

### errors that end a script 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; f() { eval 'r=2'; echo in; }; f || echo or; echo on

### errors that end a script 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; f() { eval 'r=2'; echo in; }; if f; then echo y; fi; echo on

### errors that end a script 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; f() { eval 'r=2' || echo x; echo in; }; f || echo or; echo on

### errors that end a script 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; f() { eval 'r=2'; echo in; }; f; echo on

### errors that end a script 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; f() { r=2; echo in; }; eval f || echo or; echo on

### errors that end a script 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; eval 'f() { r=2; echo in; }; f' || echo or; echo on

### errors that end a script 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly r=1; f() { eval 'r=2'; echo in $?; }; f; echo on

### errors that end a script 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; echo 'r=2; echo d' > t; . ./t || echo or; f() { . ./t; echo in; }; f || echo or2; echo on

### errors that end a script 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo tr $?' EXIT
v=((
echo on $?

### errors that end a script 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo tr $?' ERR
v=((
echo on $?

### errors that end a script 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo tr $?' USR1
v=((
echo on $?

### errors that end a script 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo tr $?' EXIT
set -Z
echo on $?

### errors that end a script 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo tr $?' ERR
set -Z
echo on $?

### errors that end a script 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo tr $?' ERR
. ./nosuch
echo on $?

### errors that end a script 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo tr $?' ERR
export 1x
echo on $?

### errors that end a script 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo tr $?' ERR
readonly r=1; r=2
echo on $?

### errors that end a script 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo tr $?' ERR
echo ${u:?}
echo on $?

### errors that end a script 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap : ERR; f() { set -Z; echo in; }; f
echo on $?

### errors that end a script 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap : ERR
if set -Z; then :; fi
echo on $?

### errors that end a script 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap : ERR
: < nosuch
echo on $?

### errors that end a script 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap : ERR
eval 'fi'
echo on $?

### errors that end a script 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap : ERR
unset -Z || echo or
echo on $?

### errors that end a script 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap : DEBUG
v=((
echo on $?

### errors that end a script 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=((
echo on $?

### errors that end a script 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; eval 'r=2' || echo or; echo on

### errors that end a script 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; r=2 || echo or; echo on

### errors that end a script 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; f() { r=2; echo in; }; f || echo or; echo on

### errors that end a script 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; if eval 'r=2; echo in'; then echo y; else echo n; fi; echo on

### errors that end a script 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; eval 'eval "r=2"' || echo or; echo on

### errors that end a script 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; f() { eval 'r=2'; echo in; }; f || echo or; echo on

### errors that end a script 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; command export r=2 || echo or; export r=2 || echo or2; declare r=2 || echo or3; (r=2) || echo or4; echo on

### errors that end a script 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; readonly r=1; ! eval 'r=2'; echo on; while eval 'r=2'; do :; done; echo on2; eval 'r=2' && echo a; echo on3

### errors that end a script 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; for i in 1 2; do break 0; done; echo on $?

### errors that end a script 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; for i in 1 2; do break 0 || echo or; echo in; done; echo on $?

### errors that end a script 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for i in 1 2; do break 0; echo in; done; echo on $?; for i in 1 2; do continue 0; echo in; done; echo on $?; while :; do break -1; echo in; done; echo $?

### errors that end a script 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; f() { echo ${1:=x}; echo in; }; f; echo on

### errors that end a script 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; echo ${1:=x}; echo on

### errors that end a script 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; f() { echo ${1:=x}; echo in; }; f || echo or; echo on

### errors that end a script 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo ${1:=x}; echo in; }; f; echo same
echo on $?

### variables that hide a caller's 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
mkdir keep tmpdir; : > keep/important; : > tmpdir/junk; clean() { local dir=$1; rm -rf "./$dir"; }; work() { local -r dir=keep; clean tmpdir; echo $dir; }; work; ls

### variables that hide a caller's 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
o() { local -r x=1; i; echo "o $x"; }; i() { local x; echo "[${x-u}] $?"; x=2; echo $x; }; o; echo ${x-u}; i() { declare x=3; echo $x; x=4; echo $x; }; o; i() { typeset x=3; echo $x; }; o; i() { local x=2; x=3; unset x; echo "[${x-u}]"; }; o; i() { local x=2; j; }; j() { local x=5; echo $x; x=6; echo $x; }; o

### variables that hide a caller's 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
o() { local x=1; readonly x; i; echo "o $x"; }; i() { local x=2; echo $x; x=3; echo $x; }; o; echo ${x-u}; o() { declare -r x=1; i; echo "o $x"; }; o; o() { local x; readonly x=1; i; echo "o $x"; }; o; o() { typeset -r x=1; i; echo "o $x"; }; o; o() { readonly x=1; i; echo "o $x"; }; o; echo "g $x"; i

### variables that hide a caller's 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
o() { local -r x=1; i; echo "o $x"; }; i() { local -a x=(7 8); echo ${x[@]}; x[0]=9; echo ${x[@]}; }; o; i() { local -A x=([k]=v); echo ${x[k]}; }; o; i() { local -i x=1+1; echo $x; }; o; i() { y=5; local -n x=y; echo $x; x=6; echo $y; }; o; i() { local -r x=2; echo $x; }; o; i() { local -x x=2; env | grep ^x=; }; o; i() { local -u x=ab; echo $x; }; o; i() { local +r x=2; echo $x; }; o

### variables that hide a caller's 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
o() { local -r x=1; i; echo "o $x"; }; i() { x=2; echo in; }; o; echo on $?; i() { unset x; echo "u $? ${x-u}"; }; o; i() { export x; env | grep ^x=; }; o; i() { readonly x=3; echo $?; }; o; i() { for x in 1 2; do echo $x; done; echo after; }; o; echo on $?; i() { read x <<< q; echo "$? $x"; }; o; i() { declare -g x=9; echo "$? $x"; }; o; echo ${x-u}

### variables that hide a caller's 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
o() { local -r x=1; x=2 i; echo "o $x"; }; i() { echo "i $x"; x=3; echo $x; local x; echo "[$x]"; }; o; o() { local -r x=1; x=2 sh -c 'echo $x'; echo $?; x=2 :; echo "o $x"; x=2 eval 'echo $x'; }; o; echo on $?

### variables that hide a caller's 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly x=0; i() { local x; echo "$? $x"; x=1; echo in; }; i; echo on; i() { local x=2; echo "$? $x"; }; i; o() { local x=1; i; echo $?; }; o; o() { local -r x=1; i; }; o; (i); echo $(i)

### variables that hide a caller's 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
o() { local -r x=1; (i); echo "o $x"; y=$(i); echo "$y $x"; i | cat; echo "o $x"; i & wait; echo $x; }; i() { local x=2; echo $x; x=3; echo $x; }; o; o() { local -r x=1; (local x=2; echo $x); (x=2; echo in); echo $x; }; o; echo ${x-u}

### variables that hide a caller's 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
o() { local -r x=1; trap 'i' USR1; kill -USR1 $$; echo "o $x"; trap - USR1; }; i() { local x=2; echo $x; }; o; o() { local -r x=1; trap 'local x=5; echo $x' DEBUG; :; trap - DEBUG; echo $x; }; o; trap 'i' EXIT; o() { local -r x=1; exit; }; o

### variables that hide a caller's 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
o() { local -r x=1; local x; echo $?; local x=2; echo "$? $x"; declare x=3; echo "$? $x"; declare -i x; echo "$? $x"; local -r x=1; echo "$? $x"; }; o; echo on; o() { local -r x=1; eval 'local x=2'; echo "$? $x"; }; o; echo 'local x=4; echo "$? $x"' > l; o() { local -r x=1; . ./l; i; }; i() { . ./l; echo $x; }; o

### variables that hide a caller's 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
o() { local -ra x=(1 2); i; echo ${x[@]}; }; i() { local x=5; echo ${x[@]}; x+=(6); echo ${x[@]}; }; o; o() { local -rA x=([k]=1); i; echo ${x[k]}; }; o; o() { local -ri x=5; i() { local x=a; echo $x; }; i; echo $x; }; o; o() { local -rx x=5; i() { local x=6; env | grep ^x=; }; i; env | grep ^x=; }; o; env | grep -c ^x=

### variables that hide a caller's 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
o() { local -r x=1; i; echo "o $x"; }; i() { local x=2; getopts a x -a; echo $x; printf -v x z; echo $x; read x <<< q; echo $x; mapfile -t x < a; echo ${x[@]}; ((x=5)); echo $x; for x in 7; do echo $x; done; unset x; echo ${x-u}; x=8; echo $x; }; o; echo ${x-u}

### variables that hide a caller's 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; o() { local -r x=1; i; echo "o $x"; }; i() { local x=2; echo $x; }; o; set -o posix; o; r() { [ $1 = 0 ] && return 0; local -r n=$1; echo "n $n"; r $((n-1)); echo "back $n"; }; r 3; echo on

### variables that hide a caller's 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s localvar_inherit; o() { local -r x=1; i; echo "o $x"; }; i() { local x; echo "$? $x"; x=2; echo $x; }; o; shopt -u localvar_inherit; shopt -s localvar_unset; i() { local x=2; unset x; echo ${x-u}; x=4; echo $x; }; o; j() { unset x; echo "$? ${x-u}"; }; o() { local -r x=1; j; echo $x; }; o

### variables that hide a caller's 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
o() { local -r x=1; i; echo "o $x"; }; i() { local x=2; local -r x; j; echo "i $x"; }; j() { local x=3; k; echo "j $x"; }; k() { x=4; }; o; echo ${x-u}; i() { local x=2; readonly x; unset x; echo $?; }; o; i() { local x; unset x; unset x; echo "$? ${x-u}"; }; o; f() { local -r PATH=/nope; g; }; g() { local PATH=/usr/bin:/bin; ls a; }; f; ls b; f() { local -r IFS=:; g; }; g() { local IFS=,; set -- a b; echo "$*"; }; f

### variables that hide a caller's 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
GLOBIGNORE='**'; echo $PWD/* | grep -c w/a; echo ./*; echo *; echo */*; echo d*/x; GLOBIGNORE='***'; echo $PWD/* | grep -c w/a; echo ./*; echo */*; GLOBIGNORE='?**'; echo */*; echo ./*; echo *; GLOBIGNORE='*'; echo $PWD/* | grep -c w/a; echo */*; GLOBIGNORE='d**'; echo */*; echo *; GLOBIGNORE='*/**'; echo */*; echo ./*; GLOBIGNORE='**/x'; echo */*; GLOBIGNORE='.**'; echo ./*; GLOBIGNORE='**?'; echo */*; echo *; echo $PWD/* | grep -c w/a; GLOBIGNORE='/**'; echo $PWD/* | grep -c w/a; GLOBIGNORE='**r/x'; echo */*

### functions and their callers' variables 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -r x; }; x=keep f; echo "$x"

### functions and their callers' variables 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -r x=in; }; x=1; x=b f; echo "$x"

### functions and their callers' variables 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { x=new readonly x; }; x=b f; echo "$x"

### functions and their callers' variables 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; f() { unset x; echo "[${x-u}]"; }; x=a x=b f; echo $x; x=a x=b x=c f; f() { unset x; unset x; echo "[${x-u}]"; }; x=a x=b f; echo ${x-u}

### functions and their callers' variables 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { echo in; }; a[0]=v f; echo on

### functions and their callers' variables 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo in; }; a[0]=v f; echo "$? ${a[0]-u}"; a[0]=v :; echo $?; a[0]=v /bin/echo x; echo $?

### functions and their callers' variables 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; a[0]=v :; echo on

### functions and their callers' variables 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; a[0]=v /bin/echo x; echo on

### functions and their callers' variables 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap 'echo r' RETURN; /bin/echo f; }; x=$(f); echo "[$x]"; x=$(f; :); echo "[$x]"; f() { trap 'echo r' RETURN; echo f; }; x=$(f); echo "[$x]"; f() { trap 'echo e' ERR; /bin/false; }; x=$(f); echo "[$x]"; x=$(f; :); echo "[$x]"; f() { trap 'echo e' ERR; false; }; x=$(f); echo "[$x]"; f() { trap 'echo r' RETURN; /bin/echo f; }; (f); f | cat; true | f; f & wait; echo "$(f)"; f() { trap 'echo x' EXIT; /bin/echo f; }; x=$(f); echo "[$x]"

### functions and their callers' variables 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x[$((1/0))]=2; }; eval 'f; echo ev'; echo after $?

### functions and their callers' variables 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x[$((1/0))]=2; echo in; }; f; echo after
echo next $?; eval 'x[$((1/0))]=2; echo ev'; echo a2 $?
f() { x[1/0]=2; echo in; }; eval 'f; echo ev'; echo a3 $?
f() { echo $((1/0)); echo in; }; eval 'f; echo ev'; echo a4 $?
echo 'f; echo ev' > t; . ./t; echo a5 $?
f() { v=$((1/0)); echo in; }; eval 'f; echo ev'; echo a6 $?; f() { v=x; readonly v; v=2; echo in; }; eval 'f; echo ev'; echo a7 $?
f() { echo ${v:?no}; }; v=; (eval 'f; echo ev'; echo a8); echo a9 $?

### functions and their callers' variables 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'trap "echo r \$1 \$#" RETURN; echo in $1' > lib; set -- out; . ./lib inner; echo $1; . ./lib; f() { . ./lib q; echo "f $1"; }; f z; trap - RETURN; echo 'echo $1' > lib2; trap 'echo R $1' RETURN; . ./lib2 inner; . ./lib2

### functions and their callers' variables 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -g x=in; echo "[${x-u}]"; }; f; echo ${x-u}; x=0; f; echo $x; g() { local x=l; f; echo $x; }; g; echo $x; f() { local -gA m=([k]=v); echo "[${m[k]-u}]"; }; f; echo ${m[k]}; f() { local -g y; y=2; }; f; echo ${y-u}; f() { local z=1; local -g z=2; echo $z; }; f; echo $z

### functions and their callers' variables 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -nr r=x; declare -p r; x=1; echo $r; r=2; echo "$? $x"; declare -n r=y; echo $?; unset -n r; echo $?; declare -p r; declare -n s=x; readonly s; declare -p s x; s=3; echo $?

### functions and their callers' variables 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; declare -n r=x; echo "[${r@a}]"; export x; echo "[${r@a}]"; declare -i x; echo "[${r@a}]"; a=(1); declare -n q=a; echo "[${q@a}]" "[${q[0]@a}]"; declare -n u=nope; echo "[${u@a}]"; echo "[${r@A}]" "[${r@Q}]"

### functions and their callers' variables 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -ai a; mapfile -t a <<< $'1+1\n2+2'; declare -p a; read -a a <<< '3+3 4+4'; declare -p a; declare -au b; mapfile -t b <<< ab; declare -p b; read -a b <<< 'x y'; declare -p b; declare -al c; read -a c <<< 'X Y'; declare -p c; declare -i n; read n <<< 1+1; echo $n; declare -u m; read m <<< ab; echo $m; declare -ai d=(1); mapfile -O 1 -t d <<< 5+5; declare -p d

### functions and their callers' variables 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
r=22; f() { declare -n r=2; echo "$? [${r-u}]"; }; f; echo $r; f() { local -n r=2; echo "$? [${r-u}]"; }; f; echo $r; declare -n r=2; echo "$? $r"; f() { local -n q=2; echo "$? [${q-u}]"; declare -p q; }; f

### functions and their callers' variables 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a=("$(declare -p a 2>&1)"); echo "$a"; b=1; b=("$(declare -p b)"); echo "$b"; c=(1 2); c=("$(declare -p c)"); echo "$c"; d+=("$(declare -p d 2>&1)"); echo "$d"; e=(x "${e[@]-u}" "$(echo ${#e[@]})"); echo "${e[@]}"; f() { local g=("$(declare -p g 2>&1)"); echo "$g"; }; f; declare -a h=("$(declare -p h 2>&1)"); echo "$h"; i=("$(declare -p i 2>&1)" "$(declare -p i 2>&1)"); echo "${i[1]}"

### functions and their callers' variables 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; return 3; echo on $?

### functions and their callers' variables 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo e' ERR; return 3; echo on $?

### functions and their callers' variables 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; (return 3; echo in); echo on $?; eval 'return 4; echo ev'; echo on2

### functions and their callers' variables 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
return 3; echo on $?; trap 'echo e' ERR; return 4; echo on $?

### functions and their callers' variables 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { x= eval 'trap "echo e" ERR'; }; f; return 3; echo on

### edges and counts in =~ 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for r in '[.é.]' '[[.é.]]' '[[.a.]]' '[[=é=]a]' '[[=-=]]' '[[.-.]]' '[[=]=]]' '[[=ab=]]' '[[.ab.]]' '[[.space.]]' '[[==]]' '[[.hyphen.]]'; do for s in a é - ']' b ' '; do [[ $s =~ $r ]]; printf %s $?; done; echo " $r"; done

### edges and counts in =~ 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for r in '\bfoo\b' '\b-' '-\b' '\b' '\b(a)\b(.)' '(-)\b(a)' '\B-' '-\B' '\B' '(\b)a' '(a)\b\1' '\ba|b\b' '\b\B' '\<a' 'a\>' '\Bé' 'é\B' '\bé' '(\B|a)' '\b[a-z]+\b' '^\b' '\b$' '^\B' '\B$' '(-)\B\1' '(-)\b\1'; do for s in '' foo ' foo ' 'foo-' '-a' 'a-' '--' é 'é-' '-é' _ 'aa' 'a.b' '- a -'; do [[ $s =~ $r ]]; printf '%s' "$?"; printf '[%s]' "${BASH_REMATCH[@]}"; done; echo " $r"; done

### edges and counts in =~ 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for r in '\x41' '\w' '\W' '\s+' '\S' '\d' '\n' '\t' '\.' '\/' '\-' '\"' '\$' '\A' '\Z' '\`a' "a\\'" '\{' '\}' '\]' '\e' '\Qa\E' '(?:a)' 'a*?' 'a+?' 'a??' 'a{2}?' 'a**' '(?i)a' '(?=a)' 'a|*b' '|a' 'a|' '()' '(|a)' '(*a)' '*a' '+a' '{1}' 'a{,2}' 'a{1' 'a{x}' '{' '}' ')' 'a)' '(a' '[a' 'a\' '^*' '$a' 'a^b' '(^a)' '(a$)' 'a$b' 'x{0}' 'a{256}' 'a{99999}' 'a{2,1}' '[z-a]' '[[:foo:]]' '[[:alpha:]' '[:alpha:]' '[a-]' '[]a]' '[^]a]' '[\d]' '[\n]' '[\]]'; do for s in '' a A d n t aa b x41 '(a)' '{' 'a{1' 'a{x}' ')' '*' '\' ' ' 'ab' 'a^b' 'a$b' '[' ']' ':' l; do [[ $s =~ $r ]]; printf %s $?; done; echo " $r"; done

### edges and counts in =~ 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
s='foo.bar(baz)[1] = "a b" # x'; for r in '([a-z]+)\.([a-z]+)' '\(([^)]*)\)' '\[([0-9]+)\]' '"([^"]*)"' '=[[:space:]]*(.*)$' '#(.*)' '^([^.]+)\.(.*)$' '(a|b)+' '(a(b)?)+' '((a)|b)*' '(a*)+' '(a*)*' '(ba?)*' '([a-z]*)([a-z]*)' '(x*)(o+)' '(.*)(b.*)' 'o{1,2}' '(o)(o)?(x)?'; do [[ $s =~ $r ]]; echo "$? ${#BASH_REMATCH[@]} $(printf '[%s]' "${BASH_REMATCH[@]}") $r"; done

### edges and counts in =~ 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
s=$(printf 'a%.0s' {1..300}); for r in 'a{256}' '^a{300}$' '^a{301}' '^.{256,}$' '^.{10,280}$' '^.{10,300}$' '^(a){300}$' '^(a|b){256}(a)' '(ab){256}' '^[a-z]{290,310}$' '^a{256}{1}' 'a{0,256}' '^(a{2}){150}$' '(a)(a{270})(a)'; do [[ $s =~ $r ]]; echo "$? ${#BASH_REMATCH[@]} ${#BASH_REMATCH[0]} ${#BASH_REMATCH[1]} ${#BASH_REMATCH[2]} ${#BASH_REMATCH[3]} $r"; done

### edges and counts in =~ 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for n in 255 256 257 1000; do s=$(printf 'x%.0s' $(seq $n)); [[ $s =~ ^.{256,}$ ]]; printf %s $?; [[ $s =~ ^.{1,256}$ ]]; printf %s $?; [[ $s =~ ^[[:alnum:]]{257}$ ]]; printf %s $?; [[ $s =~ ^x{1000}$ ]]; echo $?; done

### edges and counts in =~ 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
s=aaaa; for r in 'a{4}' '(a{256}|a)' '(a|b{256})(a)' '(x{256})?(a)(a)' '(a){0,300}(a)'; do [[ $s =~ $r ]]; echo "$? $(printf '[%s]' "${BASH_REMATCH[@]}") $r"; done

### edges and counts in =~ 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
s='- foo, bar -'; for r in '\bfoo\b' '\b[a-z]+\b' '\B-' '(\b[a-z]+\b[, ]*)+' '\bbar\b.*' '(^|\b)(foo)' '[a-z]+\b' ',\B' ' \b' '\b,' '(\bfoo\b|\bbar\b)' '^\W*\b(.*)\b\W*$'; do [[ $s =~ $r ]]; echo "$? $(printf '[%s]' "${BASH_REMATCH[@]}") $r"; done

### edges and counts in =~ 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s nocasematch; s=' Foo-Bar '; for r in '\bfoo\b' '\bbar\b' '\bfoo-bar\b' '\Boo\b' '(\w+)\b.\b(\w+)' '\b\w' '\w\b' '\B\w'; do [[ $s =~ $r ]]; echo "$? $(printf '[%s]' "${BASH_REMATCH[@]}") $r"; done

### edges and counts in =~ 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
for s in foo ' foo' 'x foo' xfoo 'foo ' ''; do for r in '(^|\b)foo' '(^|\<)foo' '(^|)foo' '(^|[^a-z])foo' 'foo(\b|$)' 'foo($|\b)' 'foo(\>|$|[0-9])' '(^| |\b)foo($| |\b)' '^|$' '(^|$)' '((^|\b)f|\bx)oo' '(|^)foo' '(\b|\B)o' '^(\b|x)' '($|^)' '(^|\b)(^|\b)foo'; do [[ $s =~ $r ]]; printf "$?%s" "$(printf '[%s]' "${BASH_REMATCH[@]}")"; done; echo; done

### edges and counts in =~ 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
s='set -e; rm -rf /x'; for r in '(^|\b)rm(\b|$)' '(^|;|\b)[[:space:]]*rm' '(\b|_)rm\b' '(^|\s)-(e|\w+)(\s|$)'; do [[ $s =~ $r ]]; echo "$? $(printf '[%s]' "${BASH_REMATCH[@]}")"; done

### lists without anything in them 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
IFS=; a=('' ''); x=${a[*]:-y}; echo "[$x]"; a=(''); x=${a[*]:-y}; echo "[$x]"; a=(); x=${a[*]:-y}; echo "[$x]"; x=${a[*]:+y}; echo "[$x]"; a=('' ''); x=${a[*]:+y}; echo "[$x]"; a=(''); x=${a[*]:+y}; echo "[$x]"

### lists without anything in them 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
IFS=; set -- '' ''; x=${*:-y}; echo "[$x]"; set -- ''; x=${*:-y}; echo "[$x]"; x=${*:+y}; echo "[$x]"; set --; x=${*:-y}; echo "[$x]"; set -- '' '' ''; x=${*:-y}; echo "[$x]"; x=${*:+y}; echo "[$x]"

### lists without anything in them 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
IFS=; a=('' ''); x="${a[*]:-y}"; echo "[$x]"; a=(''); x="${a[*]:-y}"; echo "[$x]"; case ${a[*]:-y} in y) echo y;; *) echo n;; esac; [[ ${a[*]:-y} == y ]]; echo $?; set -- '' ''; case ${*:-y} in y) echo y;; *) echo n;; esac; [[ ${*:-y} == y ]]; echo $?; [[ -n ${*:-y} ]]; echo $?

### lists without anything in them 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
IFS=; set -- '' ''; x=${@:-y}; echo "[$x]"; x="${@:-y}"; echo "[$x]"; a=('' ''); x=${a[@]:-y}; echo "[$x]"; x="${a[@]:-y}"; echo "[$x]"; a=(''); x=${a[@]:-y}; echo "[$x]"; x=${a[*]:=y} 2>&1; echo "[$x]"; (x=${a[*]:?y}; echo "[$x]") 2>&1; (set -- '' ''; x=${*:?y}; echo "[$x]") 2>&1

### the end of a killed subshell 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( sh -c 'kill -9 $$' ); echo $?

### the end of a killed subshell 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( ( sh -c 'kill -9 $$' ) ); echo $?

### the end of a killed subshell 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( echo a; sh -c 'kill -9 $$' ); echo $?

### the end of a killed subshell 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( trap 'echo e' EXIT; sh -c 'kill -9 $$' ); echo $?

### the end of a killed subshell 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( if :; then sh -c 'kill -9 $$'; fi ); echo $?

### the end of a killed subshell 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { sh -c 'kill -9 $$'; }; ( f ); echo $?

### the end of a killed subshell 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( : && sh -c 'kill -9 $$' ); echo $?

### the end of a killed subshell 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( { sh -c 'kill -9 $$'; } ); echo $?

### the end of a killed subshell 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( sh -c 'kill -9 $$' >/dev/null ); echo $?; ( sh -c 'kill -15 $$' ) >/dev/null; echo $?

### the end of a killed subshell 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(
  echo a
  sh -c 'kill -9 $$'
)
echo $?

### the end of a killed subshell 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( ! sh -c 'kill -9 $$' ); echo $?; ( sh -c 'kill -9 $$' || echo n ); echo $?

### the end of a killed subshell 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=$(sh -c 'kill -9 $$'); echo $?; x=$(echo; sh -c 'kill -9 $$'); echo $?; x=$( (sh -c 'kill -9 $$') ); echo $?

### the end of a killed subshell 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( exec sh -c 'kill -9 $$' ); echo $?; ( command sh -c 'kill -9 $$' ); echo $?

### the end of a killed subshell 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; ( sh -c 'kill -9 $$' ); echo $?; trap - ERR; trap : USR1; ( sh -c 'kill -9 $$' ); echo $?

### the end of a killed subshell 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( sh -c 'kill -9 $$' ) || echo no; if ( sh -c 'kill -9 $$' ); then :; fi; ! ( sh -c 'kill -9 $$' ); echo $?

### the end of a killed subshell 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( for i in 1; do sh -c 'kill -9 $$'; done ); echo $?; ( eval "sh -c 'kill -9 \$\$'" ); echo $?

### the end of a killed subshell 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( kill -9 $BASHPID ); echo $?; ( echo a; kill -11 $BASHPID ); echo $?

### the end of a killed subshell 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
( v=1 sh -c 'kill -9 $$' ); echo $?; ( sh -c 'kill -9 $$' <<E
a
E
); echo $?

### traps in the background and wait -n 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap -p & wait

### traps in the background and wait -n 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo i' INT; trap -p & wait

### traps in the background and wait -n 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' INT; trap -p & wait

### traps in the background and wait -n 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo i' INT; trap - INT; trap -p & wait

### traps in the background and wait -n 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(trap -p) & wait

### traps in the background and wait -n 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ trap -p; trap 'echo q' TERM; trap -p; } & wait

### traps in the background and wait -n 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo x' EXIT; trap -p & wait

### traps in the background and wait -n 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ trap 'echo q' INT; trap -p; trap - INT; trap -p; } & wait

### traps in the background and wait -n 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ trap 'echo q' QUIT; trap -p; trap - QUIT; trap -p; } & wait

### traps in the background and wait -n 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' TERM; trap 'echo q' QUIT; trap -p & wait; trap - TERM QUIT; trap -p & wait

### traps in the background and wait -n 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo i' INT; { trap -p INT; trap -p; (trap -p); } & wait

### traps in the background and wait -n 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap -p; }; trap - INT; f & wait; f | cat; echo; { f; } | cat & wait

### traps in the background and wait -n 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo i' INT; trap - INT; f() { trap -p; trap; }; f & wait; bash -c 'trap - INT; trap -p' & wait; bash -c 'trap -p' & wait

### traps in the background and wait -n 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -m; trap - INT; trap -p & wait

### traps in the background and wait -n 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo u' USR1; { trap -p; } & wait; { trap : USR2; trap -p; } & wait

### traps in the background and wait -n 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (exit 4) & wait -n $!; echo $?; wait -n $!; echo $?; } 2>/dev/null

### traps in the background and wait -n 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exit 4) & p=$!; wait $p; echo $?; wait -n $p; echo $?; wait $p; echo $?

### traps in the background and wait -n 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (exit 4) & p=$!; (exit 5) & q=$!; wait -n $p $q >/dev/null; wait -n $p $q >/dev/null; wait -n $p $q 2>/dev/null; echo $?; wait $p; echo $?; wait $q; echo $?; } 2>/dev/null

### traps in the background and wait -n 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exit 4) & p=$!; sleep .1; jobs >/dev/null; wait -n $p; echo $?

### traps in the background and wait -n 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exit 4) & p=$!; sleep .1; wait; wait -n $p; echo $?; wait -n; echo $?

### traps in the background and wait -n 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (exit 4) & p=$!; sleep .1; echo a | cat; :; wait -n $p; echo $?; wait -n $p; echo $?; wait -n %1; echo $?; } 2>/dev/null

### traps in the background and wait -n 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exit 4) & (sleep .1; exit 5) & wait -n %1; echo $?; wait -n %1 %2; echo $?; wait -n %1 %2; echo $?

### what wait remembers, and exported arrays 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exit 4) & p=$!; sleep .1; wait; jobs; wait -n $p; echo $?; wait -n $p 2>/dev/null; echo $?; wait $p; echo $?

### what wait remembers, and exported arrays 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (exit 4) & p=$!; (sleep .1; exit 5) & q=$!; wait; wait $p; echo $?; wait $q 2>/dev/null; echo $?; } 2>/dev/null

### what wait remembers, and exported arrays 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (exit 4) & p=$!; sleep .1; jobs > /dev/null; wait; wait $p; echo $?; } 2>/dev/null

### what wait remembers, and exported arrays 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (exit 4) & p=$!; sleep .1; wait $p; echo $?; wait; wait $p; echo $?; } 2>/dev/null

### what wait remembers, and exported arrays 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (exit 4) & p=$!; sleep .1; wait -n; echo $?; wait; wait $p; echo $?; } 2>/dev/null

### what wait remembers, and exported arrays 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ sh -c 'exit 7' & p=$!; sleep .1; wait; sleep .1 & wait; wait $p; echo $?; } 2>/dev/null

### what wait remembers, and exported arrays 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
sh -c 'exit 7' & p=$!; for i in 1 2 3; do sleep .05; done; wait; f() { wait $p; echo $?; }; f; (wait $p; echo $?) 2>/dev/null

### what wait remembers, and exported arrays 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exit 4) & p=$!; sleep .1; wait; wait -n; echo $?; wait $p; echo $?

### what wait remembers, and exported arrays 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
{ (exit 4) & p=$!; (exit 5) & q=$!; sleep .1; wait; wait -n; echo $?; wait -n $q; echo $?; wait $p; echo $?; } 2>/dev/null

### what wait remembers, and exported arrays 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; (exit 4) & p=$!; sleep .1; wait; wait $p; echo $?

### what wait remembers, and exported arrays 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exit 4) & p=$!; sleep .1; echo x | cat; wait; wait $p; echo $?; kill -0 $p 2>/dev/null; echo $?

### what wait remembers, and exported arrays 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(exit 4) & p=$!; sleep .1; :; wait; echo $?; wait $p; echo $?; (exit 6) & sleep .1; wait $p $!; echo $?

### what wait remembers, and exported arrays 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local -a x; sh -c 'echo "[${x-u}]"'; x=5; sh -c 'echo "[${x-u}]"'; declare -p x; }; f; sh -c 'echo $x'

### what wait remembers, and exported arrays 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local -a x=(7 8); sh -c 'echo "[${x-u}]"'; }; f; f() { local -A x=([k]=v); sh -c 'echo "[${x-u}]"'; }; f

### what wait remembers, and exported arrays 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=1; f() { local -a x; x[0]=3; sh -c 'echo "[${x-u}]"'; g; }; g() { local x=4; sh -c 'echo "[${x-u}]"'; }; f

### what wait remembers, and exported arrays 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; export x; x=(1 2); sh -c 'echo "[${x-u}]"'; declare -p x; declare -a y; export y; y[0]=5; sh -c 'echo "[${y-u}]"'

### hash, and what ends with set -e 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
hash -p /bin/ls foo; echo $?; hash -t foo; foo a; hash -l; hash -d foo; echo $?; hash -d foo; echo $?; hash -t foo; echo $?; hash -p /bin/ls foo bar; hash; hash -t foo bar; hash -lt foo; hash -r; hash

### hash, and what ends with set -e 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
hash -p /nope foo; echo $?; foo; echo $?; hash -p dir foo; echo $?; hash -p; echo $?; hash -d; echo $?; hash -t; echo $?; hash -l; echo $?; cat a; hash -l; hash -lr; hash; (hash -p /bin/ls z; hash -t z); hash -t z; echo $?; x=$(hash -d cat; hash); echo "$x"; hash -t cat; hash -p /bin/ls echo; echo $?; hash -t echo; hash -d nosuch cat; echo $?; hash

### hash, and what ends with set -e 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
hash -p /bin/ls ./x; echo $?; hash -t ./x; echo $?; f() { :; }; hash -p /bin/ls f; echo $?; hash -t f; set +h; hash -p /bin/ls q; echo $?; hash; echo $?; set -h; type foo; hash -p /bin/ls foo; type foo; command -v foo; PATH=$PATH; hash

### hash, and what ends with set -e 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
wait -n nosuch; echo $?; wait -n %9; echo $?; wait -n 99999; echo $?; sleep .1 & wait -n nosuch $!; echo $?; wait -n; echo $?; wait -n 1x 2>&1; echo $?; wait nosuch; echo $?; wait %9; echo $?

### hash, and what ends with set -e 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'grep SigIgn /proc/self/status; trap; (exit 3) & wait $!; echo $?' > s2; chmod +x s2; trap '' CHLD; ./s2; ./s2 | cat; (./s2); exec ./s2

### hash, and what ends with set -e 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'grep SigIgn /proc/self/status' > s2; chmod +x s2; trap '' INT CHLD TERM; ./s2; trap - CHLD; ./s2; trap '' CHLD; grep SigIgn /proc/self/status; printf '#!/bin/sh\ngrep SigIgn /proc/self/status\n' > s3; chmod +x s3; ./s3; x=$(./s2); echo $x

### hash, and what ends with set -e 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export x=3; f() { local -a x; env | grep ^x=; echo $?; x=1; env | grep ^x=; echo $?; }; f; f() { local x=(1); env | grep ^x=; echo $?; }; f; f() { local -A x; env | grep ^x=; echo $?; }; f; f() { local x; env | grep ^x=; echo $?; }; f; env | grep ^x=

### what a command may not do that bash does not 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare >A m=(k v); echo on; ls

### what a command may not do that bash does not 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare m=(k v) >A; echo on; ls

### what a command may not do that bash does not 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a >A m=(k v); echo on; ls

### what a command may not do that bash does not 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
export >A x=1 y=(2); echo on; ls

### what a command may not do that bash does not 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare - m=(k v); echo on $?

### what a command may not do that bash does not 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly 2>&1 m=(k v); echo on; echo ${m[1]}

### what a command may not do that bash does not 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
>A declare m=(k v); echo on ${m[1]}; ls

### what a command may not do that bash does not 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare >A m=1 n=2; echo $m $n; ls

### what a command may not do that bash does not 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
>A m=(k v); echo on ${m[1]}; ls

### what a command may not do that bash does not 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; trap 'echo t' EXIT; for i in 1; do break 0; done; echo on

### what a command may not do that bash does not 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' EXIT; for i in 1 2; do echo $i; break 0; echo in; done; echo on $?

### what a command may not do that bash does not 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; trap 'echo t' ERR; for i in 1; do continue 0; done; echo on

### what a command may not do that bash does not 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' EXIT; for i in 1 2; do echo $i; continue 0; done; echo on $?

### what a command may not do that bash does not 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; trap 'echo t' EXIT; for i in 1; do break x; done; echo on

### what a command may not do that bash does not 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; trap 'echo t' EXIT; for i in 1; do break 0 || echo or; done; echo on

### what a command may not do that bash does not 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; trap 'echo t' EXIT; (for i in 1; do break 0; done; echo in); echo on

### what a command may not do that bash does not 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; trap 'echo t' EXIT ERR; for i in 1; do break 0; done; echo on

### what a command may not do that bash does not 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -x x=0; unset x; export x=e; }; x=1; x=t f; echo $x

### what a command may not do that bash does not 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=0; unset x; x=e; }; x=1; x=t f; echo $x

### what a command may not do that bash does not 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=0; unset x; export x; x=e; }; x=1; x=t f; echo $x; declare -p x

### what a command may not do that bash does not 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { unset x; export x=e; }; x=1; x=t f; echo $x

### what a command may not do that bash does not 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=0; unset x; export x=e; echo $x; }; x=t f; echo ${x-u}

### what a command may not do that bash does not 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=0; unset x; declare -p x; export x=e; declare -p x; }; x=1; x=t f; declare -p x

### what a command may not do that bash does not 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; ( (false) ); echo on

### what a command may not do that bash does not 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; true | (false); echo on

### what a command may not do that bash does not 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; ( (false); true ); echo on

### what a command may not do that bash does not 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; (false); echo on; ( ( (false) ) ); echo on

### what a command may not do that bash does not 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; true | ( (false) ); echo on; true | false; echo on

### what a command may not do that bash does not 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; ( (exit 3) ); echo on; true | (exit 3); echo on

### what a command may not do that bash does not 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; true | (true; false); echo on

### what a command may not do that bash does not 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; true | (false; false); echo on

### what a command may not do that bash does not 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; true | { false; }; echo on

### what a command may not do that bash does not 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; true | (false); echo on; true | (true; false); echo on

### what a command may not do that bash does not 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; true | (sh -c 'exit 3'); echo on; true | (true && false); echo on

### what a command may not do that bash does not 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; true | (if false; then :; fi; exit 4); echo on

### what a command may not do that bash does not 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; f() { return 3; }; true | (f); echo on

### lists in quotes behind declare 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v='a b=2'; declare >A m=$v; echo "$m|$b"; declare m=$v; echo "$m|$b"

### lists in quotes behind declare 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v='a b=2'; export 2>&1 m=$v; echo "$m|$b"

### lists in quotes behind declare 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v=~; declare >A m=~/x n=*; echo "$m $n" | sed 's/.*\/x/x/'; declare -a l >A 'q=(1 2)'; echo "${q[1]}"

### lists in quotes behind declare 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local 2>&1 m='x  y' n=$1; echo "$m|$n"; }; f 'p q'

### lists in quotes behind declare 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare x=1 >A y=(1 2); echo on

### lists in quotes behind declare 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare >A 'm'=(1); echo on

### lists in quotes behind declare 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare >A m[1]=5 'n[2]'=6; echo ${m[1]} ${n[2]}

### lists in quotes behind declare 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare m=(1 2) >A n=3; echo ${m[1]} $n; ls

### lists in quotes behind declare 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a 'q=(1 2)'; declare -p q

### lists in quotes behind declare 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a l 'q=(1 2)'; declare -p q

### lists in quotes behind declare 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a >A 'q=(1 2)'; declare -p q

### lists in quotes behind declare 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v='(1 2)'; declare -a q=$v r="$v"; declare -p q r

### lists in quotes behind declare 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
v='([k]=1 [m]=2)'; declare -A q=$v; declare -p q; declare -A l r="$v"; declare -p r

### lists in quotes behind declare 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -a l "q=(1 2)" 'r=(3)'; declare -p q r; }; f

### lists in quotes behind declare 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a q r; declare q='(1 2)'; r='(1 2)'; declare -p q r

### lists in quotes behind declare 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly -a 'q=(1 2)'; export 'r=(1 2)'; declare -p q r; typeset -a 's=(1 $((1+1)) *)'; declare -p s

### lists in quotes behind declare 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
n=q; declare -a "$n=(1 2)" "${n}2=(3 4)"; declare -p q q2; declare -ar "z=(5)" ; declare -p z

### lists in quotes behind declare 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a l 'q=(1 2)' m=(3) 'o=4'; declare -p q m o

### lists in quotes behind declare 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
: > f1; v='a b'; declare -a 'q=(* $v "$v" ~ {1,2} f?)'; declare -p q

### lists in quotes behind declare 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a 'q=($(echo x y; echo z >&2) `echo w`)'; declare -p q

### lists in quotes behind declare 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a 'q=([2]=a b [1+4]=c)'; declare -p q; declare -a 'q+=(z)'; declare -p q

### lists in quotes behind declare 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a q=(1); declare -a q+='(2 3)'; declare -p q; declare q+='(4)'; declare -p q

### lists in quotes behind declare 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a 'q=(1 2'; declare -p q; declare -a 'r=1 2)'; declare -p r; declare -a 's=()'; declare -p s; declare -a 't=( )'; declare -p t

### lists in quotes behind declare 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a 'q=(1 ; 2)'; echo $?; declare -p q; echo on

### lists in quotes behind declare 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a 'q=("a b" '"'c  d'"' e\ f)'; declare -p q; declare -a 'q=(a
b
c)'; declare -p q

### lists in quotes behind declare 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A 'q=([a b]=1 ["c"]=2 [$HOME]=3)'; for k in "${!q[@]}"; do echo "$k ${q[$k]}"; done | sort | grep -v home

### lists in quotes behind declare 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A 'q=(k v l w)'; declare -p q; declare -A 'q=(k v l)'; echo $?; declare -p q

### lists in quotes behind declare 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -ai 'q=(1+1 2*3)'; declare -p q; declare -au 'r=(ab cd)'; declare -p r

### lists in quotes behind declare 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
IFS=,; v='1,2 3'; declare -a "q=($v)"; declare -p q; declare -a 'r=($v)'; declare -p r

### lists in quotes behind declare 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a=(1 '2 3'); s=$(declare -p a); s=${s#*=}; declare -a b="$s"; declare -p b

### lists in quotes behind declare 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m=([x]=1 ['y z']='a"b'); s=$(declare -p m); s=${s#*=}; declare -A n="$s"; echo "${n[x]} ${n[y z]} ${#n[@]}"

### lists in quotes behind declare 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a q; q='(1 2)'; declare -p q; local_() { local -a z='(1 2)'; local y='(1 2)'; declare -p z y; }; local_

### lists in quotes behind declare 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a 'q=(${nope?no})'; echo on $?; declare -p q

### lists in quotes behind declare 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o noglob; declare -a 'q=(*)'; set +o noglob; echo "$-" | grep -c f; declare -p q; shopt -s nullglob; declare -a 'q=(zz*)'; declare -p q

### lists in quotes behind declare 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=5; declare -a 'x=(1 2)'; declare -p x; readonly -a 'r=(1 2)'; r=(3); echo on

### lists in quotes behind declare 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -a "q=(1 # 2
3)"; declare -p q; declare -a 'q=(1 & 2)'; declare -p q; declare -a 'q=(a>b)'; declare -p q; ls

### what a wrong formula leaves, and nothing in brackets 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
c() { echo $#; }; c "${u@Z}"; c "${u@Q}"; c "${u@U}"; c ${u@Z}; c "a${u@Z}"; echo on

### what a wrong formula leaves, and nothing in brackets 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
c() { echo $#; }; c "${a[@]@Z}"; c "${@@Z}"; c "${*@Z}"; echo on

### what a wrong formula leaves, and nothing in brackets 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
c() { echo $#; }; x=1; c "${x@Z}"; echo on

### what a wrong formula leaves, and nothing in brackets 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
((y=7 2)); echo "$? $y"; let 'z=3 4'; echo "$? $z"; ((w=4, v=5 6)); echo "$w $v"; echo $((q=1 2)); echo "on $q"

### what a wrong formula leaves, and nothing in brackets 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
n=1; let 'n++ + )'; echo $n; let 'n=5 * '; echo $n; let 'a=2, b=3 +'; echo "$a $b"; let 'n += 2 )'; echo $n

### what a wrong formula leaves, and nothing in brackets 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a[i=3 4]=1; echo "${i-u} ${#a[@]}"

### what a wrong formula leaves, and nothing in brackets 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
let 'x=1/0, y=2'; echo "${x-u} ${y-u}"; let 'g=1 h=2'; echo "${g-u} ${h-u}"; let '++m n'; echo "${m-u}"; let 'm-- --'; echo "$m"

### what a wrong formula leaves, and nothing in brackets 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
c() { echo $#; }; set --; c "${!@:1:-9}"; echo on

### what a wrong formula leaves, and nothing in brackets 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
c() { echo $#; }; set --; c "${!*:1:-9}"; c ${!@:1:-9}; c "${@:1:-9}"; echo on

### what a wrong formula leaves, and nothing in brackets 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
c() { echo $#; }; x=5; set -- x; c "${!@:1:-1}"; c "${!@:1:-9}"; echo on

### what a wrong formula leaves, and nothing in brackets 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
true>(); echo $?

### what a wrong formula leaves, and nothing in brackets 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a>(:); echo a>(cat); wait; echo $?

### what a wrong formula leaves, and nothing in brackets 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
true>(cat); echo $?; echo >() | wc -c

### what a wrong formula leaves, and nothing in brackets 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
((x + 1 ${> 1)); echo $?; echo on

### what a wrong formula leaves, and nothing in brackets 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo $((1 ${> 1)); echo on

### what a wrong formula leaves, and nothing in brackets 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo in; ((x + 1 ${> 1)); echo $?; }; f; echo on

### what a wrong formula leaves, and nothing in brackets 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo C' CHLD; x=$(echo c); echo "$x"

### what a wrong formula leaves, and nothing in brackets 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo C' CHLD; (:); echo a; (echo b); echo c

### what a wrong formula leaves, and nothing in brackets 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo C' CHLD; f() { local z=$(echo c); echo "$z"; }; f; for i in $(echo 1 2); do echo $i; done; case $(echo k) in k) echo k;; esac

### what a wrong formula leaves, and nothing in brackets 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
unset 'a[p'; echo $?; unset 'a[1'; echo $?; unset 'a[1]x'; echo $?; unset 'a-b'; echo $?; unset 'a['; echo $?; unset '[1]'; echo $?

### what a wrong formula leaves, and nothing in brackets 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
unset -v 'a[p'; echo $?; unset -v 'a[1]x'; echo $?; unset -f 'a[p'; echo $?; a=(1 2); unset 'a[1'; echo "$? ${#a[@]}"

### what a wrong formula leaves, and nothing in brackets 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo x"${bad bad}"$y; echo on

### what a wrong formula leaves, and nothing in brackets 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
read "a[p q]" <<< 1; echo $?

### what a wrong formula leaves, and nothing in brackets 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a<()b | wc -c; echo <() | wc -c; echo "$(echo >())" | wc -c; echo x> ( ) 2>&1

### what a wrong formula leaves, and nothing in brackets 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(); echo $?; echo on

### what a wrong formula leaves, and nothing in brackets 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a<( )b | wc -c; echo >( ) | wc -c

### what a wrong formula leaves, and nothing in brackets 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=<(); echo "[$x]"; for i in <() b; do echo "[$i]"; done

### what a wrong formula leaves, and nothing in brackets 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo a > f; trap 'echo C' CHLD; x=$(<f); echo "$x"

### what a wrong formula leaves, and nothing in brackets 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo C' CHLD; x=`echo c`; echo "$x"; [[ $(echo a) == a ]]; echo $?; echo $(( $(echo 4) + 1 ))

### what a wrong formula leaves, and nothing in brackets 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo C' CHLD; f() { echo $(echo in); }; y=$(f); echo "$y"

### what a wrong formula leaves, and nothing in brackets 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap '' CHLD; x=$(echo c); echo "$x"; trap - CHLD; x=$(echo d); echo "$x"

### what a wrong formula leaves, and nothing in brackets 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo C >&2' CHLD; cat <<E
$(echo c)
E
echo <(:) > /dev/null; echo on

### what a wrong formula leaves, and nothing in brackets 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'n=$((n+1))' CHLD; n=0; for i in 1 2 3; do x=$(echo $i); done; echo $n

### what a wrong formula leaves, and nothing in brackets 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
read "a[1 2]" <<< 1; echo $?

### what a wrong formula leaves, and nothing in brackets 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
read -a "a[p q]" <<< 1; echo $?; echo on

### what a wrong formula leaves, and nothing in brackets 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { read "a[1 2]" <<< 1; echo in; }; f; echo on

### what a wrong formula leaves, and nothing in brackets 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf -v "a[1 2]" x; echo $?; echo on

### what a wrong formula leaves, and nothing in brackets 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
a=(1); read "a[1/0]" <<< 1; echo $?; echo on

### what a wrong formula leaves, and nothing in brackets 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(read "a[1 2]" <<< 1; echo in); echo "on $?"; x=$(read "a[1 2]" <<< 1; echo in); echo "on $? $x"

### what a wrong formula leaves, and nothing in brackets 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -u; c() { echo $#; }; c "${u@Z}"; echo on

### what a wrong formula leaves, and nothing in brackets 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
c() { echo $#; }; c "${u@ZZ}"; c "${u@}"; echo on

### what a wrong formula leaves, and nothing in brackets 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
c() { echo $#; }; u=; c "${u@Z}"; declare -a e; c "${e@Z}"; c "${e@Q}"; echo on

### what a wrong formula leaves, and nothing in brackets 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
let '1 + (x=2) )' ; echo "$x"

### what a wrong formula leaves, and nothing in brackets 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
let 'x=8, y=09'; echo "$x $y"; let 'x=5, y=2#3'; echo "$x"; let '(x=6) = 2'; echo "$x"; let 'x=7 @'; echo "$x"; let 'x=9, x @'; echo "$x"

### what a wrong formula leaves, and nothing in brackets 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -u; let 'x=1, zz + )'; echo "$x"; y=3; let 'x=y )'; echo "$x"

### what a wrong formula leaves, and nothing in brackets 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
let '1/0 + x++'; echo "${x-u}"; let '1/0, y=2'; echo "${y-u}"; let '(1/0) * (z=3)'; echo "${z-u}"; let '1/0 || w++'; echo "${w-u}"; let '1/0 && w++'; echo "${w-u}"; let '1/0 ? w++ : w--'; echo "${w-u}"

### what a wrong formula leaves, and nothing in brackets 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -u; let 'k + x++'; echo on

### what a wrong formula leaves, and nothing in brackets 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; let 'x += 1/0'; echo $x; let 'x = 5 + 1/0'; echo $x; let 'x++ + 1/0'; echo $x; let 'x-- , 1/0, x=9'; echo $x

### what a wrong formula leaves, and nothing in brackets 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
let 'x=1 z y'; echo "$x"; let 'x=2 z=3'; echo "$x ${z-u}"; let 'x=3 z++'; echo "$x ${z-u}"; let 'x=4 z+=2'; echo "$x ${z-u}"

### variables before eval that stay 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; x=2 eval "export x"; echo "$x"; declare -p x

### variables before eval that stay 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=2 eval "export x"; echo "${x-u}"

### variables before eval that stay 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; x=2 eval "readonly x"; echo "$x"; declare -p x

### variables before eval that stay 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; x=2 eval "x=3"; echo "$x"; x=2 eval "declare -x x"; declare -p x; x=2 eval "x=3; export x"; declare -p x

### variables before eval that stay 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 eval "export x"; echo "$x"; }; x=1; f; echo "$x"

### variables before eval that stay 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=l; x=2 eval "export x"; echo "$x"; }; x=1; f; echo "$x"

### variables before eval that stay 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 eval "export x"; echo "$x"; declare -p x; }; x=1; x=t f; echo "$x"

### variables before eval that stay 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(x=2 eval "export x"; echo "$x"); x=1; y=$(x=2 eval "export x"; echo "$x"); echo "$y $x"

### variables before eval that stay 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; x=2 export x; echo "$x"; x=1; x=2 . /dev/stdin <<< "export x"; echo "$x"; x=1; x=3 command export x; echo "$x"

### variables before eval that stay 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { ( x=2 eval "export x"; echo "$x" ); }; x=1; x=t f; echo "$x"

### variables before eval that stay 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
e=1; f() { x=2 eval "export x"; sh -c 'echo "${x-u}"'; }; f; sh -c 'echo "${x-u}"'

### variables before eval that stay 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=l; x=2 eval "readonly x"; echo "$x"; }; f; echo "${x-u}"

### variables before eval that stay 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; unset -v x; x=5; sh -c 'echo "${x-u}"'; declare -p x; }; x=t f; echo "${x-u}"

### variables before eval that stay 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { unset -v x; x=5; sh -c 'echo "${x-u}"'; }; x=t f; echo "${x-u}"

### variables before eval that stay 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=1; unset 'x[0]'; echo "${x-u}"; }; f; x=1; unset 'x[0]'; echo "${x-u}"

### variables before eval that stay 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare x=2; unset 'x[0]'; echo "${x-u}"; x=3; unset 'x[1]'; echo "$x"; local_() { local x=2; unset 'x[0]'; echo "${x-u}"; }; local_; echo "$x"

### variables before eval that stay 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=t; (unset 'x[0]'; echo "${x-u}"); export x; unset 'x[0]'; echo "${x-u}"

### variables before eval that stay 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x[1]=7; declare -g x=2; declare -p x; r=1; r+=2; declare -g r=5; echo $r

### variables before eval that stay 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf -v x %s 2; declare -g x=2; echo $x; declare -i i=1; ((i++)); declare -g i=2; echo $i

### variables before eval that stay 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { declare -g x=2; echo "$x"; }; x=1; f; echo $x; x=t f; echo $x

### variables before eval that stay 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { eval "$1"; }; x=1; x=t f 'x+=2; declare -g x=2; echo $x'; echo $x

### variables before eval that stay 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 eval "export x"; echo "f $x"; }; g() { local x=g; f; echo "g $x"; }; x=1; g; echo "$x"

### variables before eval that stay 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=l; x=2 eval "export x"; echo "f $x"; unset x; echo "u ${x-u}"; }; g() { local x=g; f; echo "g $x"; }; x=1; g; echo "$x"

### variables before eval that stay 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 eval "export x"; echo "f $x"; }; g() { x=t f; echo "g $x"; }; x=1; g; echo "$x"

### variables before eval that stay 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 eval "x=3; export x"; echo "f $x"; }; x=1; f; echo "$x"; declare -p x

### variables before eval that stay 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 eval "export x; x=3"; echo "f $x"; }; x=1; f; echo "$x"; declare -p x

### variables before eval that stay 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 eval "declare -x x"; echo "f $x"; }; x=1; f; echo "$x"; g() { x=2 eval "local x=5"; echo "g $x"; }; x=1; g; echo "$x"

### variables before eval that stay 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 eval "readonly x"; echo "f $x"; }; x=1; f; echo "$x"; x=3; echo on

### variables before eval that stay 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; x=2 eval "export x"; declare -p x; x=4; echo "$x"; }; f; echo "${x-u}"

### variables before eval that stay 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 eval "h() { :; }; h; export x"; echo "f $x"; }; f; echo "${x-u}"; echo 'export x' > l; g() { x=5 . ./l; echo "g $x"; }; g; echo "$x"

### variables before eval that stay 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 y=3 eval "export y"; echo "${x-u} ${y-u}"; }; f; echo "${x-u} ${y-u}"

### variables before eval that stay 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 export x; echo "$x"; }; x=1; f; echo "$x"; g() { local x=l; x=2 export x; echo "$x"; }; x=1; g; echo "$x"

### variables before eval that stay 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -a x=(7 8); x=2 eval "export x"; declare -p x; }; x=1; f; echo "$x"

### variables before eval that stay 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; x=2 eval "eval 'export x'"; echo $x; f() { x=2 eval "eval 'export x'"; echo $x; }; x=1; f; echo $x

### variables before eval that stay 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; x=2 eval "declare -x x"; declare -p x; x=2 eval "declare x"; declare -p x; x=1; x=2 eval "declare -i x"; declare -p x; x=2 eval "typeset -r x"; declare -p x

### variables before eval that stay 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { ( x=2 eval "export x"; echo "$x"; x=3 ); echo "$x"; y=$(x=2 eval "export x"; echo "$x"); echo "$y $x"; }; x=1; f; echo "$x"

### variables before eval that stay 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 eval "export x" | cat; echo "$x"; x=2 eval "export x; echo \$x" & wait; echo "$x"; }; x=1; f; echo "$x"

### where the EXIT trap stands after an error 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${BASH_SOURCE[*]}|${FUNCNAME[*]}|$(caller)|$(caller 0)|$LINENO"' EXIT; echo 'set -u; echo "$undefined"' > lib; . ./lib

### where the EXIT trap stands after an error 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${BASH_SOURCE[*]}|${FUNCNAME[*]}|$(caller)"' EXIT; echo 'echo ${nope?gone}' > lib; . ./lib

### where the EXIT trap stands after an error 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${BASH_SOURCE[*]}|${FUNCNAME[*]}|$(caller)"' EXIT; echo 'x=1; echo ${x@Z}' > lib; . ./lib

### where the EXIT trap stands after an error 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${BASH_SOURCE[*]}|${FUNCNAME[*]}|$(caller)"' EXIT; echo 'f() { echo ${nope?gone}; }; f' > lib; . ./lib

### where the EXIT trap stands after an error 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${BASH_SOURCE[*]}|${FUNCNAME[*]}|$(caller)"' EXIT; echo 'g() { echo ${nope?gone}; }' > lib; . ./lib; f() { g; }; f

### where the EXIT trap stands after an error 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${BASH_SOURCE[*]}|${FUNCNAME[*]}|$(caller)"' EXIT; mkdir q; echo '. q/b' > a.sh; echo 'set -u; echo $undefined' > q/b; f() { . ./a.sh; }; f

### where the EXIT trap stands after an error 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${BASH_SOURCE[*]}|${FUNCNAME[*]}|$(caller)"' EXIT; echo 'exit 3' > lib; . ./lib

### where the EXIT trap stands after an error 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${BASH_SOURCE[*]}|${FUNCNAME[*]}|$(caller)"' EXIT; echo 'set -e; false' > lib; . ./lib

### where the EXIT trap stands after an error 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${BASH_SOURCE[*]}|${FUNCNAME[*]}|$(caller)"' EXIT; echo 'readonly r=1; r=2' > lib; . ./lib

### where the EXIT trap stands after an error 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${BASH_SOURCE[*]}|${FUNCNAME[*]}|$(caller)"' EXIT; echo 'echo $((1/0))' > lib; . ./lib

### where the EXIT trap stands after an error 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${BASH_SOURCE[*]}|${FUNCNAME[*]}|$(caller)"' EXIT; echo 'x=(1 2); echo $(( 1 + )); echo in' > lib; . ./lib; echo on

### where the EXIT trap stands after an error 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}"' EXIT; f() { local v=1; echo "$v" ${nope?gone}; }; f

### where the EXIT trap stands after an error 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "${v-u} $# $1"' EXIT; f() { local v=1; echo ${nope?gone}; }; set -- a b; f x y z

### where the EXIT trap stands after an error 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "${v-u} $# $1"' EXIT; f() { local v=1; exit 3; }; set -- a b; f x y z

### where the EXIT trap stands after an error 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$# $1"' EXIT; echo 'echo ${nope?gone}' > lib; set -- a b; . ./lib p q r

### where the EXIT trap stands after an error 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}"' EXIT; echo 'trap '"'"'echo "in $BASH_SOURCE|${FUNCNAME[*]}"'"'"' EXIT; echo ${nope?gone}' > lib; (. ./lib); echo "on $?"

### where the EXIT trap stands after an error 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}"' EXIT; eval 'echo ${nope?gone}'

### where the EXIT trap stands after an error 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}"' EXIT; echo 'fi' > lib; . ./lib; echo "on $?"; echo 'x=$(fi)' > lib; . ./lib; echo "on $?"

### where the EXIT trap stands after an error 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'd=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd); echo "${d##*/}"' EXIT; mkdir q; echo 'set -u; : $undefined' > q/lib; . q/lib

### where the EXIT trap stands after an error 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval '$(<<'; echo "on $?"

### where the EXIT trap stands after an error 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'echo $(<<)'; echo "on $?"

### where the EXIT trap stands after an error 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval '$(fi)'; echo "on $?"

### where the EXIT trap stands after an error 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'x=$(<<'; echo "on $?"

### where the EXIT trap stands after an error 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo '$(<<' > l; . ./l; echo "on $?"

### where the EXIT trap stands after an error 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
(eval '$(<<'; echo in); echo "on $?"; f() { eval '$(<<'; echo in; }; f; echo on

### where the EXIT trap stands after an error 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo t' EXIT; eval '$(<<' || echo or; echo "on $?"

### where the EXIT trap stands after an error 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo '""<(( ;' > l; . ./l; echo "on $?"

### where the EXIT trap stands after an error 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'echo a<(( ;' > l; . ./l; echo "on $?"; echo '<(( ;' > l; . ./l; echo "on $?"

### where the EXIT trap stands after an error 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval '""<(( ;'; echo "on $?"

### where the EXIT trap stands after an error 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
printf '""<(( ;\necho next\n' > l; . ./l; echo "on $?"

### where the EXIT trap stands after an error 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
bash -c 'a=($("'; echo $?; bash -c 'y=(('; echo $?; bash -c 'declare m=(<'; echo $?

### where the EXIT trap stands after an error 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
bash -c 'set -e
declare m=('; echo $?; bash -c 'set -e
a=($("'; echo $?; bash -c 'set -e
y=(('; echo $?

### where the EXIT trap stands after an error 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
bash -c 'a=(1 2'; echo $?; bash -c 'declare m=('; echo $?; bash -c 'declare m=(1;'; echo $?; bash -c 'a=(;)'; echo $?; bash -c 'a=(1 <x)'; echo $?

### where the EXIT trap stands after an error 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo 'y=((' > l; bash l; echo $?; . ./l; echo $?; echo 'declare m=(<' > l; bash l; echo $?; bash < l; echo $?; eval 'y=(('; echo $?

### where the EXIT trap stands after an error 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}|${v-u}|$# $1"' EXIT; f() { local v=1; eval 'echo ${nope?gone}'; }; set -- a b; f x y z

### where the EXIT trap stands after an error 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}|${v-u}|$# $1"' EXIT; g() { local v=2; echo ${nope?gone}; }; f() { local v=1; eval 'g q'; }; set -- a b; f x y z

### where the EXIT trap stands after an error 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}|${v-u}|$# $1"' EXIT; echo 'g() { local v=2; echo ${nope?gone}; }; v=5; g q' > lib; f() { local v=1; . ./lib; }; set -- a b; f x y z

### where the EXIT trap stands after an error 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}|${v-u}|$# $1"' EXIT; echo 'eval "echo \${nope?gone}"' > lib; . ./lib c

### where the EXIT trap stands after an error 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}"' EXIT; echo 'f() { eval "g"; }; g() { echo ${nope?gone}; }; f' > lib; . ./lib

### where the EXIT trap stands after an error 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}|${v-u}"' EXIT; echo 'v=3; echo $(echo ${nope?gone}); echo in' > lib; . ./lib; echo on

### where the EXIT trap stands after an error 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}|${v-u}"' EXIT; f() { local v=1; g; }; g() { set -u; echo $nope; }; f

### where the EXIT trap stands after an error 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}"' EXIT; echo 'x=${nope?gone} true' > lib; v=9 . ./lib; echo on

### where the EXIT trap stands after an error 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${v-u}"' EXIT; echo 'echo ${nope?gone}' > lib; v=9 . ./lib; echo on

### where the EXIT trap stands after an error 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}"; exit 7' EXIT; echo 'echo ${nope?gone}' > lib; . ./lib

### where the EXIT trap stands after an error 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "e $BASH_SOURCE"' ERR; trap 'echo "x $BASH_SOURCE"' EXIT; echo 'echo ${nope?gone}' > lib; . ./lib || echo or

### where the EXIT trap stands after an error 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE" > out; cat out' EXIT; echo 'echo in; echo ${nope?gone}' > lib; . ./lib > log; echo on

### where the EXIT trap stands after an error 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|$PWD" | sed "s/|.*w/|w/"' EXIT; echo 'cd d; echo ${nope?gone}' > lib; mkdir d; . ./lib

### where the EXIT trap stands after an error 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}"' EXIT; echo 'echo ${nope?gone}' > lib; . ./lib; echo on

### where the EXIT trap stands after an error 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo "$BASH_SOURCE|${FUNCNAME[*]}"' EXIT; echo 'f() { . ./b; }; f' > lib; echo 'echo ${nope?gone}' > b; . ./lib; echo on

### where the EXIT trap stands after an error 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval '${$(fi)}'; echo "on $?"

### where the EXIT trap stands after an error 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo ${$(echo x)}; echo "on $?"

### where the EXIT trap stands after an error 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'echo ${$(echo x)}'; echo "on $?"

### where the EXIT trap stands after an error 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "${$}" | tr 0-9 N; echo "${$#1}" | tr 0-9 N | wc -l; echo "${$:0:0}|"

### where the EXIT trap stands after an error 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
echo "$(echo a <<E
b
E
)"; echo $(cat <<E
c
E
); echo on

### where the EXIT trap stands after an error 55
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(echo a (b); echo "on $?"

### where the EXIT trap stands after an error 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(case x in x) echo c;; esac) <(echo ')' "(") ; echo "on $?"

### where the EXIT trap stands after an error 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(echo "it's") <(echo a # it's (
) ; echo "on $?"

### where the EXIT trap stands after an error 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
cat <(cat <<E
it's ( one
E
) ; echo "on $?"

### prefixes further in, traps in eval, and numbers that are none 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; [ $1 = 0 ] || f $(($1 - 1)); echo "$1 [${x-U}]"; }; x=v f 3; echo "${x-U}"

### prefixes further in, traps in eval, and numbers that are none 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local y+=b; [ $1 = 0 ] || f $(($1 - 1)); echo "$1 [$y]"; }; y=a f 3

### prefixes further in, traps in eval, and numbers that are none 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; [ $1 = 0 ] || f $(($1 - 1)); echo "$1 [${x-U}]"; }; x=v eval 'f 3'

### prefixes further in, traps in eval, and numbers that are none 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; echo "f [${x-U}]"; g; }; g() { local x; echo "g [${x-U}]"; h; }; h() { local x; echo "h [${x-U}]"; k; }; k() { local x; echo "k [${x-U}]"; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { echo "f [${x-U}]"; g; }; g() { local x; echo "g [${x-U}]"; h; }; h() { local x; echo "h [${x-U}]"; k; }; k() { local x; echo "k [${x-U}]"; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { g; }; g() { h; }; h() { local x; echo "h [${x-U}]"; k; }; k() { local x; echo "k [${x-U}]"; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; g; }; g() { h; }; h() { local x; echo "h [${x-U}]"; }; x=v f; x=v eval f; x=v eval 'eval f'

### prefixes further in, traps in eval, and numbers that are none 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=1; f() { local x; echo "f [${x-U}]"; g; }; g() { local x; echo "g [${x-U}]"; }; f; export x; f; x=2 f

### prefixes further in, traps in eval, and numbers that are none 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=5; g; }; g() { local x; echo "g [${x-U}]"; }; x=v f; f() { local x; x=6; g; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -i x; echo "f [${x-U}]"; g; }; g() { local x; echo "g [${x-U}]"; h; }; h() { local x; echo "h [${x-U}]"; }; x=7 f

### prefixes further in, traps in eval, and numbers that are none 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; echo "f [${x-U}]"; x=w g; }; g() { local x; echo "g [${x-U}]"; h; }; h() { local x; echo "h [${x-U}]"; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; sh -c 'echo "f ${x-U}"'; g; }; g() { local x; sh -c 'echo "g ${x-U}"'; h; }; h() { local x; sh -c 'echo "h ${x-U}"'; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { declare x; g; }; g() { typeset x; echo "g [${x-U}]"; h; }; h() { declare x; echo "h [${x-U}]"; declare -p x; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; g; }; g() { local x; h; }; h() { local x; echo "[${x-U}]"; : "${x:?}"; echo in; }; x=v f; echo on

### prefixes further in, traps in eval, and numbers that are none 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
shopt -s localvar_inherit; f() { local x; g; }; g() { local x; h; }; h() { local x; echo "[${x-U}]"; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; (g); y=$(g); echo "$y"; g | cat; }; g() { local x; echo "g [${x-U}]"; h; }; h() { local x; echo "h [${x-U}]"; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { local x; echo "f [${x-U}]"; g; }; g() { local x; echo "g [${x-U}]"; h; }; h() { local x; echo "h [${x-U}]"; }; x=v f; echo "${x-U}"

### prefixes further in, traps in eval, and numbers that are none 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local y+=b; g; echo "f $y"; }; g() { local y+=c; h; echo "g $y"; }; h() { local y+=d; echo "h $y"; }; y=a f; y=z; f

### prefixes further in, traps in eval, and numbers that are none 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
x=v eval 'export x'; echo "${x-U}"; g() { export y; }; y=v eval 'g'; echo "${y-U}"; y=w eval 'export z=1; g'; echo "${y-U} $z"

### prefixes further in, traps in eval, and numbers that are none 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { export y; }; y=v eval g; declare -p y; h() { y=w eval g; echo "$y"; }; h; echo "$y"

### prefixes further in, traps in eval, and numbers that are none 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { readonly y; }; y=v eval g; echo "${y-U}"; y=2; echo on

### prefixes further in, traps in eval, and numbers that are none 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { declare -x y; }; y=v eval g; echo "${y-U}"; g() { declare -gx y; }; y=v eval g; echo "${y-U}"

### prefixes further in, traps in eval, and numbers that are none 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { trap 'echo E' ERR; false; }; f() { eval g; }; if f; then echo y; else echo n; fi

### prefixes further in, traps in eval, and numbers that are none 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { trap 'echo E' ERR; false; }; eval g || echo o

### prefixes further in, traps in eval, and numbers that are none 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { trap 'echo E' ERR; false; }; g || echo o; f() { g; }; f || echo o

### prefixes further in, traps in eval, and numbers that are none 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo E' ERR; g() { false; }; eval g || echo o; eval false || echo o; eval 'false; true' || echo o

### prefixes further in, traps in eval, and numbers that are none 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'trap "echo E" ERR; false' || echo o; false

### prefixes further in, traps in eval, and numbers that are none 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { trap 'echo E' ERR; false; echo in; }; eval g || echo o; echo 'trap "echo F" ERR; false' > l; . ./l || echo p

### prefixes further in, traps in eval, and numbers that are none 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; g() { false; }; trap 'echo E' ERR; eval g || echo o; f() { eval false; }; f || echo o

### prefixes further in, traps in eval, and numbers that are none 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
g() { trap 'echo E' ERR; (exit 3); }; if eval g; then :; fi; eval 'eval g' || echo o

### prefixes further in, traps in eval, and numbers that are none 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap - DEBUG; }; trap 'echo d; f' DEBUG; echo a; echo b; trap -p DEBUG

### prefixes further in, traps in eval, and numbers that are none 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo d; trap - DEBUG' DEBUG; echo a; echo b

### prefixes further in, traps in eval, and numbers that are none 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap 'echo n' DEBUG; }; trap 'echo d; f' DEBUG; echo a; echo b

### prefixes further in, traps in eval, and numbers that are none 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap - ERR; }; trap 'echo e; f' ERR; false; false; f() { trap - USR1; }; trap 'echo u; f' USR1; kill -USR1 $$; trap -p

### prefixes further in, traps in eval, and numbers that are none 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap - DEBUG; }; trap 'echo d' DEBUG; f; echo a

### prefixes further in, traps in eval, and numbers that are none 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap - RETURN; }; trap 'echo r; f' RETURN; g() { :; }; declare -ft g; g; g

### prefixes further in, traps in eval, and numbers that are none 37
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { trap 'echo "${x-U}"' EXIT; : > ./; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 38
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { trap 'echo "${x-U} ${l-U} $#"' EXIT; local l=2; : > ./; }; x=v f 1 2; echo on

### prefixes further in, traps in eval, and numbers that are none 39
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { trap 'echo "${x-U} ${l-U} $# ${FUNCNAME[*]}"' EXIT; local l=2; shift 5; export 1a=2; }; x=v f 1 2; echo on

### prefixes further in, traps in eval, and numbers that are none 40
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { trap 'echo "${x-U} ${l-U} $#"' EXIT; local l=2; readonly r=1; r=2; }; x=v f 1 2; echo on

### prefixes further in, traps in eval, and numbers that are none 41
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { trap 'echo "${x-U} ${l-U} $#"' EXIT; local l=2; . /nope; }; x=v f 1 2; echo on

### prefixes further in, traps in eval, and numbers that are none 42
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { trap 'echo "${x-U} ${l-U} $#"' EXIT; local l=2; echo ${nope?gone}; }; x=v f 1 2; echo on

### prefixes further in, traps in eval, and numbers that are none 43
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i y; getopts a:b y -z; echo "on $? $y"

### prefixes further in, traps in eval, and numbers that are none 44
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i y; getopts a:b y -a 3; echo "on $? $y"; getopts a:b y -a; echo "on $? $y"

### prefixes further in, traps in eval, and numbers that are none 45
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local -i y; getopts ab y -z; echo in; }; f; echo on

### prefixes further in, traps in eval, and numbers that are none 46
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i y; getopts :ab y -z; echo "on $? $y"; read y <<< '?'; echo "on $?"; printf -v y '?'; echo "on $?"

### prefixes further in, traps in eval, and numbers that are none 47
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly y=1; getopts ab y -a; echo "on $?"; read y <<< 2; echo "on $?"; mapfile y <<< 3; echo "on $?"

### prefixes further in, traps in eval, and numbers that are none 48
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; readonly y; : "${y=n}"; echo on

### prefixes further in, traps in eval, and numbers that are none 49
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; readonly y=; : "${y:=n}"; echo on

### prefixes further in, traps in eval, and numbers that are none 50
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly y; : "${y=n}"; echo on

### prefixes further in, traps in eval, and numbers that are none 51
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; readonly y; echo "${y=n}"; echo on

### prefixes further in, traps in eval, and numbers that are none 52
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; readonly y; f() { : ${y=n}; }; f; echo on

### prefixes further in, traps in eval, and numbers that are none 53
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; readonly y; (: ${y=n}; echo in); echo "on $?"; x=$(: ${y=n}; echo in); echo "on $?"; eval ': ${y=n}'; echo "on $?"

### prefixes further in, traps in eval, and numbers that are none 54
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i y; read y <<< '?'; echo "on $? $y"

### prefixes further in, traps in eval, and numbers that are none 55
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i y; printf -v y '?'; echo "on $? $y"

### prefixes further in, traps in eval, and numbers that are none 56
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i y; mapfile -t y <<< '1 1'; echo "on $? ${y[0]}"; read -a y <<< '? 2'; echo "on $? ${y[0]}"

### prefixes further in, traps in eval, and numbers that are none 57
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i y; wait -p y -n; echo "on $? $y"; for y in '?' 2; do echo "$y"; done; echo on

### prefixes further in, traps in eval, and numbers that are none 58
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i y; f() { read y <<< '1 1'; echo "in $?"; }; f; echo "on $?"; (read y <<< '?'; echo in); echo "on $?"

### prefixes further in, traps in eval, and numbers that are none 59
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i y; while getopts ab y -z -a; do echo "$y"; done; echo on

### prefixes further in, traps in eval, and numbers that are none 60
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; declare -i y; getopts ab y -z || echo o; echo on

### prefixes further in, traps in eval, and numbers that are none 61
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'set -e; false; echo in' || echo o; echo on

### prefixes further in, traps in eval, and numbers that are none 62
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -e; eval 'false; echo in' || echo o; f() { set -e; false; echo f; }; eval f || echo p; echo on

### prefixes further in, traps in eval, and numbers that are none 63
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'trap "echo E" ERR; if false; then :; fi; false && true; ! true; (exit 2); { false; }' || echo o

### prefixes further in, traps in eval, and numbers that are none 64
mkdir dir; for f in a b dir/x; do echo $f > $f; done
eval 'trap "echo E" ERR'; false || echo o; eval 'false' || echo p; f() { eval 'trap "echo F" ERR'; false; }; f || echo q

### prefixes further in, traps in eval, and numbers that are none 65
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { eval 'trap "echo E" ERR; false'; false; }; f || echo o; false

### prefixes further in, traps in eval, and numbers that are none 66
mkdir dir; for f in a b dir/x; do echo $f > $f; done
if eval 'trap "echo E" ERR; false | false; echo in; false'; then :; fi; x=$(eval 'trap "echo F" ERR; false' || echo o); echo "$x"

### prefixes further in, traps in eval, and numbers that are none 67
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo A' ERR; eval 'false; trap "echo B" ERR; false; trap - ERR; false' || echo o; false

### prefixes further in, traps in eval, and numbers that are none 68
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo A' ERR; eval 'false; trap "echo B" ERR; false' || echo o; false

### prefixes further in, traps in eval, and numbers that are none 69
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { g; }; g() { trap - DEBUG; }; trap 'echo d; f' DEBUG; echo a; echo b

### prefixes further in, traps in eval, and numbers that are none 70
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -T; f() { trap - DEBUG; }; trap 'echo d; f' DEBUG; echo a; echo b

### prefixes further in, traps in eval, and numbers that are none 71
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap - DEBUG; echo in; trap -p DEBUG; }; trap 'echo d' DEBUG; f; echo a; trap -p DEBUG

### prefixes further in, traps in eval, and numbers that are none 72
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { trap - DEBUG ERR; }; trap 'echo e; f' ERR; trap 'echo d' DEBUG; false; echo a; false

### prefixes further in, traps in eval, and numbers that are none 73
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo "${x-U}"' EXIT; f() { local x=2; exec /nope; }; f; echo on

### prefixes further in, traps in eval, and numbers that are none 74
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo "${x-U}"' EXIT; f() { local x=2; set -o nope; }; f; echo on

### prefixes further in, traps in eval, and numbers that are none 75
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo "${x-U}"' EXIT; f() { local x=2; unset -v 1a; echo in; readonly 1b; echo in2; }; f; echo on

### prefixes further in, traps in eval, and numbers that are none 76
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo "${x-U}"' EXIT; f() { local x=2; eval 'fi'; }; f; echo on

### prefixes further in, traps in eval, and numbers that are none 77
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo "${x-U} $BASH_SOURCE"' EXIT; echo ': > ./' > lib; . ./lib; echo on

### prefixes further in, traps in eval, and numbers that are none 78
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; (trap 'echo "${x-U}"' EXIT; f() { local x=2; : > ./; }; f; echo in); echo "on $?"

### prefixes further in, traps in eval, and numbers that are none 79
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; unset x; g; }; g() { local x; echo "g [${x-U}]"; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 80
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; local x; echo "f [${x-U}]"; g; }; g() { local x; local x; echo "g [${x-U}]"; h; }; h() { local x; echo "h [${x-U}]"; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 81
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { export x; g; }; g() { local x; echo "g [${x-U}]"; h; }; h() { local x; echo "h [${x-U}]"; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 82
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=w; g; }; g() { local x; echo "g [${x-U}]"; h; }; h() { local x; echo "h [${x-U}]"; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 83
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; g; echo "f [$x]"; }; g() { local x; x=1; h; echo "g [$x]"; }; h() { x=2; }; x=v f; echo "${x-U}"

### prefixes further in, traps in eval, and numbers that are none 84
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x y; echo "[${x-U}][${y-U}]"; }; x=v y=w f; f; x= f

### prefixes further in, traps in eval, and numbers that are none 85
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=; g; }; g() { local x; echo "g [${x-U}]"; }; x=v f; f() { local x+=; g; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 86
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; g; }; g() { local -a x; declare -p x; h; }; h() { local -a x; declare -p x; }; x=v f

### prefixes further in, traps in eval, and numbers that are none 87
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i y; for y in 1+1 '?' 08 z; do echo "$y"; done; echo "$y"

### prefixes further in, traps in eval, and numbers that are none 88
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -u y; for y in ab cd; do echo "$y"; done; declare -l z; select z in AB; do echo "$z"; break; done <<< 1

### prefixes further in, traps in eval, and numbers that are none 89
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -i y; for y in 1+1; do declare -p y; y=2+2; echo $y; done; declare -a a=(5 6); for a in x y; do declare -p a; done

### prefixes further in, traps in eval, and numbers that are none 90
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -n r=t; for r in a b; do echo "$r"; done; a=1; b=2; for r in a b; do echo "$r"; done; f() { local -i k; for k in 3+4; do echo $k; done; }; f

### prefixes further in, traps in eval, and numbers that are none 91
mkdir dir; for f in a b dir/x; do echo $f > $f; done
readonly q=1; for q in 1 2; do echo in; done; echo on; declare -x e; for e in v; do sh -c 'echo $e'; done

### prefixes further in, traps in eval, and numbers that are none 92
mkdir dir; for f in a b dir/x; do echo $f > $f; done
declare -A m; for m in x y; do declare -p m; done; for PATH in /x; do :; done; echo "$PATH"

### prefixes further in, traps in eval, and numbers that are none 93
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo d' DEBUG; f() { trap -p DEBUG; trap - DEBUG; trap -p DEBUG; }; f; echo a; trap -p DEBUG

### prefixes further in, traps in eval, and numbers that are none 94
mkdir dir; for f in a b dir/x; do echo $f > $f; done
if eval 'trap -p ERR; trap "echo B" ERR; trap -p ERR'; then trap -p ERR; fi; trap 'echo A' ERR; if eval 'trap -p ERR; trap "echo B" ERR; trap -p ERR'; then trap -p ERR; fi

### a prefix inside a function with a prefix, and lines in POSIX mode 1
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 export x; echo "f $x"; declare -p x; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 2
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 export x; echo "f $x"; }; x=0; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 3
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 readonly x; echo "f $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 4
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 declare -x x; echo "f $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 5
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 export x=3; echo "f $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 6
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { export x; x=2 export x; echo "f $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 7
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x; x=2 export x; echo "f $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 8
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=5; x=2 export x; echo "f $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 9
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 export x; export x; echo "f $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 10
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 :; echo "f $x"; x=2 eval 'export x'; echo "f $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 11
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { g; echo "f $x"; }; g() { x=2 export x; echo "g $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 12
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { local x=l; g; echo "f $x"; }; g() { x=2 export x; echo "g $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 13
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 export x y=3; echo "f $x $y"; }; x=1 y=1 f; echo "${x-U} ${y-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 14
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { x=2 export x; echo "f $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 15
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 export y; echo "f $x"; x=2 command export x; echo "f $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 16
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { ( x=2 export x; echo "s $x" ); y=$(x=2 export x; echo "$x"); echo "$y $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 17
mkdir dir; for f in a b dir/x; do echo $f > $f; done
f() { x=2 export -n x; echo "f $x"; x=2 typeset -r x; echo "f $x"; }; x=1 f; echo "${x-U}"

### a prefix inside a function with a prefix, and lines in POSIX mode 18
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { :; }; g() { a[0]=1 f; echo "in $?"; }; g; echo on

### a prefix inside a function with a prefix, and lines in POSIX mode 19
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { echo ran; }; { a[0]=1 f; echo "in $?"; }; echo on

### a prefix inside a function with a prefix, and lines in POSIX mode 20
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { echo ran; }; a[0]=1 f || echo or; echo on; if a[0]=1 f; then :; fi; echo on2

### a prefix inside a function with a prefix, and lines in POSIX mode 21
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { echo ran; }; (a[0]=1 f; echo in); echo "on $?"; eval 'a[0]=1 f; echo ev'; echo on2

### a prefix inside a function with a prefix, and lines in POSIX mode 22
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { echo ran; }; a[0]=1 :; echo "on $?"; a[0]=1 true; echo "on $?"; a[0]=1 /bin/echo x; echo "on $?"

### a prefix inside a function with a prefix, and lines in POSIX mode 23
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { :; }
a[0]=1 f
echo on $?

### a prefix inside a function with a prefix, and lines in POSIX mode 24
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { :; }; g() { a[0]=1 f; echo in; }
g; echo same
echo on $?

### a prefix inside a function with a prefix, and lines in POSIX mode 25
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { :; }
{ a[0]=1 f; echo in; } 2>/dev/null
echo on $?

### a prefix inside a function with a prefix, and lines in POSIX mode 26
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { :; }
a[0]=1 f || echo or
echo on $?

### a prefix inside a function with a prefix, and lines in POSIX mode 27
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
a[0]=1 :
echo on $?

### a prefix inside a function with a prefix, and lines in POSIX mode 28
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix
a[0]=1 eval 'echo x'
echo on $?

### a prefix inside a function with a prefix, and lines in POSIX mode 29
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; readonly r=1; f() { echo ran; }
r=2 f
echo on $?

### a prefix inside a function with a prefix, and lines in POSIX mode 30
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; readonly r=1
r=2 :
echo on $?

### a prefix inside a function with a prefix, and lines in POSIX mode 31
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; trap 'echo t' EXIT; f() { :; }
a[0]=1 f
echo on $?

### a prefix inside a function with a prefix, and lines in POSIX mode 32
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -o posix; f() { :; }
eval 'a[0]=1 f
echo ev'
echo on $?

### a prefix inside a function with a prefix, and lines in POSIX mode 33
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -eo posix; f() { :; }
a[0]=1 f
echo on $?

### a prefix inside a function with a prefix, and lines in POSIX mode 34
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo e' ERR; trap 'false' DEBUG; echo a; false; echo b

### a prefix inside a function with a prefix, and lines in POSIX mode 35
mkdir dir; for f in a b dir/x; do echo $f > $f; done
set -E; trap 'echo e' ERR; f() { trap 'false' DEBUG; echo a; }; f; echo b

### a prefix inside a function with a prefix, and lines in POSIX mode 36
mkdir dir; for f in a b dir/x; do echo $f > $f; done
trap 'echo d; false' DEBUG; trap 'echo e; trap "echo n; false" DEBUG' ERR; false; echo b

### a program whose redirections run commands, in a script that may send signals to itself 1
c() { kill -0 $$; }; c; x=abc; n=3
/bin/cat <<E >f
$(echo b)${x#a} $((n+1))
E
echo "= $?"; cat f; /bin/cat <<< "`echo b`${x#a}"; /bin/sh -c 'sleep .02; cat; exit 5' <<< "$(echo b)$x" >f; echo "= $?"; cat f

### a program whose redirections run commands, in a script that may send signals to itself 2
trap 'x=9' USR1; kill -USR1 $$; x=abc
g() { /bin/sh -c 'sleep .02; cat' <<E >f
$(echo b)${x#a}
E
cat f; v=$(/bin/cat <<< "$(echo b)${x#a}"); echo "$v $?"; }; g; ( /bin/cat <<< "$(echo b)${x#a}" >f; echo "s $?" ); cat f

### a program whose redirections run commands, in a script that may send signals to itself 3
c() { kill -0 $$; }; x=abc; echo hi | grep "$(echo h)"; echo "${PIPESTATUS[*]}"
echo i | /bin/cat <<< "$(echo b)${x#a}" >f; cat f; /bin/cat <<< "$(echo b)${x#a}" | cat; /bin/cat "$(echo f)" > "g$(echo b)$x" & wait $!; echo "w $?"; cat g*
if /bin/grep -q nosuch <<< "$(echo b)${x#a}"; then echo y; else echo n; fi

### a program whose redirections run commands, in a script that may send signals to itself 4
c() { kill -0 $$; }; x=abc
/bin/cat <<< "$(echo last)${x#a}"

### an EXIT trap in a loop or an if that is a stage, when an error ends it 1
for i in 1 2; do trap 'echo "T$?"' EXIT; exec nosuchcommand; done | cat
if :; then trap 'echo "T$?"' EXIT; exec nosuchcommand; fi & wait $!; echo $?

### an EXIT trap in a loop or an if that is a stage, when an error ends it 2
for i in 1 2; do trap 'echo "T$?"' EXIT; set -e; eval 'if'; done | cat
echo i | if :; then trap 'echo "T$?"' EXIT; set -e; . ./none; fi; echo $?
for i in 1 2; do trap 'echo "T$?"' EXIT; set -e; false; done | cat

### execfail keeps only the shell itself
shopt -s execfail; exec nosuchcommand; echo "on $?"; (exec nosuchcommand; echo on); echo $?; x=$(exec /no/such; echo on); echo "$? $x"; { exec nosuchcommand; echo on; } | cat

### lastpipe and the words of a program 1
shopt -s lastpipe; echo i | /bin/echo "${x:=5}"; echo "$x"; echo i | V=${y:=6} /bin/echo k; echo "$y"; echo i | /bin/echo $((n += 2)); echo $n

### lastpipe and the words of a program 2
shopt -s lastpipe; trap 'echo "T$?"' EXIT; f() { echo i | /bin/echo "${x?gone}"; echo on; }; (f; echo on); echo $?; f; echo on

### a broken eval as a stage in POSIX mode
set -o posix; eval 'if' | cat; echo "${PIPESTATUS[*]}"; { eval 'if'; } | cat; echo "${PIPESTATUS[*]}"; (eval 'if'); echo $?; eval 'if' & wait $!; echo $?

### BASH_SUBSHELL in the words of a program's redirections, and of stages
x=abc; w='$BASH_SUBSHELL-$(echo $BASH_SUBSHELL)${x%c}'; for c in "/bin/cat <<< \"$w\"" "( /bin/cat <<< \"$w\" )" "y=\$(/bin/cat <<< \"$w\"); echo \$y" "echo i | /bin/echo \"$w\"" "echo i | /bin/echo \"$w\" & wait" "echo \"$w\" | cat & wait" "echo i | echo a > \"q$w\"; echo q*; rm q*" "f() { echo b; }; f > \"q$w\" | cat; echo q*; rm q*" "echo i | while read l; do /bin/cat <<< \"$w\"; done"; do eval "$c"; done

### keys of brackets and quotes, as unset and its like find them
D='declare -A A=(["["]=l ["]"]=r ["a]b"]=m ["x[y"]=n ["][" ]=c ["\$x"]=d ["a\\b"]=e [q]=q)'
for o in -u -s; do
  eval "$D"; shopt $o assoc_expand_once; for k in "${!A[@]}"; do unset A[$k]; done; echo "$o bare ${#A[@]}"
  eval "$D"; for k in "${!A[@]}"; do unset A["$k"]; done; echo "quoted key ${#A[@]}"
  eval "$D"; for k in "${!A[@]}"; do unset "A[$k]"; done 2>/dev/null; printf '%q ' "${!A[@]}"; echo
  eval "$D"; for k in "${!A[@]}"; do command unset A[$k]; done; echo "command ${#A[@]}"
  eval "$D"; for k in "${!A[@]}"; do builtin unset A[$k]; done 2>/dev/null; printf '%q ' "${!A[@]}"; echo
  eval "$D"; for k in "${!A[@]}"; do printf -v A[$k] X; done 2>/dev/null; echo "${A[@]}"
  eval "$D"; for k in "${!A[@]}"; do read "A[$k]" <<< X; done 2>/dev/null; echo "${A[@]}"
  eval "$D"; for k in "${!A[@]}"; do declare A[$k]=X; done 2>/dev/null; echo "${A[@]}"
  eval "$D"; for k in "${!A[@]}"; do [[ -v A[$k] ]] && echo "has $k"; test -v "A[$k]" && echo "test $k"; done 2>/dev/null
done
k='$(echo ran >&2)'; A[$k]=1; unset A[$k]; echo "${#A[@]}"; unset 'A[$k]'

### the stack of folders by number
for c in "dirs +0" "dirs -1" "dirs -v +1" "dirs +4" "dirs +x" "pushd +1" "pushd -0" "pushd +4" "pushd -n /tmp" "pushd -n +1" "pushd -" "popd +1" "popd -0" "popd -n" "popd -n +0" "popd +9" "popd x" "pushd +1 +2"; do cd /; dirs -c; pushd /usr; pushd /etc; pushd /var; echo "# $c"; $c; echo "$? $PWD"; dirs; done 2>&1; dirs -c; popd +1; pushd +1; dirs +1

### wait -p with an element
declare -A A; sleep 0 & p=$!; wait -n -p A[x]; [[ ${A[x]} == $p ]]; echo $?; (exit 3) & p=$!; wait -p 'B[2]' $p; echo $? ${!B[@]}; [[ ${B[2]} == $p ]]; echo $?; C[1]=5; wait -n -p 'C[1]'; echo $? "${C[@]}"; wait -p 'A['; echo $?; wait -p 'A[]'; echo $?

### an option that doesn't exist, and the script goes on
exec --foo; echo $?

### the end word of a here-document over two lines
for t in $'cat <<EOF\na\nEO\\\nF\necho after' $'cat <<EOF\n\\\nEOF\necho after' $'cat <<EOF\na\\\nEOF\necho after\nEOF' $'cat <<\'EOF\'\na\nEO\\\nF\nEOF\necho after' $'cat <<-EOF\n\ta\n\tEO\\\n\tF\n\tEOF\necho after' $'x=$(cat <<EOF\na\nEO\\\nF\n)\necho "[$x]" after' $'cat <<EOF\na\n\\\nE\\\nO\\\nF\necho after' $'cat <<EOF\nEO\\\\\nF\nEOF\necho after'; do echo "$t" > t; . ./t; eval "$t"; "$BASH" t; "$BASH" < t; rm t; done

### a backslash between the double quotes of an end word
printf 'cat <<"E\\F"\na\nEF\nE\\F\necho after\n' > t; . ./t; printf 'cat <<"E\\$F"\na\nE$F\necho after\n' > t; . ./t; printf 'cat <<"E\\\\"\na\nE\\\necho after\n' > t; . ./t; printf 'cat <<E\\F\na\nEF\necho after\n' > t; . ./t; rm t

### GLOBIGNORE from the environment
touch f1 f2 .h; export GLOBIGNORE=f1; "$BASH" -c 'echo *; GLOBIGNORE=$GLOBIGNORE; echo *; unset GLOBIGNORE; echo *'; "$BASH" -c '(GLOBIGNORE=f2; echo *); echo *'; "$BASH" -p -c 'echo *'; rm f1 f2 .h

### a blank behind a backslash at the end of what read gets
for t in 'a\ ' 'a \ ' 'a b\ ' 'a b c\ ' 'a  \ \ ' '\ ' 'a\ \ ' 'a:b\ :' 'a: \ '; do for f in $' \t\n' ' :' ':'; do IFS=$f read x <<< "$t"; IFS=$f read y z <<< "$t"; IFS=$f read -a A <<< "$t"; echo "<$x> <$y> <$z> ${#A[@]} <${A[*]}>"; done; done

### tabs of the line behind a joined one
printf 'cat <<-E\n\\\n\t\tx\n\ta\\\n\tb\n\\\n\tE\necho after\n' > t; . ./t; rm t

### references to an element, also through another reference
g() { local -n o=$1; echo "${o-none} ${!o}"; o=new; o+=er; printf -v o %s "${o}s"; }; f() { local -n p=$1; g p; }
declare -A h=([k]=v); declare -n q='h[k]'; f q; declare -p h; a=(1 2); declare -n q='a[1]'; f q; declare -p a; f 'a[0]'; declare -p a
a=(1 2); declare -n r=q; ((r++)); let r+=5; echo "${a[@]} $((r)) ${#r}"; declare r=8; declare -p a; declare -i r; r=2+3; declare -p a; export r; readonly r=1; unset r; declare -p a q r
a=(x yy); declare -n r='a[1]'; for t in '[[ -v r ]]' 'test -v r' '[[ -n $r ]]' '[[ -R r ]]' 'mapfile -t r <<< 1' 'read -a r <<< 1' 'printf -v "r[0]" 1' 'printf -v r %s p'; do eval "$t"; echo "$t $?"; done; declare -p a; x='a[1]'; declare -n x; echo "$x"; declare -p x

### a key behind a reference runs only where bash looks at it
for k in '$(echo ran >&2)' 'x]+$(echo ran >&2)' '[$(echo ran >&2)'; do for u in ': "$r"' r=1 r+=1 ': ${#r}' '[[ -v r ]]' 'test -v r' ': ${!r}' 'unset r' 'printf -v r 1' 'declare r=1' '((r))'; do (declare -a a; declare -n q="a[$k]"; declare -n r=q; echo "$u" >&2; eval "$u"); done; done

### a script that wants lines of the history back
printf 'set -o history -H\necho a; [[ a != b ]]; echo "a!" '"'a!b'"' \\!x $! # !!\necho !=\n' > t; "$BASH" t; rm t
