# Research note 42: rcfs cracked open — the driver's service definition found, launch knob identified (VAR_DEVB_SD_ARGUMENT)

Date: 2026-12-09 (session 56, OFFLINE — zero device contact)
Branch: sessions/session-56-rcfs-crack
Source: downloads/r2-rehearsal/base.0.1.rcfs (402,849,792 B — intact
copy with rimh/fs-os header; the q41-flash copy is blank filler)
Serves: ADR-0015 Phase 1 (compose verbose-enabled boot image).

## Decisive observation

| Measurement (offline, byte-mining the rcfs) | Interpretation | Route-B check |
|----------------------------------------------|----------------|---------------|
| q41-flash/base.0.1.rcfs is 100% FEEDFACE filler (verified: every 512B block to EOF at 0x18030000) | that copy is empty — was carved as a placeholder in session 41; the r2-rehearsal copy is the real one | file sizes identical, contents differ; banked as a data-integrity catch |
| r2-rehearsal rcfs: rimh v2 container, name "fs-os", payload PLAINTEXT (no encryption) — service scripts, python bytecode, strings all directly grep-able | The root fs image is an unencrypted qnx6-style filesystem inside a rim container | consistency: session-41 repack lane worked on these exact files |
| "devb-sdmmc" appears at 74,269,426 (service def) and 337,282,963 (python string table) | Two hits: the real launch script and an unrelated binary's string table | contexts fully inspected |
| The launch script is a DASH service definition: "#  SERVICE: sdreader ... _HANDLER_start () { if [ -n \"${VAR_DEVB_SD_ARGUMENT}\" ]; then ... /proc/boot/devb-sdmmc-rim-msmsdcc ..." | THE LAUNCH HARNESS FOUND. The driver is started by the DASH "sdreader" service; a pre-existing VAR_DEVB_SD_ARGUMENT environment variable short-circuits/overrides argument defaults | The sdreader service def sits in the compressed services block (~0x46A0000 region) alongside racd/vibctl neighbors |
| MSR8974 branch visible: "echo \"blk cache=10M,commit=none,noatime,hookdll=vfs-m...so,ra=128k:q..." | The stock launch args for OUR SoC: cache, commit, atime, vfs hook dll, ra, pnp, user, qnx6 crypto=enable, mntperms — NO verbose flag | confirms why the WP receipt line never logged (note 35) |
| All plaintext hits live inside a COMPRESSED services block; fragments carry UCL-style interleave artifacts | The services file is compressed within rcfs; direct byte-patching is unsafe without proper fs-level mount/repack | rcfs = qnx6 image inside rim container; edit route must go through a qnx6-mounting tool, not hex surgery |

## What this buys

1. **The override knob exists and is named**: `VAR_DEVB_SD_ARGUMENT`. If
   DASH services honor a live-set variable (e.g., via
   /pps/services or an efs var file), verbose could be enabled
   WITHOUT any image modification — a live, reversible,
   zero-flash experiment. Decode task queued.
2. **The stock args are now known** (cache=10M, commit=none,
   noatime, vfs hookdll, ra=128k, pnp, user=132, qnx6
   crypto=enable, mntperms=0660) — the exact append point for
   `sdmmc verbose=N` in any composed image.
3. **rcfs route mapped**: plaintext, unencrypted, greppable —
   but the target file is compressed inside it, so the edit
   must ride a proper qnx6 mount/repack (or replace the whole
   services blob, recompressed identically).

## Next steps (ranked)

1. **Live-knob decode** (highest value, zero device risk until
   a read): where does DASH read VAR_* from — /pps/services
   objects, efs var files, or environ inherited from base?
   If settable live: restart sdreader with verbose args, fire
   the WP setter once, read the receipt line. No flash at all.
2. rcfs fs-level edit: mount qnx6 (tooling: Linux qnx6.ko or
   reconstruct via known qnx6 fs tools), patch services blob,
   recompress with UCL params recovered from the block header.
3. Fallback: full container repack (session-41 lane) with a
   rebuilt services file.

## Ledger

- ZERO device reads/writes/contacts this session.
- Data-integrity catch: q41-flash rcfs is blank filler — all
  rcfs work must use r2-rehearsal copy. Banked.
- No bytes modified; images untouched.
