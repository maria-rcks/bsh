# compgen and complete, which completion scripts are made of.

### words
compgen -W 'b a ab c' a; echo $?; compgen -W 'x y' z; echo $?; compgen -W '"a b" ac $HOME `echo ad`' a; IFS=:; compgen -W 'a b:ac:b' a; compgen -W 'one two'

### names of all kinds
f1() { :; }; f2() { :; }; v1=1; v2=2; export v3=3; arr1=(1); alias al1=x al2=y
compgen -A function f; compgen -v v; compgen -A variable v; compgen -e v; compgen -A arrayvar arr; compgen -a al; compgen -A alias al; compgen -b ec; compgen -A builtin ec; compgen -k f; compgen -A keyword wh; compgen -A shopt glob; compgen -A setopt no; compgen -A signal SIGU; compgen -A enabled ec; compgen -A disabled e; echo $?

### files and folders
mkdir -p d1/sub d2; touch f1 f2 'f 3' .hid d1/x; ln -s d1 ld; ln -s nowhere bad
compgen -f | sort; echo; compgen -f f | sort; echo; compgen -d | sort; echo; compgen -d d | sort; compgen -f d1/ | sort; compgen -f ./f | sort; compgen -f .h; compgen -f nope; echo $?; compgen -o dirnames d1/; compgen -f 'f\ '; compgen -f '~/'; echo $?

### commands
f_cmd() { :; }; compgen -c f_c; compgen -c whil; compgen -c compge | sort -u; compgen -A command basenam | sort -u; mkdir d; echo 'x' >d/xprog; chmod +x d/xprog; echo >d/xno; PATH=$PWD/d:/bin compgen -c xpro; PATH=$PWD/d compgen -c xn; echo $?

### filters, prefix and suffix
compgen -X '*b' -W 'ab ac b'; compgen -X '!*b' -W 'ab ac b'; compgen -X '&*' -W 'ab ac b' a; compgen -P '<' -S '>' -W 'a b'; compgen -P x -W 'xa b' x; touch a.c b.c c.h; compgen -G '*.c' | sort; compgen -f -X '!*.c' | sort; compgen -f -X '*.c' | sort; compgen -W 'a b' -X '' ; compgen -X '&b' -W 'ab abb' a

### functions
f() { COMPREPLY=(x "a b" "$1" "$2" "$3" "$#"); }
compgen -F f; echo $?; compgen -F f word; compgen -F nofunc; echo $?
g() { COMPREPLY=(); }; compgen -F g; echo $?; compgen -F g -W 'q r'

### mistakes
compgen -Z; echo $?; compgen -A nothing; echo $?; compgen -o nothing; echo $?; compgen -A; echo $?; compgen; echo $?; compgen a; echo $?; compgen -W 'a' -- a b; echo $?; compgen -W 'a -b' -- -; echo $?

### complete keeps what it is given
complete -W 'a b' one two; complete -F f -o nospace -o default three; complete -A function -A variable -f four; complete -P p -S s -X '*.o' -G '*.c' five; complete -C 'cmd x' six; complete -d seven; complete -u -g -j eight
for i in one two three four five six seven eight; do complete -p $i; done; complete -p nothere; echo $?
complete | sort; complete -r one; complete -p one; echo $?; complete -r nothere; echo $?; complete -r; complete; echo $?

### complete for the rest
complete -D -F d; complete -E -W 'x'; complete -I -c; complete -p -D; complete -p -E; complete -p | sort; complete -r -D; complete -p -D; echo $?

### complete and wrong names
complete -F; echo $?; complete -W x; echo $?; complete; echo $?; complete -Z a; echo $?; complete -A bad a; echo $?; complete -o bad a; echo $?; complete -W "it's" q; complete -p q; complete -F 'no name' z; echo $?; complete -p z

### compopt
compopt -o nospace; echo $?; complete -W 'a' x; compopt -o nospace x; complete -p x; compopt +o nospace x; complete -p x; compopt x; compopt -o nothing x; echo $?; compopt -o nospace nothere; echo $?

### errors while compgen works
compgen -W 'foo $(( 1 / 0 )) bar'; echo no
echo $?; f() { COMPREPLY=(foo bar); COMPREPLY+=( $((1/0)) ); }; compgen -F f foo; echo no
echo $?; PA_F() { :; }; PA_V=1; compgen -v -A function PA_
