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
