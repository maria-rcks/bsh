/* What Blood can't say itself: system calls that answer -errno, vfork, signal handlers, and a few parts of libc. */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <locale.h>
#include <math.h>
#include <regex.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sched.h>
#include <sys/mman.h>
#include <sys/syscall.h>
#include <sys/wait.h>
#include <unistd.h>

extern unsigned long bsh_state_mem[];

long bsh_sys(long n, long a, long b, long c, long d, long e, long f) {
  long r;
  register long r10 __asm__("r10") = d, r8 __asm__("r8") = e, r9 __asm__("r9") = f;
  __asm__ volatile("syscall" : "=a"(r) : "a"(n), "D"(a), "S"(b), "d"(c), "r"(r10), "r"(r8), "r"(r9) : "rcx", "r11", "memory");
  return r;
}

/* Shared state in prim.ll (@bsh_state_mem) managed by src/sig.blood and src/os.blood. */
#define ST_WAITING   (*(volatile unsigned long *)&bsh_state_mem[11])
#define ST_QUIT_OWN  (bsh_state_mem[17])
#define ST_INT_OWN   (bsh_state_mem[18])
#define ST_HANDED    (bsh_state_mem[20])
extern void bsh_on_signal(int);
struct ksig { void (*fn)(int); unsigned long flags; void (*restorer)(void); unsigned long mask; };
static void plain_signal(int s, void (*fn)(int)) {
  struct ksig a = {fn, 0, 0, 0};
  bsh_sys(SYS_rt_sigaction, s, (long)&a, 0, 8, 0, 0);
}
static void hand_child(void) {
  if (ST_HANDED >> SIGCHLD & 1) plain_signal(SIGCHLD, SIG_IGN);
  if (ST_HANDED >> SIGINT & 1) plain_signal(SIGINT, SIG_IGN);
}

/* Starts a program. ops are pairs (from, to): from >= 0 copies a descriptor, -1 closes `to`. flags: 1 the shell ignores
   SIGPIPE only for itself, 2 ignore SIGINT and SIGQUIT (a background command), 8 there are traps, 16 the shell is a
   prompt and treats SIGINT, SIGQUIT and SIGTERM in its own way, 32 Ctrl+C is the program's until bsh_wait ends. The program joins the process group `group`
   (0 a new one, -1 none), which then gets the terminal `tty` unless that is -1. Answers the pid, or
   -errno when the program didn't start. */
long bsh_spawn(const char *path, char *const *argv, char *const *envp, const int *ops, unsigned long n, int flags, int group, int tty) {
  volatile int err = 0;
  sigset_t all, old;
  int traps = flags & 8;
  if (traps) { sigfillset(&all); sigprocmask(SIG_BLOCK, &all, &old); }
  pid_t p = vfork();
  if (p == 0) {
    if (group >= 0) {
      setpgid(0, group);
      if (tty >= 0) tcsetpgrp(tty, group ? group : (pid_t)bsh_sys(SYS_getpid, 0, 0, 0, 0, 0, 0));
      signal(SIGTSTP, SIG_DFL); signal(SIGTTIN, SIG_DFL); signal(SIGTTOU, SIG_DFL);
    }
    if (flags & 1) signal(SIGPIPE, SIG_DFL);
    if (flags & 16) { signal(SIGINT, SIG_DFL); signal(SIGQUIT, SIG_DFL); signal(SIGTERM, SIG_DFL); }
    if (ST_QUIT_OWN == 2) signal(SIGQUIT, SIG_DFL); /* the handler goes by itself */
    if (ST_INT_OWN) signal(SIGINT, SIG_DFL);
    if (flags & 2) { signal(SIGINT, SIG_IGN); signal(SIGQUIT, SIG_IGN); }
    for (unsigned long i = 0; i < n; i += 2) {
      int from = ops[i], to = ops[i + 1];
      long r = 0;
      if (from < 0) bsh_sys(SYS_close, to, 0, 0, 0, 0, 0);
      else if (from == to) r = bsh_sys(SYS_fcntl, from, F_SETFD, 0, 0, 0, 0);
      else r = bsh_sys(SYS_dup2, from, to, 0, 0, 0, 0);
      if (r < 0) { err = (int)-r; _exit(126); }
    }
    if (traps) {
      for (int s = 1; s < 32; s++) { struct sigaction a; if (sigaction(s, 0, &a) == 0 && a.sa_handler == bsh_on_signal) signal(s, SIG_DFL); }
      sigprocmask(SIG_SETMASK, &old, 0);
    }
    hand_child();
    err = (int)-bsh_sys(SYS_execve, (long)path, (long)argv, (long)envp, 0, 0, 0);
    _exit(127);
  }
  int e = errno;
  if (traps) sigprocmask(SIG_SETMASK, &old, 0);
  if (p < 0 || err) ST_WAITING = 0;
  if (p < 0) return -e;
  if (err) { int s; while (waitpid(p, &s, 0) < 0 && errno == EINTR) {} return -err; }
  return p;
}

