/*
 * Quest: none
 *
 * Start a quest with:  ./q new <rank> <quest-id>
 * Save it when done:   ./q save
 */
#include <stdint.h>
#include <stdbool.h>

#ifdef HOST
#include <stdio.h>
#else
#include "board.h"
#endif

int main(void)
{
#ifdef HOST
    puts("host build: hardware free logic only");
    return 0;
#else
    for (;;) {
    }
#endif
}
