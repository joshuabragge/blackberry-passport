# Session 21 (2026-12-05): P1 R0 — flavour ground truth and live evidence refresh

Branch: sessions/session-21-p1-r0-flavour (worktree wt-session21-r0)
Gate: ADR-0010 P1 ladder rung R0 (Q40 flavour decision inputs) +
Q24 image-state evidence refresh.
Discipline: host-side and READ-ONLY throughout. No flash, no device
writes, no new code executed on the device. Single-device rule held.

## Executive summary (plain English)

We picked up the next roadmap item — the P1 "rung 0" decision prep:
which OS image flavour (retail vs developer build) we would someday
flash, and what we can prove about the images we can actually obtain.
We inventoried every image in hand, re-read the phone's hardware-level
identity (BootROM) a second time, and re-checked the two working
network channels. Bottom line: the phone is definitely running a
DEV-signed 10.3.3.3216 (two independent reads agree, one week apart),
the BootROM password attempts remain untouched at 10/10, and no
candidate image currently passes our provenance + flavour rules — so
the "no verified flavour match -> no flash" veto stays safely armed.
Also captured: port 22 turns out to run a QNX Secure Shell (OpenSSH
6.2) that refuses password logins and rejected our keyboard-interactive
attempt, which is a useful datapoint for the root-access backlog.

## What was done

1. Repo state audit: PR #29 merged; no open PRs; created worktree
   wt-session21-r0 on branch sessions/session-21-p1-r0-flavour.
2. Offline inventory + hashing (scripts/r0-groundtruth.py offline):
   Iker archive zip sha256 7a14ee78...fffd139 recorded; inner exe
   (3,057,202,736 B, member crc32 8c4a3f5b) NOT yet hash-verified;
   README = SetupBypass-only (no root claims — corrects the session-20
   reading that it shipped AutoRoot+OpenSSH; corroboration scope is
   narrower: setup-bypass only). fsos carve = partial, provenance
   unpinned.
3. Live read-only probes: 4455 OPEN; 22 OPEN with
   OpenSSH_6.2 QNX_Secure_Shell-20130711 banner; keyboard-interactive
   as devuser FAILED (allowed methods publickey+keyboard-interactive).
4. BootROM full info dump captured (expect/PTY; password auto-supplied
   and stripped from committed logs; raw log kept in downloads/
   out-of-repo). Second independent confirmation of DEV 3216
   branding; password counter 10/10; MCT dual-tables captured with
   CRCs; new detail: actual MCT ver 1.28 HWV KeyboardLangVar 0x31 vs
   expected 0x30 (cosmetic; both CRC-valid).
5. Docs: note 23, running notepad, Q40 progress row in open-questions,
   this journal entry, README milestone row (below).

## Tooling lessons (recorded in note 23 for reuse)

- bb10mt exits 11 without tools/env.sh sourced (DYLD_LIBRARY_PATH).
- Redirected output buffers; must capture via PTY (expect) for full
  dumps; -d 100 fits a single synchronous cold-plug window.
- Backgrounded listeners do not survive the spawning window here —
  cold-plug windows must be driven synchronously, in-message.
- Direct USB port on the Mac mini, not the dock (re-confirmed).

## Next steps (ranked)

1. Q40 input (a): DEV-3216 autoloader obtainability sweep (host-only
   research; bb10.root.sx, IA dev collections) — most decisive.
2. Input (b): hash-verify the Iker inner exe against its README claim.
3. Input (c): fsos carve completeness/flavour verification.
4. Input (d): community-state check (Autoroot v4 batch / root_v3.sh
   macOS story).
5. R1 prep (once flavour lane clarifies): revive mass-storage mount or
   plan root-SFTP backup sequencing per the roadmap tension note.
