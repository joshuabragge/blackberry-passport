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
