# Objectives and Misses — adversarial tracker

Purpose: a standing review of whether the project is spending effort on the
highest-value paths. Written in an adversarial-skeptic voice on purpose: the
job of this document is to name misses bluntly, attach a cost, and prescribe a
correction — not to restate the plan. Update the objectives table each session;
append miss entries; never delete (mark CLOSED instead).

First review: 2026-11-28, after session 3, covering sessions 1-3.
Basis: full read of `docs/` at commit `20eee8d`.

(ADR-0010 pivot, 2026-12-04: the objective hierarchy below is superseded
by the P1/P2/P3 gates in `docs/roadmap/plan.md`. Retained for the record;
the miss ledger remains live.)

---

## 1. Objective hierarchy (what actually matters right now)

The north star is unchanged (ADR-0002): **L2 — a graphical, daily-drivable
FOSS Unix environment on the Passport, software-only.** Everything below is
ordered by leverage toward that. If work in a session does not advance one of
these rows, it should have been declined.

| # | Objective | Why it is on the list | Status |
|---|-----------|----------------------|--------|
| O1 | **Get a code-execution / install channel on the device.** This is the single chokepoint: Q25 (every `.bar` install fails) blocks Phase 0 steps 2-5 *and* step 8. Root (bb10root), the device loop, and BerryCore validation all sit behind it. | Blocks the majority of Phase 0. | OPEN — current gate |
| O2 | Run bb10root on the device (Phase 0 step 2). Root unlocks Q13/Q14/Q19 residue, raw eMMC read, and possibly its own signature-bypass install path that skips Q25 entirely. | Not yet attempted — see M7. | BLOCKED behind O1 |
| O3 | BerryCore / BerryMuch survey and on-device validation (Phase 0 step 8). If the X11 claim holds, most of the L2 display-server critical path exists already. Highest-leverage single fact for the A1 mechanism ADR. | On-device validation part is blocked by O1. | PARTIAL (repo analysis done, note 02) |
| O4 | Toolchain acquisition, Q12 (BB10 NDK / QNX SDP). Pure host-side, zero device dependency, prerequisite for *every* A1 mechanism and for building the native display server. | Fully unblocked. Not started — see M2. | OPEN, ignored so far |
| O5 | Honest safety envelope, Q23. Without a verified restore path, no risk-bearing step is justifiable. Current state is weaker than the runbook implies — see M4. | Defines what we are allowed to do later. | WEAK |

**Reading of the current state:** the project is spending its sessions on O1,
which is correct — but only if O1 is attacked by *route discrimination*
(cheap experiments that split the Q25 hypothesis tree), not by grinding a
single delivery mechanism. See M3, M5, M7.

---

## 2. Miss ledger

Each entry: what happened, why it is a miss, estimated cost, correction,
status.

### M1. Four sessions, and the roadmap's step order no longer describes reality
The roadmap still presents Phase 0 as an ordered list (inventory -> root ->
L1 repro -> toolchain -> device loop -> recon). Reality: three of four
sessions' device-facing effort went to transfer/install plumbing that is not
on that list at all. Plumbing turned out to be genuinely upstream (nothing
installs), but the plan was never amended to say so, and no one wrote down
"Q25 is now the critical gate". **Cost:** mild drift; a newcomer following
`plan.md` would work the wrong order. **Correction:** elevate Q25 to a named
gate in the roadmap (a "Gate G1: code execution on device" line ahead of
Phase 0 step 2), and record in the journal which objective (O1-O5) each
session served. **Status:** OPEN.

### M2. Q12 toolchain acquisition untouched
Flagged twice as a Phase 0 item, called out explicitly in the session-2
journal ("the two items that need no device at all"), and it is the only
O-row with zero device dependency. Still not started. Meanwhile device-facing
work keeps hitting walls. **Cost:** pure opportunity cost; Phase 1 cannot
start without the NDK regardless of how O1 resolves. **Correction:** start
the Q12 hunt in parallel — Internet Archive, BerryMuch's documented GCC 4.6.3
toolchain, BerryCore releases, QNX SDP evaluation archives; it is fully
delegable and produces a concrete artefact (a working hello-world BAR
project, even if it cannot yet be installed). **Status:** OPEN.

### M3. "Deploy-over-network unavailable" may simply be wrong
The port scan covered the LAN IP (192.168.1.195) and found no 44199, leading
to the recorded conclusion that the dev-mode deploy path is absent. But
Development Mode on BB10 historically binds its deploy service to the USB
network interface (the 169.254.x.x self-assigned range), which a LAN scan
cannot see. `blackberry-deploy` over the USB interface was never attempted.
**Cost:** if USB deploy works, the entire on-device installer pipeline (Q25)
becomes *irrelevant* — BARs install through the development-mode path — and
several hard levers (reverse-engineering bb10mt's 4455 protocol, hunting
store-signed BARs) become unnecessary. **Correction:** enumerate the USB
interface's host-side addresses and probe 44199 there; try
`blackberry-deploy -installApp` against it. One cheap session, potentially
unblocks everything. **Status:** OPEN — this is now the single cheapest
untested discriminator in the project.

