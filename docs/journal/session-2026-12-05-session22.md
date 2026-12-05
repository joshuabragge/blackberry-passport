# Session 22 (2026-12-05): Q40(a) — DEV-3216 obtainability hunt

Branch: sessions/session-22-q40-dev3216-hunt (worktree
wt-session22-dev3216-hunt), created after PR #30 merged.
Scope: Q40 input (a) — is a DEV-flavour 10.3.3.3216 autoloader
obtainable? — plus the now-checkable inputs (b) and (d).
Discipline: host-only; zero device contact; single-device rule
trivially held.

## Executive summary (plain English)

We went hunting for a developer-build copy of the phone's OS at
version 3216, because that's the flavour currently on our phone and
it would best preserve our access channels after a reflash. The
answer: nobody has one to download. The developer-styled copies
floating around all trace back to the AutoRoot tool — the same one
the previous owner used on our phone — which takes the official
retail OS, patches it, and produces a "DEV"-branded result. That
also neatly explains our phone's odd branding: it's an AutoRoot
product, not a rare leaked developer image. Meanwhile we verified,
down to the byte, that our copy of the retail 3216 image is exactly
what its publisher says it is, and confirmed our own toolkit already
has the one-step "batch" patching mode the community solution uses.
Bottom line for the roadmap: there is no flavour choice to make —
the only real lane is "start from the verified retail image, apply
our own patches ourselves," which is precisely the next ladder rung
(R2 dry run) we had already planned. Backup (R1) becomes the
critical path before any flash.

## What was done

1. Four budgeted web searches + one page extraction (AutoRoot v4
   page) — full source list in the notepad.
2. Local checks: bb10mt `batch` verb enumeration (present, required
   params --input/--script); Iker inner-exe sha256 extraction and
   verification (exact match to README claim); standalone Nov-19 exe
   dupe test (byte-identical to zip member).
3. Docs: note 24 (verdict), running notepad, Q40 verdict row,
   this journal, README milestone row.

## Next steps (ranked)

1. R2 dry-run rehearsal on the Iker exe (unpack -> apply our patch
   set -> repack -> byte-diff), filling the pack-verb gap left from
   the 10.3.2 rehearsal (that dry run proved split/unpack only).
2. Parallel: pin the official retail 7z mirror (doubly-attested
   hashes already recorded) for the zero-third-party-bytes build.
3. R1 backup design becomes critical path: revive mass-storage mount
   or sequence root-SFTP (see roadmap tension note).
