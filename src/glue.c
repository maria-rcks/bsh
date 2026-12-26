/* What Blood can't say itself: system calls that answer -errno, vfork, signal handlers, and a few parts of libc. */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <locale.h>
#include <math.h>
#include <pwd.h>
#include <regex.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sched.h>
#include <sys/mman.h>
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
/* Signals that end the shell. Nobody has a trap for them, but the EXIT trap still has to run (`guard`), and a Ctrl+C
   while a program runs (`waiting`) is that program's: only if it dies of it does the shell end too. */
static int guard, int_asked;
static volatile sig_atomic_t doom, waiting, int_seen;
struct ksig { void (*fn)(int); unsigned long flags; void (*restorer)(void); unsigned long mask; };
static void plain_signal(int s, void (*fn)(int)) {
  struct ksig a = {fn, 0, 0, 0};
  bsh_sys(SYS_rt_sigaction, s, (long)&a, 0, 8, 0, 0);
}
/* Output that waits a little in the shell. Whoever ends it writes that first. */
static char waits[65536]; static volatile unsigned long nwaits; static int armed;
static void write_waits(void) {
  unsigned long at = 0, n = nwaits; nwaits = 0;
  while (at < n) { long r = bsh_sys(SYS_write, 1, (long)waits + at, n - at, 0, 0, 0); if (r <= 0) break; at += r; }
}
static void on_fatal(int s) {
  int me = bsh_sys(SYS_getpid, 0, 0, 0, 0, 0, 0);
  if (me == home && s == SIGINT && waiting) { int_seen = 1; return; }
  if (me == home && guard) { doom = s; any = 1; return; }
  if (me == home) write_waits();
  plain_signal(s, SIG_DFL); /* it comes again when this handler is left */
  bsh_sys(SYS_kill, me, s, 0, 0, 0, 0);
}
static int is_fatal(int s) {
  switch (s) {
    case SIGHUP: case SIGINT: case SIGILL: case SIGTRAP: case SIGABRT: case SIGBUS: case SIGFPE: case SIGSEGV: case SIGSYS:
    case SIGPIPE: case SIGALRM: case SIGTERM: case SIGXCPU: case SIGXFSZ: case SIGVTALRM: case SIGUSR1: case SIGUSR2: return 1;
  }
  return 0;
}
static void set_fatal(int s, int on) {
  struct sigaction a;
  if (sigaction(s, 0, &a) != 0 || a.sa_handler != (on ? SIG_DFL : on_fatal)) return;
  memset(&a, 0, sizeof a); a.sa_handler = on ? on_fatal : SIG_DFL; home = getpid();
  sigaction(s, &a, 0);
}
/* Whether there is an EXIT trap, which signals run too. As in bash, a signal that had a trap or was ignored when the
   first EXIT trap was set never does: after `trap - SIG` it ends the shell at once. Ctrl+C is the exception. */
