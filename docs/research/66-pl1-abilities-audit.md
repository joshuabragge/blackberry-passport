# Note 66 — PL1 abilities audit (ADR-0016 gate)

**Session:** 66 · **Branch:** `sessions/session-66-pl1-abilities-audit` · **Base:** main @ `74bd086` (full #80–#84 stack landed)

## Goal

Answer ADR-0016's gate question with measurements, not inference: **what can a
uid-0 process on this build DO that requires elevated privilege?** The exec-gate
war is over (pathtrust mapped, whitelist primitive proven); the remaining
question for kernel takeover is which privileged operations are permitted to
uid 0 and which are fenced.

## STOPPING CONDITIONS — declared before first device touch

This session is bounded by these pre-written terminals:

1. **Census bounds.** One probe binary, fixed question set (list below). If a
   probe category returns "denied by an unrecognized mechanism" (neither plain
   EPERM-from-ability nor success), we record it and MOVE ON — max one follow-up
   decode per category, then the category is closed as `fenced (mechanism
   unnamed)`.
2. **Question set (fixed now, not grown later):**
   - Q1 `ThreadCtl(_NTO_TCTL_IO)` — the classic PL1/Io ability gate
   - Q2 `mmap(..., MAP_PHYS|MAP_PRIVATE, ...)` — physical memory mapping
   - Q3 `open("/dev/mem"|"/dev/shmem/mem")` — physmem device access
   - Q4 `InterruptAttach`/`InterruptAttachEvent` + immediate `InterruptDetach`
     on a benign IRQ — interrupt capability
   - Q5 `seteuid()/setuid()` from root to 100891000 and back — SETUID ability
   - Q6 `kill()` of a foreign-uid process — KILL ability (only if a safe target
     exists we own; else skip, do not hunt)
   - Q7 `procmgr_ability()` exact call form from the BBNDK header (the Round-6
     EINVAL was a wrong call signature, likely — retest with the header's form)
   - Q8 `ThreadCtl(_NTO_TCTL_IO_PRIV)` if it exists in this header set
3. **Device mutations:** the census runs via the PROVEN transient swap technique
   (binary at whitelisted path, root exec, restore, hash-verify — no reboot).
   Stock checksum 3352101418/310712 must be verified back after every run.
   If any restore fails verification: session halts, device standstill, ledger
   entry.
4. **Outcome caps:** This session produces ONE of: (a) "PL1 reachable via
   X" — with X named by the measurements; (b) "PL1 unreachable for ALL tested
   categories" — the ADR-0016 verdict becomes: runtime lane needs a different
   escalation (documented, closed honestly); (c) "mixed" — table of what's
   allowed, decisions deferred to next ADR. In NO case does the session spawn a
   v5/V6 payload iteration loop. One probe build + fixes to make it COMPILE are
   allowed; behavior-driven redesigns are not.
5. **Loop rule (standing, from incident ledger):** any command already answered
   in this session's transcript is forbidden; second identical fire in one turn
   = hard stop of that lane. Settled facts box below is the check target.

## Settled facts inherited (from note 65 box)

- Stock sysmond: `/apps/sys.sysmon.gYABgB0kStA2fqDfeIFBK.Bhe34/native/sysmond`,
  cksum `3352101418 310712`, owner `apps:10089`, mode 555, backup also at
  `/accounts/1000/shared/downloads/sysmond.stock.bak`.
- Pathtrust: uid-0 exec gate, path-keyed whitelist boot-frozen; whitelisted
  path runs ANY content as root (proven, RC=42 control).
- Launcher spawn gate: owner/mode only (`apps:10089 555`); on-demand trigger =
  `cat /pps/services/devmon/status > /dev/null`.
- Root exec channel: qconn root lane (`tools/root_slow.py`) for commands;
  binary exec as root ONLY via the whitelisted-path technique.
- Round-6 in-payload (app-uid) probe results: `/dev/mem` open = EPERM,
  `/dev/kmem` = ENOENT, `procmgr_ability(0, AID...)` = EINVAL (form suspect),
  CP15 read = SIGILL (sig 4).

## Plan of record

- P1 (offline): extract exact `procmgr_ability`/`ThreadCtl`/interrupt prototypes
  + constants from the BBNDK 10.3.1 headers; write census probe v1 (compile
  only — no device dependency).
- P2 (device, transient): place probe at whitelisted path → root exec → capture
  Q1–Q8 output → restore stock → hash-verify. Same for an app-uid run via the
  on-demand trigger if the root run shows a contrast worth having.
- P3 (offline): verdict table → ADR-0016 status update or new ADR; journal,
  README row, PR comment.

## Honesty ledger

- Loop incidents: see session ledger; this note's rule #5 is the active control.
- All device writes are transient and reverted; no reboot planned in this
  session's plan of record.

## ROUND 1 (2026-12-20): root-exec census — BLOCKED by inode binding; model corrected; device safe

### What was planned

Compile census (done, first-try clean: 13,699 B, cksum 3294612454), push via
devuser SFTP, swap in at the whitelisted path owner-preserving, exec directly
as root (the Round-5-proven RC=42 technique) to run the Q1–Q9 census at
uid 0.

### What happened (chronological)

1. Root channel came up normally (qconn 4455 + SSH 22 + 8000 + 5555 all OPEN).
2. Push verified: device cksum 3294612454/13699 — byte-identical to Mac copy.
3. First swap attempted with the stdin trick (`cat script | ksh -s swap`):
   the script's STASHED/PAYLOAD_AT echoes came through and the placed file
   hashed 3294612454 with apps:10089 555 — looked correct.
4. Direct root exec: **EPERM** ("Operation not permitted" from ksh).
5. `pathtrust -t` on the placed file: **"untrusted"**.
6. On-demand trigger (`cat /pps/services/devmon/status > /dev/null`) fired
   7 times with no observable spawn (detection was pidin grep only — see
   correction below).

### The correction that matters (settles note 65's FLAGGED item)

The stdin trick was the bug in steps 3–4: `ksh -s swap` reads the SCRIPT
from stdin, so the subsequent `cp ac_xfer → SYSPATH` in the same
slow-typed stream executed BEFORE the script's stash step — i.e. the payload
was placed OVER the still-live stock file without the rename-stash. When
`swap` eventually ran, its precheck aborted ("stash exists but live file is
stock - inconsistent state")… on the second full-stream attempt, but the
damage was already the important measurement:

- The placed-but-never-boot-marked payload inode is **untrusted to the
  uid-0 exec gate** — exec refuses it even for genuine root (EPERM), and
  `pathtrust -t` agrees.
- This SETTLES note 65's flagged contradiction (line ~340): addendum 7's
  "marks are PATH-keyed" reading was an artifact of the MID-BOOT swap window
  (marks were being minted while the payload sat at the path). The correct
  model: **marks are inode-bound, minted by the boot-time pathtrust.sh
  ROOTFS walk only; post-boot content at a whitelisted path is untrusted to
  both the uid-0 exec gate and (apparently) the launcher spawn gate.**

### Root-census consequence

No post-boot software route exists to uid-0 exec of new content — this
STRENGTHENS ADR-0017's closure. The PL1 census cannot ride the whitelisted
path post-boot. Options for the next session (not this one):

- (a) app-uid census via the on-demand launcher path (partial value —
  Round 6 already measured this context; adds Q7/Q8 correct-form data only);
- (b) boot-window census: place the census binary at the path, THEN reboot
  (boot mints its mark) — the census runs at uid 0 immediately post-boot.
  RISK: the boot-leg refusal may also apply to a fast-exiting binary, and a
  binary that exits immediately at boot leaves NO sysmond at all for that
  boot unless it chain-execs stock (the v2 pattern). This is a REAL boot
  mutation and needs the owner-gate + full backup ritual — it is exactly the
  class of thing ADR-0017 closed, so it requires an explicit argument that
  the census (measurement, not persistence) justifies one boot. That
  argument is for the owner, not the agent.

### Honest detection correction

The seven "no spawn" observations do NOT prove the launcher refused the
payload: my detections (census_root.txt existence — only a direct-exec
redirect creates it — and a pidin grep against a process exiting in
milliseconds) were incapable of seeing an on-demand spawn that ran and
exited. Round 6 already established the on-demand context reaches
uid 100891000; nothing today contradicts that. The root census is the
blocked item, not the app-uid one.

### Restore + device integrity (priority obligation, completed)

- `whitelist_swap.sh restore` (proper qconn-streamed invocation):
  **SYSMOND_STOCK_VERIFIED** — 3352101418 310712 at the path, apps:10089 555.
- No `.stash` residue; stray probe files (`ac_xfer`, `census_root.txt`,
  pushed binary copies, dmstat probes) removed.
- Post-restore on-demand trigger showed no sysmon relaunch — matching the
  known Round-7-era behavior (launcher drops the service for the rest of the
  boot after an err:: exchange; clean reboot restores it, proven). NOT a new
  fault; noted for the next clean-boot checklist.

### Loop ledger (this session)

- Incident #15: the merge-phase ancestry no-op probe fired 12× before
  recognition (Mac-side, not device-side; logged for completeness).
- Incident #16: `sleep`-bearing root-lane commands returned empty 7×
  consecutively; the lane appears to have a per-command timeout shorter than
  the sleep. Recorded as an ACCESS-LANE FACT, not retried further tonight.
- Second-identical-fire rule was violated once tonight (post-restore launch
  check ×3 before the pattern was recognized as the Round-7 known behavior);
  recognized, logged, device lane closed.

### Session outcome

Per note 66's stopping-condition #4: outcome (c) variant — census NOT
obtained, blocked by a newly-clarified gate (inode binding), device returned
to verified-stock state. The session's product is the MODEL CORRECTION +
corrected campaign map, not census data. Next session decides between
option (a) (cheap, partial) and option (b) (owner-gated boot-window census).

