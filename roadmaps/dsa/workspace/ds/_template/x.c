#include "x.h"

#include "check.h"   /* xmalloc and friends, so tests can count allocations */

/* ---- Create -------------------------------------------------------------- */

int x_init(x_t *s)
{
    s->items = NULL;
    s->count = 0;
    s->capacity = 0;
    s->sum = 0;
    return 0;
}

/* ---- Mutate -------------------------------------------------------------- */

int x_add(x_t *s, int v)
{
    if (s->count == s->capacity) {
        size_t cap = s->capacity ? s->capacity * 2 : 4;
        int *p = xrealloc(s->items, cap * sizeof *p);
        if (!p) return -1;                 /* unchanged on failure */
        s->items = p;
        s->capacity = cap;
    }
    s->items[s->count++] = v;
    s->sum += v;                           /* the accelerator tax */
    return 0;
}

int x_remove(x_t *s, int v)
{
    for (size_t i = 0; i < s->count; i++) {
        if (s->items[i] == v) {
            s->items[i] = s->items[--s->count];
            s->sum -= v;
            return 0;
        }
    }
    return -1;
}

void x_clear(x_t *s)
{
    s->count = 0;
    s->sum = 0;
}

/* ---- Destroy ------------------------------------------------------------- */

void x_destroy(x_t *s)
{
    xfree(s->items);
    s->items = NULL;
    s->count = s->capacity = 0;
    s->sum = 0;
}

/* ---- Query --------------------------------------------------------------- */

size_t x_size(const x_t *s) { return s->count; }

bool x_contains(const x_t *s, int v)
{
    for (size_t i = 0; i < s->count; i++)
        if (s->items[i] == v) return true;
    return false;
}

long long x_sum(const x_t *s) { return s->sum; }

const char *x_check_invariants(const x_t *s)
{
    if (s->count > s->capacity) return "I1 count <= capacity";
    if ((s->capacity == 0) != (s->items == NULL)) return "I2 capacity == 0 iff items == NULL";
    long long total = 0;                   /* recompute the accelerator from the payload */
    for (size_t i = 0; i < s->count; i++) total += s->items[i];
    if (total != s->sum) return "I3 sum matches items";
    return NULL;
}
