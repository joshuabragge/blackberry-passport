# Research note 44: the verbose IFS composed, validated, and staged — one string, 400 files, exactly one diff

Date: 2026-12-09 (session 56c, OFFLINE compose — zero device contact)
Branch: sessions/session-56-rcfs-crack
Artifact: downloads/ifs_lzo_final.pad.ifs (kept OUT of repo per
backup/binary convention; hashes recorded here)
sha256(padded candidate): c90d41b37d95dbb7ea4fceb44740b422467741348222f897e5212a17d2185ab6
sha256(unpadded mkifs output): 0b4bb890b868bed5ebc421edbefa3805 (md5 4304357373fcd13aa46b8b6e528cd2c8 padded)
Serves: ADR-0015 Phase 1 COMPLETE (note 43 target; note 40 WP question).

## Decisive observation

| Measurement (offline compose + validation) | Interpretation | Route-B check |
|----------------------------------------------|----------------|---------------|
| dumpifs -x -r on stock emits a FULL buildfile.bld (527 lines) + all 400 raw files | The official QNX rebuild route exists: the stock IFS is fully reconstructible from its own buildfile — no reverse-engineered repack needed | This is the same tool family QNX used originally |
| mkifs rebuild with buildfile + patched ifs_variables.sh_i165: exits 0, LZO chunk framing matches stock (flags1=0x9 VIRTUAL+LZO) | The compose pipeline is the stock one; the candidate is algorithm-identical to what the IPL expects | earlier hand-rolled chunk-framing experiments reproduced the format byte-exactly (369 chunks, 0x16e62d8 total) before we switched to the official tools |
| Content-fidelity sweep (400 files, MD5 per file, inode suffixes normalized): exactly ONE content diff — proc/boot/ifs_variables.sh, +30 bytes (3x10 chars `verbose=5,`) | The candidate changes NOTHING except the intended driver-launch arguments for all three board variants (only the windermere/passport branch executes) | buildfile.bld and imagefs diffs are tool-regeneration artifacts, verified as such |
| IFS compression format fully decoded en route: [BE16 len][lzo1x 64KB chunk]...[0000], trailer = negated 32-bit sum | Format understanding is banked independently of the toolchain — future in-place patches of compressed IFS are now possible | my chunkwalker reproduced stock decompressed body exactly (0x16e62d8 == imagefs_size) |
| Candidate fits stock partition: 10,471,252 -> 10,485,760 padded (0xA00000, same as stock file length) | Partition-size constraint satisfied | stock == 0xA00000 exactly |
| list-file delta vs stock: header sizes only (stored_size 0x934ca0->0x936934, script ino cosmetic, mtime 0 vs rebuild stamp) | Structural integrity intact; boot-relevant fields (image_paddr, startup_size, ram_paddr, boot ino) unchanged | sanity_ifs_boot.cfg check: PROCESS rule only — the patch cannot trip the driver-presence check |

## What this buys

ADR-0015 Phase 1 is complete offline: a boot image that will launch
devb-sdmmc-rim-msmsdcc with `sdmmc verbose=5`, making the driver
print its "%s: switch ext_csd_boot_wp" old/new receipt line (note
38) into the private slog2 buffer on the next WP setter fire —
the (a)/(b) discriminator from note 35 with ZERO writes to boot
media.

Remaining Phase-2 steps (each owner-gated, none executed):
1. Wrap candidate in rim container with stock .lst layout (ifs/
   rcfs/sig2/mbr/ufs) — mechanical, session-41 lane.
2. bb10mt flash to SPARE OS SLOT (proven reversible; selector
   flip back = instant rollback).
3. Selector flip (bbswlt/boot_region tools, proven).
4. Boot, SSH in, re-fire the session-51 WP setter payload via
   uda0, read the private slog2 buffer for the receipt line.
5. Bank verdict (a)/(b); flip selector back to production slot
   regardless of outcome.

## Honest caveats

1. The rebuilt startup region differs from stock in checksum-
   irrelevant ways (mtime stamp, script inode). The startup
   trailer checksum is recomputed by mkifs and verifies
   (dumpifs exit 0). Boot-time enforcement beyond these
   checksums is empirically absent on this DEV train (note 44:
   sig2 content-hash not enforced; session 41 patched
   containers booted).
2. mkifs regenerated the imagefs with slightly different file
   ORDER/alignment than stock (preboot_size 0x4e20->0x5e20) —
   this is inherent to any rebuild and harmless per QNX
   semantics (the directory maps content, not offsets); the
   400-file content sweep is the controlling evidence.
3. The .script ino changed (3->68) because dumpifs emitted the
   script as a regular file listing order; verified the boot
   inode (e0000002) is unchanged — that is what matters for
   boot.

## Compose tooling banked

tools/ifs-compose/ifs_verbose_patch.py — the pipeline doc/runbook
(the actual compose ran via mkxfs dumpifs/mkifs inside the
debian container; the binary artifacts stay in downloads/ per
the no-binaries-in-repo convention).

## Ledger

- ZERO device reads/writes/contacts this session (root_channel
  checked status only)
- Toolchain: bigunclemax/mkxfs dumpifs+mkifs, built and run in
  debian:bookworm container (liblzo2-dev et al.)
- Artifacts: ifs_lzo_final.ifs (raw), .pad.ifs (flash-ready),
  buildfile.bld, both listings, both extractions — all under
  downloads/, hashes in this note
