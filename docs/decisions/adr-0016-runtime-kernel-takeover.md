# ADR-0016: un-park the runtime kernel-takeover lane (kexec-class) as a parallel campaign

Status: ACCEPTED (owner-approved re-ranking, 2026-12-15); **gate question
ANSWERED 2026-12-20 (session 66, note 66 Round 2): PL1 REACHABLE — the
gate is OPEN. See the addendum at the end of this file.**
Context: notes 60/57/44; ADR-0011 (port strategy), ADR-0012
(slot boot takeover — deferred); the campaign's three-lane
portfolio per the owner's step-back review.

## Context

The boot-time path to Linux requires answering two independent
walls: (L1) the boot chain's IFS verification mechanism, and
(WP) eMMC boot-area write protection. Both remain unresolved.
Meanwhile every runtime ingredient for a DIFFERENT approach —
loading a Linux kernel from the rooted QNX — has matured:

- Root (session 35+), unchecked writable userfs (note 24),
  devuser-exec capability restored and documented (note 58)
- Lineage msm8974 kernel source cloned (note 23: wseries/
  wolverine defconfig + DTS)
- Windermere DT skeleton authored under citation discipline
  (session 40, ADR-0011)
- bb2droid/stage3 prior art mapped (note 23): THEIR flow is
  boot0-write-based (bench/chip-off) — it is NOT a runtime
  loader, and does not serve as prior art for this lane
- kexec concept from ADR-0011 §parked (was blocked then by
  "no root confidence, no kernel sources" — both resolved)

## Decision

Open a parallel lane: build a QNX-root runtime loader that
boots a Linux kernel into RAM and transfers control. Do not
abandon the L1 hunt; run both. Rationale: this is the only
lane requiring no breakthrough — only engineering — and its
failure mode is benign (a failed handoff just reboots the
phone; no boot media touched; device unbrickable by design).

## Known blockers (honest, to be resolved by experiment)

1. **TrustZone / secure monitor:** msm8974 boots with TZ; the
   kernel normally runs NS (non-secure) with an EL1 monitor.
   A QNX-spawned kernel enters WITHOUT the usual TZ handoff.
   Unknown: whether QNX already de-privileged itself, whether
   peripherals hang off secure interrupts, whether the RPM/
   clock controllers reject NS writes. Probe: read-only —
   dump QNX's exception level state at runtime (SCR, VBAR,
   NS bit via our probe), inspect QNX's TZ-init in the IFS.
2. **MMU/IRQ/stack handoff:** taking over from a live QNX
   (vs clean boot). Mitigation path: QNX shutdown of its own
   devices first (the phone reboots anyway on failure).
   Experiment ladder: start with kexec-off-a-quiet-system
   (single-user QNX, minimal drivers).
3. **Persistence across reboot:**Linux runtime-loaded is lost
   at power-off. Mitigation: the proven R5-style autorun
   mechanism re-launches the loader every QNX boot; boot-time
   Linux waits on lanes 1/2 succeeding.
4. **Kernel build target:** lineage-18.1 wseries defconfig
   builds an Android-flavored zImage; need QNX-host loader
   compatible entry (no dtb handoff assumptions beyond ours).
5. **Concrete hardware delta:** Windermere board bring-up gaps
   (display/touch/radio initially OUT of scope: serial-less
   proof is "kernel prints to RAM buffer / survives").

## First experiments (all read-only or reboot-benign)

E1. Exception-level census: from u_root, read SCR/EPSR/NS-bit
    state of the running QNX (probe binary; informs blocker 1).
E2. Identify QNX's SMP/cpu park mechanism (needed for a clean
    secondary-core handoff).
E3. Windermere DTB build from lineage source (pure offline;
    reuses ADR-0011 skeleton; no device needed).
E4. Loader prototype: load zImage+dtb into RAM from QNX,
    jump with MMU off, secondary cores parked, IRQs off —
    expect a watchdog reboot on first tries (benign).

## Consequences

- Positive: unconditional path to "Linux executes on Passport";
  de-risks the whole campaign against L1 being a real signature.
- Negative: runtime Linux ≠ boot-time Linux (persistence per
  blocker 3; power-off loses state until lanes 1/2 answer).
- Neutral: WP research continues in background; required only
  when/if boot-time lanes win.

## ADDENDUM (2026-12-20, session 66) — the PL1 gate is ANSWERED: OPEN

The abilities audit (note 66, Round 2) executed the boot-window
census per ADR-0017's measurement-boot amendment (two reboots,
stock verified before and after). The uid-0 truth table:

| Probe | Result |
|---|---|
| ThreadCtl(_NTO_TCTL_IO) / _IO_PRIV | rc=0 — **IO privilege granted** |
| mmap MAP_PHYS (0x40000000) | rc=0 — **physical memory mappable** |
| open /dev/mem | rc=0 (fd 3) — **accessible** |
| /dev/shmem/mem | ENOENT (doesn't exist on this build) |
| InterruptAttachEvent ×3 | errno 14 (EFAULT) — **probe defect** (NULL sigevent), NOT a fence; retest queued |
| seteuid/setuid dance | rc=0 ×4 — **SETUID ability granted** |
| procmgr_ability (7 requests: IO, INTERRUPT, MEM_PHYS, REBOOT, SETUID, CPUMODE, PROT_EXEC) | rc=0 ×7 — **all grantable** |
| CP15 MIDR read (forked child) | exit=241, **no SIGILL** — reachable |

**Verdict: PL1 REACHABLE.** The Round-6/E1 fence (CP15 SIGILL)
does not apply to a uid-0 census parent with IO granted. The
known blockers above stand as enumerated — none is answered by
this census, but the PREREQUISITE (privileged operations from a
QNX-root process) is measured, not inferred. The lane proceeds
to E4 (loader prototype) with the windermere DTB (built) and the
lineage kernel tree (banked) already in hand.

Honest caveats carried forward:
- The census ran as the whitelist-exec'd census binary, not
  inside a launcher-spawned context; the app-uid contrast is
  Round 6's data. The E4 loader will run in the SAME context
  the census measured (boot-window root), so the contrast is
  not a blocker.
- Q4's interrupt result is unresolved-by-defect; if the loader
  needs interrupts before handoff, the retest runs first.
- Persistence (blocker 3) remains the structural gap for
  runtime Linux; unchanged by this result.
