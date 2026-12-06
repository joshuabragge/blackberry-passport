# Session 31 (2026-12-06): R5 flash — SUCCESS. The phone runs OUR image, rooted. Client-gap documented.

Branch: sessions/session-31-r5-flash-result, after PR #39 merged.
Owner-assisted live session: R5 flash with the corrected batch-built
image, followed by on-device verification and a systematic (ultimately
unsuccessful tonight) attempt to establish the host root channel.

## Executive summary (plain English)

We flashed the corrected custom operating system onto the phone and
this time it worked: the phone booted into it normally, skipped the
setup wizard as designed, and popped up a notification announcing
that the device "has been successfully rooted." The custom build is
in, working, and rooted — the goal of the entire flash lane is
achieved. We then spent the evening trying to connect from the Mac
into the phone's root command channel and hit one final snag: the
tool we have speaks an older dialect than the freshly-installed
service on the phone expects. The phone drops our connection
attempts every time, no matter which route we try (Wi-Fi, USB,
restart, passwords). We ruled out every simple explanation one by
one, and the honest conclusion is that we need a newer client
program. Three ways forward are identified and written up: derive
the new protocol ourselves from the image bytes we fully control,
ask the author for the current macOS client, or use the on-phone
terminal app that's already installed. The phone stays safe and
usable; every part of the risky work is behind us and succeeded.

## What happened

1. PR #39 merged (post-mortem + corrected build). R5 GO from owner.
2. Flash loop launched with corrected image; first try hit a
   transient stream error; second try wrote BOTH files 100%.
3. Device booted the custom image: home screen, Wi-Fi, dev mode.
4. Owner confirmed the "successfully rooted" popup (install.sh
   first-boot chain completed — u_root/__root provisioned).
5. Channel verification: AutoRoot daemons (4455/1111) live on Wi-Fi
   AND the auto-enumerated USB dev-mode NIC (169.254.0.1; the old
   Q27 answered). A QNX HTTPS server on 443 self-identifies as
   BLACKBERRY-326A (new surface, unmapped).
6. Host connect attempts: every one dropped pre-authentication.
   Ruled out: password, transport, wedged daemon, session-slot,
   link-local prereq. Conclusion: client/daemon protocol
   generation mismatch (beta4 client vs v4-final daemon).
7. Author-client hunt: root_v3.sh documented but downloads are
   supporter-gated; no public repo. Next-session routes queued
   (see note 31 section 3).

## Scoreboard

- P1 flash ladder: COMPLETE (R0-R5, all rungs executed, R5 PASS)
- Device: OUR custom image, rooted, daily-usable, fully backed up
- BootROM rescue path: proven (pw 10/10)
- Host root channel: blocked on client software (documented)

## Next steps (ranked)

1. Offline: derive the v4 daemon wire protocol from the flashed
   image bytes (btool/installer disassembly) — self-sufficient.
2. Author outreach: t.me/bb10root for the current macOS client.
3. Term49 on-device terminal for a phone-side root shell.
4. Map the 443 HTTPS surface (BLACKBERRY-326A).
5. THEN: P2 boot-surface recon with true root — the actual goal
   the whole ladder served.
