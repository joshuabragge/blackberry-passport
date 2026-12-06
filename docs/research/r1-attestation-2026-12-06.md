# R1 Backup Attestation — 2026-12-06 (session 25, live)

Owner: Joshua Bragge. Device: BlackBerry Passport SQW100-1 (single-unit rule).
Channels: qconn (port 8000, root exec) held by bb10mt connect keep-alive (4455);
device-initiated TCP push over Wi-Fi to Mac mini (192.168.1.72). Read-only on the
phone EXCEPT the owner-approved D2 deviation (SSH key-append, see below) and the
qconn-commanded tar staging of /tmp files (temporary, since removed).

## D2 decision (owner, 2026-12-05): KEY-APPEND WRITE PERMITTED.
Attempted on /accounts/devuser/.ssh/authorized_keys2 (launcher arg-limit blocked);
discovery: sshd actually reads authorized_keys (which already contained our key,
restricted to from="192.168.1.109", plus an older unrestricted entry). Net device
state change: NONE (write failed on arg limits; no bytes were modified). The D2
permission lapsed unused — recorded as a no-op deviation.

## Captures (all stored out-of-repo in downloads/bb-backup/r1-2026-12-06/)

1. irreplaceable.tar — 163,420,160 B — sha256 cb0f2c5a843dd44ce62eba722931e75eeb4e756e50e093f3a7167ff2c5e830d8
   Contents: camera, documents (incl. Database.kdbx), photos, misc (Telegram/
   WhatsApp/Signal data, podcasts, n64 saves), db, pimdata metadata, devuser,
   music, videos, books, voice. 284 entries. Pulled at 2.27 MB/s via
   device-initiated push (zlib-packed python sender over Wi-Fi direct to Mac).
2. downloads.tar — 885,442,560 B — sha256
   8ccb3ca310d0ef8b56e74774a9a64addded145d63fe11e75e090a7f5a558d7c8
   Contents: the app-installers folder (re-downloadable; captured for
   completeness). 31 entries. Pulled as 17× 50 MiB parts by a persistent
   on-device cyclic sender that survived command-window rollovers — collecting
   across 4 windows via part-numbered streams.
3. appdata-sdcard.tar — 30,013,440 B — sha256
   49502a0700c73b746e14eb2d0cb1235c800d90fce6917ccedaf96e04298b23e2
   Contents: app sandbox/settings tree + sdcard. 207 entries.
4. Additional micro-captures: devuser home tar (10,295 B test capture, superseded
   by archive 1).

## Verification

- All three archives verify as valid tars (macOS bsdtar -tf) with entry counts
  as listed; manifest.txt / downloads-manifest.txt / appdata-sdcard-manifest.txt
  record every member path.
- Transfer integrity for archives 1 and 3 was size-exact (host == device byte
  counts). Archive 2 was part-verified: each of 17 parts matched its expected
  size exactly (16 parts of 52,428,800 B + 1 short final part; exact values in sha256.txt).
- Method notes: qconn direct reading gives only ~0.18 MB/s; the device-initiated
  push technique (qconn-launched persistent python sender) achieved 2.27 MB/s —
  a 12× throughput improvement worth recording for future live sessions.

## Honest exclusions

- Protected app databases (pimdata/sys.pim.*, parts of appdata) are permission-
  denied to the devuser/qconn credential: contacts/messages SQLite stores
  remain ON-DEVICE ONLY until true root is obtained. These databases are a
  REASON TO KEEP PURSUING ROOT before any flash decision.
- /var/rootdata does NOT exist on the live device — confirming the earlier
  discovery that devworker-space is not true root and the AutoRoot patch set's
  /var/rootdata directives do not apply to this unit's actual state.
- The mass-storage USB volume (historical ~31 GB "NO NAME") was not mounted or
  copied this session; identified next steps in the runbook (D3).
