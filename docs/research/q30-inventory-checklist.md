# Q30 Inventory Checklist — read-only recon from the devuser SSH channel

Companion to: research note 08 (A17) and open-question Q30
Status: **NOT EXECUTED** — plan only. This file becomes the record when the
probes run; do not tick anything before raw output is captured.

Purpose: one or two SSH sessions (existing durable devuser publickey channel,
session 7) collect the device-side facts that decide which surveyed CVEs are
live vs nominal. Everything here is READ-ONLY: no writes, no service starts,
no fuzzing, no installs, no crash-risk probes.

Method: run `tools/ssh_key_login.py` with `--cmd` per segment. Prefer one
merged command per segment so the device sees at most a couple of
connections. Paste RAW output verbatim into `q30-raw-YYYY-MM-DD.txt` (next to
this file), then tick the box and write a one-line verdict here. Kill-switch
at any point: Ctrl-C — nothing here holds device state.

Plan constraint: if a command is unavailable or a path unreadable as devuser,
record exactly that (absence of evidence is the datum); do not retry
destructively or escalate.

## Segment A — CVE applicability inventory (A17 gating)

- [ ] **A1. Kernel identity.** `uname -a` from the SSH shell (third
      independent reading), plus devuser-readable peeks at kernel-related
      paths (`ls /proc/boot/ | head`, timestamps of procnto if listed).
      Compare against the qconn-spawned 6.5.0 and shell 8.0.0 readings
      (Q19 residue). TARGET: reconcile the readings; NO new claims without
      raw output.
- [ ] **A2. Listener/process table.** `pidin` / `pidin info` / `sin` /
      `sockinfo` — whichever answers as devuser; capture the full PID +
      name + socket listing. TARGET: presence/absence of slinger httpd,
      phrelay (:4868), and a definitive inventory of every listening port
      (4455/8000/22/445/9000/1111 expected from session notes).
- [ ] **A3. Samba version.** SMB negotiate response via existing impacket
      tooling (`tools/bb_backup.py` already speaks to it — server string is
      in the negotiate), or `strings` on the Samba binaries if devuser-
      readable. TARGET: exact version string → decides CVE-2017-7494
      (SambaCry: affected 3.5.0 through <4.6.4/4.5.10/4.4.14) and
      CVE-2012-0870-era lineage.
- [ ] **A4. BMP parser exposure (CVE-2021-32024).** Read-only: `ls`/`find`
      for image codec libs in devuser-readable dirs (e.g. /usr/lib, /usr/hwc,
      app framework dirs if reachable); list candidates WITHOUT feeding
      anything a file. TARGET: whether any daemon/service (vs sandboxed app
      processes only) appears to parse images from user-writable paths.
- [ ] **A5. Friendly-channel versions** (record-only, no action): capture
      the sshd banner again into the raw file for the Tier-4 table
      (OpenSSH_6.2 / OpenSSL 1.0.2g already known; confirm unchanged).

## Segment B — Tier-1 support facts

- [ ] **B1. `uname` binary provenance** (feeds Q19 reconciliation): on the
      SSH shell, `which uname` / `type uname`, `ls -la` on the resolved
      binary, and if readable, `strings` for a version marker; compare with
      the qconn-spawned shell's PATH resolution if obtainable from session
      logs. TARGET: explain 6.5.0 vs 8.0.0 as binary/source difference, if
      that is what the output shows.
- [ ] **B2. Abilities hardening presence** (read-only only): `ls
      /proc/boot/` for `procmgr_ability`-era artifacts is NOT a sufficient
      probe — do not conclude hardening presence from filenames alone.
      Record what is observably present; any real conclusion waits for the
      root gate (Q6) and its own ADR. TARGET: note the absence/presence of
      ability-related symbols in devuser-readable strings output ONLY.
- [ ] **B3. Samba share map** (CVE-2017-7494 preconditions): list the
      shares visible via existing SMB tooling and their read/write state AS
      SEEN BY THE EXISTING CREDENTIALS; `ls` the export roots. Do not
      create, modify, or upload anything. TARGET: is there any writable
      share at all (needed but not sufficient for SambaCry; the named-pipe
      path also must exist).
- [ ] **B4. Load-address spot-check** (informational, read-only): two
      `pidin info` snapshots seconds apart; note whether addresses are
      identical (no ASLR hint) or vary. Single data point only; label as
      hint, not conclusion. NO deliberate crash/mapping probes here.

## After collection (post-session bookkeeping, in-repo)

1. Update this file with ticks + verdicts; commit the raw file alongside it.
2. Close or narrow Q30 in `docs/open-questions.md` with pointers to raw
   output.
3. Update note 08 tier tables with live/nominal verdicts per lead.
4. Update the avenue catalogue A17 status line
   (RESEARCH READY → READY TO PLAN / BLOCKED, as facts dictate).
5. Journal entry in `docs/journal/2026-11.md`.
6. PR with all of the above (backup files and raw dumps that contain
   personal data stay OUT of the repo per the backup-file convention).

## Pre-flight (before the first session)

- [ ] Device Wi-Fi reachable (ping the device IP), dev mode ON, mass
      storage OFF, no keep-alive connect session needed (SSH is durable
      since session 7).
- [ ] Source `. tools/env.sh`-equivalent paths only as runbooks specify;
      `tools/ssh_key_login.py` takes `<ip> <user> <keyfile>`.
- [ ] Owner on hand for the interactive go/no-go (per the step-by-step
      live-session convention).
