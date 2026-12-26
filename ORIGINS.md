# Where this comes from

bsh is MIT licensed. Nothing in it comes from bash's source or that of any other shell under the GPL, and nobody who writes it opens that source.

| Part | From |
|---|---|
| Grammar, expansions, builtins | the POSIX standard, bash's manual, and running bash 5.2.21 |
| Texts of messages, usage lines, `declare -f` | what bash prints |
| Order of associative arrays | found by experiment: keys and sizes were tried until a public hash (FNV-1) and a rule for growing gave bash's order for thousands of keys |
| `$RANDOM` after a seed | the minimal standard generator of Park and Miller, a published one, checked against the numbers bash prints |
| Order of names in `en_US` and its relatives | modelled from the C library's answers for 120,000 pairs of names |
| How a small static binary is built (`build.sh`) | bcore, MIT, by the same author |
| C functions written in Blood (`prim.ll`, the exports in `build.sh`) | the way comes from blibc, MIT, by the same author; written anew |
| `memcpy`, `memmove` and `memset` in LLVM IR (`prim.ll`) | own work |
| `src/order.txt` and its use in `build.sh`: what every start runs stands side by side in the program | from bcore, MIT, by the same author; the list was recorded with bsh |
| The idea of subshells without a process | known from ksh93; written from scratch, its source was not read |

Tests and one-liners were written for this repository. Oils' spec cases, real scripts and their sources are fetched when needed and never kept here.
