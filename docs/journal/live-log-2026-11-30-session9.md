# Live Log: Session 9 — 2026-11-30/12-01 (display probe; CVE/methodology brainstorm; avenue decisions)

Crash-recovery log. Companion to the display-probe PR and
docs/research/note-09-attack-surface-survey.md.

## CHECKPOINT 1 — display probe ladder (devuser, over SSH+SFTP)

Environment: BBNDK 10.3.1.12 docker image (accupara/bbndk), qcc
gcc_ntoarmv7le, tool: tools/device-probes/paint.c. Executed as
devuser via durable SSH channel.

Ladder results:
- screen_create_context(SCREEN_APPLICATION_CONTEXT): GRANTED (rc=0)
- screen_create_window: GRANTED
- SCREEN_PROPERTY_BUFFER_SIZE 1440x1440 + create_window_buffers(2):
  GRANTED
- RENDER_BUFFERS -> STRIDE=5760 (1440*4, correct for RGBA8888),
  POINTER=0x28f8b000 (real mapped framebuffer memory): GRANTED
- magenta fill + screen_post_window + VISIBLE=1: rc=0 all steps
- **PIXELS ON GLASS: NO.** Owner confirmed visually (2 runs).
- screen_create_context(SCREEN_WINDOW_MANAGER_CONTEXT): **DENIED
  (EPERM)** — devuser cannot become the compositor.

Interpretation: the screen service accepts devuser sessions and maps
framebuffer memory, but composition/visibility is gated by the BB10
app-framework chain (window groups owned by navigator; bare windows
are not composited). Display is PARTIALLY reachable: API yes, pixels
no (yet). WM-context door explicitly closed at devuser.

Exec-channel operational notes:
- `nohup` does not exist on device; use plain `cmd > log 2>&1 &`.
- exec-channel output suppression on long-running cmds: log to
  device-side file and cat it back in a second invocation.
- QNX 4.6.3 cc1 requires copying sources into the container FS
  (can't compile from a read-only mount); cp then compile.

## CHECKPOINT 2 — committed probes + session-9 log open

tools/device-probes/paint.c (+ wm_probe one-off source inlined in
docker runs; keep device-probes/ as the canonical home going
forward).

## NEXT (decided in session 9)

See note 09: ranked attack-surface survey; then group-name hunt
(option a) as the next live experiment; 4455 client-side surface
analysis handed to the parallel agent with our findings.

## CHECKPOINT 3 — setuid census (partial; FS walk interrupted by device sleep)

Partial results before the session dropped (dirs scanned: /bin,
/sbin, /usr/bin, /usr/sbin, /var/etc):
- /usr/bin/ping: setgid 0o275
- /usr/bin/ping6: setgid 0o275
- /usr/bin/traceroute: setgid 0o275
- /usr/bin/traceroute6: setgid 0o275
- NO setuid root binaries found in any scanned dir.
Interpretation: classic QNX setuid-privesc surface appears ABSENT
(devuser -> root via suid gadget is not a lever here). The four
setgid-dialup-ish binaries are likely relics, not privesc vectors.
Tooling: tools/device-probes/setuid_scan.py (SFTP walker; needed
QNX st_mode masking fixes; full-FS scan version exists but the
auth failed once SSH dropped, rerun pending when device window
returns).

## CHECKPOINT 4 — device session dropped mid-survey

- SSH 22: connection refused. Port 8000: closed. Ping OK (RTT rose
  to 72-140 ms), 4455: OPEN.
- Pattern consistent with prior runbooks: device sleep/dev-mode
  expiry killed the sshd + qconn channels; 4455 daemon still answers.
- Recovery per runbook requires bb10mt connect (owner interaction or
  the documented keep-alive relaunch). NOT attempted autonomously
  beyond checking state; parked until owner returns or next window.

## CHECKPOINT 5 — CVE/methodology research recorded (note 09)

Attack-surface survey drafted in
docs/research/09-attack-surface-survey.md. Highlights:
- BB10/QNX published CVE corpus is thin; kernel CVEs mostly out of
  range for kernel 8.0.0 (most published bugs target 6.x/7.0 SDP).
- Methodology sources: MWR Troopers "99 Problems But a Microkernel
  Ain't One" (syscall fuzzer, messaging/PPS attacks, BB10-specific),
  BlackHat Asia 2018 "Analyzing & Breaking QNX" (RELRO break
  CVE-2017-3893, LD_DEBUG=imposter local bypass, exploit mitigations
  state), Midnight Blue CVE-2017-3891 (Qnet UID forgery; Qnet
  presence = severe).
- Local surface classes for devuser on THIS device: (1) setuid
  binaries — census says none exist; (2) Qnet — untested on-device,
  high-value check; (3) procmgr abilities abuse (interrupt attach,
  custom ISRs in kernel space) per BlackHat talk; (4) qconnDoor 4455
  service verbs beyond deploy client vocabulary (parallel agent's
  thrust); (5) deploy service installer parsing (elevated-writer);
  (6) PPS write paths (denied for devuser in current census but
  read-only census incomplete).
- Historical reminder: CVE-2014-1468 qconnDoor buffer overflow =>
  pre-10.2 devices; ours (10.3.3.3216) is past that fix, but the
  service class has a memory-corruption history worth respecting.

## STATUS

Awaiting device window. Highest-value next live experiments, ranked:
1. Qnet presence check (pidin for io-net/qnet; /dev/qnet existence)
   — one command; CVE-2017-3891 would be a genuine root-class lever
   if Qnet is loaded.
2. Window-group hunt (option a from display probe): find navigator
   group names via slog2/PPS readables; screen_join_window_group();
   retest pixels.
3. Input-provider context probe (SCREEN_INPUT_PROVIDER_CONTEXT).
4. Full-FS setuid rescan (background tool is ready).
