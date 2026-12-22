# Live log — 2026-12-21 — session 68 — E5: exec-fresh-content from the trusted context

**Objective row served:** O1 (L2 main line; ADR-0016 enablement). **Base:**
`sessions/session-67-e4-jump-rehearsal` @ `bb01e79`.

## Plan (pre-window)

One decisive measurement riding the proven two-reboot mint protocol:
from the boot-minted trusted context, `execve` fresh content at
`/data/exec_stage2`. Verdict matrix pinned in
`docs/runbooks/exec-from-data.md` BEFORE the window (house rule).
Piggybacks: Qnet presence check (Q46, overdue since session 9) and a
CPSR read from the trusted context (settles PL0-vs-SVC before E4.2
ISR design).

## Assets staged

- `tools/device-probes/exec_from_data.c` — first stage: identity line,
  direct execve (no ksh intermediary), errno to stdout + side-channel
  report file.
- `tools/device-probes/stage2_marker.c` — second stage: marker file
  `/data/exec_stage2_ran` + banner.
- Runbook with command cards, owner gates, abort conditions.

## Findings

(window pending)
