#define _POSIX_C_SOURCE 200809L
#include "bench.h"

#include <stdlib.h>
#include <time.h>

uint64_t now_ns(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000000000ull + (uint64_t)ts.tv_nsec;
}

void do_not_optimize(const void *p)
{
    __asm__ volatile("" : : "g"(p) : "memory");
}

static int cmp_double(const void *a, const void *b)
{
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}

bench_result bench_run(void (*fn)(void *ctx), void *ctx, int reps, long ops)
{
    if (reps < 1) reps = 1;
    if (ops < 1) ops = 1;
    double *t = malloc(sizeof *t * (size_t)reps);
    fn(ctx);                                    /* warmup */
    for (int i = 0; i < reps; i++) {
        uint64_t start = now_ns();
        fn(ctx);
        t[i] = (double)(now_ns() - start) / (double)ops;
    }
    qsort(t, (size_t)reps, sizeof *t, cmp_double);
    bench_result r = { t[reps / 2], t[0] };
    free(t);
    return r;
}

void bench_csv(FILE *out, const char *structure, const char *op, long n, bench_result r)
{
    fprintf(out, "%s,%s,%ld,%.2f,%.2f\n", structure, op, n, r.median_ns, r.min_ns);
}
