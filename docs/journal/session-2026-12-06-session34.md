# Session 34 (2026-12-06): v4 protocol client built from the author's open source — live handshake through negotiation

Branch: sessions/session-34-v4-client. Continuation of session 33's
Lane-A (derive protocol from bytes we hold). The author's client
turned out to be PUBLIC on GitHub, which collapsed weeks of
potential disassembly into hours of porting.

## Executive summary (plain English)

We found the root tool's source code published online by its
author. That gave us the exact "language" the phone's root service
speaks — every message, every code, every cryptographic step. We
rebuilt the client in Python and tested it against the live phone:
the greeting works, the secure channel opens, and the phone accepts
our proof of identity through the first security gate (a
cryptographic challenge) — the exact step where our old tool had
always died. One final gate remains: the phone's version has a small
extra security token that the public source doesn't document, and
the last handshake step goes quiet when we send the expected next
message. We've isolated the difference precisely (an undocumented
16-byte token labeled "18"), documented four candidate
explanations, and the next move is bounded: either account for the
token, or ask the author directly. Meanwhile we also pulled, from
the phone's own storage image, the complete on-device root SSH kit
(server software and its master key) — everything needed the moment
the handshake lands.

## What happened

1. PR #42 merged (8443 surface map). Continued session 33.
2. Hunt for the 4455 daemon in the image: patchdata and rootdata
   regions swept (ASCII/sockaddr/ELF magic). Found the sys.data.
   getroot package (the daemon BAR) but the daemon's port-binding
   lives compiled-in — no string breadcrumb.
3. Pivot: the author's bb10mt source is public on GitHub.
   mainnet.pas/ucrypto.pas contain the ENTIRE v4 client protocol.
4. Ported to Python (tools/v4client/bb_connect.py). Fixed two
   fidelity bugs en route (challenge lengths are little-endian;
   the challenge response uses RAW PKCS1 v1.5 signing — no
   library re-hash).
5. Live tests: handshake succeeds through challenge acceptance
   (feedback 0). Two crucial live findings: (a) dev mode must be
   ON post-boot — with it off the daemon answers code 2 with the
   plaintext "Development mode is not enabled on the device."
   (that message was the actual failure behind EVERY dropped
   session tonight — including the original beta4 "Socket
   disconnected"); (b) the challenge carries an undocumented
   item id=18 (16 bytes) not in the public source.
6. Post-challenge code-8 request: silence (4 spaced clean attempts
   + direct code-10 fallback). Boundaried: newer-daemon revision
   drift around the id=18 token.
7. Recovered from the carved ufs: full OpenSSH suite + sshd_config
   + master provisioning key — the on-device root-SSH building
   blocks.

## Scoreboard

- Root channel protocol: WORKS through challenge acceptance
- Remaining: one authentication-stage divergence (id=18 token)
- Old beta4 mystery: FULLY EXPLAINED (dev mode was off → daemon
  drops at connect; the tool surfaced it as "Socket disconnected")

## Next steps

1. Diff the flashed daemon binary (from the carved getroot BAR)
   against the public source's protocol constants — find what
   code the newer revision expects post-challenge, and what
   id=18 is.
2. Candidate: include/echo id=18 in the challenge response.
3. Author outreach (t.me/bb10root) — precise question: "what is
   challenge item id 18 in the v4 protocol?"
4. On protocol landing: transfer SSH key → StartServices →
   verify ports 22/8000 → true remote root on the clean OS →
   P2 boot-surface recon begins.
