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
