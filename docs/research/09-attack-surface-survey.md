# Research Note 09: Attack Surface Survey — CVEs and Methodologies for devuser→root on the Passport

Date: 2026-12-01
Status: SURVEY + RANKED PLAN (desk research; device checks marked where live-tested)
Context: devuser code exec is proven and durable (session 7/8). Root (G1b)
is closed via bar-deploy (note 07 §9). This note surveys what is publicly
known about QNX/BB10 privilege-escalation surfaces and ranks what applies
to THIS device (Passport SQW100-1, BB10 10.3.3.3216, QNX kernel reported
as 8.0.0, qconnDoor 4455, qconn 8000, sshd OpenSSH 6.2 on 22).

## 1. Published CVE landscape (relevance triage)

Primary sources: cvedetails Blackberry vendor list, OpenCVE QNX product
list, ZDI/secalerts entries, plus the three deep technical sources cited
in §2. CVSS numbers from those listings; wording condensed.

| CVE | Year | Class | Applies to us? |
|---|---|---|---|
| CVE-2014-1468 | 2014 | qconnDoor buffer overflow, pre-auth RCE | Service matches ours (qconnDoor on 4455) but fixed in 10.2; we run 10.3.3.3216. Historically instructive; not directly usable. |
| CVE-2017-3891 | 2017 | Qnet UID forgery / arbitrary node access (CVSS 9.6) | IF Qnet is loaded on the device, this is a root-class lever. Presence UNTESTED — ranked #1 next live check. QNX 6.6.0 named in advisory; our kernel reports 8.0.0, so applicability unknown even if present. |
| CVE-2017-3893 | 2017 | Broken RELRO in QNX 6.6 linker (GOT writable) + LD_DEBUG=imposter bypass | Local memory-corruption facilitator, not a standalone privesc. Relevant only once a memory-corruption bug is found. Kernel-version applicability unknown. |
| CVE-2017-9371 | 2017 | procfs info disclosure → potential address-space access | 6.5.0 SP1 and earlier per advisory; our kernel self-reports 8.0.0 so likely patched, but the bb10-era mapping between "QNX 6.5.0" marketing strings and real kernel identity is murky — see Q19/Q27 history. Worth a /proc probe attempt (devuser currently gets EPERM on /proc/*/as). |
| CVE-2021-32025 | 2021 | Neutrino kernel EoP (SDP 6.4.0–7.0) | Out of stated range (7.0 max), and our kernel string says 8.0.0. Parked. |
| CVE-2019-8998 | 2019 | procfs info disclosure, 6.5.0 SP1 and earlier | Same disposition as 9371. |
| CVE-2025-8090 | 2025 | MsgRegisterEvent() null deref, local DoS | Crash-only, no EoP. Not a lever. |
| CVE-2026-0515 | 2026 | SchedGet() validation → kernel crash | Crash-only. Not a lever. |
| CVE-2026-40272 | 2026 | traceparser .kev OOB write → RCE (ZDI-26-566) | Requires user interaction + a malicious .kev consumed by libtraceparser. Unclear whether BB10 10.3.3 ships libtraceparser in app-reachable form. Research-grade lead only. |
| CVE-2026-25278 | 2026 | TOCTOU race in QNX automotive platform I2C | Different product line (automotive platform). Not BB10. |

Bottom line: NO published CVE is a confirmed, directly usable devuser→root
lever on this exact build. The two live-worthy ones are CVE-2017-3891
(Qnet presence check) and the procfs pair (9371/8998 — cheap to re-probe
given the 6.5/8.0 kernel-string ambiguity). Everything else is context
for exploit development AFTER a memory-corruption primitive is found.

## 2. Methodology corpus (how to hunt, not just what to hunt)

- **MWR Labs, Troopers 2016 — "QNX: 99 Problems but a Microkernel ain't
  one"** (Plaskett et al.). The single most relevant methodology source
  for BB10: syscall fuzzer against the ~85-syscall BB10 kernel;
  io-connect/message-passing attack surface; PPS object attacks
  (including a WebWorks-to-PPS bridge); BB10 firmware unpacking; kernel
  debugging constraints on ARM. Their conclusion: BB10 core OS is fairly
  robust against memory corruption, and debug visibility is the main
  bottleneck for exploit development. Implication for us: invest in
  on-device observability (slog2 dumps, fault logs) BEFORE fuzzing.
- **BlackHat Asia 2018 — "Analyzing & Breaking QNX: Exploit Mitigations
  and PRNGs"** (Wetzels, Abbassi). Maps the QNX local attack surface:
  process/path/memory managers, resource managers, PPS, device drivers,
  filesystems. Key technique: low-priv process + io/interrupt privileges
  ⇒ attach custom ISR running in kernel space (procmgr abilities abuse).
  Also documents QNX 6/7 exploit-mitigation state (ASLR/DEP/NX/RELRO)
  and the LD_DEBUG=imposter RELRO bypass. Implication: enumerate which
  procmgr abilities devuser processes actually hold — a capability
  audit, cheap to do via /proc/self once we have a working read path.
- **Midnight Blue — CVE-2017-3891 writeup** (Qnet). Thesis: Qnet's
  absence of authentication makes UID forgery possible network-wide;
  mere presence of Qnet constitutes a security break. Implication:
  determine whether Qnet is enabled on this device (pidin / /dev/qnet).
  If present, study the exact SDP versions Midnight Blue tested vs ours.
- **PlayBook-era research** (slideshare "BlackBerry PlayBook security"):
  PPS as the crown-jewel IPC; firmware/pdebug legacy paths; notes that
  third-party apps could not touch /pps/services or /pps/system in
  production. Matches our live census (PPS write paths denied to
  devuser).

## 3. Live-tested surface status on THIS device (as of 2026-12-01)

- setuid binaries: NONE found in /bin /sbin /usr/bin /usr/sbin /var/etc
  (partial census; four setgid network-diagnostic relics only). The
  classic QNX setuid-privesc path appears absent. Full-FS rescan queued.
- qconn (8000): launcher service only, NUM_SRVCS=1 (session 7). Runs
  as devuser (session 6 correction). Not a root lever by itself.
- qconnDoor (4455): deploy client verbs work (listInstalledApps,
  listDeviceInfo, install→failure 881). Non-client verbs unexplored —
  assigned to the parallel agent's protocol work.
- PPS: system/development and services/firstlaunch dirs EPERM for
  devuser; census of 136 objects captured in session 8 recon.
- Display: screen API granted to devuser (context/window/buffers/
  real framebuffer pointer), pixels not composited; WM context EPERM.
  See session 9 live log.
- Qnet: NOT YET CHECKED. One pidin command. Highest-value unknown.
- procfs (/proc/*/as): EPERM for devuser (session 6). The 9371/8998
  classes would need a bypass; no known one.