static int guarded; static unsigned long bare;
void bsh_guard(int on) {
  if (guard == on) return;
  guard = on;
  if (on && !guarded) {
    struct sigaction a; guarded = 1; bare = 0;
    for (int s = 1; s < 32; s++) if (s != SIGINT && sigaction(s, 0, &a) == 0 && a.sa_handler != SIG_DFL && a.sa_handler != on_fatal) bare |= 1ul << s;
  }
  for (int s = 1; s < 32; s++) if (is_fatal(s) && !(on && bare >> s & 1)) set_fatal(s, on);
  if (!on) { int_asked = 0; doom = 0; armed = 0; }
}
int bsh_doomed(void) { return doom; }
/* All of the output that waits now: the text before is its beginning. */
void bsh_waits(const char *t, unsigned long n) {
  if (!n || n > sizeof waits) { nwaits = 0; return; }
  unsigned long had = nwaits; if (had > n) had = 0;
  memcpy(waits + had, t + had, n - had); nwaits = n;
  if (!armed && !guard) { armed = 1; set_fatal(SIGTERM, 1); set_fatal(SIGHUP, 1); int_asked = 1; set_fatal(SIGINT, 1); }
}
/* Whether a subshell has met something that bsh can't do yet. A page that all processes of a script share. */
static int *shared;
void bsh_refuse(void) { if (shared) *shared = 1; }
int bsh_refused(void) { int r = shared && *shared; if (r) *shared = 0; return r; }
void bsh_die(int s) {
  sigset_t one; sigemptyset(&one); sigaddset(&one, s);
  signal(s, SIG_DFL); sigprocmask(SIG_UNBLOCK, &one, 0); kill(getpid(), s);
}
/* Waits for a program. how: 0 only that, 1 Ctrl+C is the program's, 2 the same, but the status of another one counts. */
static void hold_int(int how) {
  if (how && !int_asked) { int_asked = 1; set_fatal(SIGINT, 1); }
  waiting = how;
}
long bsh_wait(long pid, int *st, int how) {
  long r;
  hold_int(how);
  do r = bsh_sys(SYS_wait4, pid, (long)st, 0, 0, 0, 0); while (r == -EINTR && int_seen && !any);
  waiting = 0;
  if (r != -EINTR && how == 1 && int_seen) {
    int_seen = 0;
    if (r == pid && (*st & 0x7f) == SIGINT) kill(getpid(), SIGINT);
  }
  return r;
}
int bsh_pending(void) { return any; }
int bsh_got(int s) { return got[s]; }
/* The next signal whose trap has to run. Others that wait already don't interrupt that trap, but one that comes meanwhile does. */
int bsh_next_signal(void) {
  any = 0;
  for (int i = 1; i < 65; i++) if (got[i]) { got[i] = 0; return i; }
  return 0;
}
/* Whoever stops asking before the last one: the rest must not be forgotten. */
void bsh_wake(void) { for (int i = 1; i < 65; i++) if (got[i]) any = 1; }
/* As bash does, the shell itself ignores SIGQUIT, but neither its subshells nor its programs do. */
static int quit_own, int_own; /* 1: not listened to but noticed, 2: ignored */
static volatile sig_atomic_t quit_seen;
static void on_quit(int s) {
  int me = bsh_sys(SYS_getpid, 0, 0, 0, 0, 0, 0);
  if (me == home) { quit_seen = 1; return; }
  plain_signal(s, SIG_DFL); /* a program on its way, which shares this memory */
  bsh_sys(SYS_kill, me, s, 0, 0, 0, 0);
}
/* Whether a SIGQUIT has come since the last question. */
int bsh_quit_seen(void) { int r = quit_seen; quit_seen = 0; return r; }
static int ignore_own(int s) {
  struct sigaction a, old; memset(&a, 0, sizeof a); a.sa_handler = SIG_IGN;
  return sigaction(s, &a, &old) == 0 && old.sa_handler != SIG_IGN;
}
static void not_own(int s, int *own) {
  struct sigaction a;
  if (!*own) return;
  *own = 0; sigaction(s, 0, &a);
  if (a.sa_handler == SIG_IGN || a.sa_handler == on_quit) signal(s, SIG_DFL);
}
void bsh_own_quit(int on) {
  if (on) {
    struct sigaction a, old; memset(&a, 0, sizeof a); a.sa_handler = on_quit; a.sa_flags = SA_RESTART; home = getpid();
    quit_own = 0;
    if (sigaction(SIGQUIT, &a, &old) == 0) { if (old.sa_handler == SIG_IGN) signal(SIGQUIT, SIG_IGN); else quit_own = 1; }
  } else { not_own(SIGQUIT, &quit_own); not_own(SIGINT, &int_own); }
}
/* A shell in the background ignores Ctrl+C the same way: its programs don't. */
void bsh_background(void) { if (ignore_own(SIGQUIT)) quit_own = 2; if (ignore_own(SIGINT)) int_own = 2; }
/* Signals that only programs ignore, not the shell itself. SIGCHLD: with that ignored the kernel would keep every status
   from the shell. SIGINT after `trap - INT` when it was ignored from the start. */
