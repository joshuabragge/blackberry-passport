# ADR-0017 — Whitelist-swap boot persistence lane: CLOSED

Status: Accepted (lane closed on evidence, not exhaustion)
Date: 2026-12-19
Supersedes: the "boot persistence via whitelist swap" objective opened in note 65 (Rounds 1–11)
Related: ADR-0016 (runtime lane, remains the campaign's exit), notes 64–65

## Context

Session 64 discovered the whitelist primitive: a root-owned,
path-keyed boot-frozen trust table (pathtrust) governs uid-0 exec;
the sysmon package's whitelisted executable (`native/sysmond`) is
swappable at runtime, and an ownership-preserved swap is launched
on-demand by the launcher as uid 100891000 (Rounds 5/6, proven).
Boot-time persistence via the same swap failed across four boots
with a consistent signature, and three decode rounds (9–11) plus
the Round-11 cache-key analysis failed to name a satisfyable guard.

## Evidence chain (all banked in note 65)

1. Runtime legs PROVEN: arbitrary code exec at a whitelisted path
   (RC=42 control); launcher-spawned app-uid execution with
   preserved owner/mode (Round 5, both report files + ppid=launcher);
   rename-stash technique for image-locked binaries.
2. Boot leg REFUSED pre-spawn: line-verified boot-6 slog shows the
   errno=10 skip fires 80 ms after "RUN LEVEL final" with NO
   "Autostarting service"/"sending launch request to navigator"
   lines (both present in clean stock boots). The launcher's
   request_start veto sites each log distinct lines — none fired.
   The err:: response originates in the child-reaper path
   (Round 10/11), i.e., child-tracking state, not a policy veto.
3. Manifest/EC gate falsified (Round 9): every verify_manifest
   failure (hash, per-file digest, EC signature) is a logged
   warning absorbed by policy gate fcn.0001e698 for normally
   installed signed packages. Editing MF/SF/EC/PPS-fingerprint is
   moot — they are byte-identical across stock and swap boots and
   cannot discriminate.
4. Cache-key guard (Round 11): fcn.000195bc is a pure in-memory
   linked-list lookup (zero syscalls); the cached fingerprint
   covers MANIFEST.MF, unmodified in every swap → passes in both
   boots → cannot be the discriminator. The differing artifact is
   the native binary, and per-file digest failures are
   warning-absorbed (point 3). Remaining explanations require
   unbounded reverse-engineering of the launcher's spawn/child
   state with no named on-disk guard to satisfy.

## Decision

CLOSE the boot-persistence-via-whitelist-swap lane.

- No further swap boots, no v5 payloads, no additional
  discriminators on this question.
- The runtime primitive (on-demand, per-session re-arm via root)
  stands as the campaign's code-execution mechanism of record.
- Boot persistence is re-openable ONLY if future evidence names a
  specific, satisfyable guard (e.g., community RE of the launcher's
  child-tracking initialization, or a泄露 of the boot-phase spawn
  gate in another train's build).

## Consequences

- The campaign's remaining gate is the PL1 abilities audit
  (ADR-0016): what a boot-context, app-uid payload can and cannot
  do (procmgr abilities, interrupt attach, mem phys) decides
  whether kernel takeover (kexec-class) is reachable. Session 64's
  in-payload probes already recorded first data (SIGILL persists in
  launcher context; /dev/mem EPERM; procmgr_ability EINVAL-form).
- All write-class primitives used are documented and reversible
  (swap script state machine, stock backup with verified checksums).
- Process: the Settled Facts box (note 65) is the standing
  anti-loop instrument; pre-declared stopping conditions are now
  mandatory before any device-touching experiment.

## Honesty ledger for this lane

- Four boots spent; every one restored to hash-verified stock.
- Three hypotheses killed by evidence (mount-timing, ownership-
  blindspring resolved, manifest-gate), one red herring named
  (errno=10 = local ECHILD, Round 10), one guard decoded and shown
  non-discriminating (fingerprint-vs-MF, Round 11).
- Loop incidents #1–#14 logged; the lane was closed in part because
  incident density signalled diminishing returns — the cap decision
  was made BEFORE the final decode pass, per the new rule.

## Amendment (2026-12-20, session 66) — measurement boots exempted

ADR-0017 closed the whitelist boot-PERSISTENCE lane to stop the
swap-boot campaign (no v5 payloads, no further discriminators on
the persistence question). Session 66's review established that the
PL1 census — the ADR-0016 gate, the campaign's actual exit
condition — cannot run post-boot (marks are inode-bound, minted at
boot only) and therefore requires a **boot-window measurement**:

> Two measurement reboots are authorised for the PL1 census
> (session 66, owner-gated): swap census in → reboot #1 (boot
> mints the census inode; launcher fires it as app-uid too) → root
> exec → uid-0 truth table → restore stock, hash-verify → reboot
> #2 → stock re-minted. Stock verified before and after; hashes
> recorded in note 66.

This is a MEASUREMENT exemption, not a persistence one: the lane
stays closed — no swap boot whose purpose is persistence, no v5
payload, no discriminator hunt. A census boot decides whether
ADR-0016 lives or dies and is the cheapest decisive experiment
available. Anything beyond it requires a new ADR.

