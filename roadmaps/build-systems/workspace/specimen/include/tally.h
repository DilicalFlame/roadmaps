/* tally: count words in text. The specimen code that quests build with every tool. */
#ifndef TALLY_H
#define TALLY_H

#include <stddef.h>
#include <stdio.h>

typedef struct tally tally;

typedef struct {
    const char *word;
    size_t count;
} tally_entry;

tally *tally_new(void);
void tally_free(tally *t);

/* Split text into lowercase words of letters and digits and count each one. */
void tally_add_text(tally *t, const char *text);
int tally_add_file(tally *t, FILE *in);

size_t tally_unique(const tally *t);

/* Fill out with up to n entries, most frequent first, ties in alphabetical order. */
size_t tally_top(const tally *t, tally_entry *out, size_t n);

const char *tally_version(void);

#endif
