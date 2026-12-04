# Decision Records

Decisions made in this project, most recent last. Format follows a
lightweight ADR style: context, decision, consequences. ADR bodies are
immutable; the status table below is the only part of this file that is
updated in place.

| ADR | Title | Status |
|-----|-------|--------|
| 0001 | Software-only constraint | Accepted |
| 0002 | Victory condition reframed | Accepted |
| 0003 | Prioritization axes | Accepted |
| 0004 | Endgame composites | Superseded in part by ADR-0005 (track order, L2 dependency) |
| 0005 | L2 critical path first; L3 probes deferred | Accepted |
| 0006 | A1 mechanism left open; native display server for L2 | Accepted |
| 0007 | Payload-stage work against the device Samba service | Declined (2026-12-03, Amendment 1 — premise eliminated by note-15 patched verdict) |
| 0008 | Governance controls: termination rules, CI doc-lint, tooling mandate | Proposed |
| 0009 | Payload-stage work against CVE-2012-0870 on the device smbd | Accepted (2026-12-04); rungs 0-1 executed; rung 2 PARKED (2026-12-04, ADR-0010 insurance rule) |
| 0010 | Nura endgame pivot: provisioned root, then community-port bring-up | Accepted (2026-12-04, owner approval) |

## ADR-0001: Software-only constraint

Date: 2026-11.

**Context.** Community Android-on-Passport route requires eMMC replacement
(hardware surgery). Owner rejects any hardware modification; wants a purely
software route.

**Decision.** All avenues must be achievable without opening the device or
soldering. eMMC-swap routes are excluded from the plan (documented in
docs/research/01-baseline-findings.md section 5 for context only).

**Consequences.** Rules out the fastest known community path to native boot.
Raises the value of EDL, runtime takeover, updater pipeline, and graft
approaches. Makes discipline about reversibility more important (no hardware
recovery path).

## ADR-0002: Victory condition reframed

Date: 2026-11.

**Context.** Original goal was native cold-boot Linux. With software-only
constraint, three distinct success levels exist: L1 (hosted Linux shell, done
by community May 2025), L2 (graphical daily-drivable environment), L3
(native kernel from cold boot).

**Decision.** Win condition is L2. L3 is a stretch goal ("Track B"), pursued
only as compute-available research (A5) and opportunistically via Discord
recon findings.

**Consequences.** Changes project identity from exploit-hunting to
platform-building. Converts the scoreboard from "0% done" to "L1 complete".
Opens design space: kexec-with-inheritance, Linuxulator-style bridge,
OEM-impersonation via legitimately signed updates.

## ADR-0003: Prioritization axes

Date: 2026-11.

**Context.** Twelve+ avenues need ordering. Owner specified axes: low manual
effort, predicted success, AI readiness to automate and iterate.

**Decision.** Score every avenue on those three axes; portfolio strategy with
one main line, cheap scripted background probes, and reserves.

**Consequences.** Graft (A1) becomes main line; EDL/corpus/SD probes become
background tasks; kexec and TrustZone (poor AI automatability, high manual
effort) are demoted to reserves despite being the prestige routes. Observation
recorded: AI-automatability inversely correlates with prestige in this
project's option set.

## ADR-0004: Endgame composites

Date: 2026-11.

**Context.** Two distinct "final wins" exist: (a) L2 graft victory — daily-
drivable graphical Linux atop QNX; (b) L3 native boot. Separately, an OEM-
impersonation route (A13) can ship root persistence + Linux launcher inside a
legitimately signed image if the updater pipeline (A6) or signature forgery
(A5) succeeds.

**Decision.** A13 is classified as a composite endgame dependent on A5 or A6,
not a standalone avenue. Track order: A1 main line with A2/A3/A4 probes;
A5 continuous compute; A6/A8/A9 reserves.

**Consequences.** Clear dependency graph: A13 <- (A5 OR A6); L3 <- (A5 OR A13
OR Discord recon finding); L2 <- A1 OR A8.

## ADR-0005: L2 critical path first; L3 probes deferred

Date: 2026-11-28. Supersedes in part: ADR-0004 (track order; the
dependency "L2 <- A1 OR A8").

**Context.** A critical review of the baseline docs (journal, 2026-11-28)
found that five of the seven Sprint 0 items served L3 (A2, A3 corpus,
A3 downgrade, A4, Discord recon), contradicting ADR-0002, which limits L3
to background research. Meanwhile the real L2 risks — toolchain
availability, the graphics path, and measured performance — had no Sprint 0
work at all. The A3 downgrade test was also scheduled in week 1, before any
corpus analysis, in tension with the "read-only first" rule, and it carries
a risk of an anti-theft lock that cannot be cleared now that BlackBerry ID
servers are gone. Root already exists via bb10root, so older vulnerable
firmware buys little. Separately, A8 (kexec into a mainline kernel) replaces
QNX, so it cannot deliver L2 as defined ("Linux atop QNX").

**Decision.**
1. Phase 0 (ground truth) is read-only and L2-oriented: device inventory,
   L1 reproduction with its mechanism identified and measured, toolchain
   acquisition, device loop, and read-only device reconnaissance.
2. Deferred until Phase 0 completes and a dedicated ADR approves them: the
   A3 downgrade test, A4 SD scan, A5 compute, A9, A13.
3. A2 (EDL) is kept only as hardware identification (HWID, OEM PK hash from
   the Sahara handshake), and only if EDL can be entered by software alone.
   Programmer acceptance is not expected and is not the goal.