### M4. The restore point is weaker than the docs claim
The phase-0 runbook says "firmware-level restore point = established". That is
overstated: the archived autoloader is retail **10.3.2.159**, while the device
runs a DEV-signed **10.3.3.3216** (Q24). Flashing the archived image would be
a *downgrade* onto a device whose bootrom enforces an MFI/SFI blocklist and
date-based OS blocking (note 03), and whose anti-theft downgrade behaviour is
unknown (Q4). There is also no archived DEV 10.3.3.3216 image, so "restore"
currently means "restore to something different from what is installed".
**Cost:** the safety envelope everyone would rely on before any future
risk-bearing step is partly illusory. **Correction:** (a) reword the runbook;
(b) hunt for a SQW100-1 10.3.3.3216 autoloader; (c) keep the raw-eMMC read
(Q13) high in priority once root exists, since that is the only true
image-level restore of *this* unit. Note the host has ~26 GB free against a
~29.5 GB user partition — disk space must be freed before any eMMC imaging.
**Status:** OPEN.

### M5. Repeated failed install attempts are both diagnostic noise and possible harm
Every `.bar` install has been attempted from multiple entry points (Files
app, browser, long-press). If hypothesis (b) in Q25 — prior-owner AutoRoot
damaged the installer service — is true, repeated blind retries add no
information and may churn device state further. No one defined a
one-variable-at-a-time diagnostic protocol with log capture before/after.
**Cost:** confounded diagnosis; possible worsening of the very service being
diagnosed. **Correction:** adopt a rule: each future install attempt varies
exactly one factor, and captures device-side evidence (at minimum exact error
wording and timestamp) before and after. **Status:** OPEN.

### M6. The journal and the runbook contradict each other on lever ranking
The evening runbook records the decision "bb10mt connect is NOT the most
productive path" — then the session-3 journal ranks "disassemble bb10mt
connect" as next lever #1. Disassembling a closed-source beta binary to find
a pre-socket check is exactly the kind of deep, open-ended tool archaeology
that consumes sessions without advancing any O-row. **Cost:** risk of
multi-session rabbit hole. **Correction:** timebox any bb10mt disassembly to
a maximum of one session, and only AFTER the cheap discriminators (M3, M7)
are exhausted. The runbook's ranking stands. **Status:** OPEN.

### M7. bb10root itself has never been examined or attempted
Phase 0 step 2 is "run bb10root" — and no session has even documented what
bb10root *requires*: is it delivered as a BAR (blocked by Q25)? As an APK run
through the Android runtime (a different pipeline that may still work)? As
something pushed via the bootrom/loader path (which we have proven working
end-to-end — password prompt, RAM loader, info dump)? This is uncharacteristic
of the project's own standards — everything else got a mechanism note first.
**Cost:** possibly the root unlock (O2) and the Q25 diagnosis are the same
experiment, and we have not looked. **Correction:** write the mechanism note
for bb10root delivery before the next device-facing session. **Status:** OPEN.

### M8. Avenue scoreboard scores were declared revisable-on-data; the data arrived and was not applied
The catalogue says scores "will be revised when Phase 0 data arrives". Since
then: Q11 resolved (L1 = RISC-V emulation — strengthens A14, weakens the
"incremental on proven L1" framings), Q19 answered at string level, Q24/Q25
surfaced (DEV-signed OS changes the install-policy landscape). No score moved.
**Cost:** low so far; grows when the A1 mechanism ADR leans on stale scores.
**Correction:** one-line revision pass over the scoreboard at the end of
Phase 0, mandatory before drafting the ADR. **Status:** OPEN (deadline: end
of Phase 0).

### M9. The personal-data backup is narrower than it sounds
Backed up: `media` share (~160 MB: camera, documents, photos, misc). Not
backed up and not enumerated: app data, settings/accounts, password-manager or
authenticator material if any lived on device, messages, and the
`removable_sdcard` share contents. BlackBerry Link is defunct, so there is no
vendor tool to fall back on. **Cost:** irreparable loss if anything goes wrong
later. **Correction:** inventory the `removable_sdcard` share, list what is
NOT covered in the runbook, and decide explicitly what is accepted as lost.
**Status:** OPEN.

