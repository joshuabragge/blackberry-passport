# Running Notepad: R1 backup live session (session 25, prepared state)

Name: R1 backup live-session running notepad (work named per owner
convention). Branch: sessions/session-25-r1-backup.
Purpose: ADR-0010 P1 ladder rung R1 — irreplaceable-data backup via
read-only channel + BootROM-rescue re-verification. This notepad is
PRE-SESSION: the live run has NOT started. It will be appended
live during the owner-assisted session (crash-resume convention).
Companion runbook: docs/runbooks/r1-backup-live-session.md (the
authoritative step sequence with decision points D2-D4).

## Ladder context at prep time

R0 CLOSED (sessions 21-22). R2 CORE CLOSED (sessions 23-24:
pack lossless, real patch set lands, fsck clean; residuals:
permission-tail semantics + autorun directive needing the official
unpatched 7z base). R1 IS THE SOLE REMAINING PRE-FLASH GATE (with
owner R3 go/no-go after it). Everything here is preparation; zero
device contact occurred during prep.

## Pre-session state captured at prep time (2026-12-05)

- 4455 reachable (nc probe OK) — device on Wi-Fi, AutoRoot daemon
  alive at prep time.
- Host LAN interface en1 (route to 192.168.1.195 via en1) — NOT
  192.168.1.109, so devuser SSH key auth will FAIL the from=
  restriction; expected, documented, not a blocker (qconn channel
  does not depend on it).
- Disk space: ~229 GB free on the data volume (checked session 23;
  re-verify in P0).
- Backup destination to create at session start:
  downloads/bb-backup/r1-2026-12-DD/ (out-of-repo, per the
  backup-file rule).
- Session-21 BootROM capture procedure is proven and reproducible
  (env.sh + expect/PTY + direct port + -d 100 window).

## Channel facts the live session will rely on (from ledger)

1. bb10mt connect keep-alive (4455) holds qconn (8000) open; both
   die when the connect session ends — keep-alive is mandatory.
2. qconn launcher: root exec; ARG1 is swallowed (decoy-arg quirk:
   always pass a throwaway first argument).
3. /accounts/devuser/.ssh/authorized_keys2 carries our key WITH
   from="192.168.1.109" — SSH from other IPs fails by design.
4. /var/etc/ssh has host keys only; port-22 sshd is the NATIVE dev
   sshd (publickey/keyboard-interactive only; password refused).
5. Mass-storage USB historically enumerates ~31 GB FAT32 "NO NAME"
   but was NEVER proven to be the phone's volume (camera-media-like
   layout); requires positive identification before any copy from it.

## Open decision points (owner, at session time)

- D2 pure-read-only vs single key-append write (opens scp).
- D3 mass-storage read-only mount approval, if identified.
- D4 backup scope (all /accounts + sdcard + dev configs vs subset).

## Log

(prepared-state entry above; live entries start at session open)
