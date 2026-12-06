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

---

# Session 25 LIVE UPDATE (2026-12-06): R1 backup EXECUTED — P3 COMPLETE

## Executive summary (plain English)

We did the backup. Everything the phone will give up through our channels
is now safely copied onto the Mac: all photos and videos, the documents
folder (including the KeePass vault), messenger data (Telegram, WhatsApp,
Signal), podcasts, game saves, the app-settings tree, and the SD card —
about 1.08 GB across three verified archives, each with a hash
attestation. The big "downloads" folder (885 MB of re-downloadable app
installers) was captured too, for completeness.

Two honest gaps remain: the phone refuses to hand over its protected app
databases (contacts/messages stores) to our current credential — those
stay on the phone until we get true root, and they're a reason to keep
pursuing root before any flash decision. And the BootROM rescue-path
re-check (P4) was deferred at owner request until right after this merge.

The session also produced a genuinely useful engineering discovery: the
device can be made to push data to the Mac directly over Wi-Fi at 12x
the speed of our previous channel — that technique (on-device persistent
senders, surviving window rollovers) is now in the runbook for future
sessions.

## D2 resolution

Owner approved the key-append write; the launcher's argument-length limit
blocked it before any bytes were written. Net device change: none.
Side-discovery: sshd reads authorized_keys (not authorized_keys2), which
already holds our key with a from="192.168.1.109" restriction plus an
older unrestricted entry — the from-restriction explains why key auth
failed from other IPs.

## Ladder state

R1 P3 complete. Remaining: P4 (BootROM rescue re-verify, immediately
post-merge), then R2 residuals (permission-tail second pass; official
7z mirror hunt), then R3 owner go/no-go.
