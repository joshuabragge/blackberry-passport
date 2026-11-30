# Linux-from-devuser Sketch (Tier A/B/C) and Next-Step Plan

Date: 2026-11-30
Author: Lumo (agent), reviewed live with the owner
Status: DRAFT ROADMAP DOC — for owner decision on sequencing
Stacked on: PR #7 results (note 07); session 8 recon branch.
Repo convention: proposals/ holds candidate roadmap material.

## 0. Purpose

The project's G1b (root) avenue via bar-deploy was closed by PR #7
research (failure 881 "no debug token found", tokens unobtainable
offline). This document sketches what the Linux-port goal actually
requires from a privilege standpoint, splits the remaining work into
tiers, and proposes the next concrete moves.

---

## 1. Proven-this-session capability set (devuser, live-verified)

Every item below was executed today (2026-11-30) and is repeatable.

- Durable publickey SSH as devuser (QNX 8.0.0 sshd, :22) — the
  project's primary channel; no keep-alive needed.
- SFTP works through the same transport — clean bidirectional file
  transfer (paramiko SFTPClient).
- Uploaded freshly-built QNX ARM ELF binaries execute from /tmp
  (both statically and dynamically linked) — pathtrust does NOT
  block /tmp for devuser.
- In-container qcc cross-compilation (BBNDK 10.3.1.12 docker image,
  OrbStack-emulated) produces binaries the device runs unchanged.
- Recon verbs (blackberry-deploy listInstalledApps/listDeviceInfo)
  for inventories when needed.

**In plain terms: we have a complete build-and-run pipeline for
arbitrary native QNX userspace programs, with no privilege beyond
devuser required for the code itself.**

---

## 2. The three tiers, honestly separated

### Tier A — devuser userland (AVAILABLE NOW)

What it is: compiled binaries placed in /tmp (or the devuser home),
run over SSH; each invocation starts a process, does its job, exits.
What we could build with it:
- Diagnostics, benchmarks, system probes (battery, CPU, sensors).
- Data movers: rsync-like agents, backup/exfil of devuser-readable
  data.
- Long-running daemons bound to unprivileged ports (surviving SSH
  disconnect if nohup'd, but not a reboot).
Limits: nothing persists across reboot (though /accounts/devuser IS
writable and persistent); no kernel access; no writing to /apps or
system paths; no installing "software" in the BB10 sense; no access
to hardware devices devuser can't open.

### Tier B — persistent execution environment (GAP, partly solvable)

The jump from Tier A to an environment a user could actually sit in:

- Persistent storage for our tools: devuser home is persistent and
  writable — binaries CAN survive reboot there (place them outside
  /tmp). TODO-verify: does pathtrust allow exec from
  /accounts/devuser? (/bin copies ran; fresh uploads to /tmp ran;
  home-dir exec untested.)
- Autostart: no known mechanism for devuser-owned init hooks.
  Candidates to investigate: crontab (unlikely present),
  PPS-published launch triggers (needs the right PPS perms),
  piggybacking on dev-mode's own startup (the 4455 daemon starts
  each dev session). UNPROVEN, ranked low-medium.
- Display/input: the L2 acceptance test wants Linux apps usable on
  the 1440x1440 screen. Whether libscreen/screen service is
  reachable from devuser is UNKNOWN. This is the single biggest
  open question for Tier B, and it is testable TODAY with a Tier-A
  probe binary that calls screen_create_context(). If yes: Phase 1
  display server does not need root at all.

### Tier C — actual root (STILL CLOSED)

Unchanged from PR #7 conclusions: no software-only root lever within
reach (bar token gate dead; qconn launcher is devuser; no sud.cfg;
no /var/rootdata). Root would unlock kexec / kernel-module paths
(L3 ambitions), but Tier B might carry the L2 goal without it.

---

## 3. What makes sense next (recommended order)

1. **Display probe (cheap, potentially roadmap-changing)**: build
   and run a Tier-A binary that calls screen_create_context() /
   screen_create_window() and reports what happens. If devuser can
   talk to the screen service, Phase 1's display server is
   buildable without root. Decision value: enormous. Effort: an
   afternoon with the BBNDK image.
2. **Home-dir persistence + exec probe**: upload a binary to
   /accounts/devuser, exec it, reboot (owner action), re-test.
   Cheap; unblocks durable tooling.
3. **Network daemon probe**: run a small HTTP server on an
   unprivileged port from a nohup'd Tier-A binary; verify the Mac
   can reach it; verify survival across SSH reconnects. Gives a
   generic channel independent of sshd.
4. **Input probe (follow-on to 1)**: if screen works, attempt
   navigator/BPS event subscription for keyboard/touch as devuser.
5. **Deferred**: kernel-recon items that need root (partition
   write, mmc access for kexec loading) stay parked until a G1b
   lever appears.

Pattern: Tier A probes decide Tier B scope with tiny, reversible,
owner-consented experiments. Root stays parked unless the
deploy-service parsing surface (the one residual bar-space lead) or
a future community primitive changes the picture.

---

## 4. Honest assessment against the project goals

- "Linux on the Passport" strictly interpreted (a Linux kernel
  running) remains root-gated (kexec needs root; no other path).
  No change.
- "A usable Linux-like userland on the Passport" — the actual L2
  acceptance test wording — may be achievable entirely from Tier
  A/B if the screen-service probe succeeds. The critical-path
  dependency was never root; it was the unknown of whether the
  display/input stack is reachable unprivileged. We can now test
  that directly.
- Worst case: if screen/BPS are blocked for devuser, Tier B stalls
  on display, and the project either waits for a G1b lever or
  pivots to headless uses (terminal-over-SSH with a real
  cross-compiled userland: busybox, micropython, an editor) — a
  genuine but smaller goal, achievable today.

Decision requested from owner: run probes 1-3 in order, park root
hunting, or counter-propose.
