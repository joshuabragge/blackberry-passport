# Session 41 (2026-12-07): retry succeeds — channel bug found+fixed, three probes landed

Branch: sessions/session-41-probes-round-1.

## Executive summary (plain English)

The retry paid off. First, I found and fixed the real reason last
night's probes looked broken: my one-command tool was wired to the
wrong executor (one that opens a root shell but never delivers the
command). The connection itself was healthy all along. With that
fixed, the three approved read-only probes ran:

1. Boot slots verified live: the phone's storage shows BOTH system
   slots (os0/os1) plus every auxiliary partition exactly as our map
   predicted — the two-slot safety-net plan is physically real.
   Reading the "which slot to boot" picker needs the root shell lane,
   which is queued as a careful, deliberate next step.
2. Device-description blanks filling: Wi-Fi chip identified
   (Qualcomm WCNSS — same family with well-supported public Linux
   drivers), graphics chip confirmed (Adreno 330), all sourced from
   BlackBerry's own config files. Console and RAM map remain open,
   pending decode of the boot-kernel area.
3. Copy-consistency confirmed: the live phone reports the same OS
   version as the image copies we analyze offline — our offline work
   stands on verified bytes.

The device lane rules are now documented sharply: quick repeatable
commands go through the one-shot lane (limited privileges, safely
refused where not allowed); true root reads go through the slow-typed
root shell, used sparingly. Nothing was written to the phone beyond
two harmless temp files.

## Scoreboard
- exec-lane bug: FIXED + documented (runbook updated)
- Live partition map: VERIFIED (matches note 37 + board.tdf)
- Wi-Fi chip: IDENTIFIED (WCNSS/wcn36xx) — DT updated
- GPU: confirmed Adreno 330 — DT header updated
- Slot selector read: PENDING (root lane, next deliberate step)
- Console/RAM: PENDING (offline IFS decode)
