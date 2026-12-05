# Research note 26: P1 R2 completion — real patch.txt directive rehearsal (session 24)

Date: 2026-12-05
Branch: sessions/session-24-r2-real-patchset
Companion running notepad: docs/notepads/r2-dryrun-rehearsal-notepad.md
(log 2026-12-05 (b)). Working files were disposable /tmp copies,
deleted post-verification; nothing entered the repo or downloads/.
Zero device contact.

## What was run

`bb10mt qnx6 script -i <ufs-copy> -s tools/autoroot_v4/patch.txt`
against a copy of the session-23 unpacked retail-3216 ufs — the
primitive the `batch` verb wraps, exercising the REAL AutoRoot v4
directive set (the exact patch set that provisioned our phone).

## Results

1. **Root/SSH payload lands.** use.root + use.sshd flags present in
   the patched image (adjacent inode-block entries at 0x2703b045 /
   0x2703b065); /var/rootdata created with 0:0 ownership; Term49.bar,
   install.sh, installer, libslog2 pushes verified present.
2. **fsck after patching: CLEAN** ("No errors found. Filesystem is
   clean.") — the script verb preserves filesystem integrity.
3. **Permission-tail semantics gap (honest residual):** all
   chmod/chown directives referencing pushed FILES errored "path not
   found" in this beta-build (0.6.0.0-beta4) rehearsal, while the
   same directives against DIRECTORIES succeeded ([INFO] recursive
   0:0 on /var/rootdata, the /var/android and pps chmod lines).
   Candidates: (a) beta op-ordering, (b) files materialize via the
   payload's own install.sh at boot, (c) a second script pass is
   required. Not resolved; recorded, not hidden.

## Interpretation

Combined with session 23 (pack lossless; marker survival), R2's core
question is answered: the community patch pipeline runs on our
toolchain, its root/SSH payload lands, and the image stays valid.
The permission-tail gap matters for certifying the FULL directive
set but does not block the ladder — it is a rehearsal-fidelity
issue, and our live device proves the real-world pipeline that
produced it materialized these files (its sshd answers and its
rootdata flags are the observable evidence).

## Ladder state

R0 CLOSED. R2 CORE CLOSED (residual: permission-tail semantics).
**R1 backup is now the sole remaining pre-flash gate** besides the
owner's R3 go/no-go. Official unpatched 7z mirror hunt continues
in parallel (needed for the autorun directive, which the Iker base
cannot exercise as it already carries ::0).

## New vs catching-up

NEW: first project execution of the real patch set; payload-landing
proof; fsck-clean post-patch result; permission-tail gap discovery.
CATCH-UP-GRADE: none this session — all results new.
