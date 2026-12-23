/* What Blood can't say itself: system calls that answer -errno, vfork, signal handlers, and a few parts of libc. */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <pwd.h>
#include <regex.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/resource.h>
#include <sys/syscall.h>
#include <sys/time.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

extern char **environ;

long bsh_sys(long n, long a, long b, long c, long d, long e, long f) {
  long r;
  register long r10 __asm__("r10") = d, r8 __asm__("r8") = e, r9 __asm__("r9") = f;
  __asm__ volatile("syscall" : "=a"(r) : "a"(n), "D"(a), "S"(b), "d"(c), "r"(r10), "r"(r8), "r"(r9) : "rcx", "r11", "memory");
  return r;
}

/* Signals. A handler only counts; the shell runs traps between commands. */
static volatile sig_atomic_t got[65];
static volatile sig_atomic_t any;
static int home;
static void on_signal(int s) {
  if (bsh_sys(SYS_getpid, 0, 0, 0, 0, 0, 0) != home) return; /* a vfork child shares this memory */
  got[s] = 1; any = 1;
}
int bsh_pending(void) { return any; }
int bsh_got(int s) { return got[s]; }
int bsh_next_signal(void) {
  any = 0;
  for (int i = 1; i < 65; i++) if (got[i]) {
    got[i] = 0;
    for (int j = 1; j < 65; j++) if (got[j]) any = 1;
    return i;
  }
  return 0;
}
void bsh_forked(void) { home = getpid(); for (int i = 0; i < 65; i++) got[i] = 0; any = 0; }
/* how: 0 default, 1 ignore, 2 count */
int bsh_signal(int s, int how) {
  struct sigaction a; memset(&a, 0, sizeof a); home = getpid();
  a.sa_handler = how == 0 ? SIG_DFL : how == 1 ? SIG_IGN : on_signal;
  return sigaction(s, &a, 0);
}
int bsh_ignored(int s) { struct sigaction a; return sigaction(s, 0, &a) == 0 && a.sa_handler == SIG_IGN; }

/* Starts a program. ops are pairs (from, to): from >= 0 copies a descriptor, -1 closes `to`. flags: 1 the shell ignores
   SIGPIPE only for itself, 2 ignore SIGINT and SIGQUIT (a background command), 8 there are traps, 16 the shell is a
   prompt and treats SIGINT, SIGQUIT and SIGTERM in its own way. The program joins the process group `group`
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
      for (int s = 1; s < 32; s++) { struct sigaction a; if (sigaction(s, 0, &a) == 0 && a.sa_handler == on_signal) signal(s, SIG_DFL); }
      sigprocmask(SIG_SETMASK, &old, 0);
    }
    err = (int)-bsh_sys(SYS_execve, (long)path, (long)argv, (long)envp, 0, 0, 0);
    _exit(127);
  }
  int e = errno;
  if (traps) sigprocmask(SIG_SETMASK, &old, 0);
  if (p < 0) return -e;
  if (err) { int s; while (waitpid(p, &s, 0) < 0 && errno == EINTR) {} return -err; }
  return p;
}
long bsh_fork(void) { pid_t p = fork(); if (p == 0) bsh_forked(); return p < 0 ? -errno : p; }

/* The environment as one block of NUL-ended strings; answers the length wanted. */
unsigned long bsh_environ(char *out, unsigned long cap) {
  unsigned long n = 0;
  for (char **e = environ; e && *e; e++) { unsigned long l = strlen(*e) + 1; if (n + l <= cap) memcpy(out + n, *e, l); n += l; }
  return n;
}
/* argv the same way. It lies right before the environment: argc, argv, 0, environment. */
static char **args; static long nargs;
__attribute__((constructor)) static void find_args(void) {
  char **p = environ - 1;
  while ((long)p[-1] != nargs) p--, nargs++;
  args = p;
}
unsigned long bsh_args(char *out, unsigned long cap) {
  unsigned long n = 0;
  for (int i = 0; i < nargs; i++) { unsigned long l = strlen(args[i]) + 1; if (n + l <= cap) memcpy(out + n, args[i], l); n += l; }
  return n;
}

