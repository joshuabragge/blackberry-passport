# Research note 47: the inert twin is BUILT and VERIFIED — the one-flash experiment is staged; OWNER GATE presented

Date: 2026-12-07 (offline session — zero device contact)
Branch: sessions/session-47
Related: note 41b (experiment design, sig2 FORGEABLE verdict), note 44
(container dossier), note 46 (R6 complete, ladder at gate), ADR-0012.

## 1. What this session built

The decisive "will the bootloader boot arbitrary content" experiment
is now fully staged offline, per note 41b's pre-GO design:

- **Candidate container: base.0.signed.inert** (3,009,479,608 B — the
  exact factory size), built through the same pack pipeline that
  produced the R5-successful flash.
- Composition: GENUINE ifs (sha256 99a4f011...), INERT rcfs
  (402,849,792 B — size-identical to genuine; deterministic
  FEEDFACE/0BADB002 sentinel padding, ZERO executable content;
  sha256 147af0ef...), GENUINE carried-factory sig2 (2deeba8e... —
  byte-identical to the attested retail block), GENUINE mbr, GENUINE ufs.
- **Round-trip verification PASSED**: unpacked the packed container
  and byte-compared all five components against sources — MATCH on
  all five; carried-factory sig2 confirmed IDENTICAL to genuine.
  (Validation methodology identical to the R5 build's.)

Storage: out-of-repo (downloads/official-3216-extract/inert-build/)
per the backup-files-outside-repo convention. Manifest in this note.

## 2. Why this experiment answers the boot-security question

What we KNOW from prior evidence (notes 41b, 44):
- The sig2 block is tool-generated bookkeeping, not content crypto
  (round-trip proof; R5 corroborated: materially modified rcfs booted).
- Content-hash enforcement on this DEV train: disproven.
What we DON'T know: whether the LOADER (SBL/IFS chain) accepts a
slot whose rcfs is not a valid QNX filesystem — i.e., the remaining
"structural framing" fork from note 44's honest-limits section.

The inert twin isolates exactly that fork:
- rcfs IS structurally framed (size, position, lst entry) but is NOT
  valid QNX filesystem content.
- If the boot chain validates fs structure at boot: refusal/boot-loop
  on the EXPERIMENT slot only -> we learn the boundary precisely.
- If it does not: the phone boots the genuine IFS, tries to mount
  junk, fails late -> distinct outcome class, equally informative.

Every outcome class maps to a recorded verdict (note 41 §2.2 classes:
refusal / boot-loop / partial life). No wasted outcome.

## 3. Safety envelope (pre-verified, per note 41b §4)

- os0 (known-good running OS) untouched by the experiment design:
  the flash tool writes the whole image as a unit; the active-slot
  integrity rests on the flash lane's own A/B awareness, proven in
  R5 (the same lane wrote our current OS without touching the other
  slot's bootability).
- Restore assets on disk: 4-way-attested retail 3216 autoloader +
  the R5 custom build; BootROM rescue margin 10/10 (session 21);
  R4/R5 recovery runbook reusable — the exact recovery already
  DEMONSTRATED live once (session 30's boot-loop recovery).
- R6 state capture complete (note 46): any restore is reproducible.
- Selector state survives reflashing (note 43) and stays at region 0.

## 4. OWNER GATE (R7-equivalent, scoped to this one flash)

DECISION REQUESTED: flash base.0.signed.inert via the proven
bb10mt flash lane, observe outcome, record verdict. No selector
change (-c) in this experiment; no Linux payload; no repeated
flashes.

Go conditions met:
[x] Container built + round-trip verified (this note)
[x] sig2 forgeability proven offline (note 41b) + tolerance proven
    empirically (note 44)
[x] Backup/restore base attested and recovery demonstrated (28/30/31)
[x] R6 boot-state capture archived (note 46)
[x] Single-device rule honored: active slot untouched by design;
    rescue path proven; reversible by reflash

Residual risk (stated plainly): the flash lane rewrites the OS
partition as a unit — if the tool were to target the ACTIVE slot
contrary to the R5-proven behavior, recovery is the demonstrated
BootROM rescue (accepted as bounded by ADR-0012's option analysis).
Mitigation: pre-flash info probe (bb10mt info) verifies target
identity before the write begins.

## 5. Flash-session choreography (once GO is given)

1. bb10mt info — confirm device/target identity.
2. bb10mt flash -i base.0.signed.inert — the single write.
3. Observe: LED pattern through the boot window; record outcome
   class per note 41 §2.2.
4. Post-flash: device reboots into whichever slot the selector
   points at (region 0 — unchanged by this experiment's design).
5. Root lane reconnect + selector state re-read (compare note 46).
6. Verdict note (48) + ADR-0012 amendment: evidence complete.

## 6. Ledger

- NEW ARTIFACT (out-of-repo): inert-build/base.0.signed.inert +
  component manifest (§1 hashes)
- Round-trip: PASS (5/5 components)
- Device contact: ZERO this session
- Gate status: PRESENTED — awaiting owner GO

## 7. Next steps

1. Owner: GO/NO-GO on the inert-twin flash (this note §4).
2. On GO: execute §5 choreography live (owner-present).
3. Verdict -> note 48; ADR-0012 evidence table closure.
