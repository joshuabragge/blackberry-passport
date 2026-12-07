# Session 47 (2026-12-07): the inert twin is built and verified — the one-flash experiment is staged

Branch: sessions/session-47 (offline; zero device contact)

## Executive summary (plain English)

We built the "will it boot?" experiment and it's sitting ready.
The idea: take the factory system image, replace its operating-
system store with inert filler (exact same size, zero code in it),
keep everything else genuine including the signature block, and
flash that ONCE. If the phone boots past it, the bootloader doesn't
care about slot content structure — Linux is clear to go. If it
doesn't, we've found the wall cheaply, with the phone recoverable
either way.

The image is built, and — critically — we UNPACKED it again and
verified every component matches byte-for-byte what we put in. The
signature block we carried is confirmed identical to the genuine
factory one. Nothing about the flash is improvised.

Also tonight: all outstanding PRs merged, including an older one
whose follow-up work (note 41b) turned out to contain valuable
answers we absorbed: the signature block is definitively forgeable
bookkeeping, and the discovery that flashing and the live session
are mutually exclusive (the flash reboots the phone into a special
loader mode) — which shaped the flash choreography.

## Scoreboard

- Inert candidate: BUILT + ROUND-TRIP VERIFIED (5/5 components)
- Carried-factory sig2: confirmed byte-identical
- PRs: all merged (#52 rebased per collision convention; #58)
- Device contact: NONE
- STATUS: OWNER GATE — the one flash awaits your GO

## Next steps

1. Owner GO/NO-GO on the inert-twin flash (note 47 §4).
2. On GO: flash session per note 47 §5 choreography (you present).
3. Verdict recorded as note 48 either way.
