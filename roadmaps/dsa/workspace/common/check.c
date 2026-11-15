#include "check.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

/* ---- random ---------------------------------------------------------------- */

static uint64_t current_seed;

uint64_t test_seed(void)
{
    const char *env = getenv("SEED");
    current_seed = env ? strtoull(env, NULL, 0) : (uint64_t)time(NULL) ^ (uint64_t)clock();
    fprintf(stderr, "seed: SEED=%llu\n", (unsigned long long)current_seed);
    return current_seed;
}

void rng_init(rng *r, uint64_t seed) { r->state = seed; }

uint64_t rng_next(rng *r)
{
    uint64_t z = (r->state += 0x9E3779B97F4A7C15ull);
    z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ull;
    z = (z ^ (z >> 27)) * 0x94D049BB133111EBull;
    return z ^ (z >> 31);
}

uint64_t rng_below(rng *r, uint64_t n)
{
    uint64_t limit = UINT64_MAX - UINT64_MAX % n;   /* reject the biased tail */
    uint64_t v;
    do v = rng_next(r); while (v >= limit);
    return v % n;
}

int64_t rng_range(rng *r, int64_t lo, int64_t hi)
{
    return lo + (int64_t)rng_below(r, (uint64_t)(hi - lo) + 1);
}

/* ---- allocation counter ------------------------------------------------------ */

/* Every block carries a header with its size, so xfree can count bytes. */
typedef union header { size_t size; max_align_t align; } header;

static size_t blocks, bytes;
static long   fail_countdown = -1;

void alloc_fail_after(long k) { fail_countdown = k; }

static int should_fail(void)
{
    if (fail_countdown < 0) return 0;
    if (fail_countdown == 0) { fail_countdown = -1; return 1; }
    fail_countdown--;
    return 0;
}

void *xmalloc(size_t n)
{
    if (should_fail()) return NULL;
    header *h = malloc(sizeof *h + n);
    if (!h) return NULL;
    h->size = n;
    blocks++;
    bytes += n;
    return h + 1;
}

void *xcalloc(size_t count, size_t size)
{
    if (size && count > SIZE_MAX / size) return NULL;
    void *p = xmalloc(count * size);
    if (p) memset(p, 0, count * size);
    return p;
}

void *xrealloc(void *p, size_t n)
{
    if (!p) return xmalloc(n);
    if (should_fail()) return NULL;
    header *old = (header *)p - 1;
    size_t old_size = old->size;
    header *h = realloc(old, sizeof *h + n);
    if (!h) return NULL;
    h->size = n;
    bytes = bytes - old_size + n;
    return h + 1;
}

void xfree(void *p)
{
    if (!p) return;
    header *h = (header *)p - 1;
    blocks--;
    bytes -= h->size;
    free(h);
}

size_t live_blocks(void) { return blocks; }
size_t live_bytes(void)  { return bytes; }

/* ---- failures ---------------------------------------------------------------- */

void check_fail(const char *file, int line, const char *what)
{
    fprintf(stderr, "%s:%d: check failed: %s\nreplay with SEED=%llu\n",
            file, line, what, (unsigned long long)current_seed);
    exit(1);
}
