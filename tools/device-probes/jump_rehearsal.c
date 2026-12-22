/*
 * jump_rehearsal.c — E4.1 payload (note 67): prove the chain
 *   MAP_PHYS → write magic+cycle-counter → masked spin → (watchdog reset)
 *   → post-reboot /dev/mem read finds the magic.
 *
 * Phases (selected by argv[1]):
 *   phase1   — the writer: runs at uid 0 (boot-minted, whitelist exec).
 *              1. pick page (argv[2], hex phys addr) — MUST be chosen from
 *                 evidence (see note 67 target-page rule).
 *              2. ThreadCtl(_NTO_TCTL_IO) grant.
 *              3. mmap MAP_PHYS RW at that page.
 *              4. write MAGIC 0x4C4E5558 ("LNUX") at offset 0 and a
 *                 monotonically increasing counter (CLOCK CPU cycles) at
 *                 offset 4; flush.
 *              5. disable IRQs, spin forever (the watchdog must fire).
 *   phase2   — the reader: post-reboot, runs at uid 0 via a SECOND
 *              whitelisted exec. /dev/mem read of the same page,
 *              print word[0] and word[1].
 *
 * Notes:
 * - AArch32, ARMv7 (msm8974pro). Freestanding-compatible subset.
 * - The spin relies on the QNX/system watchdog resetting the SoC.
 *   This is the "clean watchdog reset, not a brick" test — if the
 *   device hangs beyond the owner-visible window, the owner power-cycles
 *   and the session records that outcome honestly.
 * - argv[2] page selection is evidence-driven; nothing hard-coded here.
 */

#include <errno.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/neutrino.h>
#include <sys/sysmgr.h>
#include <unistd.h>

#define MAGIC 0x4C4E5558ULL /* "LNUX" little-endian */

static uint32_t rd_ticks(void)
{
    /* ClockCycles (CLOCKTHREAD_LAST_SPONENTOP tick counter) — a memory
       read in QNX's syspage page, no PMU/CP15 trap risk. */
    return (uint32_t)ClockCycles();
}

int main(int argc, char **argv)
{
    if (argc < 3) {
        fprintf(stderr, "usage: %s phase1|phase2 <phys_page_hex>\n", argv[0]);
        return 2;
    }
    const char *phase = argv[1];
    unsigned long long page = strtoull(argv[2], NULL, 16);

    if (strcmp(phase, "phase1") == 0) {
        int rc = ThreadCtl(_NTO_TCTL_IO, 0);
        printf("TCTL_IO rc=%d errno=%d\n", rc, errno);
        fflush(stdout);

        /* MAP_PHYS offsets must also be page-aligned; round down and index */
        unsigned long long pbase = page & ~(unsigned long long)0xFFFULL;
        volatile uint32_t *p = mmap(0, 0x1000,
                                    PROT_READ | PROT_WRITE | PROT_NOCACHE,
                                    MAP_PHYS | MAP_PRIVATE, NOFD, pbase);
        if (p == MAP_FAILED) {
            printf("mmap failed errno=%d\n", errno);
            return 1;
        }
        unsigned widx = (unsigned)((page & 0xFFFULL) / 4);
        printf("mapped phys %llx -> %p (word idx %u)\n",
               pbase, (void *)p, widx);
        fflush(stdout);

        p[widx] = (uint32_t)MAGIC;
        p[widx + 1] = rd_ticks();
        p[widx + 2] = 0xDEADBEEF;      /* secondary marker, write ordering check */
        __asm__ volatile("dsb" ::: "memory");

        printf("MAGIC written; readback w0=%08x w1=%08x w2=%08x\n",
               p[widx], p[widx + 1], p[widx + 2]);
        fflush(stdout);
        sleep(1);

        /* Deterministic warm reset via QNX's own reboot path (DRAM stays
           powered — the property E4.2 depends on). The masked-spin +
           watchdog design was dropped: the petter runs on another CPU,
           so the watchdog likely never fires and a hang forces a cold
           power-cycle, which makes DRAM retention untestable. */
        printf("rebooting (warm)\n");
        fflush(stdout);
        sleep(1);
        sysmgr_reboot();

        /* not reached; fallback: masked spin */
        __asm__ volatile("cpsid if");
        for (;;)
            __asm__ volatile("nop");
    }

    if (strcmp(phase, "phase2") == 0) {
        int fd = open("/dev/mem", O_RDONLY);
        if (fd < 0) {
            printf("open /dev/mem failed errno=%d\n", errno);
            return 1;
        }
        /* mmap the phys page read-only via /dev/mem. MUST be page-aligned:
           mmap offsets must be multiples of the page size, so round the
           physical address DOWN to its 4 KiB boundary and index back in. */
        off_t base = (off_t)(page & ~(unsigned long long)0xFFFULL);
        unsigned idx = (unsigned)((page & 0xFFFULL) / 4);
        volatile uint32_t *p = mmap(0, 0x1000, PROT_READ,
                                    MAP_SHARED, fd, base);
        if (p == MAP_FAILED) {
            printf("mmap /dev/mem failed errno=%d\n", errno);
            close(fd);
            return 1;
        }
        printf("PHASE2 phys=%llx w0=%08x w1=%08x w2=%08x\n",
               page, p[idx], p[idx + 1], p[idx + 2]);
        printf(p[idx] == (uint32_t)MAGIC ? "RESULT: MAGIC FOUND\n"
                                          : "RESULT: MAGIC ABSENT\n");
        fflush(stdout);
        munmap((void *)p, 0x1000);
        close(fd);
        return p[idx] == (uint32_t)MAGIC ? 0 : 3;
    }

    fprintf(stderr, "unknown phase\n");
    return 2;
}
