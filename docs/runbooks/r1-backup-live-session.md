# R1 backup live-session runbook (prepared 2026-12-05, session 25)

ADR-0010 P1 ladder rung R1: full backup of irreplaceable data via a
READ-ONLY channel, plus BootROM-rescue re-verification, before any
flash decision (R3). OWNER-ASSISTED session; every device-side step
is directed by the agent and confirmed by the owner before the next.

## Situation summary (from ledger)

- The single device is the only device; the restore path defines the
  safety envelope (ADR-0005 binding).
- Channels proven: Wi-Fi qconn launcher (root exec, port 8000) while
  a bb10mt connect keep-alive (4455) holds services open; dev-mode
  sshd (port 22) accepts our key ONLY from 192.168.1.109 (from=
  restriction) — we are currently on en1 (different IP), so SSH key
  auth is expected to FAIL until we either connect from .109 or
  append a restriction-free key via qconn (root write; note: that is
  a WRITE, allowed under R1 only if owner approves the deviation from
  pure read-only, see decision point D2).
- Mass-storage over USB: historically enumerates as FAT32 "NO NAME"
  ~31 GB (sdcard-class) but ownership was never PROVEN via diskutil;
  AVF_INFO/DCIM/MP_ROOT/PRIVATE contents look like camera-media
  layout. R1 must positively identify the volume before trusting a
  copy from it.
- Q23 notes ~26 GB free constraint at time of writing; RECHECK disk
  space in pre-flight (earlier sessions freed ~24 GB; currently
  ~220+ GB free was observed in session 23 — verify).

## Live-session sequence (agent-directed)

### P0 — pre-flight (host-side, before owner touches the phone)
- [ ] Disk space check: need >= 35 GB free for full-userdata tar.
- [ ] Create backup destination: downloads/bb-backup/r1-2026-12-DD/
      (OUT of repo per convention). Date-stamped subfolder.
- [ ] Network: confirm host LAN IP (route get 192.168.1.195);
      if not 192.168.1.109, SSH-key auth will fail — expected.
- [ ] 4455 reachability probe (nc -z 192.168.1.195 4455).
- [ ] Decide D2 with owner BEFORE any write: pure read-only (qconn
      reads only) vs. permitted single write (append our key without
      from= restriction to enable scp). DEFAULT: pure read-only.

### P1 — establish channels
- [ ] Start bb10mt connect keep-alive (FIFO-held, session-proven
      procedure; survives the whole live session).
- [ ] Verify port 8000 qconn banner appears on Wi-Fi IP.
- [ ] Probe 22/8000/4455 states; log all banners.

### P2 — inventory (read-only, via qconn)
- [ ] /bin/ls x / — root layout re-confirm.
- [ ] Enumerate user-data areas read-only:
      /accounts/100*/ (media, photos, docs), /accounts/devuser/,
      /sdcard/, /data/, /var/rootdata contents (AutoRoot state we
      must preserve knowledge of), /var/etc (dev config).
- [ ] Size the irreplaceable subset: du-style estimates via
      /bin/ls -l recursions (qconn has no du; approximate).
- [ ] Record findings to the running notepad as we go.

### P3 — backup capture (read-only; THE rung deliverable)
- Preferred: tar on-device via qconn (tar exists? /bin/tar — verify)
      piped to a host file over qconn connection; or
- Alternative A: mass-storage copy IF the volume's ownership is
      positively proven (diskutil + content cross-check vs P2
      inventory) AND owner approves mounting a live FAT32 volume
      read-only (mount -o rdonly).
- Alternative B: if owner permits the D2 key-append write, use
      scp -O / sftp to pull /accounts tree directly (fastest, most
      complete for user data).
- Deliverable: hash manifest (sha256 of every captured file +
      a top-level "R1 ATTESTATION" summary: counts, bytes, date,
      channel used, deviations). Store under downloads/bb-backup/
      r1-2026-12-DD/. Manifest copy MAY be committed in a later PR
      as evidence (it is metadata, not data).

### P4 — BootROM-rescue path re-verification (read-only)
- [ ] Cold-plug procedure (session-21 proven, ~2 min): power off,
      direct-port, expect-PTY listener, password auto-prompt.
- [ ] Capture info dump; verify branding + password counter 10/10.
- [ ] Do NOT load anything beyond the read-only info dump.

### P5 — close-out
- [ ] Kill keep-alive cleanly; verify ports closed.
- [ ] Device back to normal state; owner confirms homescreen normal.
- [ ] Commit journal + notepad + attestation metadata to the PR.

## Decision points for the owner (flag when reached)

- D2: pure read-only vs. permit the single key-append write (opens
      the scp channel; keeps every other rule intact).
- D3: if mass storage identifies as the phone's SD card, approve
      read-only mount for copying, or stick to qconn/tar only.
- D4: backup scope confirmation: everything under /accounts + sdcard
      + dev configs, vs. only designated irreplaceable content.

## Abort conditions (stop and log; do not improvise)

- qconn keep-alive flaps > 2 times in P2/P3.
- Any unexpected write error, mount failure, or device reboot.
- Disk space below 20% of estimated need mid-copy.
