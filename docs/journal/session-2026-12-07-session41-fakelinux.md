# Session 41 (2026-12-07): the fake-Linux question — novelty of the no-kernel verdict, and a designed (not yet executed) forgeability experiment

Branch: sessions/session-41-fakelinux-verify. Autonomous session; owner
away. Continuation of session 40 (ADR-0011 accepted, ADR-0012 proposed).

## Executive summary (plain English)

Two questions were asked and both now have committed answers-in-progress.
First: "does the public already know there's no Linux kernel in BlackBerry
10?" The honest split answer: the general idea has been public since 2013
(the Android runtime was always described as Dalvik re-built to run directly
on QNX), but the specific smoking-gun details we found — the fake
"/proc/version" file with its joke timestamp, the little helper programs
pretending to be kernel features, the made-up storage list for Android apps
— those appear in no public source we could find. That makes our finding a
genuine addition to the record, not a rediscovery. Second: "can we make a
deliberately fake image, flash it, and boot it to verify?" Yes — but the
smart version doesn't just verify; it rehearses. The same container
engineering that would carry a Linux kernel into a boot slot can first
carry an obviously inert, empty payload. Six rungs (R0–R5) are designed and
committed, each independently valuable, with a hard owner gate before
anything touches the phone. If the answer at the gate is GO, the experiment
doubles as the dress rehearsal for the first real Linux flash; if NO-GO,
the offline rungs still produce the container dossier ADR-0012 needs.

## What happened

1. Assessed main state on session open (PRs #50, #51): note 39 (no kernel)
   and ADR-0011/-0012 already landed. This session builds on them rather
   than duplicating.
2. Web sweep for prior art (note 41 §1; raw log committed verbatim with
   negative results). Concept-level prior art abundant (2013 coverage);
   mechanism-level prior art not found in the first sweep round. Novelty
   claim held at "plausibly" pending the targeted string-level round (Q42).
3. Designed the verification experiment as an ADR-0012 Option A dress
   rehearsal (note 41 §2.2): R0 container dossier → R1 inert-payload
   fabrication → R2 forgeability verdict (sig2/HS-record surface; reuses the
   committed note-15 disasm toolchain and playbook v2 termination rules) →
   R3 slot-selector read via root channel (read-only) → R4 owner gate →
   R5 flash + observe with restore choreography pre-committed. Outcome
   table recorded: refusal, boot-loop, or partial life are each a verdict
   that narrows the enforcement model.
4. Opened Q41 (forgeability + chain behavior) and Q42 (novelty claim) in
   the open-questions ledger.

## What is deliberately NOT done this session

- No device interaction of any kind (R0–R2 are offline; R3–R5 await gate).
- The novelty claim is NOT promoted past "plausibly" — the targeted search
  round (exact strings, GitHub code search, forum archaeology) is owed
  before that (Q42).
- No Linux payload construction: the fabricated image is executable-free by
  design, isolating the chain-format question from the kernel-question.

## Honest gaps / open ends

- Two broad search queries is a thin basis for a novelty claim; Q42 exists
  because of that, and the raw log says so in writing.
- R2's forgeability verdict depends on whether the sig2 blocks are
  content-derived (tool-computable) or opaque BB signatures — unknown until
  the offline diff runs; both branches are priced in note 41 §2.2.
- Slot-selector store (dmi vs cal_work0) is still note-37 inference until
  R3's read-only window confirms it.

## Next session candidates

- Execute R0 (container dossier) — pure offline work on assets in
  downloads/ (r2-rehearsal splits + official-3216-extract).
- Execute the Q42 targeted string-level sweep (GitHub code search +
  forum archaeology) and update note 41 §1 accordingly.
- Prepare the R3 read-only probe script (slot-selector reads via the root
  channel) for a future live window.

## Addendum (session 41b, same evening): offline rungs EXECUTED, live rung gated

Executed per owner direction ("prepare to flash, do the needful up till you
need my OK"):
1. R0/R2 (offline): round-trip proof executed live — repacked the genuine 159
   split with the tool's `-s` fake-signature option and re-split it; every
   component byte-identical including the 64KB sig2 (100.00%). Cross-build
   sig2 comparison shows structural bookkeeping, not content crypto; R5's
   booted-and-patched rcfs corroborates. VERDICT: container FORGEABLE.
2. R3 (live, read-only): root channel up; captured active slot = os0
   (/base), inactive experiment slot = os1, full /dev/emmc inventory, /efs =
   cal_work0. Raw-device dd probes BLOCKED by the session-37 standing rule
   (service-stack stability) — respected, recorded.
3. Discovery: flash lane ↔ QNX session are mutually exclusive (the flash
   protocol requires a device reboot into BootROM loader mode), so the
   "in-place mutation" first-resort is physically unavailable; the ladder
   collapses to offline-verdicts → owner gate → flash experiment. Recorded
   honestly in note 41b §3; note 41 amended with a pointer.
4. Zero device writes this session. The gate package below awaits owner GO/NO-GO.
