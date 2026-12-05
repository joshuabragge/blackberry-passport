# Session 23 (2026-12-05): P1 R2 — dry-run rehearsal (PASS)

Branch: sessions/session-23-r2-dryrun (worktree wt-session23-r2-dryrun),
created after PR #31 merged. Host-only; zero device contact.

## Executive summary (plain English)

We took the verified copy of the retail OS and did the full
"dry run" of the flash-image modification pipeline — take the
image apart, put it back together, and check nothing broke. It
passed: taking the image apart and reassembling it reproduces every
piece bit-perfectly, and when we planted our own marker bytes in
the image beforehand, they survived the round trip untouched. Two
bonuses: we confirmed in the actual bytes that the publisher's
"only one byte changed" claim about the base image is true, and we
located that famous byte at exactly the offset the community said
it would be. One correction to our own earlier assumptions: the
repacking tool rebuilds the container from scratch (offsets change)
so a container-level hash comparison will NEVER match — the right
test is comparing the unpacked pieces, which match perfectly.
What's left before any flash: run the real patch set on the
official unpatched base (mirror hunt continues), and the backup
(R1) — which is now the critical path item.

## What was done

1. split -> unpack -> pack -> re-unpack on the verified base;
   component-level cmp all-identical.
2. autorun survey (::1 count 0; ::0 at 0x9908b008 — Iker patch
   present, community offset re-derived).
3. Marker-injection patch-survival test (use.sshd in zero-pad ->
   repack -> unpack -> intact).
4. Cleanup: bulky intermediates deleted (~24 GB reclaimed);
   downloads/r2-rehearsal/ retains the split artifacts + base.
5. Docs: this journal, note 25, notepad updates, README milestone.

## Next steps (ranked)

1. R2 completion: rehearse the REAL patch.txt directives
   (root/SSH patchdata paths) on the Iker base — host-only.
2. Pin the official retail 7z mirror (unpatched base) — the autorun
   directive needs it.
3. R1 backup design becomes critical path (needs a live session
   with the owner at the bench).
