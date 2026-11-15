/* test_x.c: randomized test against a simple reference implementation.
 * Every mutation is followed by CHECK_INV, and the test ends with zero live
 * allocations. Replay a failure with SEED=<n> make test. */
#include "x.h"

#include "check.h"

#include <stdio.h>
#include <stdlib.h>

enum { OPS = 100000, KEYS = 64, REF_CAP = OPS };

/* Reference: a fixed array, too simple to be wrong. */
static int    ref[REF_CAP];
static size_t ref_n;

static void ref_add(int v) { ref[ref_n++] = v; }

static int ref_remove(int v)
{
    for (size_t i = 0; i < ref_n; i++)
        if (ref[i] == v) { ref[i] = ref[--ref_n]; return 0; }
    return -1;
}

static int ref_contains(int v)
{
    for (size_t i = 0; i < ref_n; i++)
        if (ref[i] == v) return 1;
    return 0;
}

static void test_randomized(uint64_t seed)
{
    rng r;
    rng_init(&r, seed);
    x_t s;
    CHECK(x_init(&s) == 0);
    CHECK_INV(x, &s);

    for (int op = 0; op < OPS; op++) {
        int v = (int)rng_range(&r, 0, KEYS - 1);
        switch (rng_below(&r, 10)) {
        case 0: case 1: case 2: case 3:
            CHECK(x_add(&s, v) == 0);
            ref_add(v);
            break;
        case 4: case 5: case 6:
            CHECK(x_remove(&s, v) == ref_remove(v));
            break;
        case 7:
            if (rng_below(&r, 100) == 0) { x_clear(&s); ref_n = 0; }
            break;
        default:
            CHECK(x_contains(&s, v) == ref_contains(v));
            break;
        }
        CHECK_INV(x, &s);                  /* after every mutation */
        CHECK(x_size(&s) == ref_n);
    }
    x_destroy(&s);
    assert_no_leaks();
}

static void test_allocation_failure(void)
{
    /* A failed mutator must leave the structure unchanged and valid. */
    for (long k = 0; k < 8; k++) {
        x_t s;
        CHECK(x_init(&s) == 0);
        for (int i = 0; i < 10; i++) CHECK(x_add(&s, i) == 0);
        size_t before = x_size(&s);
        alloc_fail_after(k);
        for (int i = 0; i < 100; i++) {
            if (x_add(&s, i) != 0) { CHECK(x_size(&s) == before); break; }
            before = x_size(&s);
        }
        alloc_fail_after(-1);
        CHECK_INV(x, &s);
        x_destroy(&s);
        assert_no_leaks();
    }
}

int main(void)
{
    uint64_t seed = test_seed();
    test_randomized(seed);
    test_allocation_failure();
    puts("x: all tests passed");
    return 0;
}