/* POSIX extended regular expressions. Answers 0 match, 1 no match, 2 bad pattern. at gets pairs of offsets. */
int bsh_regex(const char *pat, const char *text, int nocase, int *at, unsigned long n) {
  static regex_t re; static char *last; static int lastcase = -1;
  regmatch_t m[64];
  if (!last || strcmp(last, pat) || lastcase != nocase) {
    if (last) { regfree(&re); free(last); last = 0; }
    if (regcomp(&re, pat, REG_EXTENDED | (nocase ? REG_ICASE : 0))) return 2;
    last = strdup(pat); lastcase = nocase;
  }
  if (regexec(&re, text, 64, m, 0)) return 1;
  unsigned long k = re.re_nsub + 1;
  for (unsigned long i = 0; i < n / 2; i++) { at[2 * i] = i < k && i < 64 ? (int)m[i].rm_so : -2; at[2 * i + 1] = i < k && i < 64 ? (int)m[i].rm_eo : -2; }
  return 0;
}

/* printf for floating point: fmt is a checked `%...L?` directive. bad is set when num isn't all a number. */
long bsh_float(char *out, unsigned long cap, const char *fmt, const char *num, int width, int prec, int *bad) {
  char *end; errno = 0;
  long double v = strtold(num, &end);
  *bad = end == num ? 2 : *end ? 1 : errno == ERANGE ? 3 : 0;
  return snprintf(out, cap, fmt, width, prec, v);
}
long bsh_strftime(char *out, unsigned long cap, const char *fmt, long t) {
  time_t v = t; struct tm tm; tzset(); localtime_r(&v, &tm); return (long)strftime(out, cap, fmt, &tm);
}
/* A home folder by user name; an empty name means the current user. what: 0 home, 1 name, 2 shell */
long bsh_user(const char *name, char *out, unsigned long cap, int what) {
  struct passwd *p = *name ? getpwnam(name) : getpwuid(getuid());
  if (!p) return -1;
  const char *s = what == 0 ? p->pw_dir : what == 1 ? p->pw_name : p->pw_shell;
  unsigned long n = strlen(s); if (n > cap) n = cap; memcpy(out, s, n); return (long)n;
}
void bsh_set_tz(const char *v) { if (v) setenv("TZ", v, 1); else unsetenv("TZ"); tzset(); }
/* user, system, children's user and system time in microseconds, then the clock */
void bsh_times(long *t) {
  struct rusage a, b; struct timeval v; getrusage(RUSAGE_SELF, &a); getrusage(RUSAGE_CHILDREN, &b); gettimeofday(&v, 0);
  t[0] = a.ru_utime.tv_sec * 1000000L + a.ru_utime.tv_usec; t[1] = a.ru_stime.tv_sec * 1000000L + a.ru_stime.tv_usec;
  t[2] = b.ru_utime.tv_sec * 1000000L + b.ru_utime.tv_usec; t[3] = b.ru_stime.tv_sec * 1000000L + b.ru_stime.tv_usec;
  t[4] = v.tv_sec * 1000000L + v.tv_usec;
}
long bsh_limit(int what, int hard, long value, int set) {
  struct rlimit r; if (getrlimit(what, &r)) return -2;
  if (!set) { rlim_t v = hard ? r.rlim_max : r.rlim_cur; return v == RLIM_INFINITY ? -1 : (long)v; }
  rlim_t v = value < 0 ? RLIM_INFINITY : (rlim_t)value;
  if (hard & 1) r.rlim_max = v; if (hard & 2) r.rlim_cur = v;
  return setrlimit(what, &r) ? -errno : 0;
}
const char *bsh_errtext(int e);
