#include "tally.h"

#include <ctype.h>
#include <stdlib.h>
#include <string.h>

#ifndef TALLY_VERSION
#define TALLY_VERSION "0.1.0"
#endif

struct tally {
    tally_entry *items;
    size_t len, cap;
};

tally *tally_new(void) { return calloc(1, sizeof(tally)); }

void tally_free(tally *t) {
    if (!t) return;
    for (size_t i = 0; i < t->len; i++) free((char *)t->items[i].word);
    free(t->items);
    free(t);
}

static void add_word(tally *t, const char *w, size_t n) {
    for (size_t i = 0; i < t->len; i++) {
        if (strlen(t->items[i].word) == n && memcmp(t->items[i].word, w, n) == 0) {
            t->items[i].count++;
            return;
        }
    }
    if (t->len == t->cap) {
        size_t cap = t->cap ? t->cap * 2 : 16;
        tally_entry *items = realloc(t->items, cap * sizeof *items);
        if (!items) abort();
        t->items = items;
        t->cap = cap;
    }
    char *copy = malloc(n + 1);
    if (!copy) abort();
    memcpy(copy, w, n);
    copy[n] = '\0';
    t->items[t->len++] = (tally_entry){copy, 1};
}

void tally_add_text(tally *t, const char *text) {
    char word[128];
    size_t n = 0;
    for (const char *p = text;; p++) {
        if (*p && isalnum((unsigned char)*p)) {
            if (n < sizeof word) word[n++] = (char)tolower((unsigned char)*p);
        } else {
            if (n) add_word(t, word, n);
            n = 0;
            if (!*p) break;
        }
    }
}

int tally_add_file(tally *t, FILE *in) {
    char line[4096];
    while (fgets(line, sizeof line, in)) tally_add_text(t, line);
    return ferror(in) ? -1 : 0;
}

size_t tally_unique(const tally *t) { return t->len; }

static int by_count(const void *a, const void *b) {
    const tally_entry *x = a, *y = b;
    if (x->count != y->count) return x->count < y->count ? 1 : -1;
    return strcmp(x->word, y->word);
}

size_t tally_top(const tally *t, tally_entry *out, size_t n) {
    tally_entry *sorted = malloc((t->len ? t->len : 1) * sizeof *sorted);
    if (!sorted) abort();
    memcpy(sorted, t->items, t->len * sizeof *sorted);
    qsort(sorted, t->len, sizeof *sorted, by_count);
    size_t k = n < t->len ? n : t->len;
    memcpy(out, sorted, k * sizeof *out);
    free(sorted);
    return k;
}

const char *tally_version(void) { return TALLY_VERSION; }
