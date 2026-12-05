# Running Notepad: R0 flavour & ground truth (session 21)

Name: R0 flavour & ground truth running notepad (work named per owner
convention). Branch: sessions/session-21-p1-r0-flavour.
Purpose: P1 ladder rung R0 per ADR-0010 — Q40 flavour decision inputs
plus Q24 image-state evidence refresh. Append-only, newest at bottom.
Everything here is host-side / read-only; no flash, no device writes.

## LOG 2026-12-05 — R0 first sweep (offline + live reads)

### Local image inventory (all in downloads/, out-of-repo per convention)

- Autoload-SQW100-1-10.3.2.159.exe (+ split parts) — retail 10.3.2.159,
  SHA-1 a680beffe3f939f414cb8133df6e7a279c34e328, Internet-Archive
  attested. DEAD as a flash target since the anti-downgrade finding
  (note/notepad 2026-11-30): bootrom OS blocklist rejects MFI below
  10.3.3, and the unit runs 3216.
- Passport_10.3.3.3216_Retail_SetupBypass_by_IkerXD1437.zip (2,021,960,604
  bytes; zip sha256 7a14ee78f55c8529c0899910786b0f148e05b7fd767b5a30dc
  ade98abbffd139). Contains ONE exe (3,057,202,736 B, member crc32
  8c4a3f5b) + trilingual README. README states: built from OFFICIAL
  RETAIL 10.3.3.3216, sole patch = autorun::1 -> autorun::0 (setup
  bypass), no root, no dev GUIs; exe sha256 claimed
  944c04fe...221db (not yet verified against extracted member — todo).
  SUPPLY-CHAIN RULE: corroboration only; not an approved flash source
  (third-party prebuilt blob).
- fsos-10.3.3.3216.carve (2,998,993,728 B; sha256 e362f7543959fc4684f0
  5f2278263fc4a1c84110221484e00d5ae8382ff7ea6e) — magic "rimh"+"fs-os".
  PARTIAL/incomplete extraction status; provenance UNPINNED. TODO for
  R0: verify completeness + which flavour it actually is before it can
  count as a candidate image.

### Live device reads (read-only, this session)

- Port 4455 (AutoRoot daemon): OPEN, reachable at 192.168.1.195.
- Port 22 (dev-mode sshd): OPEN. Banner: OpenSSH_6.2 QNX_Secure_Shell-
  20130711. Auth methods offered: publickey, keyboard-interactive ONLY
  (password refused by config). Keyboard-interactive as devuser with
  the known device password FAILED this attempt (Authentication
  failed). Host-key fingerprint observed:
  cf:1a:b7:5f:d4:05:f9:0e:c4:1c:62:87:48:a7:96:22. NOTE: session-18
  wedge warning was for smbd, not sshd; sshd answered normally.

### BootROM re-read (fresh full capture, 2026-12-05)

Full dump captured to docs/research/raw/q40-bootrom-dump-2026-12-05.txt
(cleaned) and downloads/q40-bootrom-dump-2026-12-05.raw.log (verbatim,
out-of-repo). Live-primary-source confirmations vs the session-3 read:

- Branding: OS Version 10.3.3.3216 DEV, Feb 21 2018 17:54:00, user
  "developer" — IDENTICAL to 2026-11-28. No drift; Q24's core puzzle
  (BootROM says 3216 DEV vs Settings 10.3.3.2137 retail) is UNCHANGED.
- Password counter: 10/10 before this handshake; "1234" accepted.
  Counter displays as session-scoped (10/10 again at prompt).
- HWID 0x87002C0A -> loader LDR_77, start 0x0DD00000 — matches
  loaders.ini mapping; bootrom 5.42.0.39 (Apr 10 2014).
- MCT expected-vs-actual: ver 1.29 expected vs ver 1.28 ACTUAL tables
  match structurally; CRCs 0x8DC9A65A / 0xD892C71F. Dual OS slots
  (blocks 2080-10271 / 10272-18463) confirmed — A/B layout stands.
- NEW DETAIL vs note 03's summary: the actual MCT lists HWV Entry
  0x55-0x31 (Keyboard Lang Var) where expected table shows 0x55-0x30 —
  a one-step variance, cosmetic or minor revision difference; no
  action triggered (both tables CRC-valid).
- NEW DETAIL vs note 03: "Unsupported,Untrusted" blocklist range is
  stated "From 0.0.0.0 DEV To 255.31.31.8191 PROD" — broader prose than
  note 03's summary conveyed; supports the anti-downgrade reading.
- Tool session quirks (operational notes, reusable): bb10mt dies with
  exit 11 silently if tools/env.sh is not sourced (DYLD_LIBRARY_PATH);
  output is buffered when redirected (use expect/PTY); sandboxed
  background listeners do not survive the invoking window here, so
  cold-plug windows must be driven synchronously (~100s, -d 100 fits).

### Q40 input status

Established this session: unit branding = DEV 3216 (confirmed twice,
primary source); obtainable images inventoried (above); IkerXD1437
retail-3216 prebuilt = corroborative only. NOT yet decided: (a) whether
a DEV-flavour 3216 autoloader is obtainable (bb10.root.sx / dev
collections), (b) inner-exe hash verification of the Iker archive,
(c) completeness + flavour of fsos-10.3.3.3216.carve. Decision veto per
ADR-0010: no flash without a verified flavour match; community-state
check (Autoroot v4 batch mode / root_v3.sh availability on macOS)
still owed as the standing-rule item of R0.

## LOG 2026-12-05 (b) — R0 live items still open

- The tooling notes above make the BootROM read REPRODUCIBLE on demand;
  re-verification before R4 costs one cold-plug window (~2 min).
- 4455 keep-alive/channel state after this session's reads: not
  re-verified post-bootrom; re-check before any next live step (the
  daemon's single-session-slot behaviour, Q26, is still unprobed).

