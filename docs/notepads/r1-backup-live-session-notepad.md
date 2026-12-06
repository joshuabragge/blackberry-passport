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

## LOG 2026-12-05/06 — LIVE SESSION (owner-assisted, P0-P5 executed)

### P0 — pre-flight
- 397 GB free; backup dest created (downloads/bb-backup/r1-2026-12-06/).
- Host IP 192.168.1.72 on en1 (≠ .109, so SSH from-restriction would block;
  qconn unaffected, as expected).
- 4455 answering.

### P1 — channels
- bb10mt connect keep-alive up (authenticated, key re-transferred); 8000
  qconn channel confirmed answering.

### P2 — inventory (read-only via qconn)
- User data lives under /accounts/1000 (shared/camera, documents, photos,
  misc incl. Telegram/WhatsApp/Signal data + podcasts + n64 saves, db,
  pimdata metadata) + /sdcard; /accounts/devuser small.
- du via sh -c works (NOT via direct tar argv): /accounts/1000 ~large;
  downloads dominates (~885 MB of re-downloadable APKs); irreplaceable
  set ~163 MB.
- /var/rootdata DOES NOT EXIST on live device — devworker-space ≠ true
  root, re-confirmed. AutoRoot patch-data directives for /var/rootdata do
  not describe this unit's actual state.
- Protected app DBs (pimdata/sys.pim.*, parts of appdata) are permission-
  denied to devuser/qconn credential.

### P3 — backup capture (owner decision D2 = key-append permitted)
- D2 write attempt BLOCKED by qconn launcher arg limit — net device state
  change: NONE. DISCOVERY: sshd reads authorized_keys (not _2), which
  already contains our key restricted to from="192.168.1.109" plus an
  older unrestricted entry — explains persistent keyboard-interactive /
  auth anomalies. Permission lapsed unused.
- Technique chain (all new, recorded for reuse):
  1. qconn direct streaming: ~0.18 MB/s only.
  2. Device-initiated TCP push (zlib-packed python3.2 one-liner via
     qconn): 2.27 MB/s — 12x faster. Needs: device outbound TCP allowed
     to Mac on high ports (55502+).
  3. Persistent on-device sender survives Mac-side command windows
     (sandbox kills our listeners, not the device's processes): cyclic
     50 MiB part streaming solved the 885 MB pull across 4 windows.
- Archives captured (sha256 in attestation; archives out-of-repo):
  irreplaceable.tar 163,420,160 B (284 entries); downloads.tar
  885,442,560 B (31 entries); appdata-sdcard.tar 30,013,440 B (207
  entries). All verify as clean tars; manifests recorded.
- Superseded/partial artifacts (relay v1/v2 windows, .tmp parts) cleaned
  from /tmp; device /tmp staging files removed post-capture.

### P4 — BootROM rescue-path re-verification
- DEFERRED at owner request (commit PR first, then P4); scheduled
  immediately post-merge. Expected: branding 10.3.3.3216 DEV, password
  counter 10/10.

### P5 — close-out
- Keep-alive remains up pending P4 (will close after).
- Owner to confirm homescreen normal post-session.

## LOG 2026-12-06 — P4 EXECUTED (session 26): BootROM rescue-path re-verification PASS

- Procedure: session-21-proven flow (env.sh sourced; expect/PTY capture;
  synchronous ~100s cold-plug window; direct Mac mini port, not the dock).
- Password counter: 10/10 CONFIRMED — no attempts consumed by this or any
  prior session's listening attempts (third verification).
- Branding: 10.3.3.3216 DEV, Feb 21 2018 17:54:00, user "developer" —
  IDENTICAL to 2026-11-28 and 2026-12-05 captures. Third independent
  confirmation; no drift.
- MCT dual-tables (ver 1.29 expected / ver 1.28 actual) structurally match
  prior reads; HWV KeyboardLangVar 0x31-vs-0x30 variance persists
  (cosmetic, both CRC-valid — as recorded in note 23).
- A/B OS slots, dual radio fsys, user partition blocks 20512-524287 all
  re-confirmed. eMMC: Toshiba 032GE4, DRAM 3 GB Samsung — unchanged.
- Benign exit quirk as usual: host-side LIBUSB_ERROR_OTHER after dump
  completes (same tail as session-21 log; the dump itself is complete).
- Raw log preserved out-of-repo (downloads/q40-bootrom-dump-2026-12-06-p4
  .raw.log); cleaned transcript committed at docs/research/raw/.

### R1 STATUS AFTER P4: RUNG COMPLETE

R1 is now fully executed per the runbook: P0-P5 all done. The backup
(1.08 GB, three hash-attested archives) is secured; the BootROM rescue
path is re-verified live with the password margin untouched (10/10).
The pre-flash gate ladder now stands at: R0 closed, R1 closed, R2
core closed (residuals queued), R3 owner go/no-go pending.

### P5 close-out (final)

- Keep-alive can be retired; device back to normal BB10 boot post-dump.
- Device-side /tmp staging (b.tar, done.txt, e.txt) was already removed
  in session 25; sender processes died with their sockets' closure.
