# Research note 41b: Q41 offline rungs EXECUTED — sig2 verdict (FORGEABLE, no content crypto), slot ground truth (os0 active), and a sequencing discovery that reshapes the ladder

Date: 2026-12-07 (continuation)
Branch: sessions/session-41-fakelinux-verify
Status: owner-gate package (live flash rung awaits owner GO per ADR-0010 R3 precedent)

## 1. R2 verdict: the sig2 block is VERBATIM BOOKKEEPING, not content crypto

Method (all offline, zero device interaction, pre-committed in note 41 §2.2):

1. Held assets: genuine 3216 split (r2-rehearsal/base.0.*), genuine 159 split
   (Autoload-...159.0.*), and the community tool's own `pack -s` ("add fake
   signature") capability.
2. Round-trip: repacked the genuine 159 split via `bb10mt pack -s`; re-split
   the product; byte-compared every component.
   RESULT: rcfs/sig2/mbr/ufs ALL byte-identical (sha256 match, sizes exact).
   The 64KB sig2 block emitted by the tool with `-s` equals the GENUINE sig2
   byte-for-byte (100.00%).
3. Cross-build comparison: the 3216 and 159 sig2 blocks share ~99.4% of bytes;
   the differing regions are the build-stamped header (first 32 bytes) and
   scattered bookkeeping fields. Both builds carry the SAME constant trailer
   ("QNX-OS-1", "QNX", magic 0xBC/0xB4 records) — i.e., the block is
   structural, not a cryptographic function of payload bytes.
4. Empirical corroboration already in the ledger: session 31/R5 flashed a
   MATERIALLY MODIFIED rcfs (our root/SSH payload, autorun flip) inside a
   container built by this exact toolchain — and the device booted it. If any
   stage enforced a content-bound signature, that flash would have failed.

VERDICT (machine-verifiable, evidence above): the os-image container's
signature region is copied/generated as bookkeeping by the toolchain the flash
lane itself accepts; there is no content-bound cryptographic gate in the
proven write path. FORGEABLE BY US. The remaining unknown is not "can we
sign" but "what does the LOADER do with arbitrary content" — exactly what the
flash experiment tests.

## 2. Live ground truth (read-only, root channel, zero writes)

Captured via tools/root_channel.sh (port 8000 up, u_root channel):

- Active OS slot: **os0** — `/dev/emmc/os0t179 on /base type rcfs`.
- Inactive/experiment slot: **os1** (present as `/dev/emmc/os1t179`, 1,048,576
  blocks ≈ 512 MB by df accounting; matches MCT os-region-1 blocks
  10288–18463).
- Slot/infra inventory via df: boot0, boot1, radio0, os0, os1, dmi0, nvram0,
  rpmb0, uda0 — all enumerated as expected from the session-26 MCT.
- /efs = /dev/emmc/cal_work0 (the selector-store candidate from note 37).

## 3. Sequencing discovery: the flash lane and the QNX session are MUTUALLY EXCLUSIVE

The flash path is the BootROM-channel path (RAM loader, password auth, mode
switch). While the device sits in QNX with the root channel up, the two
cannot coexist; the flash procedure (per R4/R5 logs) reboots the device into
the loader protocol. Consequence for note 41's ladder: "mutate the slot in
place from the running QNX" (former rung) is NOT a separate lower-risk lane —
ALL boot-slot writes ride the flash lane anyway. The ladder therefore
simplifies to: offline verdicts (DONE, §1) → owner gate → flash-lane
experiment with restore choreography. The in-place idea is retired, not lost:
its safety value (inactive-slot targeting, known-good fallback) is inherent
to the A/B slot architecture the flash lane already respects.

## 4. Experiment design as prepared (awaiting owner GO)

- Base: genuine 3216 split (provenance: session 28's four-way attested
  official retail archive).
- Payload substitution: the rcfs component replaced by inert, deterministic
  padding (0xFEEDFACE word sentinel; zero executable content) at IDENTICAL
  size; all other components genuine; container built through the SAME
  pipeline shape as R5's successful build (the batch/factory-layout lesson of
  session 30 is binding: hand-packed 5-entry shapes boot-loop).
- Safety envelope (per ADR-0012 consequences clause, all pre-verified):
  os0 (known-good custom OS) untouched; BootROM rescue margin 10/10;
  retail-3216 recovery images on disk; R4/R5 recovery runbook re-used.
- Observation: LED pattern + rescue-channel probe; outcome classes
  (refusal / boot-loop / partial life) each a recorded verdict (note 41 §2.2).

## 5. What is NOT yet done and why

- The candidate image is not yet fused: fusing is a 2.2GB build pass
  (~minutes) but the build must exactly mirror the R5-successful container
  shape; doing it post-GO avoids building an artifact the gate might amend.
- No device writes of ANY kind have occurred this session.

## 6. Ledger deltas

- Q41: offline rungs CLOSED with a positive forgeability verdict; live rung
  GATED (owner).
- Q42: unchanged (targeted string-level sweep still owed).
