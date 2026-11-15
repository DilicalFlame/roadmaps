/* bench.h: the shared benchmark helper.
 *
 * Every accelerator report measures two sides: the query it speeds up and the
 * mutators it taxes. Use bench_run for both and print rows with bench_csv.
 */
#ifndef BENCH_H
#define BENCH_H

#include <stdint.h>
#include <stdio.h>

typedef struct bench_result {
    double median_ns;   /* per operation */
    double min_ns;      /* per operation */
} bench_result;

uint64_t now_ns(void);  /* monotonic clock */

/* Calls fn(ctx) `reps` times; each call performs `ops` operations.
 * Reports per operation time over the repetitions. */
bench_result bench_run(void (*fn)(void *ctx), void *ctx, int reps, long ops);

/* Keeps the compiler from deleting work whose result is otherwise unused. */
void do_not_optimize(const void *p);

/* One CSV row: structure,operation,n,median_ns,min_ns */
void bench_csv(FILE *out, const char *structure, const char *op, long n, bench_result r);

#endif