## 4. Ranked plan (next experiments, cheapest-first)

1. **Qnet presence check** — one pidin command + ls /dev/qnet. If
   present: map against CVE-2017-3891 affected versions; if absent:
   close the question permanently. Decision value high, cost trivial.
2. **Window-group hunt** (display option a) — discover navigator-owned
   group names from readable PPS/slog2 strings; join via
   screen_join_window_group; repaint test. If pixels show, devuser
   display path is real and L2 display server becomes buildable
   without root.
3. **Input-provider context probe** — SCREEN_INPUT_PROVIDER_CONTEXT
   and SCREEN_INPUT_MANAGER_CONTEXT attempts; documents the exact
   devuser ability boundary for input, complementing §3 display data.
4. **procmgr ability audit** — via /proc/self/abilities or equivalent
   read; if the interrupt-attach ability is present (BlackHat Asia 18
   technique), that's a theoretical kernel-space code path from
   devuser. Expect absent; cheap to falsify.
5. **Full-FS setuid rescan** — complete the interrupted census
   (background tool ready; needs device window).
6. **Parallel-agent handed items**: qconnDoor 4455 non-client verb
   enumeration; installer parser pre-analysis (bar-format handling in
   the elevated install path — file-format fuzz targets: MANIFEST.MF,
   payload zip entries, symlinks, long names).
