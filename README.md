# blackberry-passport

Research and engineering project: bring a FOSS Unix (Linux) environment to the
BlackBerry Passport (SQW100-1), **software-only** — no soldering, no hardware
modification.

## Scope & authorization statement

- The device used in this project is **owned by the project author**; no
  third-party devices, networks, or accounts are touched.
- Constraint: **software-only** — no soldering, no hardware modification,
  single device (no sacrificial hardware), destructive tests deferred
  behind explicit ADRs.
- Third-party tooling used on the device (e.g. AutoRoot) is treated as
  **untrusted code**; all device-originated traffic is treated as hostile
  input (see docs/conventions/disclosure-and-sanitization.md).
- Details like live LAN IPs, full hardware serials, and credentials are
  kept out of the repository per that policy.

## Repository layout

```
docs/
  research/     # Facts and findings, each claim sourced
  avenues/      # Catalogue of candidate approaches, scored and ranked
  roadmap/      # Sequenced plan, phases, milestones
  decisions/    # Architecture decision records (ADRs)
  journal/      # Dated work log (newest at top)
  reviews/      # Adversarial reviews: objectives, misses, low-value paths
```

## Mission statement

Victory condition (reframed, ADR-0002): **a usable FOSS Unix environment on the
device, delivered by software alone**. Not "cold-boot a native kernel" — that is
a stretch goal (Level 3), not the win condition.

Progress levels:

| Level | Definition | Status (2026-11) |
|-------|------------|------------------|
| L1 | Linux shell/userland running on device | Done by community (May 2025) |
| L2 | Graphical Linux environment, daily-drivable | Main objective |
| L3 | Native Linux kernel, cold boot, full chain-of-trust victory | Stretch goal |

## Working principles

- Software-only. No desoldering, no eMMC swaps, no hardware surgery.
- Nothing touches the device destructively until success is already known.
- Portfolio strategy: one mainline approach plus cheap scripted background probes.
- Every claim in `docs/research/` carries a source. Unsourced claims do not
  belong there; they belong in `docs/open-questions.md`.

Entry point for newcomers: read `docs/research/01-baseline-findings.md`, then
`docs/avenues/00-index.md`, then `docs/roadmap/plan.md`.
