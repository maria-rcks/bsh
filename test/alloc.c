/* Random calls to src/alloc.blood against a model: contents, alignment, zeros.
   MAIN=test/alloc.c ./build.sh alloc && ./alloc, and the same with CHECK=1 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
enum { N = 3000 };
static unsigned char *p[N]; static size_t n[N]; static unsigned char tag[N];
static unsigned r(void) { static uint64_t s = 88172645463325252ull; s ^= s << 13; s ^= s >> 7; s ^= s << 17; return s >> 7; }
static size_t size(void) { switch (r() % 8) { case 0: return r() % 9; case 1: return r() % 300000; case 2: return 131000 + r() % 200; case 3: return r() % 5000; default: return r() % 400; } }
static void check(int i, size_t k) { for (size_t j = 0; j < k; j++) if (p[i][j] != tag[i]) { printf("wrong at %d+%zu of %zu\n", i, j, n[i]); exit(1); } }
int main(void) {
  for (long t = 0; t < 200000; t++) {
    int i = r() % N; size_t m = size();
    if (p[i] && r() % 3) { check(i, n[i]); if (r() % 4 == 0) { unsigned char *q = realloc(p[i], m); if (!q) return 2; p[i] = q; check(i, m < n[i] ? m : n[i]); n[i] = m; } else { free(p[i]); p[i] = 0; continue; } }
    else { if (p[i]) { check(i, n[i]); free(p[i]); } size_t al = 8u << (r() % 11); int k = r() % 3;
      if (k == 0) { if (posix_memalign((void **)&p[i], al, m)) return 3; if ((uintptr_t)p[i] % al) { puts("not aligned"); return 1; } }
      else if (k == 1) { p[i] = calloc(m, 1); for (size_t j = 0; j < m; j++) if (p[i][j]) { puts("not zero"); return 1; } } else p[i] = malloc(m);
      if (!p[i] || (uintptr_t)p[i] % 16) return 4; n[i] = m; }
    tag[i] = r(); memset(p[i], tag[i], n[i]);
  }
  puts("allocator right"); return 0; }
