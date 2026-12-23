# Climb log

**The goal: every row of [the numbers](numbers.md) won against every other shell.** Work goes to the row that is furthest behind and that people use most. A change stays only if its row wins by more than the noise, no other row loses, and all tests pass.

Start: commit 3d154dc on December 23, 2026, best of all twelve shells in 45 of 69 rows, level in 10, behind in 14. Commit 85badac: 47, 9 and 13. The machine was up to 1.5 times slower in the second run, for all shells alike, so rows are compared by ratios.

## Kept

| Change | Row | Before | After |
|---|---|--:|--:|
| one copy of the script's text, and room for its code set aside at once | 20,000 lines of functions, time | 22.1 ms | 18.3 ms |
| | the same, memory | 8.5 MB | 6.5 MB |
| programs in pipelines and in the background start side by side: the shell goes on before they have begun | 300 programs started with `&` | 23.5 ms | 16.7 ms |
| | three programs in a pipeline, 150 times | 94 ms | 85 ms |
| names are sorted eight bytes at a time, and one pattern's buffers serve the next | `*` over 2,000 names, 40 times | 29.5 ms | 23.4 ms |
| | `*/[a-c]*.txt` over 50 folders, 40 times | 16.1 ms | 14.0 ms |
| a pattern that ends in ordinary characters is compared with the end of the text only | `case` with `*.txt` and 560 characters, 30,000 times | 149 ms | 20 ms |
| in a large script or sourced file a function is read, but built only when it is called first | 18,760 lines of functions, time | 12.9 ms | 9.7 ms |
| | the same, memory | 6.4 MB | 2.2 MB |
| | loaded with `.`, memory | 6.7 MB | 2.6 MB |
| an allocator for one thread, which starts in memory that the program already has, `src/alloc.blood` (in C at first, the same instructions within 0.5 %) | `-c 'echo hi'` | 0.39 ms, 37 system calls | 0.34 ms, 19 |
| | `*/[a-c]*.txt` over 50 folders | 4.06 ms | 3.47 ms |
| | 20,000 lines of functions, never called | 7.06 ms | 6.35 ms |
| | 20,000 lines read with `while read` | 6.98 ms | 6.12 ms |
| | memory with 20,000 lines of functions | 2.7 MB | 2.8 MB |
| the long output of a `$( )` changes places with the buffer it goes to instead of being copied | memory with a 1 MB variable | 4.6 MB | 3.6 MB |

All but the first change are from a machine with 8 processors, old and new in turn, medians. dash took 25.5, 111, 26.1, 13.0, 70 and 9.3 ms there, and 4.4 MB; for the four times of the allocator, measured on two machines, 0.48, 3.60, 6.02 and 326 ms.

## Tried and dropped

| Change | Row | What happened |
|---|---|---|
| ask the kernel once for news of all background programs instead of once for each | 300 programs started with `&` | no difference: the time goes into starting them one after the other. Kept anyway, because the number of calls no longer grows with the number of jobs |

## What limits the rows behind

- **BusyBox ash with small tools.** `basename`, `grep` and others are part of its own program and start no process. bsh needs the same: tools it can run itself, with the output of the GNU ones.
- **Parsing.** Half of the time goes into looking at the text character by character.
- **Patterns for file names** that go through several folders. Three quarters of the time is the kernel reading them.
- **Size.** 1.4 MB against dash's 127 KB. Two thirds are the shell itself, the rest is Blood's runtime and the C library.
