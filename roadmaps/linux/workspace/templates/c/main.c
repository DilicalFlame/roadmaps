/* A system programming quest. `./q play` builds with make and runs run.sh. */
#define _GNU_SOURCE
#include <stdio.h>
#include <unistd.h>

int main(void)
{
	printf("ready: pid %d\n", getpid());
	return 0;
}
