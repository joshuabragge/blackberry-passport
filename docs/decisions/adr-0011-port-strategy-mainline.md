# ADR-0011: Port strategy — mainline-first Linux with an authored Windermere device tree

Date: 2026-12-07
Status: ACCEPTED (2026-12-07, owner approval — "approved please proceed with these 4 items").
Supersedes: the "extract BlackBerry's golden kernel/DTB" strategy implied by
notes 33/37b/38 (retired after note 39's verdict; nothing exists to extract).
Related: ADR-0001 (software-only — binding), ADR-0005 (single-device rule —
binding), ADR-0010 (Nura endgame — this ADR implements its P2→P3 bridge),
note 39 (kernel-hunt verdict), note 37/37b/38 (boot surface + extracted /base).

## Context

Session 39 closed the kernel hunt with a five-line evidence verdict: BB10's
Android Runtime is Dalvik ported to QNX; no BlackBerry Linux kernel, DTB, or
modules exist anywhere in the image (the "3.2.41-QNX" version string is
synthesized by the runtime's own compat shim). This removes the last reason
to wait on extraction and validates the strategy sketched in note 37:
author our own device description from public silicon references, backed by
BlackBerry's own board files as ground truth for board-level wiring.

What we hold on disk today (all extracted, archived, committed):
- board.tdf — the board's own disk/boot contract: CPU armle-v7,
  BOARD_CONFIG=factory_sfi_hybrid_qc8974, IFS on hd1@sector-offset-256,
  base OS at hd1t179/hd2t179.
- Full /base (578MB, extracted via bb10mt rcfs extract) — driver-level
  ground truth: etc/acdb/windermere_r132 (audio calibration),
  hwinit2_qc8974.sh, startup.sh service order, wpa_supplicant configs,
  display/touch/keypad parameters.
- IFS startup semantics (CPU/PLL bringup, bootrom-log cookies, MCT tables).
- The complete eMMC partition map (note 37): boot0/boot1, os0/os1 A/B,
  radio0, user0, cal_work0, nvram0, rpmb0, dmi0; boot chain =
  Qualcomm SBL BOOT.BF.2.1-L (8974A) — no LK/u-boot in the chain.
- SoC identity: MSM8974AA-ES1.1 (Snapdragon 801 AA, "WindermereEMEA Rev:05"),
  4x ARM Cortex-A15-class v7 (Krait 400), 3GB RAM, armle-v7 ABI.

Mainline support reality (well-established public knowledge, to be pinned
with citations in the P2 dossier per ADR-0010's community-first rule):
MSM8974 is one of the best-supported ARM SoCs in mainline Linux — the same
silicon powers Sony Xperia Z1/Z2, OnePlus One, and contemporaries that boot
modern mainline kernels via the qcom-msm8974 DTSI; postmarketOS ships
devices of this generation today.

## Decision

1. **Kernel base: mainline (or LTS) ARMv7 Linux**, msm8974 platform
   support, NOT any BlackBerry-derived or Android-vendor kernel. First
   boot target = mainline arm32 with msm8974.dtsi; kernel version chosen
   at bring-up time (prefer current LTS; no pinned version until the DTB
   compiles against it).
2. **Device tree: authored by us** ("windermere.dts"), derived from the
   mainline qcom msm8974.dtsi SoC description plus board-level constants
   harvested from BlackBerry's own files (board.tdf geometry, hwinit2
   init sequences, acdb profiles, GPIO/clock hints in startup strings).
   Confirmed requirement: BB10's image contains no DTB of any kind, so
   authoring (not extraction) is the only path.
3. **Board-constant harvest rule:** every constant we put in the DTB
   must cite a source — either a mainline DTSI (silicon truth) or a
   BlackBerry file (board truth) — recorded in the DT skeleton's
   comments. No invented values; unverifiable nodes are TODO-marked
   with the exact probe that will settle them.
4. **Bring-up ladder (mirrors ADR-0010's veto-rung style):**
   - **B0:** DTB compiles against chosen mainline; qemu/virt boot sanity.
   - **B1:** UART console identified (see ADR-0012) — first physical
     boot prints via earlycon. Veto: no console → no flashing.
   - **B2:** eMMC visible (sdhci/msm nodes per board.tdf + note 37 map);
     read-only mount of user0 only. Veto: cannot read flash → stop.
   - **B3:** peripherals stepwise (touch, display, Wi-Fi/BT, sensors) —
     each has a BB ground-truth file and a mainline driver candidate.
   - **B4:** Nura/pmOS packaging (ADR-0010 P3) once B1-B3 hold.
5. **Single-device safeguards (ADR-0005) carry through:** every physical
   boot attempt happens only after a full current-image backup exists
   (R1 already satisfied for the flashed image; re-verify at B2), BootROM
   rescue path re-confirmed before B1, and no destructive write to any
   partition not backed up byte-for-byte. The A/B os slots (os0/os1) are
   the natural experiment slot; boots go there, never to the rescue slot.

## Consequences

- Positive: the port becomes a known-shaped problem (SoC upstream-supported;
  board constants in hand; no reverse-engineering of a foreign kernel ABI).
- Positive: the full /base tree serves as permanent board documentation.
- Cost: we own the DTB authorship forever (community-mergeable later).
- Risk (acknowledged): TrustZone/secboot interactions with a non-BB
  kernel are untested on this unit — that is ADR-0012's entire subject,
  and B1's veto governs.
- ADR-0009 (CVE insurance) stays parked, unchanged.

## Misses/Misses-avoided rule

Per ADR-0010's standing rule, every gate (B0, B1...) begins with a
community-state check: Nura/pmOS wolverine port status, mainline msm8974
regressions, and related forks (Sony-flavored msm8974 trees) — cheap,
before commitments.
