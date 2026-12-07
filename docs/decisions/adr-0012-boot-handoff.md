# ADR-0012: Boot-path decision — how Linux takes over from the stock BB10 chain

Date: 2026-12-07
Status: PROPOSED (working hypothesis locked at owner gate before first
physical boot; evidence plan below defines what unblocks it).
Related: ADR-0011 (port strategy), ADR-0010 (P2 gate), ADR-0005 (single-device
safeguards — binding), notes 37/38 (boot-chain + board.tdf ground truth).

## Context (what we proved about this device's boot)

The Passport chain is: PBL/SBL (Qualcomm BOOT.BF.2.1-L for 8974A) → QNX
IFS (os.0.0.ifs; startup code + procnto, mounted from hd1@sector-256 per
board.tdf) → /base rcfs (hd1t179/hd2t179) → startup.sh runlevels. No LK,
no u-boot, no fastboot, no documented unlock for this SBL. BlackBerry
signed-images enforcement (cert gates) governs OS-partition content on
RETAIL trains; this unit runs a DEV-signed train (ADR-0010 R0/Q24) with
dev-mode install paths available.

Every prior image write to this unit succeeded via the bb10mt
(BootROM-stage, SBL-mediated) flashing lane — the tool that reflashed R5
with our patched autoloader. That is the one PROVEN write path into the
boot chain we possess.

## Options

**Option A — dev-slot swap (write our Linux payload via the proven
flashing lane into an os slot).** Mechanically identical to the R5 flash
that already succeeded: host-side image build (kernel zImage + DTB +
initramfs packaged as the slot's expected container), flash, boot-test.
Pros: uses the already-proven write path end-to-end; no new exploit
surface; A/B slots give automatic fallback (failed experimental slot →
stock slot still boots). Cons: container format for the os slot must be
authored correctly; secboot/SBL signature expectations on the os slot
are UNVERIFIED — if the SBL enforces signatures on os images, a foreign
image fails harmlessly (falls back) OR bricks the slot (recoverable via
the proven BootROM-rescue lane — the lane that flashed R5).

**Option B — kexec from QNX (boot Linux from the running root system).**
No kexec tool exists in /base (verified: zero kexec strings in the full
extracted tree); building one means authoring a QNX binary against a
dead platform, and every attempt still depends on the root channel.
Parked as a possible non-destructive lab experiment only after A's first
attempt, not before.

**Option C — aboot/fastboot retrofit.** Absent from this chain (no
LK); would require replacing the SBL — strictly higher-risk than A.
Rejected for this device generation.

## Decision (draft)

**Option A — dev-slot swap — is the working hypothesis.** Rationale: it
reuses the only proven write path, keeps the stock slot as guaranteed
rollback, and its failure mode is bounded (slot-level, BootROM-rescue
recoverable — demonstrated, not theoretical).

## Evidence plan before locking

1. Offline (zero risk): os-slot container dossier — exact layout the
   SBL parses, from the R5 split images (hs.rec/xsvf-style headers vs
   os.0.0.ifs/os.0.1.rcfs framing).
2. Offline: audit the SBL/IFS-visible strings for signature-check
   behavior (cert/rollback strings in the regions we hold).
3. Live, read-only (root channel): slot-switch mechanics — which
   region the boot selector reads (note 37's dmi/cal_work0 is the
   likely selector store).
4. Owner gate: present evidence; lock A or pivot.

## Consequences

- Next concrete deliverable after ADR-0011 B0: the os-slot container
  format dossier.
- First physical boot attempt carries the full ADR-0005 ladder
  (byte-for-byte slot backup, BootROM-rescue rehearsal, A/B fallback
  verified BEFORE writing the experiment slot).
