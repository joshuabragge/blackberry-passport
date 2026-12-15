# Design Draft: Signal on the Passport — signal-cli gateway architecture (DRAFT PR — issue #62)

Status: DRAFT — pre-review sketch. Not an ADR. Sourced 2026-12-08; on-device verification pending BerryCore v0.90.1 install.

## Problem

Signal requires Android 8+ / modern stacks; the Passport's Android runtime caps at API 18 (Android 4.3), and even old TextSecure-era clients are dead against today's servers. The goal is a functional, phone-feeling Signal experience on the rooted Passport — software-only, reversible, using the community stack we now run (BerryCore, Berry Browser, notify port).

## Verified prior art (2026-12-08 survey)

- **Comparable fringe platforms did exactly this shape:** Axolotl (Ubuntu Touch) = Go textsecure backend + VueJS web frontend in a container; Whisperfish (Sailfish) = native Rust client. Cautionary tale: Axolotl's secondary-device linking reportedly broke recently as Signal/Molly tightened pairing — fringe clients rot if they don't track server changes. Verdict: rely on maintained gateway tech (signal-cli), not a bespoke protocol port.
- **signal-cli** (AsamK): links as a secondary device (same mechanism as Signal Desktop), JSON-RPC/REST via signal-cli-rest-api wrappers; up to 5 linked devices; linked devices receive from link-time forward (no history backfill). ~3-month server-change treadmill — must stay updated on the Mac side.
- **Community proofs on-device:** BerryCore's Telegram port is a Python/Telethon web app on localhost:8010 doing PPS notify writes; Hyper Berry (zsavajji, WhatsApp) is a native Cascades app with BPS post_notification; BerryCore ships a notify port (BPS + PPS) installable via qpkg.
- **Gateway precedent:** WhatsBerry (danzkigg) is a self-hosted WhatsApp Web bridge consumed by a BB10 client — the same architecture for WhatsApp. We are building the Signal analogue.

## Architecture (three stages, each valuable on its own)

### Stage 1 — Mac mini gateway + Berry Browser UI (weeks, high confidence)
- Mac mini runs signal-cli (Docker, bbernhard/signal-cli-rest-api for the REST/WS layer) linked to the primary phone (QR scan once).
- Berry Browser on the Passport opens the gateway's web UI over LAN. Plain HTTP on trusted home LAN only — no port forwarding, matching the signal-web project's own guidance.
- Components: docker-compose on Mac; firewall rule limiting exposure to the LAN subnet; Berry Browser bookmark/pinned tile.
- Exit criteria: two-way text + image messaging through Berry Browser; message-latency sanity check.

### Stage 2 — Device-side frontend + notify (the "app feel" stage)
- Small Python (BerryPy pattern) or Node (bb10-node24) app runs on-device as a lean UI proxy to the Mac REST gateway; UI served at localhost:PORT in Berry Browser.
- Inbound messages trigger the BerryCore notify port (BPS notification_notify, PPS fallback) — Hub entry + LED, following the verified Telegram-port recipe (msgid-dedupe, last-message tracking).
- Optional: webapp shell BAR (issue #64) for a home-screen icon; tap-notification deep-links to the app URL.
- Exit criteria: Hub notification on inbound message while browser is closed; app opens from icon; dedupe working.

### Stage 3 — Assess native ambitions (deliberately gated)
- luka-dev/qnx65-armv7-toolchain proves Rust/Go/C for QNX 6.5 armv7 with full std. If adapted to QNX 6.6, a Whisperfish-class native client becomes conceivable (libsignal is Rust).
- Deliberately NOT the near-term plan: linking-rot risk (Axolotl lesson) + effort put this as a research appendix, revisit only after Stages 1-2 are in steady state and the ports/CI lane (#63) can sustain a Rust toolchain port.

## Security & trust notes (material, decide-before-build)

- Plain HTTP on LAN is the accepted pattern for these bridges (signal-web, term49-web both note it); the threat model is household network, not hostile WAN. Record the decision in the ADR when we promote this.
- The gateway Mac holds the linked-device keys: it must be in our backup/recovery plan (key loss = re-link, not catastrophe; losing the primary phone is the catastrophic case, unchanged).
- Signal ToS/anti-abuse considerations: single-user self-hosted linked device mirrors sanctioned Signal Desktop usage; no distribution of the server component to third parties as a service.

## Sequencing & dependencies

1. BerryCore v0.90.1 install completes (chunked SFTP push running) -> qpkg install notify -> notification smoke tests (issue #62 tasks)
2. TLS baseline verdict (issue #61 / PR #65) for the device-side daemon's HTTPS needs
3. Stage 1 build-out on Mac mini
4. Stage 2 frontend; webapp shell (issue #64); simulator tier for UI iteration (issue #66)

## Exit criteria (overall)

- [ ] Stage 1 demo: two-way Signal text from the Passport
- [ ] Stage 2: Hub notification + icon-launch experience
- [ ] ADR promoted from this draft with the HTTP-LAN decision and gateway maintenance plan
- [ ] Maintenance note: signal-cli update cadence documented (3-month treadmill)

## Sources

- AsamK/signal-cli wiki (provisioning, linked-device limits); bbernhard/signal-cli-rest-api; austingregoryus/signal-web README
- Axolotl (UT) forum reports of linking breakage; Whisperfish forum threads
- BerryCore ports/telegram (PPS notify recipe), ports/notify (HELP.txt, notify.c), Hyper Berry sources (zsavajji) — cloned locally 2026-12-08
- Issues #61, #62, #64, #66; draft PR #65
