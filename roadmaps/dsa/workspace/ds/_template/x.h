/* x: a bag of ints (example content, replace it with your structure).
 *
 * Schema (PCA), every variable classified with the deletion test:
 * "what happens if I delete it?"
 *   Payload:     items, count   deleting either loses the elements
 *   Controller:  capacity       data survives; only when the block grows changes
 *   Accelerator: sum            recomputable from items[0..count); taxes every mutator
 *
 * Invariants (true after every API call, verified by x_check_invariants):
 *   I1  count <= capacity
 *   I2  capacity == 0 if and only if items == NULL
 *   I3  sum == items[0] + ... + items[count - 1]
 *
 * Ownership: the structure owns items. x_destroy frees it; x_clear keeps it.
 */
#ifndef X_H
#define X_H

#include <stdbool.h>
#include <stddef.h>

typedef struct x_t {
    /* Payload */
    int    *items;
    size_t  count;
    /* Controller */
    size_t  capacity;
    /* Accelerator */
    long long sum;
} x_t;

/* Create: establishes every invariant. Returns 0, or -1 on allocation failure. */
int  x_init(x_t *s);

/* Mutate: preserves every invariant and updates every accelerator.
 * On failure, returns -1 and leaves the structure unchanged. */
int  x_add(x_t *s, int v);
int  x_remove(x_t *s, int v);     /* removes one copy; returns 0, or -1 if absent */
void x_clear(x_t *s);

/* Destroy: releases everything the structure owns. */
void x_destroy(x_t *s);

/* Query: pure reads. */
size_t      x_size(const x_t *s);
bool        x_contains(const x_t *s, int v);
long long   x_sum(const x_t *s);
const char *x_check_invariants(const x_t *s);   /* NULL, or the name of the broken invariant */

#endif
