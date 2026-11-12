/* Exits 0 when the library behaves, 1 otherwise. Register it with CTest, make check or meson test. */
#include "tally.h"

#include <stdio.h>
#include <string.h>

static int failures;

#define CHECK(cond)                                                    \
    do {                                                               \
        if (!(cond)) {                                                 \
            fprintf(stderr, "%s:%d: CHECK(%s)\n", __FILE__, __LINE__, #cond); \
            failures++;                                                \
        }                                                              \
    } while (0)

int main(void) {
    tally *t = tally_new();
    tally_add_text(t, "The cat and the hat. THE end!");
    CHECK(tally_unique(t) == 5);

    tally_entry top[3];
    size_t k = tally_top(t, top, 3);
    CHECK(k == 3);
    CHECK(strcmp(top[0].word, "the") == 0 && top[0].count == 3);
    CHECK(strcmp(top[1].word, "and") == 0 && top[1].count == 1);
    CHECK(strcmp(top[2].word, "cat") == 0);

    tally_add_text(t, "");
    CHECK(tally_unique(t) == 5);
    CHECK(strlen(tally_version()) > 0);
    tally_free(t);

    if (failures) fprintf(stderr, "%d check(s) failed\n", failures);
    return failures ? 1 : 0;
}
