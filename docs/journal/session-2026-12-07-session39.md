# Session 39 (2026-12-07): The kernel hunt ends — there is no BlackBerry Linux kernel; Android Runtime is Dalvik-on-QNX

Branch: sessions/session-39-android-runtime-is-qnx

## Executive summary (plain English)

We were hunting a needle in a haystack — then proved the needle
doesn't exist, which is actually great news. The phone's Android
compatibility feature does NOT run on a hidden Linux kernel:
BlackBerry rewrote the whole Android layer to run directly on
their QNX operating system. The "Linux version" line the phone
reports was written by BlackBerry as a mask — a fake string with
a joke timestamp (10:10:10 on the tenth) so Android apps would
feel at home. Five separate proofs, all from data already on the
Mac. What this means for our Linux port: we can stop searching
for their kernel (there isn't one) and commit fully to the
well-supported public Linux for this chip, using BlackBerry's
own configuration files — which we already extracted — as the
hardware cheat-sheet. This is the well-trodden path: this chip
was used in many 2013-14 phones that run modern mainline Linux
today. The port strategy is now settled and every needed
reference is in hand.

## Evidence trail (for the record)
1. Fake /proc/version string lives in the runtime's own
   error-message table (it prints that string when asked for the
   kernel version) — with the tell-tale joke build timestamp.
2. The Player's own startup script launches only QNX programs
   (binder/epolld/lowmemorykiller as QNX processes) — no kernel
   boot anywhere.
3. Zero kernel-image signatures in the entire 2.6GB storage copy
   (no zImage magics, no kernel boot strings, no compressed
   kernel blobs).
4. Zero kernel modules (.ko) anywhere.
5. The fake "Hardware: BlackBerry" line sits in the same
   shim table.

## What we keep from the hunt
- start-android-core.sh + init.rc (committed): userland bring-up
  recipes.
- Confirmed: mainline msm8974 DTSI is the DTB basis; BB's configs
  (acdb windermere_r132, etc/) supply the board constants.
- Channel ops lesson recorded: root channel dropped twice today;
  persist tools/root_channel.sh per note 35 §3 as next infra
  task.

## Scoreboard
- Kernel hunt: CLOSED (verdict: no BB Linux kernel exists)
- Port strategy: SETTLED (mainline-first, now with ADR-0011 to
  draft)
- Reference materials: COMPLETE (extracted /base + scripts + board.tdf)