static unsigned handed;
static void drop_seats(void);
void bsh_forked(void) {
  drop_seats(); bsh_own_quit(0); home = getpid();
  for (int i = 0; i < 65; i++) got[i] = 0;
  if (handed >> SIGINT & 1) { handed &= ~(1u << SIGINT); plain_signal(SIGINT, SIG_IGN); }
  any = 0; doom = 0; int_seen = 0; waiting = 0; nwaits = 0; bsh_guard(0); guarded = 0; bare = 0;
}
static void hand(struct ksig *was) {
  static const int both[2] = {SIGCHLD, SIGINT};
  for (int i = 0; i < 2; i++) if (handed >> both[i] & 1) {
    if (was) bsh_sys(SYS_rt_sigaction, both[i], 0, (long)&was[i], 8, 0, 0);
    plain_signal(both[i], SIG_IGN);
  }
}
/* execve in place of the shell. When it fails the shell goes on as before. */
long bsh_exec(long n, long path, long argv, long envp) {
  struct ksig was[2];
  hand(was);
  long r = bsh_sys(n, path, argv, envp, 0, 0, 0);
  if (handed >> SIGCHLD & 1) bsh_sys(SYS_rt_sigaction, SIGCHLD, (long)&was[0], 0, 8, 0, 0);
  if (handed >> SIGINT & 1) bsh_sys(SYS_rt_sigaction, SIGINT, (long)&was[1], 0, 8, 0, 0);
  return r;
}
__asm__(".text\nback:\n\tmov $15, %eax\n\tsyscall\n");
extern void back(void) __asm__("back");
/* how: 0 default, 1 ignore, 2 count, 4 default here, and programs ignore it */
int bsh_signal(int s, int how) {
  struct sigaction a; memset(&a, 0, sizeof a); home = getpid();
  if (s == SIGCHLD && how == 1) how = 4;
  if (s == SIGCHLD || s == SIGINT) handed = (handed & ~(1u << s)) | (how == 4 ? 1u << s : 0);
  if (how == 4) how = 0;
  if (s == SIGQUIT && quit_own) {
    if (how == 0) { bsh_own_quit(1); return 0; }
    if (how == 1) quit_own = 0;
  }
  if (s == SIGINT && int_own) { if (how == 1) int_own = 0; else if (how == 0) how = 1; }
  if (s == SIGINT) int_asked = how != 0;
  if (s > 31) {
    /* libc keeps the first of the real-time signals for itself. */
    struct ksig k = {how == 0 ? SIG_DFL : how == 1 ? SIG_IGN : on_signal, 0x04000000, back, 0};
    return (int)bsh_sys(SYS_rt_sigaction, s, (long)&k, 0, 8, 0, 0);
  }
  a.sa_handler = how == 0 ? (guard && is_fatal(s) && !(bare >> s & 1) ? on_fatal : SIG_DFL) : how == 1 ? SIG_IGN : on_signal;
  return sigaction(s, &a, 0);
}
int bsh_blocked(int s) { unsigned long m = 0; bsh_sys(SYS_rt_sigprocmask, SIG_BLOCK, 0, (long)&m, 8, 0, 0); return m >> (s - 1) & 1; }
int bsh_ignored(int s) {
  if (s < 32 && (handed >> s & 1)) return 1;
  struct sigaction a;
  if (s > 31) { struct ksig k; return bsh_sys(SYS_rt_sigaction, s, 0, (long)&k, 8, 0, 0) == 0 && k.fn == SIG_IGN; }
  if ((s == SIGQUIT && quit_own) || (s == SIGINT && int_own)) return 0; return sigaction(s, 0, &a) == 0 && a.sa_handler == SIG_IGN; }

/* Starts a program. ops are pairs (from, to): from >= 0 copies a descriptor, -1 closes `to`. flags: 1 the shell ignores
   SIGPIPE only for itself, 2 ignore SIGINT and SIGQUIT (a background command), 8 there are traps, 16 the shell is a
   prompt and treats SIGINT, SIGQUIT and SIGTERM in its own way, 32 Ctrl+C is the program's until bsh_wait ends. The program joins the process group `group`
   (0 a new one, -1 none), which then gets the terminal `tty` unless that is -1. Answers the pid, or
   -errno when the program didn't start. */
