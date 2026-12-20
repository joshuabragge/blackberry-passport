/* e1_pl0.c — ADR-0016 E1 part A: PL0-legal CPU-state census (READ-ONLY).
 *
 * ARMv7-A: MIDR/MPIDR/CNTFRQ (c0, c14) and MRS CPSR/ISR are readable
 * from unprivileged mode. Everything PL1-only (SCTLR/TTBR/VBAR/ACTLR)
 * is deliberately absent — those trap (SIGILL) at PL0 (proven by
 * e1_census RC=132). PL1 half awaits the root-exec-lane resolution.
 *
 * Compile: qcc -Vgcc_ntoarmv7le -O2 -o e1_pl0 e1_pl0.c
 */
#include <stdio.h>
#include <stdint.h>

#define READ_MIDR()   ({ uint32_t v; __asm__("mrc p15,0,%0,c0,c0,0":"=r"(v)); v; })
#define READ_MPIDR()  ({ uint32_t v; __asm__("mrc p15,0,%0,c0,c0,5":"=r"(v)); v; })
#define READ_CPSR()   ({ uint32_t v; __asm__("mrs %0,cpsr":"=r"(v)); v; })
#define READ_CNTFRQ() ({ uint32_t v; __asm__("mrc p15,0,%0,c14,c0,0":"=r"(v)); v; })
#define READ_CTR()    ({ uint32_t v; __asm__("mrc p15,0,%0,c0,c0,1":"=r"(v)); v; })

static const char *mode_name(uint32_t m) {
    switch (m & 0x1F) {
        case 0x1F: return "System (PL1 shared)";
        case 0x13: return "SVC (PL1)";
        case 0x1A: return "HYP (PL2)";
        case 0x10: return "User (PL0)";
        default:   return "OTHER";
    }
}

int main(void) {
    uint32_t midr = READ_MIDR();
    uint32_t mpidr = READ_MPIDR();
    uint32_t cpsr = READ_CPSR();
    uint32_t cntfrq = READ_CNTFRQ();
    uint32_t ctr = READ_CTR();

    printf("=== E1-PL0 census (read-only) ===\n");
    printf("MIDR    = %#010x  (implementer=%#x part=%#x rev=%u)\n",
           midr, (midr>>24)&0xff, (midr>>4)&0xfff, midr&0xf);
    printf("MPIDR   = %#010x  (aff0=%u aff1=%u aff2=%u U=%u MT=%u)\n",
           mpidr, mpidr&0xff, (mpidr>>8)&0xff, (mpidr>>16)&0xff,
           (mpidr>>30)&1, (mpidr>>5)&1);
    printf("CPSR    = %#010x  mode=%#05x => %s\n",
           cpsr, cpsr&0x1f, mode_name(cpsr));
    printf("CNTFRQ  = %#010x (%u Hz)\n", cntfrq, cntfrq);
    printf("CTR     = %#010x (cache hierarchy)\n", ctr);
    printf("=== done (zero writes) ===\n");
    return 0;
}
