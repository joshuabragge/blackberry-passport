# Research Note 17: Q36 window-group display probe — ANSWERED NEGATIVE (renumbered from note 16 / Q35 after the PR #22 collision; joined groups not composited)

Date: 2026-12-04 (session 15)
Author: Lumo (agent), owner observing device glass in real time
Methodology: playbook v2 (note opened post-hoc mid-session; decisive
observation declared at pass 5 — recorded honestly as a T2 deviation).
Raw: docs/research/raw/q35-paint-logs-2026-12-04.txt

## Decisive observation

Measurement: `paint_own` clean isolated run — context, window, OWN
window-group create + join, buffers (real framebuffer), magenta fill,
post, VISIBLE=1, flush — held 40 s on glass with the owner watching.

Interpretation table (declared before the run):
- magenta visible -> Q36 POSITIVE: devuser gets composited pixels;
  L2 display server buildable without root.
- nothing visible -> Q36 NEGATIVE: the compositor requires navigator
  app-framework registration, not merely group membership. Join
  avenue closes; next rung is navigator/BPS registration or another
  composition route.

Result: **NOTHING VISIBLE — owner confirmed twice (pass-5 window and
the pass-7 clean 40 s hold). Q36 ANSWERED NEGATIVE.**

## What IS proven (all rc=0, reproducible across passes 2-7)

1. devuser screen API is fully granted: context, window creation,
   1440x1440 RGBA8888 buffers at real framebuffer addresses (STRIDE
   5760, PTR 0x28a28000/0x28b44000 across runs), fill, post, VISIBLE.
2. `screen_create_window_group` + `screen_join_window_group` BOTH
   succeed for devuser — own group AND foreign navigator group
   (`sys.settings.gYABgFXZghhSmuJ6oBTACT1DwpQ`, discovered via
   /pps/services/navigator/state `curr_window` field; rundata objects
   confirm the `sys.<appid>.<token>` naming scheme).
3. Buffers succeed after a single join (pass 5/7); double-join of the
   same window returns EBUSY (pass 6, our own duplicate-block bug,
   now understood).

## Conclusion

Window-group membership does NOT gate composition on BB10. The
compositor ignores windows (joined or bare) that lack navigator
app-framework registration. Session 9's boundary is thereby SHARPENED:
it is not "devuser lacks the group"; it is "devuser lacks
registration in the navigator's window chain."

## Next rung (ranked, for the owner)

1. Navigator/BPS registration probe: subscribe to navigator events /
   attempt window registration as devuser (no launch involved).
2. PPS write probe to /pps/services/navigator (state object is
   devuser-READABLE; writability untested — one open() call answers).
3. Screen `SCREEN_INPUT_PROVIDER_CONTEXT` probe (input side of Tier B).
4. Park: display; continue headless Tier-B (terminal userland) which
   does not need the compositor.

## Traps registered this session (playbook candidates)

- **Heredoc-patch corruption trap**: five patch-script attempts
  silently failed or corrupted the C file (nested quoting); the pass-1
  SIGSEGV was OUR bug (join before create, uninitialized handle), not
  a device denial. Withdrawn hypothesis recorded. Lesson: write probe
  source files whole, never patch them via nested shell escapes.
- **stale-errno trap**: QNX strerror shows stale errno when rc=0
  ("ok (errno 3)"); rc is the sole truth.
- **Self-confirming-ladder trap**: passes 2-4 interleaved foreign-join,
  own-group and bare paths on ONE window, so "buffers work" evidence
  was confounded until isolation. One variable per run.