7. **Parked**: kernel syscall fuzzing (needs better observability and
   an owner-approved crash-tolerance window; single-device rule makes
   destructive kernel testing unwise), .kev/traceparser path, .bar
   parser fuzzing (same crash-tolerance concern).

## 5. Honest expected-value statement

The published-CVE well is dry for direct use on this build. The
plausible paths to root, in order of expected value: (1) 4455 protocol
surface (parallel agent, in progress), (2) Qnet if present,
(3) unknown memory-corruption in the elevated installer or qconnDoor
(parser fuzzing — crash-risk constrained by single-device rule),
(4) procmgr abilities abuse if the audit surprises us. Meanwhile the
devuser track (display groups, persistence, daemons) delivers project
value regardless of whether root ever arrives.

---

## 6. ADDENDUM (2026-12-01): reconciliation with note 08 (parallel agent)

A parallel agent produced docs/research/08-cve-leverage-survey.md covering
the same territory from the OPPOSITE kernel-identity reading. Points of
agreement and divergence:

**Agreement (high confidence, both notes):**
- Published CVE corpus is thin; no confirmed direct devuser→root lever
  for THIS build in the public record.
- CVE-2014-1468 (qconnDoor overflow) fixed in our build's ancestry; not
  directly usable but defines the bug class to hunt in the 4455 protocol
  work.
- MWR Troopers deck is the canonical methodology source (their copy:
  2014 edition; my copy: 2016 edition; both document syscall fuzzing +
  messaging/PPS attacks; the 2014 deck additionally claims "2 exploitable
  kernel bugs" and an arbitrary kernel r/w primitive for QNX 6.5).

**Divergence — kernel identity (Q19) is now the decisive question:**
- Note 08 assumes the "QNX 6.5.0" qconn-spawned `uname` reading is TRUE,
  making CVE-2021-32025 (kernel EoP, SDP 6.4.0-7.0) the top G1b lead and
  CVE-2021-22156 (BadAlloc calloc overflow, ≤6.5.0 SP1) a strong
  supporting primitive.
- This note weighs the "8.0.0" reading (three independent sources:
  qconn Info, pidin, devuser SSH uname) as the real kernel version, with
  6.5.0 possibly a compat string or a different-binary artifact.
- Note 08's strongest counterargument: the qconn Metasploit module
  (EDB-21520) was authored for QNX 6.5.0 and works against our device's
  launcher semantics, and the frozen-2018 argument means ANY
  pre-2018-discovered bug is unpatched regardless of version-string
  labeling.

**Ledger additions note 08 contributes that this note lacked:**
- CVE-2021-32024 (BMP codec RCE, 6.4-7.1) — high value if any elevated
  process parses images from user-writable paths.
- CVE-2020-6932 (slinger httpd, CVSS 10, file read + RCE) — needs only a
  presence check.
- CVE-2013-2687 (Phrelay/Phditto port 4868 stack overflow) — needs only
  a presence check.
- Samba family (CVE-2017-7494 SambaCry et al.) — SMB already answers on
  our device (bb_backup.py works); a version banner costs one packet.
- CVE-2017-3891/3892/9369 as exploit-enablement (PRNG/loader-env), not
  standalone.

**Unified ranked live-experiment queue (merging both notes):**
1. KERNEL IDENTITY SETTLEMENT (Q19): repeated uname from multiple
   spawned contexts; qnxosinfo/kerminfo reads; compare binary
   timestamps of /proc/boot. EVERYTHING in the CVE plan hinges here.
   Zero risk, minutes.
2. Qnet presence (pidin/io-net modules; /dev/qnet).
3. Samba version banner via existing SMB tooling.
4. Listener inventory (sin/pidin/netstat-equivalent) — decides slinger
   and Phrelay presence in one sweep.
5. BMP-parser surface inventory (who parses BMPs: thumbnailer? home
   screen background renderer?).
6. Display window-group hunt (independent track, per proposal PR #9).
7. 4455 protocol verbs (parallel agent owns).
8. THEN choose the memory-corruption target by what 1-5 reveal;
   syscall-fuzzer work only with owner-approved crash staging.
