/* tally: print the most frequent words of stdin or of the files given. */
#include "tally.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int main(int argc, char **argv) {
    size_t top = 10;
    int first = 1;
    if (argc > 2 && strcmp(argv[1], "-n") == 0) {
        top = (size_t)strtoul(argv[2], NULL, 10);
        first = 3;
    } else if (argc > 1 && strcmp(argv[1], "--version") == 0) {
        printf("tally %s\n", tally_version());
        return 0;
    }

    tally *t = tally_new();
    if (first >= argc) {
        tally_add_file(t, stdin);
    } else {
        for (int i = first; i < argc; i++) {
            FILE *f = fopen(argv[i], "r");
            if (!f) {
                perror(argv[i]);
                tally_free(t);
                return 1;
            }
            tally_add_file(t, f);
            fclose(f);
        }
    }

    tally_entry *out = malloc((top ? top : 1) * sizeof *out);
    size_t k = out ? tally_top(t, out, top) : 0;
    for (size_t i = 0; i < k; i++) printf("%7zu %s\n", out[i].count, out[i].word);
    free(out);
    tally_free(t);
    return 0;
}
