# Runbook: the root channel (one command now)

Implements note 35 §3, persisted after the session-39 lesson. Updated
session 41: exec lane corrected (see "the two lanes").

**Tool: `tools/root_channel.sh`** (untracked in tools/ with the other
device binaries; this runbook is the tracked documentation).

## Usage
    tools/root_channel.sh status           # health report: ports + tool state
    tools/root_channel.sh up               # idempotent bring-up, 3 attempts
    tools/root_channel.sh exec CMD...      # one-shot command (devuser lane)

## The two lanes (critical, learned session 41)

- **`exec` lane = qconn one-shot as DEVUSER** via
  tools/qconn_shell.py (start/flags run BIN x ARGS). World-readable
  files only; root-owned/ACL'd paths return a clean "Permission
  denied". Safe and repeatable; one command per connection.
- **root lane = u_root interactive ksh** (tools/root_exec.py pattern:
  start/flags run /base/bin/u_root x /bin/ksh). ROOT reads/writes go
  through here: SLOW-TYPED input (chars drop otherwise), one session
  at a time, don't burn the slot on throwaway probes.
- FAILURE MODE RECORDED: routing exec through root_exec.py delivered
  no command (bare ksh prompt). exec now routes through qconn_shell.py.

## Standing facts encoded in the script (change only with a new note)
- Dev mode ON, charging mode off, USB mass storage off (dev-mode OFF was
  the root cause behind all historic "Socket disconnected" failures).
- beta4 connect launched detached: nohup, stdin < /dev/zero (EOF-kill
  was the old failure mode), success judged by ports 22/8000 opening —
  the first "Socket disconnected." in the log is a NORMAL handshake
  artifact, not a verdict.
- Recovery ladder: status → up (3 attempts) → still dead means the known
  device-side zombie → OWNER ACTION: power-cycle the phone (~10s hold),
  verify dev mode ON, rerun `up`.
- Single-session-slot rule still applies: one qconn/4455 session at a
  time; raw-disk probes remain banned for the devuser lane (cleanly
  refused by ACL; root lane reads only, never writes raw).

## Verified states (2026-12-07)
- Zombie diagnosed by script (4455 answers, 8000 refuses) → owner
  power-cycle → `up` restored in 12s, first attempt.
- exec lane live-verified: /etc/os.version = 10.3.3.3216 read cleanly.
- devuser lane denials are clean (no service-stack destabilization).