long bsh_spawn(const char *path, char *const *argv, char *const *envp, const int *ops, unsigned long n, int flags, int group, int tty) {
  volatile int err = 0;
  sigset_t all, old;
  int traps = flags & 8;
  if (flags & 32) hold_int(1);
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
    if (quit_own == 2) signal(SIGQUIT, SIG_DFL); /* the handler goes by itself */
    if (int_own) signal(SIGINT, SIG_DFL);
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
    hand(0);
    err = (int)-bsh_sys(SYS_execve, (long)path, (long)argv, (long)envp, 0, 0, 0);
    _exit(127);
  }
  int e = errno;
  if (traps) sigprocmask(SIG_SETMASK, &old, 0);
  if (p < 0 || err) waiting = 0;
  if (p < 0) return -e;
  if (err) { int s; while (waitpid(p, &s, 0) < 0 && errno == EINTR) {} return -err; }
  return p;
}

/* Starts a program without waiting until it has begun, for pipelines and the background: several then begin side by side
   on several processors. The new process shares the shell's memory until it has become the program, so it works on a
   seat: a stack and copies of all it needs. The kernel sets `busy` to 0 when it no longer uses the memory. It makes
   system calls only, because errno and libc's own state are the shell's. */
enum { SEATS = 32, STACK = 16384, ROOM = 65536 };
struct seat {
  volatile int busy;
  int flags, group, tty;
  unsigned long n, mask; /* the signals that whoever started the shell has blocked */
  int ops[64];
  const char *path, *head;
  char **argv, **envp;
  char data[ROOM];
  _Alignas(16) char stack[STACK];
};
static struct seat *seats[SEATS];
/* A forked shell has a copy of the seats, which nobody frees. */
static void drop_seats(void) { memset(seats, 0, sizeof seats); }

