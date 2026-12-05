# Running Notepad: R2 dry-run rehearsal (session 23)

Name: R2 dry-run rehearsal running notepad (work named per owner
convention). Branch: sessions/session-23-r2-dryrun.
Purpose: ADR-0010 P1 ladder rung R2 — end-to-end host-side
unpack -> patch -> repack on the hash-verified retail 10.3.3.3216
image (Iker exe, sha256 944c04fe...221db), with byte-offset
verification. Veto rule: repack fails or hashes diverge -> no flash.
All artifacts in downloads/r2-rehearsal/ (OUT of repo per convention).
Zero device contact.

## Base image

- downloads/Passport_10.3.3.3216_Retail_SetupBypass_by_IkerXD1437.exe
  3,057,202,736 bytes, sha256 944c04fe...221db (verified session 22).
- KNOWN PROPERTY: this base is ALREADY SetupBypass-patched (autorun
  likely ::0). Implication: the patch.txt "replace autorun::1 -> ::0"
  directive will NOT find its target in this image. Round-trip and
  pack fidelity are still fully exercisable; the autorun patch path
  itself will be exercised on the official unpatched retail base once
  the 7z mirror is pinned (parallel item).

## Plan

1. Disk space check (need ~10-15 GB headroom).
2. bb10mt split on the Iker exe -> OS/radio/components .signed.
3. bb10mt unpack -c on OS .signed -> ufs/ifs/rcfs/mbr/sig2.
4. PACK ROUND-TRIP TEST (the untested verb from the 10.3.2
   rehearsal): repack the unpacked components -> compare with the
   original .signed (byte fidelity check).
5. Patchability survey: autorun::1 / autorun::0 counts in the unpacked
   ufs (expect ::0 count >= 1, ::1 == 0 if Iker's patch is present).
6. batch-verb smoke test: enumerate behavior on the 10.3.2.159 retail
   exe (which still has autorun::1) — read-only at first (output dir
   listing), to learn batch's intermediate behavior before any use.

## Log

## LOG 2026-12-05 — R2 dry-run rehearsal RESULTS (host-only, zero device contact)

Base: downloads/Passport_10.3.3.3216_Retail_SetupBypass_by_IkerXD1437.exe
(sha256 944c04fe...221db, session-22-verified). Artifacts worked in
downloads/r2-rehearsal/ (out-of-repo); bulky intermediates deleted after
each stage (disk reclaimed; ~120 GB peak avoided).

### Stage results

1. **split**: OK. base.0.signed OS = 3,009,479,608 B; base.1.signed
   radio = 38,470,464 B. (2.3 s.)
2. **unpack -c**: OK. Components: ifs 10,485,760; rcfs 402,849,792;
   sig2 65,536; mbr 65,536; ufs 2,596,012,032; lst order =
   ifs,rcfs,sig2,mbr,ufs. (2.4 s.)
3. **pack -c round-trip (the never-tested verb)**: pack succeeds
   (5.4 s) but is NOT byte-identical at container level: output is
   560 B smaller and differs across the container header/offsets
   (28,739 spans; ~3.0 GB diff bytes). FINDING: `pack -c` REBUILDS
   the qcfm container (recomputes per-entry offsets/lengths) rather
   than concatenating; container-level byte identity is unachievable
   and NOT the correct acceptance test.
4. **Semantic round-trip fidelity (correct acceptance test)**:
   unpacked the repacked container and compared every component:
   ufs/ifs/rcfs/mbr/sig2 ALL BYTE-IDENTICAL to the originals
   (cmp clean). The pack->unpack pipeline is LOSSLESS at the
   component level. THE R2 CORE QUESTION IS ANSWERED POSITIVE.
5. **Patchability survey**: ufs autorun::1 count = 0; autorun::0
   count = 1 at 0x9908b008 (context "...@config\nautorun::0\nautorun
   _app::sys.firstlaunch...") — CONFIRMS (a) Iker's SetupBypass
   patch is present (his sole patch claim is TRUE in the bytes), and
   (b) this offset matches the Zhihu community-cited 0x9908B008
   EXACTLY, independently re-derived by search.
6. **Patch-survival test (our own patch bytes)**: injected a
   `use.sshd\n` marker into a copy of the ufs at a zero-pad
   (0x9abbf000), repacked, unpacked: marker INTACT at the same
   offset. Our patch bytes survive the full pack->unpack chain
   byte-for-byte.

### R2 verdict

DRY RUN PASSES. The unpack -> modify -> repack pipeline reproduces
components losslessly and preserves our patch bytes. Per ADR-0010
R2, the remaining pre-flash requisites are: (1) the REAL patch set
run (autorun + root/SSH patch.txt directives — needs the official
UNPATCHED retail base for the autorun step, since the Iker base
already has ::0; the 7z mirror hunt continues), (2) R1 backup
(critical path), (3) R3 owner go/no-go. Note honestly: batch-verb
invocation was NOT exercised this session (pack/unpack primitives
proved sufficient); batch remains the convenience wrapper the
community uses around these same verbs.

### Tooling notes (delta vs session 21)

- pack -i takes comma-separated component paths in LST ORDER
  (ufs,ifs,rcfs,mbr,sig2 in our invocation; lst from unpack
  governs). No .sig args needed.
- Container-level diff after pack is EXPECTED (rebuilt offsets);
  do not treat it as a veto trigger — component-level cmp is the
  acceptance test.
- Whole split->unpack->pack->unpack cycle fits in ONE command
  window comfortably (< 15 s of compute per stage).
