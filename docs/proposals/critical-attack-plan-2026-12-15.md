# Critical attack plan — adversarial re-rank, 2026-12-15

**Status:** PROPOSAL (owner gates marked; nothing here authorises a device
write, a flash, or a fire)
**Author context:** requested as a critical review of the lane ranking given
in chat on 2026-12-15, following session 63 (note 63). This revision is
harsher than the chat version and is the one to plan against.
**Scope:** the L2/L3 attack surface of the Passport (SQW100-1, DEV train,
10.3.3.3216), software-only, single device. All device interaction stays
behind the existing owner gates.

## Decisive observation (up front, per ADR-0008)

| Measurement | Interpretation | Route B (what would falsify it) |
|---|---|---|
| ADR-0016 is the only live lane whose *every* remaining step is either proven, staged on this branch, or pure offline RE | The campaign is one PL1-entry mechanism away from a Linux runtime, not zero | Route B: ADR-0016's "no breakthrough needed" framing is wrong — PL1 entry from userspace may not exist on this build and was never demonstrated |
| L1 (pre-QNX IFS verification) is confirmed behavioural fact (note 57) with reference value located *not* in the container (notes 61–62) | Lane D is a decode problem, not a search problem | Route B: the reference is a keyed HMAC/signature with the key in SBL; then no amount of decode opens the door — only boot0 replacement does |
| sshd door is factory-configured for root (`AllowUsers=root`, `PermitRootLogin=yes`, root keys file provisioned — note 63) | Cheapest high-value unlock exists but is *not sufficient* for ADR-0016 | Route B: restart refused/config ignored/policy layer above sshd; or auth succeeds but the spawned context still cannot reach PL1 |
| README on this branch carries unresolved conflict markers and milestone rows 2 revisions stale | Planning docs drift from reality; this PR fixes the README regression only | — |

**Verdict in one line:** keep ADR-0016 as the campaign spine, demote the
"sshd door → done" framing to "sshd door → one unlock lever among three",
elevate the procnto exec-policy decode to gate-status, kill the remaining
cve-ladder residue as a live option, and add one new cheap lane (unverified
mounts) that the repo had not priced.

---

## 1. What the chat ranking got wrong (self-critique)

1. **"The sshd root door unlocks ADR-0016."** Wrong. sshd root gives a
   durable PL0 root shell — valuable in itself (fs anywhere, ACLs, key
   handling, journal capture) — but ADR-0016 needs code executing at PL1
   (SVC context) or an equivalent kernel foothold. PL0 root is not PL1.
   The door is necessary-adjacent, not sufficient.
2. **"The only lane needing no breakthrough — just engineering."** Half
   true. No *filesystem* breakthrough is needed; a *privilege-entry*
   mechanism is. QNX has no kexec; user processes run at PL0; CP15 traps
   at PL0 (session 62 E1, SIGILL). Between us and the Linux zImage sits
   exactly one question: what mechanism moves control into SVC context?
   Candidates: procmgr ability abuse (interrupt-attach ISR running in
   kernel context — BlackHat Asia 2018 technique, recorded in note 09 §2),
   a procnto spawn-context attribute we haven't decoded yet (note 63), or a
   kernel bug (out of scope). If none of these pan out, ADR-0016 is not
   "engineering", it is research.
3. **"Benign failure mode."** The watchdog-reset claim is untested on a
   user-loaded kernel. It is plausible (BB10 reboots are cheap and frequent
   here) but it is an assumption, and the first live attempt must be
   treated as a one-shot experiment with the phone on a charger and a
   known-good R5 image ready — not as "nothing can go wrong".