static void tell(const char *t) { unsigned long n = 0; while (t[n]) n++; bsh_sys(SYS_write, 2, (long)t, n, 0, 0, 0); }
static const char *why(long e) {
  switch (e) {
    case EPERM: return "Operation not permitted\n"; case ENOENT: return "No such file or directory\n"; case EIO: return "Input/output error\n";
    case E2BIG: return "Argument list too long\n"; case ENOMEM: return "Cannot allocate memory\n"; case EACCES: return "Permission denied\n";
    case ENOTDIR: return "Not a directory\n"; case EINVAL: return "Invalid argument\n"; case ENFILE: return "Too many open files in system\n";
    case EMFILE: return "Too many open files\n"; case ETXTBSY: return "Text file busy\n"; case ELOOP: return "Too many levels of symbolic links\n";
    case EISDIR: return "Is a directory\n"; case EAGAIN: return "Resource temporarily unavailable\n"; case ENOEXEC: return "Exec format error\n";
    case EBADF: return "Bad file descriptor\n"; default: return "Unknown error\n";
  }
}
__attribute__((noreturn)) static void leave_with(int code) { for (;;) bsh_sys(SYS_exit_group, code, 0, 0, 0, 0, 0); }
__attribute__((noreturn, used)) static void in_seat(struct seat *t) {
  if (t->group >= 0) {
    bsh_sys(SYS_setpgid, 0, t->group, 0, 0, 0, 0);
    if (t->tty >= 0) { int g = t->group ? t->group : (int)bsh_sys(SYS_getpid, 0, 0, 0, 0, 0, 0); bsh_sys(SYS_ioctl, t->tty, TIOCSPGRP, (long)&g, 0, 0, 0); }
    plain_signal(SIGTSTP, SIG_DFL); plain_signal(SIGTTIN, SIG_DFL); plain_signal(SIGTTOU, SIG_DFL);
  }
  if (t->flags & 1) plain_signal(SIGPIPE, SIG_DFL);
  if (t->flags & 16) { plain_signal(SIGINT, SIG_DFL); plain_signal(SIGQUIT, SIG_DFL); plain_signal(SIGTERM, SIG_DFL); }
  if (quit_own == 2) plain_signal(SIGQUIT, SIG_DFL);
  if (int_own) plain_signal(SIGINT, SIG_DFL);
  if (t->flags & 2) { plain_signal(SIGINT, SIG_IGN); plain_signal(SIGQUIT, SIG_IGN); }
  for (unsigned long i = 0; i < t->n; i += 2) {
    int from = t->ops[i], to = t->ops[i + 1];
    long r = from < 0 ? 0 : from == to ? bsh_sys(SYS_fcntl, from, F_SETFD, 0, 0, 0, 0) : bsh_sys(SYS_dup2, from, to, 0, 0, 0, 0);
    if (from < 0) bsh_sys(SYS_close, to, 0, 0, 0, 0, 0);
    if (r < 0) { tell(t->head); tell(why(-r)); leave_with(126); }
  }
  if (t->flags & 8) {
    struct ksig a;
    for (int s = 1; s < 32; s++) if (bsh_sys(SYS_rt_sigaction, s, 0, (long)&a, 8, 0, 0) == 0 && a.fn == on_signal) plain_signal(s, SIG_DFL);
  }
  hand(0);
  bsh_sys(SYS_rt_sigprocmask, SIG_SETMASK, (long)&t->mask, 0, 8, 0, 0);
  char **argv = t->argv + 1;
  long e = -bsh_sys(SYS_execve, (long)t->path, (long)argv, (long)t->envp, 0, 0, 0);
  if (e == ENOEXEC) {
    if (handed >> SIGCHLD & 1) plain_signal(SIGCHLD, SIG_DFL); /* bash runs such a file itself */
    /* A script without #!: this shell runs it, unless it isn't text. */
    char b[80]; int text = 1;
    long f = bsh_sys(SYS_open, (long)t->path, O_RDONLY | O_CLOEXEC, 0, 0, 0, 0), k = f < 0 ? 0 : bsh_sys(SYS_read, f, (long)b, sizeof b, 0, 0, 0);
    for (long i = 0; i < k && b[i] != '\n'; i++) if (!b[i]) text = 0;
    if (!text) { tell(t->head); tell("cannot execute binary file: Exec format error\n"); leave_with(126); }
    argv[0] = (char *)t->path;
    e = -bsh_sys(SYS_execve, (long)"/proc/self/exe", (long)t->argv, (long)t->envp, 0, 0, 0);
  }
  tell(t->head);
  if (e == ENOENT && bsh_sys(SYS_access, (long)t->path, 0, 0, 0, 0, 0) == 0) tell("cannot execute: required file not found\n");
  else if (e == EACCES && bsh_sys(SYS_open, (long)t->path, O_RDONLY | O_DIRECTORY | O_CLOEXEC, 0, 0, 0, 0) >= 0) tell(why(EISDIR));
  else tell(why(e));
  leave_with(e == ENOENT ? 127 : 126);
}
static long begin(struct seat *t) {
  long r;
  register long tid __asm__("r10") = (long)&t->busy, tls __asm__("r8") = 0;
  long *top = (long *)(t->stack + STACK - 32);
  top[0] = (long)t;
  __asm__ volatile("syscall\n\ttest %%rax, %%rax\n\tjnz 1f\n\txor %%ebp, %%ebp\n\tpop %%rdi\n\tand $-16, %%rsp\n\tcall *%[go]\n\tud2\n1:"
    : "=a"(r) : "a"(SYS_clone), "D"((long)(CLONE_VM | CLONE_CHILD_CLEARTID | SIGCHLD)), "S"(top), "d"(0L), "r"(tid), "r"(tls), [go] "b"(in_seat) : "rcx", "r11", "memory");
  return r;
}
static char *lay(struct seat *t, unsigned long *at, const char *s) {
  unsigned long n = strlen(s) + 1;
  if (*at + n > ROOM) return 0;
  char *p = memcpy(t->data + *at, s, n); *at += n; return p;
}
static char **lay_all(struct seat *t, unsigned long *at, char *const *v, unsigned long first) {
  unsigned long n = 0; while (v[n]) n++;
  *at = (*at + 7) & ~7ul;
  char **o = (char **)(t->data + *at);
  if (*at + (first + n + 1) * 8 > ROOM) return 0;
  *at += (first + n + 1) * 8;
  for (unsigned long i = 0; i < n; i++) if (!(o[first + i] = lay(t, at, v[i]))) return 0;
  o[first + n] = 0;
  return o;
}
/* As bsh_spawn, but answers at once. `head` begins the message if it fails, `zero` is the shell's $0. */
long bsh_start(const char *path, char *const *argv, char *const *envp, const int *ops, unsigned long n, int flags, int group, int tty, const char *head, const char *zero) {
  struct seat *t = 0;
  static int off;
  for (int i = 0; n <= 64 && !off && i < SEATS; i++) {
    if (!seats[i]) {
      void *m = mmap(0, sizeof(struct seat), PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
      if (m == MAP_FAILED) break;
      seats[i] = m;
    }
    if (!seats[i]->busy) { t = seats[i]; break; }
  }
  unsigned long at = 0;
  if (!t || !(t->path = lay(t, &at, path)) || !(t->head = lay(t, &at, head)) || !(t->argv = lay_all(t, &at, argv, 1)) || !(t->argv[0] = lay(t, &at, zero)) || !(t->envp = lay_all(t, &at, envp, 0)))
    return -EAGAIN;
  memcpy(t->ops, ops, n * sizeof(int));
  t->n = n; t->flags = flags; t->group = group; t->tty = tty;
  unsigned long all = ~0ul, old;
  bsh_sys(SYS_rt_sigprocmask, SIG_BLOCK, (long)&all, (long)&old, 8, 0, 0);
  t->mask = old; t->busy = 1;
  long p = begin(t);
  if (p < 0) { t->busy = 0; off = 1; } else if (group >= 0) bsh_sys(SYS_setpgid, p, group ? group : p, 0, 0, 0, 0);
  bsh_sys(SYS_rt_sigprocmask, SIG_SETMASK, (long)&old, 0, 8, 0, 0);
  return p < 0 ? -EAGAIN : p;
}
int bsh_copied; /* prim.ll reads it: every command asks, and a call would cost more than the question */
long bsh_fork(void) {
  if (!shared) { void *m = mmap(0, 4096, PROT_READ | PROT_WRITE, MAP_SHARED | MAP_ANONYMOUS, -1, 0); if (m != MAP_FAILED) shared = m; }
  pid_t p = fork(); if (p == 0) bsh_copied++, bsh_forked(); return p < 0 ? -errno : p;
}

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
  struct ksig a; unsigned long chld = 1ul << (SIGCHLD - 1);
  bsh_sys(SYS_rt_sigprocmask, SIG_UNBLOCK, (long)&chld, 0, 8, 0, 0);
  if (bsh_sys(SYS_rt_sigaction, SIGCHLD, 0, (long)&a, 8, 0, 0) == 0 && a.fn == SIG_IGN) { handed = 1u << SIGCHLD; plain_signal(SIGCHLD, SIG_DFL); }
}
unsigned long bsh_args(char *out, unsigned long cap) {
  unsigned long n = 0;
  for (int i = 0; i < nargs; i++) { unsigned long l = strlen(args[i]) + 1; if (n + l <= cap) memcpy(out + n, args[i], l); n += l; }
  return n;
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

/* %La the way glibc writes it: the first digit holds the top four bits of the number. */
static long hex_float(char *out, unsigned long cap, const char *fmt, int width, int prec, long double v) {
  int left = 0, plus = 0, space = 0, alt = 0, zero = 0, up = fmt[strlen(fmt) - 1] == 'A', e = 0, neg = signbit(v) != 0;
  for (const char *p = fmt + 1; *p && *p != '*'; p++) { left |= *p == '-'; plus |= *p == '+'; space |= *p == ' '; alt |= *p == '#'; zero |= *p == '0'; }
  if (neg) v = -v;
  unsigned long m = 0;
  if (v != 0) { v = frexpl(v, &e); m = (unsigned long)ldexpl(v, 64); e -= 4; }
  char d[17]; int n = 15; const char *hex = up ? "0123456789ABCDEF" : "0123456789abcdef";
  if (prec >= 0 && prec < 15) {
    int drop = (15 - prec) * 4; unsigned long rest = m << (64 - drop), half = 1ul << 63;
    m >>= drop;
    if (rest > half || (rest == half && (m & 1))) { m++; if (m >> (4 * (prec + 1))) { m >>= 4; e += 4; } }
    m <<= drop; n = prec;
  }
  for (int i = 0; i < 16; i++) d[i] = hex[m >> (60 - 4 * i) & 15];
  if (prec < 0) while (n > 0 && d[n] == '0') n--;
  int pad = prec > 15 ? prec - 15 : 0;
  char tail[16]; int tl = snprintf(tail, sizeof tail, up ? "P%+d" : "p%+d", e);
  long len = (neg || plus || space) + 3 + (n || pad || alt) + n + pad + tl, gap = width > len ? width - len : 0, k = 0;
#define PUT(c) do { if ((unsigned long)k < cap) out[k] = (c); k++; } while (0)
  if (!left && !zero) while (gap > 0) { PUT(' '); gap--; }
  if (neg || plus || space) PUT(neg ? '-' : plus ? '+' : ' ');
  PUT('0'); PUT(up ? 'X' : 'x');
  if (!left) while (gap > 0) { PUT('0'); gap--; }
  PUT(d[0]);
  if (n || pad || alt) PUT('.');
  for (int i = 1; i <= n; i++) PUT(d[i]);
  while (pad-- > 0) PUT('0');
  for (int i = 0; i < tl; i++) PUT(tail[i]);
  while (gap-- > 0) PUT(' ');
#undef PUT
  if ((unsigned long)k < cap) out[k] = 0;
  return k;
}
/* printf for floating point: fmt is a checked `%...L?` directive. bad is set when num isn't all a number. */
long bsh_float(char *out, unsigned long cap, const char *fmt, const char *num, int width, int prec, int *bad) {
  char *end; errno = 0;
  long double v = strtold(num, &end);
  *bad = end == num ? 2 : *end ? 1 : errno == ERANGE ? 3 : 0;
  char kind = fmt[strlen(fmt) - 1];
  if ((kind == 'a' || kind == 'A') && isfinite(v)) return hex_float(out, cap, fmt, width, prec, v);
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
/* The shell's own stack: under a limit for memory the part that nobody has used yet would count too, so all but 8 MB goes. */
static char *stack_from;
static void trim_stack(void) {
  char here, *to = (char *)((unsigned long)(&here - (8l << 20)) & ~4095ul);
  if (!stack_from || to <= stack_from + 4096) return;
  munmap(stack_from, to - stack_from); mprotect(to, 4096, PROT_NONE); stack_from = to;
}
long bsh_limit(int what, int hard, long value, int set) {
  struct rlimit r; if (getrlimit(what, &r)) return -2;
  if (set && what == RLIMIT_AS && value >= 0) trim_stack();
  if (!set) { rlim_t v = hard ? r.rlim_max : r.rlim_cur; return v == RLIM_INFINITY ? -1 : (long)v; }
  rlim_t v = value < 0 ? RLIM_INFINITY : (rlim_t)value;
  if (hard & 1) r.rlim_max = v; if (hard & 2) r.rlim_cur = v;
  return setrlimit(what, &r) ? -errno : 0;
}

/* The shell calls itself for everything that is nested, and the usual 8 MB end long before bash gives up. So it runs on a
   stack of its own; only what is used of it takes memory. The page below stays closed: whoever gets there is ended. */
int bsh_main(int argc, char **argv, char **envp);
__attribute__((weak)) int main(int argc, char **argv, char **envp) {
  for (unsigned long size = 1ul << 30; size >= 1ul << 25; size >>= 1) {
    char *m = mmap(0, size, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS | MAP_NORESERVE | MAP_STACK, -1, 0);
    if (m == MAP_FAILED) continue;
    madvise(m, size, MADV_NOHUGEPAGE);
    mprotect(m, 4096, PROT_NONE);
    stack_from = m;
    int r; char *top = m + size - 64;
    __asm__ volatile("mov %%rsp, %%rbx\n\tmov %[top], %%rsp\n\tcall bsh_main\n\tmov %%rbx, %%rsp"
      : "=a"(r), "+D"(argc), "+S"(argv), "+d"(envp) : [top] "r"(top) : "rbx", "rcx", "r8", "r9", "r10", "r11", "memory", "cc",
        "xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5", "xmm6", "xmm7", "xmm8", "xmm9", "xmm10", "xmm11", "xmm12", "xmm13", "xmm14", "xmm15");
    return r;
  }
  return bsh_main(argc, argv, envp);
}
