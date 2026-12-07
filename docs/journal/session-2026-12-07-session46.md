# Session 46 (2026-12-07): R6 executed — boot state captured, ladder corrected by standing rules, rung complete

Branch: sessions/session-46 (live session; reads only)

## Executive summary (plain English)

We ran the backup rung (R6) tonight. Halfway through planning the
raw disk reads, the project's own earlier verdict resurfaced: the
device BLOCKS raw partition dumps by design, and forcing them was
previously seen to destabilize the very services we depend on. So we
did the smart version instead: backed up everything that actually
needs backing up through the safe interface — the boot selector state
(current slot, counters, history, radio state, full device identity) —
fresh captures taken tonight after the restart, every value matching
the pre-restart readings, so we know the restart changed nothing
material.

The slot CONTENT restore-base was already secured months ago (the
factory image, verified four independent ways, plus our own custom
image that is verifiably what's on the phone). Between that and
tonight's state capture, everything that would be needed to put the
phone back to stock after an experiment exists, verified, in two
independent forms.

Rung R6 is complete. The ladder now stands at R7: YOUR gate — the
go/no-go decision on ADR-0012, the plan to put Linux in the spare
slot. Every piece of evidence the gate needs is committed and
cross-checked. Nothing else stands between the project and that
decision.

## Scoreboard

- R6 (corrected form): COMPLETE — selector state + identity captured
  fresh, archived as raw artifacts, zero writes
- Standing-rule compliance: raw dd vetoed BEFORE running (note 37);
  TASR partitions untouched by design
- Slot geometry: triple-confirmed (live fdisk = autoloader mbr decode
  = container dossier)
- Selector health post-restart: SANE (region 0 active, spare idle,
  boot_count ticking normally)
- Next rung: R7 owner gate — ADR-0012 go/no-go

## Next steps

1. Owner: R7 decision on ADR-0012 (all evidence in notes 43-46).
2. If GO: R8 candidate-build scaffolding (offline, no device).
3. Convenience follow-up (non-blocking): SSH key-auth regression.
