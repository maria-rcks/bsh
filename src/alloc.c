/* malloc for a shell: one thread, a short life, and most of it small. It begins in memory that the program already has,
   so that a shell that only starts a program asks the kernel for none. Every pointer is on a multiple of 64, which is
   what Blood asks for; the 16 bytes in front of it say how large the block is. A freed block waits for the next of its
   size. Blocks from 128 KB on come from the kernel and go back to it. */
#define _GNU_SOURCE
#include <errno.h>
#include <stddef.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>

enum { FIRST = 64 << 10, BIG = 128 << 10, CLASSES = 48, MAPPED = 100, MOVED = 101 };
struct head { uint32_t kind, back; size_t size; };
static _Alignas(64) char first[FIRST];
static char *at = first, *end = first + FIRST;
static size_t chunk = 256 << 10;
static void *waiting[CLASSES];

#define HEAD(p) ((struct head *)(p) - 1)

/* The class for `n` pieces of 64 bytes: each number up to 16, then four steps for every doubling. */
static inline unsigned class_of(size_t n, size_t *whole) {
  if (n <= 16) { *whole = n; return n - 1; }
  unsigned up = 63 - __builtin_clzl(n - 1), low = up - 2;
  size_t step = (n - 1) >> low; /* 4 to 7 */
  *whole = (step + 1) << low;
  return 16 + (up - 4) * 4 + (step - 4);
}

static void *map_new(size_t n) {
  if (n > PTRDIFF_MAX - 8192) { errno = ENOMEM; return 0; }
  size_t len = (n + 64 + 4095) & ~4095ul;
  char *m = mmap(0, len, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
  if (m == MAP_FAILED) { errno = ENOMEM; return 0; }
  *HEAD(m + 64) = (struct head){MAPPED, 64, len};
  return m + 64;
}

static __attribute__((noinline)) int more(size_t bytes) {
  size_t len = chunk;
  if (chunk < (4 << 20)) chunk *= 2;
  (void)bytes; /* a chunk always holds the largest block that isn't mapped */
  char *m = mmap(0, len, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
  if (m == MAP_FAILED) { errno = ENOMEM; return 0; }
  at = m; end = m + len;
  return 1;
}

void *malloc(size_t n) {
  if (n >= BIG) return map_new(n);
  size_t whole;
  unsigned c = class_of((n + sizeof(struct head) + 63) / 64, &whole);
  void *p = waiting[c];
  if (p) { waiting[c] = *(void **)p; return p; }
  size_t bytes = whole * 64;
  if ((size_t)(end - at) < bytes + 64 && !more(bytes)) return 0;
  p = at + 64;
  at += bytes;
  *HEAD(p) = (struct head){c, 0, bytes - sizeof(struct head)};
  return p;
}

void free(void *p) {
  if (!p) return;
  struct head *h = HEAD(p);
  if (h->kind < CLASSES) { *(void **)p = waiting[h->kind]; waiting[h->kind] = p; return; }
  if (h->kind == MOVED) { free((char *)p - h->back); return; }
  int e = errno;
  munmap((char *)p - h->back, h->size);
  errno = e;
}

size_t malloc_usable_size(void *p) {
  if (!p) return 0;
  struct head *h = HEAD(p);
  return h->kind == MAPPED ? h->size - h->back : h->kind == MOVED ? malloc_usable_size((char *)p - h->back) - h->back : h->size;
}

void *calloc(size_t a, size_t b) {
  size_t n;
  if (__builtin_mul_overflow(a, b, &n)) { errno = ENOMEM; return 0; }
  void *p = malloc(n);
  if (p && HEAD(p)->kind != MAPPED) memset(p, 0, n);
  return p;
}

void *realloc(void *p, size_t n) {
  if (!p) return malloc(n);
  size_t had = malloc_usable_size(p);
  struct head *h = HEAD(p);
  if (h->kind == MAPPED && n >= BIG && n <= PTRDIFF_MAX - 8192 && h->back == 64) {
    size_t len = (n + 64 + 4095) & ~4095ul;
    char *m = mremap((char *)p - 64, h->size, len, MREMAP_MAYMOVE);
    if (m == MAP_FAILED) { errno = ENOMEM; return 0; }
    HEAD(m + 64)->size = len;
    return m + 64;
  }
  if (n <= had && (n >= had / 2 || had <= 1024)) return p;
  void *q = malloc(n);
  if (!q) return 0;
  memcpy(q, p, n < had ? n : had);
  free(p);
  return q;
}

int posix_memalign(void **out, size_t align, size_t n) {
  if (align < sizeof(void *) || (align & (align - 1))) return EINVAL;
  int e = errno;
  void *p = n > PTRDIFF_MAX - align ? 0 : malloc(align <= 64 ? n : n + align);
  errno = e;
  if (!p) return ENOMEM;
  size_t off = -(uintptr_t)p & (align - 1);
  if (off) {
    char *q = (char *)p + off;
    *HEAD(q) = (struct head){MOVED, off, 0};
    p = q;
  }
  *out = p;
  return 0;
}

void *aligned_alloc(size_t align, size_t n) {
  void *p = 0;
  int e = posix_memalign(&p, align < sizeof(void *) ? sizeof(void *) : align, n);
  if (e) { errno = e; return 0; }
  return p;
}
void *memalign(size_t align, size_t n) { return aligned_alloc(align, n); }
