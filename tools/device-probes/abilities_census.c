/*
 * abilities_census.c — Session 66 PL1/ability census probe (note 66, Q1–Q8)
 *
 * Run as: abilities_census <mode>
 *   mode "root"   — run via whitelisted-path root exec (pathtrust context)
 *   mode "appuid" — run via launcher on-demand trigger (uid 100891000)
 *
 * Fixed question set from note 66; each probe is non-mutating or
 * immediately undone. Output: one line per probe, "Qn name rc=%d errno=%d".
 * A child fork performs the E1 CP15 census read (parent records sig).
 */
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/neutrino.h>
#include <sys/mman.h>
#include <sys/procmgr.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>
#include <stdint.h>

static void rep(int qn, const char *name, long rc)
{
    int e = errno;
    printf("Q%d %-34s rc=%ld errno=%d (%s)\n", qn, name, rc, e, strerror(e));
    fflush(stdout);
}

/* side-channel: append the same line to a pre-created 0666 report file, so a
   boot-time (no-stdout) spawn still leaves evidence. Opened per line; failure
   is silent — stdout (when present) is authoritative. */
static void repf(int qn, const char *name, long rc)
{
    rep(qn, name, rc);
    {
        FILE *f = fopen("/accounts/1000/shared/downloads/census_report.txt", "a");
        if (f) {
            fprintf(f, "Q%d %-34s rc=%ld errno=%d\n", qn, name, rc, errno);
            fclose(f);
        }
    }
}

static int child_census(void)
{
    uint32_t v = 0;
    __asm__ volatile("mrc p15, 0, %0, c0, c0, 0" : "=r"(v));
    return (int)(v & 0xff);
}

int main(int argc, char **argv)
{
    const char *mode = (argc > 1) ? argv[1] : "?";
    printf("CENSUS mode=%s uid=%d euid=%d pid=%d ppid=%d\n",
           mode, getuid(), geteuid(), getpid(), getppid());

    /* Q1: ThreadCtl IO — the classic PL1/Io ability gate */
    errno = 0; repf(1, "ThreadCtl(_NTO_TCTL_IO)",
                   (long)ThreadCtl(_NTO_TCTL_IO, 0));

    /* Q8: ThreadCtl IO_PRIV if distinct */
    errno = 0; repf(8, "ThreadCtl(_NTO_TCTL_IO_PRIV)",
                   (long)ThreadCtl(_NTO_TCTL_IO_PRIV, 0));

    /* Q2: physical-memory mmap (small, read-only intent, freed if OK) */
    {
        errno = 0;
        void *p = mmap(0, 0x1000, PROT_READ,
                       MAP_PHYS | MAP_PRIVATE, NOFD, 0x40000000ULL);
        repf(2, "mmap MAP_PHYS 0x40000000", (long)(intptr_t)p);
        if (p != MAP_FAILED && p != NULL)
            munmap(p, 0x1000);
    }

    /* Q3: physmem device opens */
    errno = 0; { int fd = open("/dev/mem", O_RDONLY);
                 repf(3, "open /dev/mem", (long)fd);
                 if (fd >= 0) close(fd); }
    errno = 0; { int fd = open("/dev/shmem/mem", O_RDONLY);
                 repf(3, "open /dev/shmem/mem", (long)fd);
                 if (fd >= 0) close(fd); }

    /* Q4: interrupt attach + detach on a benign IRQ (try a few ids) */
    {
        static const int irqs[] = { 0, 32, 64 };
        unsigned i;
        for (i = 0; i < sizeof irqs / sizeof irqs[0]; i++) {
            int id, irq = irqs[i];
            errno = 0;
            id = InterruptAttachEvent(irq, NULL, 0);
            if (id < 0) {
                char nm[64];
                snprintf(nm, sizeof nm, "InterruptAttachEvent irq=%d", irq);
                repf(4, nm, (long)id);
            } else {
                char nm[64];
                snprintf(nm, sizeof nm, "InterruptAttachEvent irq=%d", irq);
                repf(4, nm, (long)id);
                errno = 0;
                repf(4, "  InterruptDetach", (long)InterruptDetach(id));
            }
        }
    }

    /* Q5: seteuid dance */
    errno = 0; repf(5, "seteuid(100891000)", (long)seteuid(100891000));
    errno = 0; repf(5, "seteuid(0) back",    (long)seteuid(0));
    errno = 0; repf(5, "setuid(100891000)",  (long)setuid(100891000));
    errno = 0; repf(5, "setuid(0) back",     (long)setuid(0));

    /* Q7: procmgr_ability in the CORRECT form:
       request = (ADN flag | AOP op | AID id) — terminal sentinel AID_EOL.
       Query-ish use: attempt ALLOW/ROOT request for IO; a granted request
       returns 0; a refused one fails with errno. */
    {
        struct { const char *nm; unsigned a1; } reqs[] = {
            { "ADN_ROOT|AOP_ALLOW|AID_IO",      PROCMGR_ADN_ROOT   | PROCMGR_AOP_ALLOW | PROCMGR_AID_IO },
            { "ADN_ROOT|AOP_ALLOW|AID_INTERRUPT", PROCMGR_ADN_ROOT | PROCMGR_AOP_ALLOW | PROCMGR_AID_INTERRUPT },
            { "ADN_ROOT|AOP_ALLOW|AID_MEM_PHYS",  PROCMGR_ADN_ROOT | PROCMGR_AOP_ALLOW | PROCMGR_AID_MEM_PHYS },
            { "ADN_ROOT|AOP_ALLOW|AID_REBOOT",    PROCMGR_ADN_ROOT | PROCMGR_AOP_ALLOW | PROCMGR_AID_REBOOT },
            { "ADN_ROOT|AOP_ALLOW|AID_SETUID",    PROCMGR_ADN_ROOT | PROCMGR_AOP_ALLOW | PROCMGR_AID_SETUID },
            { "ADN_ROOT|AOP_ALLOW|AID_CPUMODE",   PROCMGR_ADN_ROOT | PROCMGR_AOP_ALLOW | PROCMGR_AID_CPUMODE },
            { "ADN_ROOT|AOP_ALLOW|AID_PROT_EXEC", PROCMGR_ADN_ROOT | PROCMGR_AOP_ALLOW | PROCMGR_AID_PROT_EXEC },
        };
        unsigned i;
        for (i = 0; i < sizeof reqs / sizeof reqs[0]; i++) {
            errno = 0;
            repf(7, reqs[i].nm,
                (long)procmgr_ability(0, reqs[i].a1, PROCMGR_AID_EOL));
        }
    }

    /* E1: forked CP15 read — parent records the wait status */
    {
        pid_t c = fork();
        if (c == 0)
            _exit(child_census());
        else if (c > 0) {
            int st = 0;
            waitpid(c, &st, 0);
            if (WIFSIGNALED(st))
                printf("Q9 e1_cp15_child signaled sig=%d\n", WTERMSIG(st));
            else if (WIFEXITED(st))
                printf("Q9 e1_cp15_child exit=%d (MIDR reachable)\n",
                       WEXITSTATUS(st));
            fflush(stdout);
        } else {
            printf("Q9 fork failed errno=%d\n", errno);
        }
    }

    printf("CENSUS-DONE mode=%s\n", mode);
    return 0;
}
