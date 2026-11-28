# Decision Records

Decisions made in this project, most recent last. Format follows a
lightweight ADR style: context, decision, consequences.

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