/* CLONE_VM trampoline for src/spawn.blood: enters bsh_in_seat(seat) on the child's stack. */
extern void bsh_in_seat(unsigned long);
long bsh_clone_seat(unsigned long seat, unsigned long stack_top) {
  long r;
  register long tid __asm__("r10") = (long)seat, tls __asm__("r8") = 0;
  long *top = (long *)stack_top;
  top[0] = (long)seat;
  __asm__ volatile("syscall\n\ttest %%rax, %%rax\n\tjnz 1f\n\txor %%ebp, %%ebp\n\tpop %%rdi\n\tand $-16, %%rsp\n\tcall *%[go]\n\tud2\n1:"
    : "=a"(r) : "a"(SYS_clone), "D"((long)(CLONE_VM | CLONE_CHILD_CLEARTID | SIGCHLD)), "S"(top), "d"(0L), "r"(tid), "r"(tls), [go] "b"(bsh_in_seat) : "rcx", "r11", "memory");
  return r;
}

/* POSIX regular expressions. how: 1 upper and lower case are the same, 2 the pattern is a basic one, for the sake of
   back-references, 4 the text is UTF-8, 8 and 16 its beginning and end are not those of the whole text. Answers 0 match, 1 no match, 2 bad pattern. at gets pairs of offsets. */
int bsh_regex(const char *pat, const char *text, int how, int *at, unsigned long n) {
  static regex_t re; static char *last; static int lastcase = -1, wide;
  int nocase = how & 1, part = (how & 8 ? REG_NOTBOL : 0) | (how & 16 ? REG_NOTEOL : 0); how &= 7;
  if (wide != (how & 4)) { wide = how & 4; lastcase = -1; setlocale(LC_CTYPE, wide ? "C.UTF-8" : "C"); }
  regmatch_t m[64];
  if (!last || strcmp(last, pat) || lastcase != how) {
    if (last) { regfree(&re); free(last); last = 0; }
    if (regcomp(&re, pat, (how & 2 ? 0 : REG_EXTENDED) | (nocase ? REG_ICASE : 0))) return 2;
    last = strdup(pat); lastcase = how;
  }
  unsigned long k = re.re_nsub + 1;
  if (regexec(&re, text, k < 64 ? k : 64, m, part)) return 1;
  for (unsigned long i = 0; i < n / 2; i++) { at[2 * i] = i < k && i < 64 ? (int)m[i].rm_so : -2; at[2 * i + 1] = i < k && i < 64 ? (int)m[i].rm_eo : -2; }
  return 0;
}

/* Extracts x87 long double parts for %La/%LA in src/printf.blood. Returns 1 if finite, 0 for inf/nan. */
int bsh_float_hex(const char *num, int *neg, int *exp, unsigned long *mant, int *bad) {
  char *end; errno = 0;
  long double v = strtold(num, &end);
  *bad = end == num ? 2 : *end ? 1 : errno == ERANGE ? 3 : 0;
  if (!isfinite(v)) return 0;
  *neg = signbit(v) != 0; if (*neg) v = -v;
  int e = 0; unsigned long m = 0;
  if (v != 0) { v = frexpl(v, &e); m = (unsigned long)ldexpl(v, 64); e -= 4; }
  *exp = e; *mant = m;
  return 1;
}
/* printf for floating point: fmt is a checked `%...L?` directive. bad is set when num isn't all a number. */
long bsh_float(char *out, unsigned long cap, const char *fmt, const char *num, int width, int prec, int *bad) {
  char *end; errno = 0;
  long double v = strtold(num, &end);
  *bad = end == num ? 2 : *end ? 1 : errno == ERANGE ? 3 : 0;
  return snprintf(out, cap, fmt, width, prec, v);
}

/* The shell calls itself for everything that is nested, and the usual 8 MB end long before bash gives up. So it runs on a
   stack of its own; only what is used of it takes memory. The page below stays closed: whoever gets there is ended. */
int bsh_main(int argc, char **argv, char **envp);
__attribute__((weak)) int main(int argc, char **argv, char **envp) {
  bsh_state_mem[0] = (unsigned long)argc;
  bsh_state_mem[1] = (unsigned long)argv;
  bsh_state_mem[2] = (unsigned long)envp;
  for (unsigned long size = 1ul << 30; size >= 1ul << 25; size >>= 1) {
    char *m = mmap(0, size, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE | MAP_STACK, -1, 0);
    if (m == MAP_FAILED) continue;
    madvise(m, size, MADV_NOHUGEPAGE);
    mprotect(m, 4096, PROT_NONE);
    bsh_state_mem[3] = (unsigned long)m;
    int r; char *top = m + size - 64;
    __asm__ volatile("mov %%rsp, %%rbx\n\tmov %[top], %%rsp\n\tcall bsh_main\n\tmov %%rbx, %%rsp"
      : "=a"(r), "+D"(argc), "+S"(argv), "+d"(envp) : [top] "r"(top) : "rbx", "rcx", "r8", "r9", "r10", "r11", "memory", "cc",
        "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5", "xmm6", "xmm7", "xmm8", "xmm9", "xmm10", "xmm11", "xmm12", "xmm13", "xmm14", "xmm15");
    return r;
  }
  return bsh_main(argc, argv, envp);
}
