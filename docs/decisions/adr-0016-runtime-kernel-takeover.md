# ADR-0016: un-park the runtime kernel-takeover lane (kexec-class) as a parallel campaign

Status: ACCEPTED (owner-approved re-ranking, 2026-12-15)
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
