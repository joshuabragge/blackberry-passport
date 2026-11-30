# Proposal: Next Priority Queue — 2026-12-01

Decisions ranked and committed for the next period of work. This supersedes
the "Next steps" tail of `docs/proposals/linux-from-devuser-tiers.md`
(formed pre-merge; picked up in PR #9's base and refined through PR #13).

Basis: research notes 08–10, session 9 live log, session 10 kickoff state,
post-merge `main` (`768fb57`).

## Priority 1 — Free Intel Sweep (session 10, in flight)

Runtime cost near-zero; expected sessions to completion: 1. All read-only
probes. These gate whole chains in note 10's framework, so they are
unconditionally first — no chain ranking survives contact with these
facts.

- **Samba banner capture** (Q30 item b) — decides Chain 5 (SambaCry
  applicability) outright: in-range version means a live network-reachable
  RCE candidate; out-of-range closes the chain.
- **Qnet presence check** (`pidin` for io-net/qnet, `/dev/qnet`) — decides
  Chain 4 (UID forgery via Qnet) outright. One command.
- **UID census** across `getpwuid`-visible identities — groundwork for
  Chain 3's "union of unprivileged identities" and for any
  capability-gap analysis.
- Whatever else the revived 4455/8000 channel yields without further
  owner interaction.

Session 10 is already executing this plan. Its findings go to a PR.

## Priority 2 — L2 via devuser: native compile + SSH staging

The key insight unlocked by the merges: **we do not need a working BAR
install path or root to ship native QNX binaries to the device.**

Session 7 proved the pipeline end-to-end:

1. Compile natively against the BBNDK 10.3.1 docker toolchain (`qcc`,
   `gcc_ntoarmv7le`) — proven with `tools/device-probes/paint.c`.
2. Stage the binary over SFTP via the Q28-fixed durable SSH channel.
3. Execute as devuser.

Nothing in that pipeline is gated on root, G1b, or the broken installer
(Q25). The A15 main-line thread can therefore start immediately and run
in parallel with the root campaign, which was previously (wrongly, as it
turns out) assumed to gate everything.

Concrete first milestone: stage a trivially-verifiable native binary via
SFTP, execute as devuser, confirm output over durable SSH. Second
milestone: re-stage the display-probe binary (`paint`) this way, removing
the fragile in-container compile from the display work's critical path.

Blocking gate: none. Ready to begin next session. This is the mission
thread; the root campaign is a background thread, not the goal.

## Priority 3 — Display composition push (gates all graphical L2)

Blocks any GUI flavour of L2 regardless of mechanism (A14/A15/A1b all
draw into a libscreen window eventually).

- **Primary: window-group hunt** — discover navigator-owned window group
  names (slog2/PPS readables), call `screen_join_window_group`, re-test
  pixel composition. Ranked first in note 09.
- Secondary: `SCREEN_INPUT_PROVIDER_CONTEXT` probe (keyboard/touch mapping
  matters to every display mechanism).
- Tertiary: WM-context follow-ups only if the group hunt unblocks.

Read-only exploration at devuser; no ADR needed for probes themselves
(any write-behaviour change on the device still needs ADR signoff).

## Priority 4 — Kernel identity settlement (Q19) — blocked, do not force

Stays gated on root/G1b. The decisive probe (`strings` on
`/proc/boot/procnto*`) is EPERM as devuser, and nothing else in
Priorities 1–3 waits on Q19. Note 10's Chain-2 fork assessment is
suspended until a root window opens; the rest of the chain framework is
live research regardless.

## Explicitly deprioritized (per note 10 §ranking)

- **Chain 1 (DoS-to-race)**: requires crashing device processes; needs an
  explicit ADR and careful design before any execution — not a "cheap"
  probe no matter its paper ratio.
- **Chain 7 (cross-version harvest)**: effort H, worst ratio.
- **On-device UI sideload path (Q25)**: closed as a lever (session 7 +
  PR #13 milestone entry); devuser+SFTP supersedes it.

## Agent assignments (if splitting work across parallel agents)

- Agent A — Priority 1: finish session 10 probes; write findings PR.
- Agent B — Priority 2: first SFTP-staging proof of concept.
- Agent C — Priority 3: window-group hunt from the session-9 findings.

All three lines are compatible with the single-device rule (no fuzzing,
no crash probes, no writes beyond the designed key-transfer path).
