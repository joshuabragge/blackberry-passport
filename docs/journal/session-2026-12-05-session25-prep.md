# Session 25 (2026-12-05, prep): R1 backup — runbook + readiness package

Branch: sessions/session-25-r1-backup (worktree wt-session25-r1-backup),
created after PR #33 merged. PREPARATION ONLY: zero device interaction
beyond a passive 4455 reachability probe; the live owner-assisted R1
session has NOT started. Owner stepped away; this PR stages everything
needed to begin the moment they are back at the bench.

## Executive summary (plain English)

The next gate on the ladder is the backup: before we ever flash a
modified OS onto the phone, we must have its irreplaceable data safely
copied off and the emergency-rescue path re-proven. I've prepared a
complete step-by-step runbook for that session — which channels to
open (the proven Wi-Fi root channel plus the USB mass-storage
option), what to inventory, how the backup gets captured read-only,
what gets hashed and attested, the rescue-path check, and the three
decision points you'll be asked at session time (pure-read-only vs.
allowing one tiny key-append write that unlocks fast scp copying;
whether to trust-and-mount the SD-card volume; and how wide the
backup scope should be). Also confirmed right now: the phone is
online and its root channel daemon answers, disk space is ample,
and the BootROM rescue procedure is freshly proven. Nothing for the
owner to do until they return; the session starts on their signal.

## Contents of this PR (prep artifacts only)

1. docs/runbooks/r1-backup-live-session.md — the authoritative
   P0-P5 step sequence with owner decision points D2-D4 and abort
   conditions.
2. docs/notepads/r1-backup-live-session-notepad.md — running
   notepad, prepared-state entry logged; live entries append at
   session open (crash-resume convention).
3. This journal entry.

## What happens at session open (owner actions only)

1. Phone charged, powered on, on Wi-Fi (it already is at prep time).
2. Owner says "go"; agent runs P0 pre-flight and drives every step;
   owner confirms device-side actions (power/plug toggles if needed)
   and answers D2-D4 when reached.

## Next steps after R1 completes

R2 residuals (permission-tail second-pass test; official 7z mirror
hunt for the autorun directive) remain host-only items that can run
before or after the live session. After R1 + residuals: R3 owner
go/no-go presentation (flavour rationale, backup attestation,
dry-run diffs, recovery plan, channel matrix).
