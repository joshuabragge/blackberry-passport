/* e1_census.c — ADR-0016 E1: exception-level / CPU-state census (READ-ONLY).
 *
 * Purpose: measure the ARM execution state the runtime-kernel handoff
 * would inherit from QNX on the Passport (msm8974/Krait 400, ARMv7-A
 * with Security Extensions). Purely observational: reads coprocessor
 * registers, printed as hex. Zero writes, zeroMMU/irq changes.
 *
 * What each register tells us for ADR-0016:
 *  - CPSR mode bits (0x1F=sys, 0x13=svc, 0x1A=hyp, 0x11=fiq, 0x12=irq,
 *    0x17=abt, 0x1B=und): which privileged state QNX user/root runs in
 *  - SCR.NS (via SMC only if Monitor present — NOT probed here, we do
 *    not execute SMC: that would be a security-boundary poke, and this
 *    probe is deliberately passive)
 *  - CP15 c1 SCTLR: MMU on? caches? vectors base (VBAR c12)
 *  - TTBR0/TTBR1: translation tables present
 *  - MIDR/MPIDR/CNTFRQ/TIMER: sanity for loader design (multi-core,
 *    arch timer presence for Linux's arch_timer driver)
 *  - L2CTLR (0,1,1 -> aux reg on Krait): L2 present/enabled
 *
 * Compile: qcc -Vgcc_ntoarmv7le -O2 -o e1_census e1_census.c
 * Run: from root lane or devuser lane (reads only; QNX user regs are
 *      readable at PL1 under root; some CP15 reads trap from PL0, we
 *      therefore run this under the ROOT lane as designed)
 */
#include <stdio.h>
#include <stdint.h>

static inline uint32_t r_cp15(uint32_t opc1, uint32_t CRn, uint32_t CRm, uint32_t opc2)
{
    uint32_t v;
    __asm__ volatile("mrc p15, %0, %1, c%d, c%d, %2" :: "r"(opc1), "r"(v), "r"(CRn), "r"(CRm), "r"(opc2));
    return v;
}

/* we must use literal register numbers; macro-generate the ones we need */
#define READ_MIDR()     ({ uint32_t v; __asm__("mrc p15,0,%0,c0,c0,0":"=r"(v)); v; })
#define READ_MPIDR()    ({ uint32_t v; __asm__("mrc p15,0,%0,c0,c0,5":"=r"(v)); v; })
#define READ_CPSR()     ({ uint32_t v; __asm__("mrs %0,cpsr":"=r"(v)); v; })
#define READ_SCTLR()    ({ uint32_t v; __asm__("mrc p15,0,%0,c1,c0,0":"=r"(v)); v; })
#define READ_VBAR()     ({ uint32_t v; __asm__("mrc p15,0,%0,c12,c0,0":"=r"(v)); v; })
#define READ_TTBR0()    ({ uint32_t v; __asm__("mrc p15,0,%0,c2,c0,0":"=r"(v)); v; })
#define READ_TTBCR()    ({ uint32_t v; __asm__("mrc p15,0,%0,c2,c0,2":"=r"(v)); v; })
#define READ_DFSR()     ({ uint32_t v; __asm__("mrc p15,0,%0,c5,c0,0":"=r"(v)); v; })
#define READ_ISR()      ({ uint32_t v; __asm__("mrs %0,isr":"=r"(v)); v; })
#define READ_CNTFRQ()   ({ uint32_t v; __asm__("mrc p15,0,%0,c14,c0,0":"=r"(v)); v; })
#define READ_CNTP_TVAL(){ uint32_t v; __asm__("mrc p15,0,%0,c14,c2,0":"=r"(v)); v; }
#define READ_L2CTLR()   ({ uint32_t v; __asm__("mrc p15,1,%0,c9,c0,2":"=r"(v)); v; })
#define READ_ACTLR()    ({ uint32_t v; __asm__("mrc p15,0,%0,c1,c0,1":"=r"(v)); v; })

static const char *mode_name(uint32_t m) {
    switch (m & 0x1F) {
        case 0x1F: return "System (PL1, shared with user)";
        case 0x13: return "SVC (PL1)";
        case 0x1A: return "HYP (PL2!)";
        case 0x12: return "IRQ";
        case 0x11: return "FIQ";
        case 0x17: return "ABT";
        case 0x1B: return "UND";
        default:   return "OTHER";
    }
}

int main(void) {
    uint32_t midr = READ_MIDR();
    uint32_t mpidr = READ_MPIDR();
    uint32_t cpsr = READ_CPSR();
    uint32_t sctlr = READ_SCTLR();
    uint32_t vbar = READ_VBAR();
    uint32_t ttbr0 = READ_TTBR0();
    uint32_t ttbcr = READ_TTBCR();
    uint32_t cntfrq = READ_CNTFRQ();
    uint32_t actlr = READ_ACTLR();

    printf("=== E1 census (e1_census.c, read-only) ===\n");
    printf("MIDR    = %#010x  (implementer=%#x part=%#x rev=%u)\n",
           midr, (midr>>24)&0xff, (midr>>4)&0xfff, midr&0xf);
    printf("MPIDR   = %#010x  (aff0=%u aff1=%u aff2=%u U=%u)\n",
           mpidr, mpidr&0xff, (mpidr>>8)&0xff, (mpidr>>16)&0xff, (mpidr>>30)&1);
    printf("CPSR    = %#010x  mode=%#05x => %s\n",
           cpsr, cpsr&0x1f, mode_name(cpsr));
    printf("SCTLR   = %#010x  MMU=%u I-cache=%u D-cache=%u high-vectors=%u\n",
           sctlr, (sctlr>>0)&1, (sctlr>>12)&1, (sctlr>>2)&1, (sctlr>>13)&1);
    printf("VBAR    = %#010x\n", vbar);
    printf("TTBR0   = %#010x  TTBCR=%#010x\n", ttbr0, ttbcr);
    printf("CNTFRQ  = %#010x  (%u Hz if timer programmed)\n", cntfrq, cntfrq);
    printf("ACTLR   = %#010x  (Krait SMP/aux bits)\n", actlr);

    /* Direct TZ/monitor evidence we CAN passively obtain:
       - Hyp mode active? CPSR mode 0x1A implies hypervisor present
       - SCTLR.TE (thumb exceptions)? industry sign of secure init
       - If we can read TTBR0 at all from user, MMU state is PL0-visible;
         under QNX root these come back with real values (not zeroes).
       Value zero patterns:
         VBAR=0 => vector table unmapped from VBAR (QNX uses high vectors? */
    printf("\n--- passive TZ indicators ---\n");
    printf("mode_is_hyp=%d  sctlr_TE=%d  high_vec=%d\n",
           ((cpsr&0x1f)==0x1a), (sctlr>>30)&1, (sctlr>>13)&1);

    printf("=== E1 census done (no writes performed) ===\n");
    return 0;
}
