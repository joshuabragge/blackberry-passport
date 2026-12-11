# Research note 57: session 57 (continued) — splice pipeline validated bit-exact; failed-image analysis corrected; cosmetic control confounded

Date: 2026-12-10/11 (session 57 continued, offline + live)
Branch: sessions/session-57-chunk-splice
Tooling: tools/ifs_splice/ (ifs_decomp.c, ifs_splice.py, splice_container.py)

## FINAL UPDATE (2026-12-11): IFS-MODIFICATION LANE CLOSED — boot-time
## content verification CONFIRMED by the corrected cosmetic-2 control

The corrected cosmetic control (cosmetic-2) was built with the
defect-free shrink layout (comment block shortened, '#'-padding at
EOF, stored_size SHRANK to 0x934c3c, trailer at 0x9faa58, all
trailing structures zero-padded to stock offsets — the exact layout
handling the booting null-control validated). Its decompressed-body
delta vs stock was confined to comment text in ifs_variables.sh; zero
verbose bytes; zero driver-argument changes. Flashed in a clean
complete session (both files Done) — DEVICE CYCLES.

VERDICT (matrix now closed):
| image                          | IFS content            | result  |
|--------------------------------|------------------------|---------|
| null-control (spliced stock)   | stock                  | BOOTS   |
| cosmetic-2 (defect-free)      | harmless comments only | CYCLES  |
| verbose splice (correct layout)| +verbose=5            | CYCLES  |
| (prev) mkifs verbose           | drift + verbose        | CYCLES  |

=> Theory A CONFIRMED: the boot chain verifies IFS bytes at boot.
   Harmless comment bytes in a structurally perfect image are
   rejected. The verification is enforced AFTER the flasher accepts
   the image (every flash session completes 100%; every modified
   image dies at boot) — consistent with a hash/signature over the
   IFS region checked by the boot chain, not the flash protocol.
=> verbose=5 VINDICATED: never was the problem.
=> Consequence: IFS modification is a dead lane for this campaign
   (unless the verification mechanism itself becomes a target).
   Software-only write avenues reduce to: (1) UFS-side payloads —
   proven by R5: they boot AND persist; (2) userspace work on the
   rooted image — the WP campaign's vendor-query/slog2/DEVINFO suite.
=> Pipeline retained as a validated instrument (bit-exact, controls
   attached) — see tooling and the four-flash matrix below.

Device end state: R5 ROOTED image restored (clean complete session,
proper split radio container this time), booted, Wi-Fi + dev mode on.
Root lane ready for the WP observation suite.

## Decisive observation

Measurement (four flashes, all clean complete sessions, byte-level
deltas verified offline before each flash):

| # | image | verified delta vs known-bootable stock | device outcome |
|---|-------|------------------------------------------|----------------|
| 1 | null-control (full splice pipeline, identity patch) | 0 bytes — container sha256 EQUAL to stock (239b8328...) | BOOTS |
| 2 | verbose splice | 30x3 'verbose=5,' insertions in script; layout correct (stored region shrank, trailing structures zero-padded to stock offsets) | CYCLES |
| 3 | cosmetic (first attempt) | 4 comment bytes + PACKAGING DEFECT (+8 stored_size overflow past fixed QNXH-OS-1 label) | CYCLES (confounded) |
| 4 | cosmetic-2 (corrected) | comment-block rewording only, defect-free shrink layout, zero verbose, zero driver args | CYCLES |

Interpretation vs route-B (alternative explanations considered):

- Route B-1: 'our recompression/pipeline is broken' — REFUTED by row 1
  (bit-identical output boots) and the null-patch offline regression
  (Linux liblzo reproduces QNX compressor bytes exactly).
- Route B-2: 'the packaging/layout defect killed the cosmetics' —
  REFUTED by row 4 (defect eliminated; still cycles).
- Route B-3: 'verbose=5 arg breaks the boot chain' — NOT VIABLE as the
  explanation for rows 3/4 (neither image contains it); row 2 alone
  cannot discriminate, hence the controls.
- Remaining consistent explanation for rows 2-4 (content-only
  variable): the boot chain VERIFIES IFS bytes at boot and rejects
  any change. Enforcement is post-flash (flash protocol accepts all
  four; boot rejects the three modified).

Confidence: high on 'IFS byte changes are rejected at boot' as a
behavioral fact. Lower on the mechanism (hash vs signature, and
WHERE it is computed — boot ROM vs early startup: unobserved). The
mechanism question is a new open item if the lane is ever revisited.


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