### M10. CVE-2012-1182 closed PATCHED — redirect to the next-highest avenue (2026-12-03)
Session 14's gated line resolved exactly as its ADR designed: the off-device
carve (ADR-0007 condition 6) vetoed the payload ladder by proving the
device's smbd carries the 2012 fix (note 15: both wkssvc container pulls
machine-verified; the vulnerable form survives only in cite-silent
ndr_print_* report code, unexploitable and unfixable-by-design). **This
is a CLEAN closure: zero device risk was spent, and the veto path was
built into the ADR before any payload authorization existed.** Cost
assessment: NOT a miss — the effort priced the avenue cheaply and closed
it with certainty; the project's own stop-loss rules (§4.5) worked. What
redirects now, in priority order: (1) the Q33-successor smbd-vs-devuser
CAPABILITY-DELTA enumeration (read-only device window, ~10 min) — now the
pricing gate for the ENTIRE remaining Samba 3.0.37 surface, since smbd
is probably not root and any successor payload ADR's target definition is
"enumerate the capability delta", not "get code exec"; (2) the note-08
~18-CVE 3.0.37 harvest triage against the now-proven toolkit (fresh
extraction, computed debug-cite maps, verified decoders, cite-bracketed
loop analysis) — beginning with CVE-2012-0870 (smbd process.c heap
overflow, 3.0-native), the highest-priority unvetted candidate.
**Status:** CLOSED (avenue resolved; redirect recorded).

---

## 3. Low-value path watchlist

Paths this project has already burned time on, or is tempted by, that should
carry an explicit justification before any further session goes to them:

- **Disassembling bb10mt beyond the specific pre-socket connect check** (M6).
  Timebox: one session, only after M3/M7 discriminators.
- **Reverse-engineering the 4455 listener protocol** before simpler install
  routes (USB deploy, bb10root's own path) are exhausted.
- **Hunting a "store-signed retail BAR" for Q25 discrimination** — valuable in
  theory, but 2014-era signed BARs may be effectively unobtainable; spend one
  search, no more, before abandoning that discriminator.
- **Any further EDL/downgrade/escreen work** — already correctly deferred by
  ADR-0005; the temptation should be treated as closed.
- **Indiscriminate port scans and banner hunts** without naming the decision
  the scan informs beforehand.

---

## 4. Standing stop-loss rules

Adopted with this review:

1. **Timebox tools, not questions.** Any single binary, protocol, or library
   (bb10mt, impacket, Samba dialects) gets at most one dedicated session
   without progress before rotating to the next route on that objective.
2. **One variable per install attempt** (M5), with before/after evidence
   captured, or the attempt is not made.
3. **No device writes beyond user-visible file staging** until either the raw
   eMMC read path exists (Q13) or a dedicated ADR authorizes the specific
   write with the M4-corrected restore analysis attached.
4. **Every session states, in its journal entry, which O-row it served.** A
   session serving no row should not have happened; that is the early-warning
   signal this whole document exists to catch.
5. **Cheap discriminators before deep mechanism work.** If an experiment costs
   under an hour and splits a hypothesis tree, it outranks any analysis task,
   however interesting.

---

## 5. Next actions, ranked by (cost, discriminating power)

| Rank | Action | Objective | Est. cost |
|------|--------|-----------|-----------|
| 1 | Probe the USB-interface dev-mode deploy path (169.254.x.x:44199) with `blackberry-deploy -installApp` (M3) | O1 | < 1 h |
| 2 | Write the bb10root delivery-mechanism note; determine whether its path bypasses the on-device installer (M7) | O1/O2 | 1-2 h, host-side |
| 3 | Start the Q12 toolchain hunt in parallel (M2) | O4 | ongoing, delegable |
| 4 | Finish the honest backup inventory (sdcard share + not-covered list) (M9) | O5 | 1 h |
| 5 | If 1 and 2 both dead-end: the single timeboxed bb10mt disassembly session (M6), targeting only the pre-socket failure | O1 | 1 session, hard cap |

Actions 1-4 can run in a single session or in parallel; none requires a risky
device interaction.


### M11. Six sessions of CVE ground-truthing against a community-solved root problem (2026-12-04, ADR-0010)

The 2026-12-04 prior-art sweep (note 21) found that true root on BB10
was productized by the bb10-root.sx lineage (Autoroot v3/v4) well before
our sessions 8-18: a patched-autoloader reflash, with the setup-wizard
byte-patch our own note 08 had already rediscovered sitting unexamined
in `tools/autoroot_v4/patch.txt`. Sessions 13-18 concentrated
exploitation effort (CVE-2012-1182/0870 verdicts) on a G1b problem that
had a provisioning answer. The rung-1 benign-chain work and the verdict
methodology ARE standing assets, and ADR-0009 rung 2 remains valid
insurance — but the main-road spend was misallocated.
**Cost:** roughly four sessions of alternative-use opportunity cost
against P1/P2 items (Q38/Q39 were equally checkable weeks earlier).
**Correction:** ADR-0010's standing rule — every phase gate begins with
a community-state check; the ADR-0009 runway is parked behind explicit
reopen triggers rather than ambient priority.
**Status:** OPEN (rule adopted; effectiveness to be reviewed at the
first P-gate).
