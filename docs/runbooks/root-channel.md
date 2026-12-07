# Runbook: the root channel (one command now)

Implements note 35 §3, persisted after the session-39 lesson (the
channel died twice mid-session; the manual ritual cost real time).

**Tool: `tools/root_channel.sh`** (untracked in tools/ with the other
device binaries; this runbook is the tracked documentation).

## Usage
    tools/root_channel.sh status           # health report: ports + tool state
    tools/root_channel.sh up               # idempotent bring-up, 3 attempts
    tools/root_channel.sh exec "ls /base"  # one root command via qconn→u_root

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
  time; raw-disk probes remain banned (destabilize the service stack).

Verified 2026-12-07: script deployed live; correctly diagnosed a real
zombie state (4455 answers, 8000 refuses) and printed the exact owner
action. It also successfully suppressed the stale-tool race by killing
prior connect instances before each attempt.
