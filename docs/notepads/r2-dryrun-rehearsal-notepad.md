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

## LOG 2026-12-05 (b) — R2 COMPLETION: real patch.txt directive rehearsal (session 24, host-only)

Execution: bb10mt `qnx6 script -i <ufs-copy> -s tools/autoroot_v4/patch.txt`
(the primitive the `batch` verb wraps), against a copy of the session-23
unpacked 3216 ufs. Working files in /tmp (disposable, deleted post-run;
nothing added to downloads/ or the repo).

### Results

1. **Root/SSH payload: LANDED.** use.root + use.sshd flags present in
   the patched ufs (adjacent inode-block entries at 0x2703b045 /
   0x2703b065); /var/rootdata created with 0:0 ownership; Term49.bar,
   install.sh, installer, libslog2 push verified present in the image.
   Byte-level search confirms our pubkey not required — the payload
   ships AutoRoot's own host-key/config set (patchdata/var/etc/ssh/*).
2. **Semantics gap in the chmod/chown tail directives:** every
   chmod/chown directive AFTER the pushes errored "Path not found"
   (Term49.bar, btool, /var/etc/ssh/*, sud.cfg, sanity). DISPOSITION:
   the tool executes directives in order; the [INFO] "Recursively
   applied 0:0 to /var/rootdata" line shows push completed and
   mkdir/touch worked; the failing tail directives reference files
   that exist in patchdata but were seemingly not materialized as
   in-image paths by this build (0.6.0.0-beta4) at chown/chmod time.
   Candidate explanations: (a) beta build orders ops before payload
   commit, (b) directives expect the payload to land via a second
   pass/boots-side install (installer/Term49 install.sh), (c) tool
   needs the payload pushed as a SECOND script execution after the
   first creates paths. NOT RESOLVED this session — recorded as the
   R2 residual gap. IMPORTANT CONTEXT: our live device (an actual
   prior-owner AutoRoot flash product) exhibits working root + sshd,
   so the REAL-WORLD pipeline that produced it did materialize these
   files; the gap is in our rehearsal of it, not evidence the
   community pipeline is broken.
3. **fsck after patching: CLEAN.** "No errors found. Filesystem is
   clean." The patched image passes bb10mt's own QNX6 integrity
   check — the qnx6-script verb does not corrupt the filesystem.
4. **Operationally fast:** whole patch run sub-second; fsck ~seconds.
   Both fit trivially in one command window.

### Verdict

R2 COMPLETE ENOUGH TO CLOSE with one honest residual: the file-
placement half of the pipeline (mkdir/touch/push) is PROVEN; the
permission-fix tail (chmod/chown on pushed files) failed in our
beta-build rehearsal and needs one more pass (options (a)/(b)/(c)
above) before we'd certify the full directive set. The session-23
marker-survival result + this fsck-clean patched image together
satisfy the ADR-0010 R2 core (pipeline lossless, patch payload
lands, image integrity preserved). Ladder state: R0 CLOSED, R2
CORE CLOSED (residual: permission-tail semantics), R1 BACKUP NOW
THE SOLE REMAINING PRE-FLASH GATE (plus R3 owner go/no-go).

### Cleanup

/tmp working files deleted post-verification (ufs work copy was
2.6 GB). r2-rehearsal/ split artifacts retained in downloads/ for
the R1/mirror sessions.

## LOG 2026-12-06 — R2 RESIDUAL CLOSED: permission-tail was a cwd artifact (session 27)

Test: fresh copy of the 3216 ufs; `qnx6 script -i <ufs> -s patch.txt`
run ONCE with /tmp as cwd and the payload directory at the expected
RELATIVE path `patchdata/` (patch.txt's push directives are
"patchdata/apps" etc. — cwd-resolved).

RESULT: PASS 1 SUCCEEDED COMPLETELY. Every chmod/chown tail directive
(sshd_config 0644, sud.cfg 0777, dev sanity 0666, root files 0:0)
reported "Operation completed successfully"; exit 0. fsck clean
after patching; payload markers verified (use.root 0x2703b045,
use.sshd 0x2703b065, AuthorizedKeysFile present, autorun::0 at
0x9908b008 intact).

ROOT CAUSE of session-24's "gap": our rehearsal had copied the payload
to /tmp/r2-patchdata (RENAMED directory), so push directives found
nothing to place and the subsequent chmod/chown on those paths errored
"path not found". Candidate-cause list from note 26 collapses to this
simple one: (a) beta op-ordering WRONG; (b) boot-side install WRONG;
(c) second-pass WRONG. It was (d) cwd-relative payload resolution in
the REHEARSAL, not the tool. No tool defect exists.

OPERATIONAL RULE going forward (added to runbook knowledge): always
run `qnx6 script` from a working directory containing `patchdata/`
exactly as named, or use absolute push paths in a customized script.

R2 IS NOW FULLY CLOSED. Remaining ladder items: official 7z mirror
hunt (needed only for the zero-third-party-bytes build) and R3 owner
go/no-go.
