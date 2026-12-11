# Research note 57: session 57 (continued) — splice pipeline validated bit-exact; failed-image analysis corrected; cosmetic control confounded

Date: 2026-12-10/11 (session 57 continued, offline + live)
Branch: sessions/session-57-chunk-splice
Tooling: tools/ifs_splice/ (ifs_decomp.c, ifs_splice.py, splice_container.py)

## The IFS chunk-splice pipeline (NEW, validated end-to-end)

Full decode of the stock IFS compressed stream, verified against the
mkxfs/dumpifs source semantics:
- Stream start: spos + startup_size = 0xc5e20 + 0xa4108 = 0x169f28
  (AUTHORITATIVE — dumpifs.c decompresses from wherever fp sits after
  copying the non-compressed part; my earlier guesses 0xc5f20/0xcb020
  were wrong, corrected by reading the source)
- 369 chunks, BE16 length-prefixed lzo1x, terminator BE16 0000 at
  0x9faab7, decompressed total 0x16e62d8 == imagefs_size (exact)
- Chunks are NOT uniformly 64KiB: stock chunk 42 decompresses to
  0xf000 — the mkifs lzoflush "len -= 0x1000" split-ret路径 is present
  in stock (reuse logic must be decoded-range driven, not index driven)
- ifs_variables.sh located by hash-search at BODY offset 0x14e4bd,
  byte-identical to the pristine host copy (dumpifs's listing offset
  0x2b83e5 is NOT body-relative — misleading, do not use)
- Directory entry: body 0x1450 = file offset LE32, 0x1454 = size LE32,
  inline name follows. Constant-length design leaves both untouched.
- Image trailer: negated 32-bit sum of the whole file prefix through
  the 4-aligned pad before the trailer (per mk_image_fsys.c
  itlr/stlr semantics); trailer at 0x9faabc stock.

NULL-PATCH CONTROL (identity transform through the full pipeline):
output IFS bit-identical to stock (sha256 99a4f011... equal; 0 differing
pages; trailer and stored_size reproduced exactly). This validates:
decompression exact; recompression bit-perfect (Ubuntu liblzo2
lzo1x_999 == original QNX toolchain bytes for identical input);
trailer/stored_size math exact. The spliced CONTAINER through the
full build+copy+overwrite procedure hashed IDENTICAL to the known-
bootable r2 container (239b8328...) — and FLASHED IT BOOTED PERFECTLY.

=> PIPELINE VERDICT: fully sound. Process exonerated.

## The four-flash experiment matrix (all clean complete sessions)

| image | delta vs known-bootable | result |
|-------|------------------------|--------|
| null-control (spliced stock) | 0 bytes (hash-identical) | BOOTS |
| chunk-splice verbose | +30x3 bytes in script, 2 recompressed chunks, trailer/stored_size -84 (shrinking, zero-padded, trailing structures at stock offsets) | CYCLES |
| cosmetic control | 4 comment bytes (must->will), stored_size +8 OVERFLOW DEFECT (trailing structures shifted +8 past fixed QNXH-OS-1 label at 0x9faac0) | CYCLES |
| (previous session) mkifs verbose | structural drift + verbose | CYCLES |

## Verdicts and retractions (honest ledger)

1. RETRACTED: "the IFS lane is walled by a boot-time content check"
   (declared after the cosmetic flash, withdrawn next session-entry).
   The cosmetic control carried a +8 stored_size overflow defect — its
   failure may be that defect, not content verification.
2. ESTABLISHED: the splice pipeline + container procedure is validated
   end-to-end by the booting null-control.
3. OPEN (the real question): WHY did the verbose splice fail? Its
   trailing structures were handled correctly (shrinking, zero-pad).
   Candidates ranked:
   a. Boot-time verification of IFS content (hash/HMAC over the IFS
      region) — would explain BOTH failures; the flasher accepts
      anything, the boot chain verifies. UNPROVEN either way.
   b. The verbose=5 arg itself breaking the boot chain (driver abort ->
      sanity PROCESS rule -> reboot loop). NOT exonerated by the
      confounded cosmetic run.
   c. Stored-size/label handling subtleties in the verbose build.
      Considered unlikely (shrinking case was padded to stock offsets)
      but not formally eliminated.
4. NEXT EXPERIMENT (designed, cheap): corrected cosmetic control —
   cosmetic delta that compresses to <= stock, or shrink-pad handling,
   keeping ALL trailing offsets at stock positions. Boots => (a)
   convicted as any-modification wall; cycles-with-defect-fixed =>
   hunt (b) via a verbose build on the now-proven pipeline.

## Tactical notes for the corrected build

- The cosmetic candidates grew: comment rewrites broke lzo back-
  references (+8 bytes). The verbose build SHRANK (-84) and was
  zero-padded to stock offsets — that layout handling is correct
  and reusable; reuse it, and add a hard assert that the new stored
  end <= stock stored end for any future candidate.
- scripts: ifs_splice.py --null-patch / --cosmetic modes added;
  identity run doubles as the pipeline regression test.

## Session device-writes ledger

- verbose-splice flash (complete, clean session) -> cycles
- cosmetic-splice flash (complete, clean session) -> cycles
- null-control flash (complete, clean session) -> BOOTS
- Device end state: stock r2 container (factory-pristine, no root
  payload), booted, stable. Root lane requires R5 reflash (proven pair
  on disk, hashes banked) before any WP-suite work.
