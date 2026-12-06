# Session 26 (2026-12-06): R1 P4 close-out — BootROM rescue-path re-verification

Branch: sessions/session-26-r1-p4-closeout (worktree wt-session26-p4-closeout),
created after PR #34 merged. The deferred P4 step of the R1 runbook, executed
live with the owner at the bench. Read-only throughout.

## Executive summary (plain English)

We finished the backup gate. The last remaining check was to re-prove the
phone's emergency-rescue path works after all our recent work: we powered
the phone off, plugged it into the Mac directly, and ran the read-only
hardware identity dump. It passed perfectly — the phone identified itself
exactly as it has in every previous read (10.3.3.3216 DEV build), and the
hardware-level password attempt counter remains untouched at 10 of 10, so
we retain the full safety margin for any future rescue scenario. With this,
the entire backup rung of the ladder (data captured + rescue path proven)
is complete. The only things left before a flash decision are the small
rehearsal residuals from the image-pipeline work and, ultimately, your
go/no-go.

## What was done

1. Owner powered the device off and cold-plugged into a direct Mac mini
   port during the 100-second expect-driven window.
2. Full BootROM info dump captured (cleaned transcript committed; raw log
   out-of-repo per convention). Password auto-supplied via expect and
   stripped from committed copies.
3. Findings verified against the three prior captures: branding, password
   counter, MCT tables, partition layout, eMMC/DRAM identity — all
   consistent.
4. Notepad + journal close-out: R1 marked COMPLETE (P0-P5 all executed).

## Ladder state

R0 closed. R1 closed. R2 core closed (residuals: permission-tail second
pass, official 7z mirror hunt). R3 owner go/no-go pending. No flash has
occurred; no device writes beyond the no-op D2 (arg-limit blocked, no
bytes changed).

## Next steps (ranked)

1. R2 residual: permission-tail second-pass test (host-only, disposable
   /tmp copies) — tests whether a second qnx6-script run materializes the
   chmod/chown tail directives the beta build skipped.
2. R2 residual: official unpatched retail 7z mirror hunt (web, host-only).
3. R3 presentation assembly: flavour rationale, backup attestation,
   dry-run diffs, recovery plan, channel matrix — the go/no-go package.
