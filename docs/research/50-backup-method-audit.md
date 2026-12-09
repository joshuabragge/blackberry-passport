# Research note 50: backup-method audit before ADR-0015 Phase 2 — three tiers verified, one gap closed

Date: 2026-12-09 (session 56d, OFFLINE audit + live read-only checks)
Serves: owner gate for the verbose-IFS flash (ADR-0015 Phase 2);
closing the loop the 53b audit opened (R6 holds no boot0 bytes).

## The recovery model, stated plainly

For the planned Phase-2 experiment, recovery NEVER depends on a
raw byte backup of the device's boot partitions, because none
exists and none can exist (note 53b: raw dd of boot0 fails
ENOTTY even as root — the resource manager refuses raw block
reads; note 46: R6 was completed as PPS state capture + geometry
snapshot, NOT a byte dump). Instead, recovery rests on THREE
tiers, each independently sufficient for its failure class:

| Tier | Asset | Covers | Verified how |
|------|-------|--------|--------------|
| T1 — designer rollback | spare-slot flash + boot selector flip (bbswlt/boot_region tools) | The verbose IFS itself: production slot is untouched; flipping the selector back is one command and does not write any partition | Proven in sessions 42-43: selector state lives in NVRAM (/pps/system/nvram/osregion), readable+writable from the live OS; session 41 flashed a spare-slot container that booted |
| T2 — full-image restore base | stock factory container set (downloads/q41-flash/base.0.*): ifs 10,485,760 B; rcfs 402,849,792 B; sig2 65,536 B; mbr 65,536 B; ufs 2,596,012,032 B | Catastrophic case: if BOTH slots somehow got corrupted, the BootROM lane (bb10mt) can reflash a full stock set — the same lane that flashed R5 | sha256 hashes recorded in s56-stock-image-hashes.txt; verify with `shasum -a 256` before any flash; R5-flash precedent |
| T3 — state snapshot | R6 PPS capture (s46-r6-pps-boot-state-postrestart.txt, s46-r6-fdisk-geometry.txt) | OS configuration state (nvram, boot_region, PPS settings) for sanity-checking a restored device | Files confirmed on disk in docs/p2-artifacts/raw/ |

## The gap this audit found (now closed)

**No hash records existed for the T2 stock images.** A restore
base you cannot verify byte-integrity on is a hope, not a
backup. This audit computed and banked sha256 for all five
stock images (see s56-stock-image-hashes.txt); the Phase-2
runbook now mandates a pre-flash `shasum -a 256` check against
this record. Any bit-rot or accidental modification of the
restore base would previously have gone undetected.

## Residual risks, named honestly

1. **The T2 images' provenance is the 10.3.3.2137 factory
   set pulled in earlier sessions** — they match the running
   device's firmware train (R5-flash and rehearsal work used
   them), but a bitwise-device-identity attestation (comparing
   flashed slot vs stock file) has not been performed since the
   last full flash. The Phase-2 runbook adds a post-flash,
   pre-selector-flip slot-hash check to close this.
2. **Single physical location**: the stock images live only on
   this Mac (downloads/q41-flash/). An off-machine copy (cloud
   drive, external disk) is recommended before Phase 2; flagged
   to owner, not blocking.
3. **rcfs/ufs bytes for the CURRENT device state** (post-app-
   installs, post-settings) are not backed up — T2 restores
   factory content, not user data. Accepted project-wide since
   the beginning (owner's data-expendable stance); restated
   here for the gate record.
4. **sig2 is not enforced on this DEV train** (verified
   empirically, sessions 41/44) — meaning T2 restoration does
   not depend on signing, which also means the toolchain's own
   errors are the protection frontier (hence the hash mandate).

## Verdict

The backup method is SOUND for the Phase-2 experiment: primary
recovery is the proven selector path (one command, zero
partition writes), secondary is the hashed-and-verified stock
container set through the proven BootROM lane. The audit's one
find (missing hash records) is closed as of this note. Phase 2
may proceed at owner's discretion.