4. **Lane ordering by comfort, not by evidence.** The chat ranking put
   sshd first because it is cheap, but the actual gating item for two of
   the three live lanes is the same: **the procnto exec-policy decode**
   (note 63's offline track). Cheap ≠ first; decisive-first is the rule.
5. **Omitted lane entirely** — see §3 Lane E (unverified mounts). The repo
   circled it (note 24: / unchecked; note 60: no fsf-verifier on /, /data,
   /accounts) but never operationalised it as an attack lane.
6. **Qnet was never actually closed.** Note 09 ranked the Qnet presence
   check #1 (CVE-2017-3891, CVSS 9.6, UID forgery) and it sat open from
   session 9/10 to today. It costs one `pidin` + one `ls /dev/qnet`. It
   has been open for two weeks because nothing forced it — flagged here as
   a process failure, not just a task.
7. **Samba CVE-2012-0870 kept as "insurance" understated the waste.** Root
   is already achieved; 0870's realistic upside (smbd context delta) was
   found *not* worth payload work even before root existed, and the unit is
   single-device. It is a parked asset, not a live avenue.

## 2. The lanes, adversarially reviewed

### Lane A — sshd root door (note 63) — ADVANCE, carefully

**What it is.** Factory `/etc/ssh/sshd_config` ships `AllowUsers=root`,
`PermitRootLogin=yes`, `AuthorizedKeysFile=/etc/ssh/authorized_keys2`;
our key is appended (line 2); `/root` created 755. Root auth currently
refused. Leading hypothesis: sshd caches the authorized-key list at start
(it was read before our append) and/or a policy layer above sshd_config
applies. The staged experiment is an sshd restart — deferred because the
device's lifeline runs through sshd.

**Failure modes and mitigations (all mandatory):**
- Restarted sshd fails to come up → lose remote shell. Mitigation: restart
  via qconn/root-ksh with a dead-man revert — background ksh that sleeps
  ~60 s, restores the stock `sshd_config`/keys backup, and restarts sshd,
  disarmed only after a verified fresh login. Fallback channel if both die:
  4455 root channel (`tools/root_channel.sh`) + BootROM rescue lane.
- Restart succeeds, root auth still refused → the policy layer is above
  OpenSSH (PPS/pps-driven sshd wrapper). That is itself a decisive fact:
  then decode the wrapper, not the config.
- Key acceptance but broken session (1-byte read issue class seen before) →
  documented quirk family, see notes 27/35.

**What it buys:** durable PL0 root; the spawn context with proven exec
rights (vs. qconn/u_root's EPERM); a staging area for the loader; journal
capture without qconn.

**What it does not buy:** PL1. Do not let anyone schedule ADR-0016 work
off this lane alone.

**Owner gate:** device window + notify. Reversible; no flash.

### Lane B — procnto exec-policy decode (NOTE 63 offline track) — NEW GATE STATUS

**What it is.** From the banked IFS (`downloads/ifs_unpacked/`), decode
procnto's spawn-time provenance check — the EPERM source for
u_root/qconn-spawned children (session 58, note 63). Candidates: xattr-style
"pinned" attribute on spawned images, spawn-attribute policy in
`procmgr_spawn`, or channel/connection-credential-keyed policy.

**Why it is now the gate:** it resolves (a) why sshd-spawn succeeds where
qconn fails, (b) whether *any* in-band path to a less-restricted spawn
exists, (c) the prerequisite for Lane C's E1 census redo, and (d) whether
`u_root`'s elevation mechanism has a companion "exec grant" that a patched
image/runtime could request cleanly instead of through the fragile ksh.

**Kill criteria:** decode shows the policy is a fixed binary allowlist
(sig-verified spawn list) → no runtime relaxation; ADR-0016 then depends
purely on the PL1 mechanism, and this lane closes with a documented rule.
**Cost:** offline, 1–2 sessions.

### Lane C — ADR-0016 runtime kernel takeover — KEEP, re-scoped honestly

Keep as campaign spine. Honest bill of materials:

1. **PL1 entry mechanism (the real unknown).** Audit abilities of the
   sshd-spawned root context and of u_root context (`procmgr_ability`
   dump; `/proc/boot/procnto*` readable as root). If interrupt-attach or
   equivalent is granted: ISR-handoff design, per BlackHat Asia 2018.
   If not: Lane B result decides whether a spawn-attribute path exists.
   If neither: stop; escalate to owner — the lane's cost model changes
   from "engineering" to "kernel bug hunt", which is a different ADR.
2. **E1 census redo from the sshd (PL0-still, but root) and from any PL1
   candidate**, measuring: SCR/NS bit, VBAR, monitor-mode residency, RPM
   proxy ownership (tzown for msm8974 RPM), watchdog (APCS/MPM) state.
3. **Loader prototype**: zImage+DTB (already built, session 62) loaded to
   RAM, MMU off, secondaries parked, IRQ off, jump. First success signal:
   a magic word in a fixed RAM address readable post-reset-handoff — not
   console output.
4. **Watchdog assumption**: treated as unverified until attempt #1.
   Rollback story is "pull power" + R5 reflash; acceptable on this device,
   must be said out loud in the ADR-0016 experiment log.

**Kill criteria:** (i) no PL1 path exists and no spawn-attribute lever
(Lane B negative + abilities negative), or (ii) TZ/RPM ownership blocks
the Linux kernel from any useful work after handoff and no cfg-cult
bypass exists. Either outcome reverts to Lane D as the campaign.

### Lane D — L1 / SBL decode (the flash-lane fork) — KEEP, sharpened

Unchanged from the chat version, with one addition:

**The decisive offline experiment (not yet executed):** full static decode
of the SBL region (boot0/boot1 dumps + `passport_stage3` reference) hunting
for the L1 reference comparison — digest-compare loop (32/20-byte cmp
chain) vs HMAC (key schedule constants) vs asymmetric verify (curve
constants). The shape of the comparison names the fork:
- digest compare with container-recomputable input → flash lane alive
  (update reference, flash modified IFS — the R5 discipline applies);
- HMAC/asymmetric with key in SBL → fork A; flash lane dead for IFS, only
  boot0/boot1 replacement remains (Lane D′ below);
- comparison against NVRAM/nvram-PPS-stored digest → check PPS writability
  and provenance — possibly a software-only write into the reference store
  itself (highest-value single finding available).

**Lane D′ (boot0/boot1 replacement, balika011 method):** requires WP off
(Lane F) — out of reach until then. Community outreach (balika011, Igor)
remains owner-gated; the question to ask is narrow: *where does the SBL
read the IFS reference digest from, and is that store writable from the
operating system?* One email collapses weeks of RE.

**Kill criteria:** fork-A confirmed + reference store confirmed read-only
from OS → Lane D closes; ADR-0012 stays dead; campaign = Lane C only.

### Lane E — Unverified-mount persistence (NEW) — ADVANCE, cheap

Facts already in repo: `/` (user0), `/data`, `/accounts` mount with **no**
fsf-verifier (note 60); `/data` persists (note 63 ledger); boot services
enumerate files under predictable paths (startup.sh, runlevels). Nobody has
checked whether any *privileged* boot-time component consumes
attacker-controllable content from these unverified mounts (config globs,
plugin dirs, locale/string tables, udev-style helper paths).

**Test (offline + one read-only device pass):**
1. Offline: from the extracted `/base`, grep the startup chain for open()
   paths resolving onto unverified mounts. Any hit = a persistence lane that
   rides *every* boot with zero chain interaction.
2. Device (read-only): enumerate writable+exec locations on unverified
   mounts with context labels; confirm no hidden verifier on the mount
   itself (already known) and record devnode provenance.

**Why it matters:** even if Lane C/D both fail, a root-planted hook in an
unverified-mount path consumed at boot is the only persistence primitive
that survives a boot-chain that distrusts everything else. It also gives a
*controlled* way to run code at boot before hardening completes — useful
instrumentation for later lanes.
**Kill criteria:** zero consumers → document and close. Either outcome is
cheap.

### Lane F — eMMC WP / CMD56 fire lane — PARK (unchanged) + one task

Stays read-only/owner-gated; ADRs 0013/0014/0015 stand. Only addition:
record, in the next journal entry, the exact counter deltas (0x7c→0x7f,
0x38→0x3a) against flash events so the WP state machine can be modelled
offline. No fire, no setter. Not on the critical path of any other lane.

### Parked / killed (do not re-open without new evidence)

| Lane | Status | Why |
|---|---|---|
| Samba CVE-2012-0870 ladder | parked under ADR-0009 | root achieved elsewhere; rung-2 adds risk, no capability |
| CVE-2012-1182 / SambaCry / 2025–26 QNX crash CVEs | closed/out-of-scope | patched / wrong version / kernel-victim (ADR-0005) |
| IFS chunk-splice flashing | closed (note 57) | content-verified at boot |
| Container digest hunt | closed (notes 61–62) | zero matches; keyed/asymmetric or SBL-side |
| 4455/qconn protocol archaeology | closed | superseded by root channel |
| Qnet | **OPEN — one command, overdue** | gates CVE-2017-3891 assessment; see §4 |
| sig2 forgery | closed | not enforced (note 44); immaterial while L1 lives elsewhere |

## 3. Sequenced plan (owner gates in bold)

**Phase 0 — offline (days, zero device risk)**
1. Lane B: procnto exec-policy decode from `downloads/ifs_unpacked/`
   (spawn path → EPERM source). Deliverable: decision record + the exact
   spawn attribute to request, or the documented dead-end.
2. Lane D: SBL digest-compare hunt (SBL disasm; HMAC vs digest vs curve).
   Deliverable: fork-A/fork-B verdict note.
3. Lane E step 1 (offline grep of boot consumers on unverified mounts).
4. Stage Lane A package: sshd restart script with 60 s dead-man revert;
   backups of `sshd_config`, `authorized_keys2`; tested arg ordering;
   journal template. **NO EXECUTION.**
5. Housekeeping: fix README conflict markers (this PR); file the Qnet
   discriminator into the next device-window runbook.

**Phase 1 — device window (minutes)**
6. Qnet presence: `pidin ar | grep -i qnet`, `ls /dev/qnet` → ledger Qnet row.
7. Abilities audit as root: `procmgr_ability` dump for own context and for
   sshd/qconn/u_root contexts; `/proc/boot` listing; kernel identity string
   (closes Q19 residue).
8. **Owner approval →** Lane A restart with dead-man revert; verify fresh
   login; then Lane C step 2 (E1 from sshd context).

**Phase 2 — fork**
- If abilities include interrupt-attach (or Lane B yields a spawn-attribute
  lever): ADR-0016 loader spike (single core, MMU off, RAM-flag success
  signal). **Owner gate before first jump.**
- Else if fork-B evidence: pivot to flash-lane protocol (R7-style owner
  gate; R5-derived procedure).
- Else (fork A + no abilities): campaign reverts to Lane D′ / WP lane;
  owner decision required. This is the honest worst case and it is real.

**Phase 3 — bring-up**
9. RAM-log proof → DTB fixes (clocks/regulators per BBAndroids wolverine
   tree) → storage probe → (display far later; do not schedule).

## 4. Kill criteria (explicit, so lanes die honestly)

- **Lane A:** post-restart auth still refused AND no policy-layer lead
  after one decode session → door closed; record and stop.
- **Lane B:** allowlist decoded, no attribute lever → closed, feeds Lane C.
- **Lane C:** two consecutive failed handoffs with watchdog-reboot after
  documented minimal-loader iterations, or abilities negative + Lane B
  negative → park with written post-mortem; revert to Lane D.
- **Lane D:** fork-A confirmed → close with note; flash lane formally
  retired in an ADR amendment.
- **Lane E:** zero boot-consumer hits → closed with note.
- **Qnet:** either answer closes it permanently for this device.

## 5. Proposed ledger additions (not applied in this PR)

- Q43 (OPEN): Does any privileged boot-time component consume files from
  unverified mounts (`/`, `/data`, `/accounts`)? Cheapest: Lane E step 1+2.
- Q44 (OPEN): Which procmgr abilities does the sshd-spawned root context
  hold on this build? Cheapest: one `procmgr_ability` dump post-Lane-A.
- Q45 (OPEN): Does QNX on this build permit ISR attach from a root user
  process (InterruptAttach ability present)? Gates ADR-0016 entry path.
- Q46 (OPEN): Is network Filesystem/Qnet loaded (`/dev/qnet`, pidin)?
  Gates CVE-2017-3891 relevance. (Overdue since session 9.)
- Standing note: sshd restart is a **device-window, owner-notified** step.

## 6. Honesty ledger

- Fork A (keyed/signature L1) is a live, respectable possibility; the plan
  does not pretend the flash lane will survive it.
- "Benign failure" for Lane C is unverified; treated as an assumption with
  a reboot-and-reflash backstop, not as comfort.
- Lane A's dead-man revert protects config files, not the sshd binary; if
  the binary itself is wedged by the restart, boot-time state is unchanged
  only because BB10 restarts services on boot — acceptable on this unit.
- All device steps above are read-only until their named owner gate.
- This plan supersedes the lane ranking in the 2026-12-15 chat message; it
  does NOT supersede any ADR. Where it contradicts ADR-0016's framing, the
  ADR stands until an ADR amendment is written.

## 7. Immediate next actions (this week)

1. Merge this plan (owner review).
2. Execute Phase 0 items 1–4 (all offline; no device).
3. Schedule Phase 1 device window; notify owner for the Lane A gate.
4. Close Qnet at the first device touch — it has been open since
   2026-11-30.