4. L3 runs as a single read-only background thread: Discord recon plus the
   boot-chain certificate comparison (A16). No device writes on this thread
   without a dedicated ADR.
5. Corrected dependencies: L2 <- A1 (any mechanism in ADR-0006).
   L3 <- (A16 finding + a proven write path) OR A5 OR A8.
   A13 <- (A5 OR A6) AND "boot chain does not verify the full OS
   filesystem" (Q15).

**Consequences.** Slower start on the prestige routes; L2 risks surface in
the first two weeks instead of sprint 3+. The downgrade test needs its own
ADR covering anti-theft removal, a verified recovery autoloader, and
confirmation of a sacrificial lab device.

## ADR-0006: A1 mechanism left open; native display server for L2

Date: 2026-11-28. Refines ADR-0003's choice of A1 as main line (A1 remains
main line; its definition changes).

**Context.** A1 was written as a syscall bridge "incremental on proven L1".
The baseline does not establish how SW7FT's L1 works; its description
(a Linux *image*, a bridged network adapter, a serial console) is
consistent with full-system emulation, which would make a syscall bridge a
from-scratch project. A raw syscall bridge on QNX also faces structural
problems: Linux `svc` calls land in the QNX kernel with Linux numbering, so
they can only be caught by binary translation or slow debug-interface
tracing; glibc expects to own the ARM TLS register, which QNX's kernel
manages; futex, clone/fork and /proc semantics differ. Cheaper mechanisms
exist and were missing from the catalogue (A14 system emulation, A15 native
ports such as BerryMuch). Every mechanism needs the same graphics component.

**Decision.**
1. A1 is redefined as "FOSS Unix userland atop the QNX kernel, mechanism to
   be chosen". Candidates, cheapest first: A14 system emulation (likely what
   L1 already is); A15 native POSIX ports (BerryMuch / pkgsrc); QEMU
   linux-user ported to a QNX host (bsd-user as template); a libc-level shim
   (BlackBerry's Android runtime, which loaded native Android libraries on
   QNX, is probable prior art — unverified, see Q17); a
   custom syscall bridge, last resort only.
2. The choice is made in a follow-up ADR at the end of Phase 0, based on
   measured L1 performance and toolchain availability.
3. The L2 critical-path component is a display server (X11 or Wayland)
   compiled natively for QNX, software-rendered, drawing into a libscreen
   window, with keyboard and touch input mapped. GPU surface sharing across
   the QNX/Linux boundary is out of L2 scope.
4. L2 gets a written acceptance test (roadmap, "L2 acceptance test") before
   Phase 1 implementation starts.

**Consequences.** The Sprint 1 "first ten syscalls" milestone is withdrawn.
The display server is useful regardless of which userland mechanism wins,
so Phase 1 work is not wasted by a later mechanism change.

## ADR-0007: Payload-stage work against the device Samba service (DECLINED)

Date: 2026-12-01. Status: DECLINED 2026-12-03 (Amendment 1). File:
`adr-0007-payload-stage-samba.md`. The staged ladder never ran a payload
rung: the QCFM carve (its own condition 6) proved the device's smbd
carries the 2012 fix for CVE-2012-1182 (note 15 verdict, both wkssvc
container pulls machine-verified patched), eliminating the premise.
Closure at zero device risk; Q33 repriced to the smbd-vs-devuser
capability-delta question for the remaining 3.0.37 surface. A numbering note: a stray
`adr-0006-payload-stage.md` file (uncommitted) was superseded by this
ADR-0007 to avoid clashing with the existing accepted ADR-0006
(display server / A1 mechanism).

## ADR-0009: Payload-stage work against CVE-2012-0870 on the device smbd (PROPOSED)

Date: 2026-12-04. Status: PROPOSED (owner go/no-go pending). File:
`adr-0009-payload-stage-cve-2012-0870.md`. Successor to the declined
ADR-0007's ladder design, re-targeted at the note-17 verdict: the device
smbd's chain_reply retains the CVE-2012-0870 AndX chain-recursion surface
(two in-house bounds guards present but no upstream monotonicity fix;
constant/oscillating offsets pass). Four rungs: 0 respawn/config/snapshot
pre-flight; 1 benign depth-1 chain (ordinary-traffic-equivalent); 2
constant-offset recursion trigger (CRASH-ATOM boundary, owner go/no-go +
fresh snapshot + respawn facts FIRST); 3 post-crash evaluation then PARK.
No payload rung may run before the owner gate; Q35 closed positive
feeding this proposal.


## ADR-0010: Nura endgame pivot (ACCEPTED)

Date: 2026-12-04. File: `adr-0010-nura-endgame.md`. Owner-approved via the
2026-12-04 four-question decision session (Nura endgame; CVE runway held as
insurance; Q5 separate; flash approved conditional on full backup).
Supersedes ADR-0002's victory condition (L2 graft retained as the FALLBACK
track); parks ADR-0009 rung 2 as owner-gated insurance; binds ADR-0001
(software-only) and ADR-0005 (single-device rule) to every rung.
Establishes the P1 provisioning ladder (R0 flavour/ground-truth -> R1
backup -> R2 dry run -> R3 owner go/no-go -> R4 flash+verify), the P2
read-only boot-surface recon phase (WI0/Q38/Q39/Q5/A16), and the P3 Nura
bring-up + long-term-maintenance victory condition. New standing rule from
miss M11: every phase gate begins with a community-state check.
