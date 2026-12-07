# Session 42 (2026-12-07): the boot selector is FOUND — BlackBerry ships the slot-picker as an official tool

Branch: sessions/session-42-boot-selector-found.

## Executive summary (plain English)

We went looking for the byte that decides which system the phone
boots — and found something much better: BlackBerry built an official
tool for exactly that, sitting in the phone's own software. It can
report the current boot region, show the region table, and (when we
deliberately choose to) redirect the next boot to the other slot.
That last function is the exact switch our "Linux in the spare slot,
stock system as safety net" plan needs — and it's manufacturer-made,
not something we'd hack together. We also confirmed the small
boot-metadata partition starts empty, so the selector state lives
wherever this tool keeps it — and since the tool is the sanctioned
interface, we don't need to hunt the raw byte.

Tonight's session also produced a permanent, properly-built version of
the slow-typed root access driver (tools/root_slow.py), so the
careful root lane is now one clean tool instead of improvisation.

Safety notes, in full honesty: we did only reads tonight — zero
writes, zero raw-disk changes. The slot-switch verb was deliberately
NOT touched; flipping it is reserved for the approved flash moment
with backups verified. All activity stayed within the read-only
probe scope you approved.

## Scoreboard
- Boot selector mechanism: FOUND (official tools: boot_region, bbswlt)
- tools/root_slow.py: persisted + live-proven
- dmi0-offset-0 hypothesis: disproven (zeros) — recorded
- Writes tonight: ZERO (all reads; -c verb untouched)
- Next: PPS read of the boot-region service (devuser lane), then the
  offline container dossier for ADR-0012's go/no-go
