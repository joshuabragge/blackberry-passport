# Contribution Conventions

Rules that apply to every PR in this repository.

## 1. README milestones rule (added 2026-11-30)

Every PR that lands new work **must include an update to the `README.md`
Milestones section** (under "New (done in this project)") or explicitly state
in the PR description why no milestone update is warranted (e.g. a pure
formatting change, conflict resolution only, or purely editorial work).

Why: the Milestones section is the project's executive scoreboard — the
owner reads it to see what has actually been achieved, what is genuinely new
versus already-known, and whether progress is real discovery or catching up
to prior community work. A PR that changes device behaviour, answers a
question in the Open Questions Ledger, or lands a new avenue/doc deserves a
milestone line so the scoreboard never drifts out of sync with `main`.

What qualifies as a milestone update:

- A new dated entry under **New (done in this project)** for any first-time
  achievement, corrected claim, or resolved blocker (gate G*, question Q*).
- An update to the **Tracker summary** table when its signals change state.
- Renaming/renumbering entries is **not** required unless the change is
  itself a milestone-worthy correction.

Reviewers (human or agent) should flag any PR missing a milestone update as
incomplete unless the PR description carries an explicit justification.

## 2. Standing conventions (existing practice, restated)

- Every claim in `docs/research/` carries a source; unsourced claims belong
  in `docs/open-questions.md` instead.
- Live-session work is logged in a running notepad committed alongside the
  work ("running notepad" convention) and in `docs/journal/` (newest at top).
- Backup files stay out of this repository, even when documentation is
  updated in the same PR.
- Destructive device actions are deferred behind explicit ADRs
  (ADR-0001, ADR-0005) — no exceptions for expediency.
- Multi-PR lines of work should be reviewed (adversarial/skeptic review
  welcome) before merge; review comments are recorded as PR comments.
