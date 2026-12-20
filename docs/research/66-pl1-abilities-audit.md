# Note 66 — PL1 abilities audit (ADR-0016 gate)

**Session:** 66 · **Branch:** `sessions/session-66-pl1-abilities-audit` · **Base:** main @ `74bd086` (full #80–#84 stack landed)

**EXIT CRITERION (one line, written before scope grows):** the uid-0
Q1–Q9 census table is MEASURED — "PL1 allowed or fenced, with the errno
evidence." Nothing else in this session counts as progress. (Reviewer
course correction, 2026-12-20: the campaign's exit condition was always
ADR-0016's gate; scope stops at the measurement.)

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
path post-boot.

**Options as originally framed were both census options; the reviewer's
course correction (2026-12-20) re-ranked them and one of them is dropped:**

- (a) app-uid census via the on-demand launcher path — **SKIPPED.** It
  re-measures the context Round 6 already mapped and cannot answer Q1–Q5
  (IO privilege, MAP_PHYS, interrupt attach, setuid are uid-0 questions;
  app-uid answers are foregone EPERM). A table that cannot change any
  decision is not worth device time.
- (b) **boot-window census — THE PLAN.** Two-reboot protocol:

  1. Swap the census binary into the whitelisted path (stock-preserving
     per the proven recipe: rename-stash, cp, chown apps:10089, chmod 555,
     cksum-verify). Verify pathtrust state and stash/backup hashes.
  2. **Reboot #1.** pathtrust mints the census inode at boot. The launcher
     also fires it at RUN LEVEL final as app-uid — both contexts from one
     boot for free (the app-uid console output, if any, is captured via
     the payload's own report file).
  3. Root SSH / root channel in, exec the census at the whitelisted path
     (now boot-minted → legal) → **uid-0 truth table.**
  4. Restore stock, verify hash, **Reboot #2** → stock sysmond re-minted,
     device back to pristine.

  **Honest risk statement carried into the census:** if the uid-0 table
  comes back all-EPERM (Q1–Q4 fenced), ADR-0016's runtime path is dead on
  this build, and the right moves are: (i) declare it, (ii) revert to the
  reflash lane for boot-time kernel injection (the lane already proven by
  R5), or (iii) formalize the L2-atop-QNX fallback as the final
  deliverable. All three are wins of information; none is a failure — but
  only if the census actually runs.

  **ADR-0017 amendment** (folded into the same PR, per the no-silent-
  drift rule): ADR-0017 closed the boot-PERSISTENCE lane to stop the
  swap-boot campaign; the PL1 census consumes two measurement reboots,
  stock verified before and after, hashes recorded. That amendment text
  is in the ADR file.

### Sequencing after the census

Verdict → ADR update in the same PR → if PL1 is viable, the next session
is the kernel build + load harness (E4), not another recon pass. The
windermere DTB exists, the toolchain exists, the device is flash-stable.
The only missing piece between here and a screen that says "Linux" is the
census answering yes. No further launcher-internals work this campaign
(Lane B is consumed).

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

## ROUND 2 (2026-12-20): BOOT-WINDOW CENSUS — approved by owner ("Approved"); command cards

### Command cards — written BEFORE first device touch

Sentinel-echo convention for every root-lane command (the lane returns empty
on sleep-bearing commands; sentinels confirm execution without sleeps):

**CARD 0 — preflight (read-only):**
```
cksum SYSPATH
ls -la SYSPATH
ls -la BACKUP (sysmond.stock.bak)
ls SYSPATH.stash (expect: no such file)
cat /pps/services/devmon/status | cut -c1-40   (status object alive)
echo PF_OK
```
Abort if: SYSPATH ≠ 3352101418 310712, or stash exists.

**CARD 1 — place census (stock-preserving swap; reuse the script):**
```
cp /accounts/1000/shared/downloads/abilities_census /accounts/1000/shared/downloads/ac_xfer
cat whitelist_swap.sh | ksh -s swap   # NB: must be SCRIPT-STREAMED via cat|ksh -s,
                                      # NOT executed as a file (file exec = EPERM);
                                      # and NEVER with a second cp in the same stream
                                      # (Round-1 desync bug, tagged incident)
```
Expected: STASHED 3352101418 310712 → PAYLOAD_AT 3294612454 13699 → cksum SYSPATH = 3294612454 13699.
Then: chown apps:10089 SYSPATH; chmod 555 SYSPATH; cksum SYSPATH again; echo CARD1_OK.

**CARD 2 — reboot #1 (owner-gated; owner confirms device state after):**
- Reboot via root lane: `reboot` (QNX reboot command; confirm form from the
  session ledger — the campaign used "single reboot, channel restored" and
  "clean stock reboot, owner").
- Wait: device offline → port 22/8000 back → devuser shell reachable.
- After boot: verify census ran at boot (its report/log; boot_report path
  conventions from payload v2), and pathtrust -t SYSPATH = trusted (minted
  on the census inode).

**CARD 3 — uid-0 census run (the measurement):**
```
SYSPATH root > /accounts/1000/shared/downloads/census_out.txt; echo CARD3_RC=$?
cat census_out.txt
```
(If direct exec still EPERM → the boot-mint hypothesis is false → abort to
CARD 4 restore; verdict: no uid-0 census reachable at all.)

**CARD 4 — restore + reboot #2:**
```
cat whitelist_swap.sh | ksh -s restore    # expect: RESTORED 3352101418 310712, SYSMOND_STOCK_VERIFIED
cksum SYSPATH
reboot                                    # reboot #2: stock re-minted, pristine device
```
After boot: sysmond alive (stock signature), pathtrust -t SYSPATH = trusted,
cksum stock. Device pristine.

**ABORT CONDITIONS (any → stop, restore, report):**
- SYSPATH cksum ≠ expected after any step.
- Boot #1 lands but census never ran AND exec EPERM (both contexts lost).
- Device not reachable 10 min after a reboot.
- Any step produces unexpected sentinel output twice (loop rule).

### Session outcome (Round 1)

Per note 66's stopping-condition #4: outcome (c) variant — census NOT
obtained, blocked by a newly-clarified gate (inode binding), device returned
to verified-stock state. The session's product is the MODEL CORRECTION +
corrected campaign map, not census data. **Decision requested from the
owner: approve option (b), the two-reboot boot-window census, with the
ADR-0017 amendment folded into this PR.** Fallback (a) is explicitly
deprioritized: a table that changes nothing. Recommendation: approve (b) —
whatever the table says, the campaign either builds a kernel or writes the
verdict.

## ROUND 2 (2026-12-20): BOOT-WINDOW CENSUS — APPROVED AND EXECUTED; **PL1 IS REACHABLE — ADR-0016's gate is OPEN**

### Execution record (chronological, sentinels observed)

- **Card 0 preflight:** stock 3352101418 310712 at the path, apps:10089 555,
  no stash; backup same. PASS.
- Census re-push after the Round-1 cleanup: 3294612454 13699 verified.
- **Census v2** (report-file side-channel added so a boot-time app-uid spawn
  without stdout still leaves evidence; rebuilt: cksum **3600434809 13781**,
  repf() now mirrors every result line into
  `/accounts/1000/shared/downloads/census_report.txt`).
- **Card 1 swap:** explicit steps (mv → stash verified 3352101418 310712;
  cp → 3294612454; then re-copied v2 → **3600434809 13781**, chown
  apps:10089, chmod 555). Report file pre-created root 0666. All sentinels
  observed.
- **Card 2 reboot #1:** issued via `/base/bin/shutdown -S reboot` (root ksh;
  first attempt `/base/sbin/shutdown` was a wrong path — symlink lives in
  /base/bin). Connection reset = shutdown commenced. Device returned in
  ~75 s; qconn needed one channel bring-up.
- **Boot-mint CONFIRMED:** `pathtrust -t` on the census inode = **trusted**;
  cksum unchanged. The inode-binding model is operationally verified.
- Census report file: EMPTY — the boot-time launcher spawn did not run the
  census (consistent with the closed boot leg; expected).
- **Card 3 — THE CENSUS RAN AT UID 0** (direct exec, CARD3_RC=0):

```
CENSUS mode=root uid=0 euid=0 pid=17977404 ppid=17961015
Q1 ThreadCtl(_NTO_TCTL_IO)            rc=0 errno=0 (No error)
Q8 ThreadCtl(_NTO_TCTL_IO_PRIV)       rc=0 errno=0 (No error)
Q2 mmap MAP_PHYS 0x40000000           rc=680652800 errno=0 (No error)
Q3 open /dev/mem                      rc=3 errno=0 (No error)
Q3 open /dev/shmem/mem                rc=-1 errno=2 (No such file or directory)
Q4 InterruptAttachEvent irq=0         rc=-1 errno=14 (Bad address)
Q4 InterruptAttachEvent irq=32        rc=-1 errno=14 (Bad address)
Q4 InterruptAttachEvent irq=64        rc=-1 errno=14 (Bad address)
Q5 seteuid(100891000)                 rc=0 errno=0 (No error)
Q5 seteuid(0) back                    rc=0 errno=0 (No error)
Q5 setuid(100891000)                  rc=0 errno=0 (No error)
Q5 setuid(0) back                     rc=0 errno=0 (No error)
Q7 ADN_ROOT|AOP_ALLOW|AID_IO          rc=0 errno=0 (No error)
Q7 ADN_ROOT|AOP_ALLOW|AID_INTERRUPT   rc=0 errno=0 (No error)
Q7 ADN_ROOT|AOP_ALLOW|AID_MEM_PHYS    rc=0 errno=0 (No error)
Q7 ADN_ROOT|AOP_ALLOW|AID_REBOOT      rc=0 errno=0 (No error)
Q7 ADN_ROOT|AOP_ALLOW|AID_SETUID      rc=0 errno=0 (No error)
Q7 ADN_ROOT|AOP_ALLOW|AID_CPUMODE     rc=0 errno=0 (No error)
Q7 ADN_ROOT|AOP_ALLOW|AID_PROT_EXEC   rc=0 errno=0 (No error)
Q9 e1_cp15_child exit=241 (MIDR reachable)
CENSUS-DONE mode=root
```

- **Card 4 restore:** rm payload → mv stash → **3352101418 310712
  RESTORED** — verified.
- **Card 4 reboot #2:** issued, device returned; stock cksum + pathtrust
  trusted re-confirmed post-boot.

### Verdict table (interpretation)

| Question | Result | Meaning |
|---|---|---|
| Q1/Q8 ThreadCtl IO / IO_PRIV | rc=0 | **IO privilege granted** — the classic PL1/Io ability gate is OPEN at uid 0 |
| Q2 mmap MAP_PHYS | rc=0 (mapped 0x40000000) | **Physical memory mappable** |
| Q3 /dev/mem open | rc=0 (fd 3) | **Physmem device accessible** |
| Q3 /dev/shmem/mem | ENOENT | Doesn't exist on this build (not a denial) |
| Q4 InterruptAttachEvent ×3 | errno 14 (EFAULT) | **Probe defect** — NULL sigevent arg; NOT a denial. Retest warranted with a real sigevent |
| Q5 seteuid/setuid dance | rc=0 ×4 | **SETUID ability granted** |
| Q7 procmgr_ability (7 requests) | rc=0 ×7 | **All seven abilities grantable** — IO, INTERRUPT, MEM_PHYS, REBOOT, SETUID, CPUMODE, PROT_EXEC |
| Q9 CP15 read (forked child) | exit=241, **no SIGILL** | **MIDR reachable from a child of a uid-0 census parent with IO granted** — the PL0 fence from Round 6 is not present here |

**VERDICT: PL1 REACHABLE. ADR-0016's gate is OPEN.** The uid-0 process on
this build obtains IO privilege, maps physical memory, accesses /dev/mem,
and grants itself all seven requested procmgr abilities. The runtime path
to kernel takeover (kexec-class) is viable on this device — no flash
detour, no L2-atop-QNX fallback needed on the current evidence.

Q4's errno 14 is a probe artifact (my NULL sigevent), not evidence of a
fence; it is recorded as probe-defect, and the interrupt question stays
open as the ONE retest item for the next session (with a real sigevent).
Everything else is decision-grade as-is.

### Loop/access ledger (Round 2)

- Access-lane degradation recurred and worse: qconn root lane returned
  empty for ALL commands (even `echo`) after boot #2's channel collapse —
  recorded as incident #17; SSH lane healthy throughout; the devmon
  on-demand trigger is ACL-denied for devuser (measured, TRIG_RC=1).
- Post-boot-#2 sysmond absence: expected per the model (the boot dropped
  the service; on-demand trigger is root-gated), device power-cycled by
  the owner → clean-stock state restored.
- No repeat-identical-fire incidents this round; all device commands
  checked against the box.

### Session outcome (Round 2)

**Exit criterion MET.** The uid-0 census table is measured; the campaign's
next session is the kernel build + load harness (E4), not another recon
pass. ADR-0016 status flips to OPEN (amended in this PR); ADR-0017's
amendment (measurement boots) is exercised exactly as written: two
reboots, stock verified before and after, hashes recorded.

