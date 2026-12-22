/*
 * exec_from_data.c — session 68 E5 first-stage exec-gate probe (note 67)
 *
 * Run FROM the boot-minted trusted context (whitelisted sysmond path swap,
 * census-class ritual per note 66 Round 2). Objective: one decisive
 * measurement — can the trusted uid-0 context exec fresh content living on
 * an unverified mount (/data)? Decides whether the boot-window tax is
 * ONE-TIME (exec works → stage everything from /data) or PER-ITERATION
 * (EPERM → Lane B procnto spawn-policy decode regains gate status).
 *
 * Usage (from trusted context): exec_from_data [/data/exec_stage2]
 *
 * Output discipline per abilities_census.c: one line per step to stdout
 * AND appended to the downloads side-channel report (survives a channel
 * drop / no-stdout spawn). NO mutation beyond the stage-2 marker file.
 */
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#define REPORT "/accounts/1000/shared/downloads/exec_from_data_report.txt"
#define DEFAULT_STAGE2 "/data/exec_stage2"

static void rep(const char *fmt, const char *what, long v, int e)
{
    char line[160];
    FILE *f;

    snprintf(line, sizeof(line), fmt, what, v, e, strerror(e));
    printf("%s", line);
    fflush(stdout);
    f = fopen(REPORT, "a");
    if (f) {
        fputs(line, f);
        fclose(f);
    }
}

int main(int argc, char **argv)
{
    const char *stage2 = (argc > 1) ? argv[1] : DEFAULT_STAGE2;
    char * const argv2[] = { (char *)stage2, NULL };
    char * const envp[] = { NULL };

    rep("E5 %%s uid=%ld errno=%d (%s)\n", "START", (long)getuid(), 0);

    /* accessibility pre-check (diagnostic only; exec gate may differ) */
    if (access(stage2, X_OK) != 0)
        rep("E5 %%s access-X errno=%ld (%s)\n", "precheck", 0L, errno);
    else
        rep("E5 %%s access-X errno=%ld (%s)\n", "precheck", 1L, 0);

    /* THE measurement: direct execve, no ksh intermediary. */
    execve(stage2, argv2, envp);

    /* only reached on failure */
    rep("E5 %%s execve-failed rc=-1 errno=%d (%s)\n", "exec", 0L, errno);
    printf("E5 VERDICT: BLOCKED (errno above; EPERM => content-gated, "
           "boot-window tax is per-iteration)\n");
    fflush(stdout);
    return 1;
}
