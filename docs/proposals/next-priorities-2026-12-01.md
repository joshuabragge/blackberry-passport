# Proposal: Next Priority Queue — 2026-12-01

Decisions ranked and committed for the next period of work. This supersedes
the "Next steps" tail of `docs/proposals/linux-from-devuser-tiers.md`
(formed pre-merge; picked up in PR #9's base and refined through PR #13).

Basis: research notes 08–10, session 9 live log, session 10 findings
(PR #14: Q32), post-merge `main`.

## Priority 1 — Free Intel Sweep (session 10, in flight)

Expected sessions to completion: 1. These gate whole chains in note 10's
framework, so they are unconditionally first — no chain ranking survives
contact with these facts. All are read-only probes over the existing
revived channels; none is destructive.

- **Samba banner capture** (Q30 item b) — decides Chain 5 (SambaCry
  applicability) outright: in-range version means a live network-reachable
  RCE candidate; out-of-range closes the chain.
  **NOT free — owner-gated, and currently presence-blocked.** Note 10 §8
  records the owner-toggle requirement, and session 10 (PR #14, Q32)
  sharpened it: with Wi-Fi Sharing verifiably ON, 445/139 still refused
  every probe. First discriminator is a one-second owner toggle (USB MSC
  OFF → re-probe 445/139, Q32 hypothesis a). Until that runs, no banner.
  An assigned agent must NOT burn a session chasing the version string
  while the listener itself is absent.
- **Qnet presence check** — decides Chain 4 (UID forgery via Qnet)
  outright if answerable. One command from a context that can see it.
  Caveat (session 10, PR #14): devuser `pidin` and `/dev/qnet` reads hit
  the empty-output ceiling — empty output is ambiguous between "absent"
  and "unreadable", so a devuser-only result is recorded as INCONCLUSIVE,
  not as absence. If the Q32 discriminator or any other session gets a
  privileged-context read, close this there.
- **UID census** across `getpwuid`-visible identities — groundwork for
  Chain 3's "union of unprivileged identities" and for any
  capability-gap analysis. Read-only; genuinely free.
- Whatever else the revived 4455/8000 channel yields without further
  owner interaction beyond the Q32 toggle (session 10's revive runbook
  makes the channel itself routine).

Session 10 already executed part of this sweep; its findings are in
PR #14. Remaining items go to the next device window.

## Priority 2 — L2 via devuser: native compile + SSH staging

The key insight unlocked by the merges: **we do not need a working BAR
install path or root to ship native QNX binaries to the device.**

Proven end-to-end in session 7 (live log CHECKPOINT 8,
`docs/journal/live-log-2026-11-30-session7.md`; cross-compile in the
BBNDK container → SFTP upload → on-device exec with a fresh binary,
`/tmp/probe_up`, `UPLOAD_EXEC_PROBE_OK`, rc=0; dynamic linking works;
`paint.c` compile proven in the same session):

1. Compile natively against the BBNDK 10.3.1 docker toolchain (`qcc`,
   `gcc_ntoarmv7le`).
2. Stage the binary over SFTP via the durable publickey SSH channel
   (Q28 SOLVED, session 7; root cause and fix in the ledger entry and
   `tools/ssh_key_login.py`).
3. Execute as devuser.

Nothing in that pipeline is gated on root, G1b, or the broken installer
(Q25). The A15 main-line thread can therefore start immediately and run
in parallel with the root campaign, which was previously (wrongly, as it
turns out) assumed to gate everything.

Concrete first milestone: stage a trivially-verifiable native binary via
SFTP, execute as devuser, confirm output over durable SSH (session 7
checkpoint 8 already demonstrated this once; the milestone re-proves it
as a routinized procedure). Second milestone: re-stage the display-probe
binary (`paint`) this way, removing the fragile in-container compile
from the display work's critical path.

Blocking gate: none. Ready to begin next session.

**Mission-thread decision (owner sign-off recorded in PR #15
disposition, 2026-12-01):** L2-via-devuser is promoted to the mission
thread; the root campaign continues as a background thread, not as the
goal. Basis: the tiers doc's honest-assessment section already argued the
critical-path dependency was never root — only the display/input reachability
unknown. The owner's merge directive on this PR constitutes the recorded
decision (same treatment as an A18-c line); any future reversal is an
owner call, not an agent call.

## Priority 3 — Display composition push (gates all graphical L2)

Blocks any GUI flavour of L2 regardless of mechanism (A14/A15/A1b all
draw into a libscreen window eventually).

- **Primary: window-group hunt** — discover navigator-owned window group
  names (slog2/PPS readables), call `screen_join_window_group`, re-test
  pixel composition. Ranked first among display options in note 09 §4
  (item 2 overall, behind the Qnet check) and top display experiment in
  the session-9 ranked list.
- Secondary: `SCREEN_INPUT_PROVIDER_CONTEXT` probe (keyboard/touch mapping
  matters to every display mechanism).
- Tertiary: WM-context follow-ups only if the group hunt unblocks.

**Exit criteria (success vs. recorded-absence):** success = a joined
window group name that composites test pixels (observable repaint);
absence = exhaustive sweep of readable slog2/PPS sources finds no
navigator-owned group name joinable by devuser, and
`screen_join_window_group` fails on every candidate — in which case the
recorded absence IS the finding (per note 10 §4's identity-sweep ethos),
it closes this line for devuser, and display work parks until a root
window or another composition mechanism appears.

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

- Agent A — Priority 1 remainder: Qnet check via whatever context can
  answer it (or record inconclusiveness); findings PR.
- Agent B — Priority 2: SFTP-staging proof of concept, routinized.
- Agent C — Priority 3: window-group hunt from the session-9 findings,
  against the exit criteria above.

**Device-access serialization (added per PR #15 review):** the
single-device rule prohibits destruction; it says nothing about
contention. Three agents over one sshd is a schedule hazard, not a
schedule. Rules:

- One **device-session owner at a time**; the active session claims
  ownership in its session log / live log header, and other agents
  operate desk-only until the owner releases it.
- Any **device-state change** (dev-mode toggle, MSC toggle, file-sharing
  toggle, keep-alive session churn) is announced to other agents first
  and pauses their in-flight device assumptions until reconciled.
- Channel conflicts (e.g. session-10's 4455 single-session-slot
  collision, Q26) are the concrete precedent for why.

With those rules, the three lines are compatible with the single-device
rule (no fuzzing, no crash probes, no writes beyond the designed
key-transfer path).
