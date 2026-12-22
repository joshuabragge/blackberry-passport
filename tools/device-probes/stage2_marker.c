/*
 * stage2_marker.c — session 68 E5 second-stage exec probe (note 67, ADR-0017)
 *
 * Purpose: prove or refute that a boot-minted trusted context (uid 0, ALL
 * abilities per note 66 census) can exec FRESH, untrusted-path content.
 * Placed at /data/exec_stage2 before the window. If it runs, it leaves:
 *   /data/exec_stage2_ran  — "STAGE2 <uid> <pid>\n"
 * and prints a banner on stdout.
 *
 * Static, tiny, no libc paths beyond stock; mirrors hello_bb conventions.
 */
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

int main(void)
{
    char line[64];
    int fd;

    snprintf(line, sizeof(line), "STAGE2 uid=%d pid=%d\n", getuid(), getpid());

    fd = open("/data/exec_stage2_ran", O_WRONLY | O_CREAT | O_TRUNC, 0666);
    if (fd >= 0) {
        (void)write(fd, line, strlen(line));
        close(fd);
    }
    printf("%s", line);
    fflush(stdout);
    return 0;
}
