# Research note 23: P1 R0 — flavour ground truth and live evidence refresh (session 21)

Date: 2026-12-05
Branch: sessions/session-21-p1-r0-flavour
Companion running notepad: docs/notepads/r0-flavour-ground-truth-notepad.md
Raw evidence: docs/research/raw/q40-bootrom-dump-2026-12-05.txt (cleaned);
verbatim copy preserved out-of-repo at
downloads/q40-bootrom-dump-2026-12-05.raw.log per the backup-file rule.
Scope: ADR-0010 P1 ladder rung R0 (flavour decision inputs, Q40) plus
Q24 image-state evidence refresh. Host-side and read-only throughout;
no flash performed, nothing written to the device.

## What this rung establishes

1. **Q24 evidence refreshed and STRENGTHENED.** A second full BootROM
   info dump (2026-12-05, expect/PTY capture, password auto-supplied
   and excluded from committed logs) confirms the 2026-11-28 reading
   byte-for-byte where they overlap: OS Version 10.3.3.3216 DEV,
   built Feb 21 2018 17:54:00 by "developer". Two independent live
   reads now agree. The DEV-versus-Settings-2137 puzzle (Q24) is
   unchanged; the leading theory (prior owner flashed a DEV-signed
   image via AutoRoot) stands.
2. **BootROM password state is CLEAN: 10/10 attempts.** The dump shows
   the full allowance both before and at the handshake. No security
   margin was consumed by this session's listening attempts (several
   died pre-handshake with env.sh/DYLD_LIBRARY_PATH and listener-
   lifetime issues — operational notes below).
3. **Obtainable-image inventory (R0 core input) now in the record:**
   - Retail 10.3.2.159 (archived, SHA-1-attested): DEAD as a flash
     target — anti-downgrade (BootROM OS blocklist; see note 03 and
     the 2026-11-30 flash-prep notepad finding).
   - Retail 10.3.3.3216 prebuilt by IkerXD1437 (in downloads/): README
     states official-retail base, sole patch autorun::1 -> autorun::0;
     archive-level SHA-256 recorded; inner-exe hash not yet verified.
     Corroborative only under the supply-chain rule; not a sanctioned
     flash source (third-party prebuilt blob).
   - fsos-10.3.3.3216.carve (partial extraction, provenance unpinned):
     candidate only if completeness and flavour are verified. Carried
     as an open R0 item, not as evidence.
4. **Channel truth refresh (read-only):** 4455 AutoRoot daemon OPEN;
   port 22 OPEN with banner OpenSSH_6.2 QNX_Secure_Shell-20130711,
   auth methods publickey + keyboard-interactive only;
   keyboard-interactive login as devuser did NOT succeed this session
   (adds a live datapoint to the G1b/Open ledge; host-key fingerprint
   cf:1a:b7:5f:d4:05:f9:0e:c4:1c:62:87:48:a7:96:22 recorded).
5. **Partition/MCT dual-table confirmation:** A/B OS slots, dual radio
   fsys, user partition blocks 20512-524287 all confirmed live; the
   actual MCT (ver 1.28) differs cosmetically from expected (ver 1.29)
   in HWV Keyboard Lang Var (0x31 vs 0x30) — both CRC-valid, no
   action.

## What R0 still owes before the Q40 flavour decision can close

- (a) DEV-flavour 3216 autoloader obtainability (bb10.root.sx, IA dev
  collections, Blaze/Darcy dev dumps) — the single most decisive open
  input: if no DEV 3216 image is obtainable, retail-with-channel-loss
  becomes the only flashable candidate and the R1 backup stakes rise.
- (b) Inner-exe hash verification of the IkerXD1437 archive member
  (README-claimed sha256 944c04fe...221db vs extracted member).
- (c) Completeness/flavour verification of fsos-10.3.3.3216.carve.
- (d) Standing-rule community-state check: Autoroot v4 `batch` mode /
  root_v3.sh on macOS (M11 rule: every phase gate starts with this).

## Operational notes (reusable; also mirrored in the running notepad)

- bb10mt exits 11 ("Connecting to BootROM..." forever) if run WITHOUT
  sourcing tools/env.sh — DYLD_LIBRARY_PATH for vendored libusb/lzo.
- Output buffering: bb10mt stdout must be captured via a PTY (expect)
  for full dumps; plain redirection loses the tail (observed twice).
- Listener lifetime: backgrounded bb10mt instances do not outlive the
  shell window that spawned them in this environment; cold-plug
  captures must be driven synchronously, `-d 100` fits comfortably
  inside a single window.
- Direct-port rule re-confirmed: first successful handshake came only
  after moving off the hub/dock branch (research note 06 rule).

## Verdict

R0 is PARTIALLY EXECUTED (this PR); ground-truth inputs materially
advanced but the rung is not closable. Q40 remains OPEN with inputs
(a)-(d) above ranked in that order. No ADR-level consequence: the
veto ("no verified flavour match -> no flash") has not fired; no
candidate image currently passes the supply-chain + flavour-match bar.
