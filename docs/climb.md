# Climb log

**The goal: every row of [the numbers](numbers.md) won against every other shell.** Work goes to the row that is furthest behind and that people use most. A change stays only if its row wins by more than the noise, no other row loses, and all tests pass.

Start: commit 3d154dc on December 23, 2026, best of all twelve shells in 45 of 69 rows, level in 10, behind in 14. Commit 85badac: 47, 9 and 13. The machine was up to 1.5 times slower in the second run, for all shells alike, so rows are compared by ratios.

## Kept

| Change | Row | Before | After |
|---|---|--:|--:|
| one copy of the script's text, and room for its code set aside at once | 20,000 lines of functions, time | 22.1 ms | 18.3 ms |
| | the same, memory | 8.5 MB | 6.5 MB |

## Tried and dropped

| Change | Row | What happened |
|---|---|---|
| ask the kernel once for news of all background programs instead of once for each | 300 programs started with `&` | no difference: the time goes into starting them one after the other. Kept anyway, because the number of calls no longer grows with the number of jobs |

## What limits the rows behind

- **BusyBox ash with small tools.** `basename`, `grep` and others are part of its own program and start no process. bsh needs the same: tools it can run itself, with the output of the GNU ones.
- **Parsing and holding files of functions.** dash keeps a function as a tree without its text. bsh keeps the text too, because `declare -f` and exported functions need it.
- **Programs in the background.** bsh starts them with `vfork` and waits until each has begun. dash forks and goes on at once, so on several processors its programs begin side by side: 70 ms against 184 for 300 of them.
- **Patterns for file names** that go through several folders.
- **Size.** 1.1 MB against dash's 127 KB. Two thirds are the shell itself, the rest is Blood's runtime and the C library.
