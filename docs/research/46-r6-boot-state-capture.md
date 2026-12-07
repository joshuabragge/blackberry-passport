# Research note 46: R6 executed as PPS state capture — the pre-flash backup, redefined by standing rules and completed

Date: 2026-12-07 (live session — reads only)
Branch: sessions/session-46
Related: note 45 (R6-R9 ladder), note 37 (standing rule on raw
devices), note 43 (PPS state store), note 44 (container dossier),
ADR-0012 (owner gate pending).

## 1. What R6 was supposed to be, and what it became

The R6 runbook (note 45) called for byte-for-byte dd of the OS slots.
Executing it surfaced the note-37 STANDING RULE first: raw dd of
/dev/hd* and /dev/emmc nodes is ENOTTY-blocked by the block-device
resource manager, and repeated raw probes coincide with service-stack
destabilization (the exact "Socket disconnected" flapping that hit
session 45 mid-flight). The ladder was corrected BEFORE any dd ran:

- OS slot bytes: restore base = the 4-way-attested factory container
  (PROVENANCE.md) + our own R5 patched image (verifiably what is on
  the slot). A live dd copy would add nothing restorable.
- Boot-state bytes: the irreplaceable, device-unique state is in
  nvram — and the PPS layer exposes its full semantic content
  (session 43). THAT is what R6 backs up: the PPS state capture.
- nvram0/rpmb0 raw bytes: TASR-relevant, intentionally locked — the
  project rule says leave them locked. R6 respects that.

R6 therefore landed as: full PPS boot-state capture + boot_region -p
live snapshot + geometry confirmation. All reads, all safe lanes.

## 2. Live captures (root lane; raw artifacts in docs/p2-artifacts/raw/)

- s46-r6-pps-boot-state-postrestart.txt: osregion, osregionhistory0..2,
  radioregion, deviceinfo — every value matches session 43's capture;
  the owner's restart changed NOTHING material in the selector state.
- boot_region -p (live, safe verb only): OS region 0 active,
  boot_count 6 (ticking per boot), region 1 idle at 0, radio 0/0,
  extra region error_code 0. Selector SANE.
- s46-r6-fdisk-geometry.txt: os0/os1 = exactly 500 MB each
  (1,024,000 blocks, type 179/QNX6, LBA 24576 per the autoloader
  mbr decode), radio0 = 2x 63 MB sub-partitions. MBR container
  decode cross-check: DOS entry type 0xB3 at LBA 24576,
  1,024,000 sectors — matches live fdisk exactly.

## 3. What this means for the ladder

- R6 is COMPLETE in its corrected form. The restore base exists and
  is attested; the live-state capture is fresh and archived.
- The next rung is R7 — the OWNER GATE on ADR-0012. All evidence is
  in hand: container shape + signature tolerance (note 44), selector
  mechanics + state store (note 43), geometry + spare-slot
  confirmation (note 45), and now the R6 state capture (this note).
- After the gate (if GO): R8 offline candidate build; R9 first flash.

## 4. Honest limits

- The "byte-for-byte slot backup" phrasing in note 45's R6 was
  over-specific given the standing rules; corrected here rather
  than silently reinterpreted. What the single-device rule actually
  requires — a proven, verified way to restore the stock slot — is
  satisfied by the attested images + proven flash lane (session 30/31
  demonstrated exactly this recovery).
- Region 1 (spare) content was never dumped raw (blocked, and empty
  in the selector's view) — if R8/R9 proceed, the spare slot receives
  the candidate image; nothing of value is lost.
- SSH publickey regression from session 45 remains open (non-blocking;
  root lane is the operative lane).

## 5. Ledger

- NEW EVIDENCE: docs/p2-artifacts/raw/s46-r6-pps-boot-state-postrestart.txt
- NEW EVIDENCE: docs/p2-artifacts/raw/s46-r6-fdisk-geometry.txt
- R6 (corrected): COMPLETE
- Writes: ZERO (reads only; safe verbs only; no -c, no raw dd)
- Scratch scripts removed from repo tree per convention

## 6. Next steps

1. Owner gate (R7): ADR-0012 go/no-go — present this note + 43/44/45.
2. If GO: R8 candidate-build scaffolding (offline).
3. SSH regression follow-up (convenience lane only).
