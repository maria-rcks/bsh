### names in en_US order
unset LC_ALL; export LANG=en_US.UTF-8
touch hello hello.py hello_preamble.sh hello-test.sh Zoo apple Apple banana B2 b1 _x .hid '~t' '#n' a_b a.b ab aB a-b 'a b' 10 9 1a A1 z Z '$d'; echo *; echo [a-c]*; echo .*
LANG=C; echo *; LC_COLLATE=en_US.UTF-8; echo *; LC_ALL=C; echo *; LC_ALL=; LC_COLLATE=xx_YY; echo *
### comparing in en_US order
unset LC_ALL; LANG=en_US.UTF-8; for a in a B b A 1 _ a_b ab '$' ''; do for b in a B b A 1 _ a_b ab '$' ''; do [[ $a < $b ]] && echo -n "$a<$b "; [[ $a > $b ]] && echo -n "$a>$b "; done; done; echo; [ B \< a ]; echo $?
### characters and bytes
x=héllo; echo ${#x} ${x:1:1} ${x^^} ${x/é/e}; case é in ?) echo one;; esac; LC_ALL=C; echo ${#x}; case é in ?) echo one;; ??) echo two;; esac
