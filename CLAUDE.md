# blackberry-passport

Research and engineering project: bring a FOSS Unix environment to the
BlackBerry Passport (SQW100-1) **software-only** — no soldering, no hardware
modification. Victory condition is L2 (graphical, daily-drivable Linux atop
QNX); cold-boot native kernel (L3) is a stretch goal. See `README.md`.

## Commands

Documentation-only phase; no build system yet. Sprint 0 (see
`docs/roadmap/plan.md`) will add a Makefile wrapping the device loop:

- `make deploy` — push artifacts to the device (unsigned BAR via bb10root /
  blackberry-deploy)
- `make run` — launch on device
- `make logs` — capture device logs for analysis

Never run destructive flashes outside the documented downgrade test (Q4 in
`docs/open-questions.md`) and only on the lab device.

## Architecture

- `docs/research/` — verified facts, each claim with a source and confidence.
- `docs/avenues/00-index.md` — catalogue of all 13 candidate approaches,
  scored on three axes (manual effort, predicted success, AI automatability).
- `docs/roadmap/plan.md` — sprint sequencing; the executable plan.
- `docs/decisions/` — ADRs. Decisions are append-only; supersede, never edit.
- `docs/open-questions.md` — ledger of unknowns with cheapest-resolution
  tests and status (OPEN/TESTING/ANSWERED/WONTFIX).
- `docs/reviews/` — adversarial reviews: current objectives (O1-O5), miss
  ledger (M1-M9), low-value path watchlist, and standing stop-loss rules.
  **Read the latest review before starting any session.** Rule: each journal
  entry names the objective row (O1-O5) it served. Cheap discriminators
  (<1 h, splits a hypothesis tree) outrank deep analysis; tools are timeboxed
  to one session without progress.
- `docs/journal/` — one dated entry per work session, newest at top.

Endgame is Nura (postmarketOS-family Linux) on this device, software-only
(ADR-0010, 2026-12-04): P1 provisioned root via the controlled flash
ladder R0-R4, P2 boot-path recon (Q38/Q39), P3 Nura bring-up +
maintenance. The former main line A1 (graft toward L2) is the FALLBACK
track, dormant. ADR-0009 rung 2 is parked as owner-gated insurance.
Background probes: A2 (EDL, identification only), A3 (corpus), A4 (SD
scan). Reserves: A5, A6, A8, A9.

## Conventions

- Software-only constraint (ADR-0001) is absolute. Any approach requiring
  hardware modification is rejected wherever it reappears.
- Read-only first: no destructive device action until simulated or
  corpus-proven; lab device only for risky work.
- Every factual claim in `docs/research/` carries a source and confidence
  level. Unsourced claims go to `docs/open-questions.md` instead.
- Every result — positive or negative — gets a journal entry the same day.
- ADRs are immutable once written; supersede with a new ADR referencing the
  old one.
- Canadian spelling.
