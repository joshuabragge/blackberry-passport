# ADR-0010: Nura endgame pivot — provisioned root, then community-port bring-up

Date: 2026-12-04
Status: ACCEPTED (2026-12-04, owner approval — four-question decision session).
Supersedes: ADR-0002 (victory condition). ADR-0002's L2 is retained in full
as the FALLBACK track, not discarded.
Related: ADR-0001 (software-only — binding), ADR-0005 (single-device rule —
binding), ADR-0006 (A1 mechanism — moves to the fallback track),
ADR-0009 (rung 2 — PARKED as owner-gated insurance), Q5 (kept open as its
own L3 item, per owner), note 21 (evidence base), Q23, Q24, Q38–Q40.

## Context

Session 19's external-tool and community prior-art sweep (note 21) surfaced
three facts that change the strategic picture:

1. **G1b is community-solved by provisioning, not exploitation.** The
   bb10-root.sx lineage (Autoroot v3/v4, the same bb10mt tool family already
   in `tools/autoroot_v4/`) productizes a patched-autoloader reflash that
   yields true root on first boot, with Linux/macOS build scripts and a
   single-step `batch` mode. Our own note 08 already byte-solved the setup
   wizard (`autorun::1` → `autorun::0`) without promoting it to the plan.
2. **The Passport has a live Linux-port community.** The Nura wiki
   (postmarketOS-family) lists wolverine (the Passport) as able to boot,
   with "Bootloader unlocked"; the pmOS wiki page names contributors
   (Wilcomder, BotchedRPR) but says "Not booting" — the two wikis
   disagree and neither claim is verified for OUR unit (Q39).
3. **ADR-0009's runway is real but no longer load-bearing.** Q37/note 20
   proved the live smbd VULNERABLE to CVE-2012-0870, and rung 1 (benign
   chain) passed, but provisioned root reaches G1b with zero exploitation
   risk to the single device.

Owner decisions (2026-12-04): Nura becomes the endgame; the CVE runway is
held as insurance (not closed); Q5 stays a separate item (not folded into
the Nura track); the provisioning flash is APPROVED conditional on a full
backup, under the rung ladder below.

## Decision

1. **Victory condition redefined:** Nura (postmarketOS-family Linux)
   booting on this Passport and maintained long-term, software-only.
   The A1 graft (ADR-0006) becomes the fallback track. ADR-0005's
   single-device safeguards continue to govern every rung.
2. **P1 — provisioned root via controlled flash.** Conditional
   authorization, executed as a veto ladder mirroring ADR-0009's design:
   - **R0 (flavour and ground truth, host+read-only):** settle Q40
     (retail vs dev 10.3.3.3216 — retail likely destroys the AutoRoot
     4455 / dev-mode sshd / devuser channels; Q24 says this unit already
     runs a DEV-signed train) and confirm current image state. Veto: no
     verified flavour match → no flash.
   - **R1 (backup):** full backup of irreplaceable data (Q23's open
     part: mass-storage copy or equivalent read-only channel), plus the
     existing BootROM-rescue recovery path re-verified. Veto: no backup
     → no flash.
   - **R2 (dry run):** end-to-end host-side unpack → patch → repack on
     the chosen 3216 image with byte-offset verification, reusing the
     proven session-17/Q37 carve pipeline. Veto: repack fails or hashes
     diverge → no flash.
   - **R3 (go/no-go):** owner decision immediately before the flash;
     not delegable.
   - **R4 (flash + verify):** flash, then verify true root, firstlaunch
     bypass, and surviving channels before ANY further work.
     Anti-downgrade is respected (target ≥ 10.3.3.3216; note 08).
3. **P2 — boot-surface recon (read-only):** WI0 wolverine
   state-of-the-port dossier (Q39); software-only boot-path determination
   (Q38) grounded in the Q13 raw-eMMC/boot-chain survey from provisioned
   root; Q5 answers recorded under Q5; A16 certificate comparison
   continues. Exit: a P2 gate decision — software-only Nura path exists
   (proceed to P3) or does not (invoke the fallback track).
4. **P3 — Nura bring-up and long-term maintenance:** adopt/continue the
   wolverine port in the Nura/pmOS ecosystem; feature matrix; contributor
   relationships; promotion toward Community status. Long-term
   maintenance role is part of the victory condition, not an afterthought.
5. **ADR-0009 rung 2 PARKED as insurance,** still owner-gated per its own
   ladder. Trigger to reopen: P1 fails irrecoverably, or P2/P3 needs a
   root write path the provisioning route cannot supply.
6. **Q5 stays its own item.** Its answers (same signing root? why eMMC
   swap on retail?) feed P2/A16 but are tracked independently.

## Consequences

- CVE-exploitation work stops being the main road to root. The note-15/16/
  18/20 verdict methodology and the disasm toolchain remain standing
  assets; the live VULNERABLE verdict remains documented insurance.
- The L2 display-server plan is preserved but dormant; it resumes intact
  if the P2 gate turns negative.
- The endgame now depends on UNVERIFIED external facts (Q38, Q39). This
  is acknowledged risk, not oversight: the pivot deliberately front-loads
  the cheapest possible verification (a read-only dossier) before any
  further commitment.
- Toolchain acquisition (Q12) regains priority for P3 maintenance work.
- Miss M11 (six sessions of CVE work while the blockers were
  community-solved) motivates a standing rule: every phase gate now
  begins with a community-state check.
