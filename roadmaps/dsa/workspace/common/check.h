/* check.h: the shared test harness.
 *
 * Every structure test uses it for three things:
 *   1. a seeded random generator, so any failure can be replayed with SEED=...
 *   2. an allocation counter, so Destroy is proven by a number, not by faith
 *   3. CHECK_INV, which calls x_check_invariants after every mutation
 *
 * Structures allocate through xmalloc, xcalloc, xrealloc and xfree.
 */
#ifndef CHECK_H
#define CHECK_H

#include <stddef.h>
#include <stdint.h>

/* ---- seeded random generator (splitmix64) -------------------------------- */

typedef struct rng { uint64_t state; } rng;

uint64_t test_seed(void);                 /* SEED env var, or the clock; printed once */
void     rng_init(rng *r, uint64_t seed);
uint64_t rng_next(rng *r);
uint64_t rng_below(rng *r, uint64_t n);   /* uniform in [0, n), no modulo bias */
int64_t  rng_range(rng *r, int64_t lo, int64_t hi); /* uniform in [lo, hi] */

/* ---- allocation counter and fault injection ------------------------------ */

void  *xmalloc(size_t n);
void  *xcalloc(size_t count, size_t size);
void  *xrealloc(void *p, size_t n);
void   xfree(void *p);

size_t live_blocks(void);
size_t live_bytes(void);
void   alloc_fail_after(long k);          /* the kth next allocation returns NULL; -1 disables */

/* ---- assertions ---------------------------------------------------------- */

void check_fail(const char *file, int line, const char *what);

#define CHECK(cond) \
    do { if (!(cond)) check_fail(__FILE__, __LINE__, #cond); } while (0)

/* name##_check_invariants returns NULL when all invariants hold, or the name
 * of the first one that fails. */
#define CHECK_INV(name, ptr) \
    do { const char *why_ = name##_check_invariants(ptr); \
         if (why_) check_fail(__FILE__, __LINE__, why_); } while (0)

#define assert_no_leaks() \
    do { if (live_blocks() != 0) check_fail(__FILE__, __LINE__, "live allocations at end of test"); } while (0)

#endif
