# Research note 51: session 57 — the flash-playbook session: verbose-IFS flash failed (structural drift), R5 rooted image restored, session-completeness rule discovered

Date: 2026-12-09 (session 57, live + offline)
Branch: sessions/session-57-flash-playbook-and-verbose-failure
Raw: docs/p2-artifacts/raw/s57-verbose-flash-failed-bootlog.txt,
      s57-r5-flash-interrupted-radio.txt,
      s57-radio-complete-session-boots.txt
Binding artifact: docs/runbooks/flashing-playbook.md (consult before
EVERY flash from now on)

## Timeline (complete, honest)

1. Verbose IFS candidate (note 49) spliced surgically into the
   proven-bootable r2-rehearsal container: flash session COMPLETE
   (both files 100%, Send signature, Done) — device BOOT-CYCLED.
2. Diagnostic control build prepared (mkifs rebuild WITHOUT the
   verbose patch) — discovered during prep that it carried TWO
   confounds (same +4KB preboot drift AND UCL vs LZO), so it was
   never flashed. Instead the failure analysis sharpened (below).
3. Stock restore (r2-rehearsal pair): COMPLETE, booted. But
   factory-pristine = no sshd/root (note 31's finding re-observed:
   port 22 refuses indefinitely; key-transfer succeeds but nothing
   listens — this is by image design, not a flap).
4. R5 rooted image (sha256-verified vs session-30 records): OS
   100%/Done, radio ERRORED at 0% (my mistake: fed the wrapped
   autoloader exe instead of the split container — the exact
   playbook rule I had just written; session 31's own R5 try-1
   made the same error with the same result).
   Device BOOT-CYCLED despite the OS file completing.
5. Discovery: r5-radio-autoloader.exe split produces a container
   BYTE-IDENTICAL to r2-rehearsal/base.1.signed (the stock radio).
   So the device already carried the right radio; the cycle was
   NOT a pairing problem.
6. Flashed the radio container in a COMPLETE clean session
   (Send signature + Done). Device BOOTED.
   => NEW RULE (session-completeness): an interrupted flash session
   can leave the OS slot uncommitted even when the OS file shows
   100%/Done. A boot test is only valid after a complete session.
   (Session 31's own history corroborates: R5 booted only after
   both files completed in one session, try 2.)

## Why the verbose flash failed (hypothesis, ranked)

Prime suspect: MKIFS STRUCTURAL DRIFT. Every mkxfs/mkifs rebuild
shows preboot_size 0x4e20->0x5e20 (+4KB), changed startup-region
checksum (0x99d34428 -> 0x99b11b8c), grown stored/imagefs sizes.
Note 49's claim "boot-relevant fields unchanged" was WRONG and is
corrected here: those fields are boot-relevant. The boot chain
loads preboot/startup at fixed baked addresses; a size delta is
exactly the R4-class structural deviation that boot-loops.

Corroborating control (same night): R5 rooted image = modified
CONTENT (UFS payload), stock STRUCTURE (IFS byte-identical to
factory) — BOOTS. Verbose candidate = modified content (30 bytes)
PLUS structural drift — CYCLES. Every failure in project history
shares structural deviation; every success shares stock structure.

Rival hypothesis (not excluded, est. 20-30%): the verbose=5 patch
itself breaks the driver launch and the sanity checker
(PROCESS rule on the driver) reboots. Only the minimal-delta
candidate can discriminate.

Ruled out: compression algo (flashed candidate was LZO flags1=0x9,
authoritative dumpifs; an earlier byte-scan suggesting UCL was a
false positive, retracted), container framing (surgical splice,
header byte-identical), flash-session contamination for the
VERBOSE verdict (its session was complete — the cycle is a true
image rejection).

## The fix under construction: chunk-splice candidate

Design: patch ONLY the 30 bytes inside ifs_variables.sh (stored
UNCOMPRESSED at imagefs offset 0x2b83e5, size 23,164), stealing
204 bytes net from a 234-byte comment block (lines 68-72) so the
file SHRINKS in place. Re-frame affected LZO chunks; fix the
inode size field, chunk lengths, trailer checksum, imagefs_size.
MANDATORY: every structural header field byte-identical to stock
(preboot 0x4e20, startup checksum 0x99d34428, framing). Dry-run
null-patch must reproduce stock byte-exactly before any flash.

Expected verdict matrix:
- BOOTS: structural drift confirmed as the killer; verbose patch
  vindicated; WP receipt line becomes readable => campaign answer.
- CYCLES (complete session): the verbose=5 patch itself rejected;
  pivot to lower verbose level or different instrumentation.

## Operational lessons (all new this session)

- bb10mt flash REQUIRES A REAL TTY — without one it dies SILENTLY
  with zero output (six wasted silent launches diagnosed). Use the
  pty.fork wrapper, password 1234 fed at prompt.
- Multi-file flash = ONE comma-separated -i argument. Separate
  invocations flash only the first file ("Flashing 1 files...").
- Orphaned flash processes contend for USB and wedge the lane;
  exactly one live process, kill by precise PID, never blanket
  pkill while a flash may be live.
- USB enumeration is the first diagnostic when "Connecting to
  BootROM..." hangs: system_profiler SPUSBDataType must show the
  RIM device; LED state alone is not proof of USB presence.
- A 76% stall mid-write is recoverable: reflash from 0% works.
- Fresh-image boots may not rejoin Wi-Fi automatically; the
  Wi-Fi/dev-mode chore is EXPERIMENT-lane only — flashing needs
  none of it (USB/BootROM is independent).

## Ledger

- Device writes tonight: verbose-IFS flash (failed image, clean
  session), stock restore (complete), R5 rooted OS (file complete,
  session interrupted by my wrapped-exe radio error), radio
  container (complete). Final device state: ROOTED R5 image,
  booted, owner re-enabled dev mode. Wi-Fi state at session end:
  not yet rejoined (experiment lane pending).
- Honesty corrections: (1) my "flash-ready" claim for the mkifs
  candidate (sessions 56-57) was premature — validation covered
  content, not structure; (2) note 49's "boot-relevant fields
  unchanged" retracted and corrected here; (3) the wrapped-radio
  error repeated a known playbook rule within one hour of writing
  it — recorded as a process lesson (playbook must be READ before
  firing, not just written).
- Offline work this session: diagnostic build analysis, radio
  equivalence discovery, playbook authoring, this note.
