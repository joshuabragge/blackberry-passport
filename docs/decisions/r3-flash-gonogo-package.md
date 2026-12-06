# R3 GO/NO-GO PACKAGE — Flash decision brief for the owner
Prepared 2026-12-06 (session 29). Per ADR-0010, R3 is the owner's
decision, made immediately before the flash, and is NOT DELEGABLE.
This document assembles every input the ladder produced so the
decision can be made with all facts on the table.

## 1. What is being decided

Whether to flash a self-built, hash-recorded OS image onto the
Passport (SQW100-1, the project's single device), replacing the
prior owner's AutoRoot-v4-patched DEV-flavoured 10.3.3.3216 with:
the OFFICIAL RETAIL 10.3.3.3216 base + OUR OWN root/SSH patch set
(AutoRoot v4 directives), built on the certified pipeline.

## 2. The build (what we would flash)

- BASE: official retail 10.3.3.3216, four-way hash-attested
  (Martview, Zhihu, lunar-project manifest + PGP-signed collection,
  our own byte-exact verification). Archive sha256 BDDF3C0D…3931A7;
  inner exe sha256 2c5b7759…a03ed4. ZERO THIRD-PARTY BYTES.
  (Session 28, note 28.)
- PATCH SET: the AutoRoot v4 directive set we hold (patch.txt +
  patchdata) — the exact recipe that produced our working dev
  channels. Every directive certified on our toolchain: pushes,
  mkdirs, chmod/chown tails (session 27 closure), fsck clean.
  Known payload effects: use.root + use.sshd flags; root sshd on
  port 22 with authorized_keys2 auth; Term49 terminal; CIFS shim;
  sud.cfg 0777. Full inventory in note 23 / flash-image-prep.
- PIPELINE: split → unpack → qnx6 script → fsck → pack — certified
  LOSSLESS at component level (session 23), full directive set
  proven (sessions 24/27), radio split proven (session 28).
- ANTI-DOWNGRADE: respected — target 10.3.3.3216 equals the
  device's current branding version (blocklist floor is 10.3.3).

## 3. Safety envelope (why the risk is bounded)

- BACKUP COMPLETE (R1, sessions 25-26): 1.08 GB in three
  hash-attested archives, every readable datum off the device.
  Attestation: docs/research/r1-attestation-2026-12-06.md.
- BOOTROM RESCUE PATH: re-verified live AFTER the backup (three
  total independent reads); password counter 10/10 — full margin
  intact. A failed/bricked flash is recoverable via cold-plug
  BootROM re-flash (proven procedure, ~2 min).
- SINGLE-DEVICE RULE: satisfied — recovery exists before risk is
  taken (ADR-0005 binding condition met for THIS operation).

## 4. Honest cost list (what flash DESTROYS)

A retail-flavoured flash wipes the current partition contents:
1. THE PROTECTED PIM DATABASES — contacts/messages SQLite stores
   (sys.pim.*) are permission-denied to our current credential and
   were NOT captured in the R1 backup. They exist nowhere else.
   After flash they are GONE. (Reason to consider root-first
   rescue: if a true-root read of these is achievable BEFORE
   flashing, they become recoverable; see §7.)
2. Prior-owner AutoRoot state (channel knowledge we already hold
   in the ledger — recoverable knowledge, not data loss).
3. Any residual device state not in our backup (all readable user
   data IS backed up; the unreadable pim DBs are the gap).

## 5. What the flash GAINS

- Root-by-design on a clean, provenance-verified OS (vs today's
  devworker-space illusion of root; true root enables the pim DB
  backup for the NEXT cycle, full system read for the P2 boot-surface
  recon Q38 needs, and the Nura port's maintenance lane).
- The DEV-vs-retail brand ambiguity resolved on our terms.
- A reproducible, community-standard provisioning state — the
  exact state P2/P3 (wolverine/Nura) assume for the port.

## 6. Recovery plan (if flash fails or result is unacceptable)

1. BootROM cold-plug rescue (procedure proven 3x; pw margin 10/10)
   → re-flash the SAME official base (hashes pinned) or the Iker
   base as fallback (hash-verified, 196-byte delta documented).
2. Data restoration: backup archives are plain tars — restorable
   via qconn/SFTP once any channel is re-established.
3. Worst case (BootROM refuses image): password counter allows
   10 attempts; anti-downgrade floor means any 3216-era image is
   accepted — both bases in hand qualify.

## 7. The one open strategic question (owner's judgement call)

The pim databases (§4.1) argue for ONE more push at true-root
rescue BEFORE flashing — e.g. via the keyboard-interactive sshd
lane (G1b) or a BAR-based privilege escalation — but every
such avenue so far has yielded devworker-space only. The owner
weighs: (a) flash now, accept pim DB loss [they may be empty
anyway — unverified]; or (b) spend N more sessions on root-first
rescue with uncertain payoff, keeping flash as the fallback.

## 8. Decision

- [x] GO — build from official base, schedule R4 flash session
- [ ] NO-GO — hold flash; pursue root-first pim rescue first
- [ ] DEFER — revisit after P2 recon advances

Owner signature/date: Joshua Bragge, 2026-12-06 — GO issued verbally in live session ("GO"), recorded by agent contemporaneously.
