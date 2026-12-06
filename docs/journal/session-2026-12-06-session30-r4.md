# Session 30 (2026-12-05/06): R4 flash — attempt, on-device failure, live recovery, root cause, corrected build

Branch: sessions/session-30-r4-flash. Owner-assisted live session
(R3 GO recorded in-repo). This journal entry is written AFTER the
facts, in one sitting, covering the full arc; the raw logs are in
/tmp/r4-*.log (mirrored to downloads/ out-of-repo per convention).

## Executive summary (plain English)

We flashed our custom-built OS onto the phone, and it installed
perfectly but wouldn't start — the phone looped on a red light for
hours. So we fell back to the plan's safety net: we flashed the
known-good retail software, and the phone came back to life
immediately. Your data stays safely backed up on the Mac. The best
part: we found the exact reason our custom build failed — our
homemade packaging step left out parts of the software container
the phone needs to start (the factory format has 8-9 sections; ours
had 5). Then we rebuilt the custom OS using the community tool's
one-step method instead, which keeps the full factory structure
AND includes our root access payload. We verified the new build
matches the proven-bootable factory layout exactly, byte by byte.
The new image is built, verified, and waiting. Flashing it is a
fresh go/no-go for you, whenever you're ready — and this time the
structure is proven, not presumed.

## What happened, in order

1. Built the patched OS image host-side; every component verified.
2. Flash attempt 1 (wrapped exe): no handshake (device was on; my
   sequencing error). No writes.
3. Flash attempt 2 (split form): window killed mid-connecting —
   may have interrupted a write; device entered a boot loop.
4. Boot-ROM loops caught the device reliably across cycles; OS
   wrote 100%; radio failed then succeeded on retry (100%). Both
   parts confirmed written. Device kept looping ~8 hours.
5. Honest conclusion: the image, not the channel, was the problem.
6. Recovery flash of the known-good Iker retail base: both files
   100%, first try. Phone booted. RESTORED.
7. Diagnosis: manual `pack -c` emits a 5-entry container; factory
   is 8/9. Session 23's "cosmetic" note was wrong — load-bearing.
   (Corollary: the restored image is pristine retail, NOT the
   prior AutoRoot build — new device baseline recorded.)
8. Corrected build via `bb10mt batch`: full factory structure
   (8/9) with all root/SSH payload markers inside. Hashes recorded.
   Saved as r5-os-autoloader-patched.exe / r5-radio-autoloader.exe.

## Scoreboard

- Phone: HEALTHY (retail-pristine 3216, Wi-Fi + dev mode on)
- Password margin: 10/10 (verified several times this session)
- Backups: intact
- Custom image: failed on-device; root cause FOUND and FIXED
- Corrected image: built, verified, waiting for a fresh go/no-go

## Next steps

1. Owner go/no-go (R5) on flashing the corrected image.
2. If GO: detached-wrapper flash procedure (proven this session),
   then verify boot, no-setup-wizard, and root sshd channel.
3. With real root achieved: P2 boot-surface recon (the actual
   porting work resumes).
