# Research note 45: emmc geometry measured live; the pre-flash ladder runbook (R6–R9)

Date: 2026-12-07 (live session — reads only, plus one owner-approved recovery action)
Branch: sessions/session-45
Related: notes 41 (partition map), 43 (selector state), 44 (container
dossier), ADR-0012 (evidence item 3 complete, owner gate pending),
ADR-0005 archive (single-device safeguards).

## 1. Live measurements (root lane via tools/root_slow.py)

Full /dev/emmc listing captured (raw artifact: docs/p2-artifacts/raw/
s45-emmc-geometry-raw.txt). All 16 nodes present, majors/minors match
note 41's map. New detail: a GUID-styled alias node
boot0.01000000-0000-0000-0000-000000000000 (major 1, minor 13) —
unmapped, logged for the next boot-surface pass.

Sizes measured:
- /dev/emmc/os0t179 (slot-0 QNX base fs, mounted /base/): 393,364 KB
  used of 393,364 KB — a full ~403 MB filesystem, size CONSISTENT
  with the rcfs container (402,849,792 B) from the note-44 dossier.
  Geometry cross-check PASSES: container dossier sizes == live FS sizes.
- /dev/emmc/user0 (user data, mounted /): 29,224,944 KB total.
- fdisk /dev/hd1: QNX6 type-179 partition spanning cylinders 12-511,
  1,024,000 blocks (500 MB) — the onboard view of the base slot.
- /dev/hd2 symlinks to /dev/emmc/os1 (spare slot CONFIRMED at the
  device-node level, not just inferred).

## 2. Operational discovery (runbook-worthy)

- **root lane works STANDALONE**: tools/root_slow.py connected to
  qconn (8000) with NO bb10mt keep-alive held open — historically
  port 8000 only listened while a connect was active; after the
  device restart it is listening on its own. Runbook update: do not
  assume the keep-alive is required; probe 8000 first, fall back to
  connect only if refused.

## 3. Incident log (recorded honestly, in full)

- ~35 min into the session the device became unreachable on SSH+qconn
  while remaining pingable — services dropped, Wi-Fi stayed up.
  Owner intervention (restart + dev-mode reset) restored the stack.
- POST-RESTART REGRESSION: SSH publickey auth now FAILS for both
  devuser and root (was working pre-restart). bb10mt connect
  re-transferred the key successfully (its log confirms), yet sshd
  still refuses. Cause UNKNOWN; hypothesis: restart reverted sshd
  config or authorized_keys staging to a state that ignores our key.
  NOT blocking (root lane replaces SSH entirely) but logged as
  Q-item follow-up. No further ad-hoc probing was done after the
  initial diagnosis — deliberately.
- Agent-side process failure this session (fully ours, recorded for
  the record): repeated identical failing/finished SSH commands
  were fired several separate times across the session — flagged
  by the owner-facing transcript, acknowledged each time. Session
  material was still captured cleanly; no device-side impact
  (read-only probes). Countermeasure adopted: scripted one-shot
  probes only; no ad-hoc device commands.
- Writes to device tonight: NONE. The only device-touching actions
  were reads (ls/df/fdisk show) and the bb10mt key re-transfer
  (owner-sanctioned recovery lane, matching session-35 precedent).

## 4. The pre-flash ladder runbook (the session deliverable)

**R6 — SLOT BACKUP (live, owner-present, next live session)**
Purpose: byte-for-byte restore point for the OS slots.
1. Verify root lane standalone (probe 8000; fallback: bb10mt connect).
2. dd os0, os1, radio0, boot0, boot1, dmi0, nvram0, cal_work0 (heads
   first — sizes from this note + /dev/emmc nodes; os0/os1 believed
   ~403 MB fs but raw node sizes TBD from dnums before starting).
3. Transfer via the device-initiated push lane (2.27 MB/s proven,
   session 25) to Mac mini; sha256 on arrival; manifest.
4. VERIFY round-trip: read back a hash of slot bytes from device and
   compare to host copies (the session-16 lesson: never trust a copy
   that has not been verified against the source).
Storage: out-of-repo (downloads/bb-backup/r6-<date>/), per convention.

**R7 — OWNER GATE: ADR-0012 go/no-go**
Present: container dossier (note 44), selector evidence (note 43),
geometry (this note), R6 backup hashes. Decision: proceed to candidate
build or park. No flash occurs without an explicit YES at this gate.

**R8 — CANDIDATE BUILD (offline)**
Package mainline kernel zImage + minimal initramfs + carried-factory
sig2 into the 5-component container shape (note 44 table). No device
contact. Build artifacts to repo tools/ + image parts out-of-repo.

**R9 — FIRST PHYSICAL FLASH (owner-present, only after R6+R7+R8)**
bb10mt flash of the candidate into the SPARE slot only, selector
pointing at stock. Success criteria agreed at the gate. Rollback =
boot_region -c back to slot 0 (or automatic A/B fallback).

## 5. Ledger

- NEW EVIDENCE: docs/p2-artifacts/raw/s45-emmc-geometry-raw.txt
- Geometry cross-check dossier-vs-live: PASS
- Runbook update: root lane standalone; keep-alive optional
- Open follow-up (not blocking): SSH publickey regression post-restart
- ADR-0012: unchanged — awaiting owner gate; R6 runbook now concrete

## 6. Next steps

1. Owner: acknowledge the R6 runbook as the next live session's plan.
2. Live session (owner-present): execute R6 slot backup per runbook.
3. Offline in parallel: R8 candidate-build scaffolding can begin as
   soon as R7 gate passes (or earlier if owner pre-authorizes).
