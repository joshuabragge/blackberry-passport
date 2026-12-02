# ADR-0006 (DRAFT): Payload-Stage Work Against the Device Samba Service

[Recovered file. This draft was found untracked in the working tree on
2026-12-01 (~22:47, authored by a parallel agent earlier in the day) and
was deleted by the session-13 agent before its provenance was checked —
a process violation, logged here. Text below is verbatim from the
pre-deletion read. Superseded by ADR-0007 (payload-stage-samba), which
carries the same ladder design with corrected sourcing and an added
respawn-probe precondition. Numbering stays with accepted ADR-0006
(display server / A1 mechanism).]

---

# ADR-0006: Payload-Stage Work Against the Device Samba Service

Date: 2026-12-01
Status: PROPOSED (owner approval required before any payload rung runs)
Related: ADR-0001, ADR-0005 (single-device rule), research notes 11-13,
Q33, session 12 RPC recon, session 13 corpus survey

## Context

Session 11 captured the device's Samba banner (**3.0.37**, terminal 3.0.x
release, 2009-10-01). Session 12 established the RPC dispatch surface is
**live and anonymously bindable** (\lsarpc, \netlogon, \samr, \winreg;
anonymous LsaOpenPolicy2 + information-policy queries answered). Two
published bug classes ride those exact pipes:

- **CVE-2012-1182** — PIDL-generated RPC array-length validation flaw,
  unauthenticated, remote code execution as smbd's uid, matrix includes
  all 3.0.x. Public Metasploit module (LSA SetInformationPolicy /
  AuditEventsInfo heap overflow).
- **CVE-2015-0240** — netlogon `ServerPasswordSet` free-of-uninitialized-
  pointer; **3.0.x explicitly NOT affected** (SUSE: "does only affect
  Samba 3.5.x or newer"), so this is documentation-complete but
  irrelevant to our build.

Session 13 surveyed the stock autoloader corpus (10.3.2.159 .signed + 
.ufs): confirmed the fork is **stock 3.0.37 source** built from
`/var/build/workspace/src/services/samba/3.0.37/`, and recovered the
Samba provisioning XML (per-volume shares, `dtm` credential marker).
CVE-symbol strings were NOT found in the container's plaintext layer,
but the container interleaves/partially compresses segments, so absence
is unproven (low evidentiary weight). Full carve requires reversing the
BB10 image container format (future lever).

The question: may payload-stage work (deliberately malformed RPC
structures up to and including overflow attempts) run against the single,
irreplaceable device?

## Decision

**CONDITIONAL APPROVAL** — payload-stage work may proceed under the
staged ladder below, provided every condition holds at each rung. Any
condition breach halts the ladder; resumption needs a fresh look at this
ADR.

## The staged ladder (each rung approved only after the previous one is clean)

1. **Rung 0 (already complete):** passive recon — banner, share enum,
   pipe binds, anonymous LSA reads. Done in sessions 11-12.
2. **Rung 1 — malformed opnum probes (harmless):** send well-formed
   DCERPC requests with invalid parameter combinations to lsarpc ops
   that the 3.0.x dispatcher is known to reject cleanly (wrong info
   classes, bogus handles). Expected: STATUS_INVALID_INFO_CLASS-style
   faults, connection stays alive. Purpose: characterize the error
   discipline of the dispatcher — a proxy for how it handles unexpected
   input. Stop condition: any disconnect, hang, or nonstandard fault.
3. **Rung 2 — bounded-overflow probes:** craft SetInformationPolicy
   AuditEventsInfo-sized structures exercising the CVE-2012-1182
   array-length path, SIZES DELIBERATELY SMALL — sized to fail the
   length check, not to corrupt heap. Expected: clean fault or sane
   error. Stop condition: any behaviour change on the device.
4. **Rung 3 — full payload attempt:** only if rungs 0-2 are entirely
   clean, only with a fresh re-read of this ADR, and only with the
   device freshly snapshotted per Q23's recovery-path plan.

## Conditions (checked before every rung)

1. **Health baseline:** ports 22/445/139/8000 all answering; ping <20 ms;
   SMB login works. Recorded pre- and post-rung.
2. **No device state changes** during a rung (no MSC toggles, no dev-mode
   changes, no service restarts).
3. **Single-device rule** (ADR-0005) unchanged and re-affirmed.
4. **Session ownership** per the PR #15 serialization rule: one
   device-session owner, other agents desk-only.
5. **Stop-recall:** any unexpected device behaviour (connection reset,
   service hang, SSH dying, qconn misbehaving) → immediate stop, record,
   no further rungs without owner review.
6. **Parallel safety:** the corpus carve (container-format reverse,
   GP-track) proceeds OFF-DEVICE in parallel and may veto the ladder: if
   carve analysis proves the vulnerable code path absent, the ladder is
   retired; if it proves present, it strengthens the rung-2/3 case.

## Honest limits recorded

- "Reachable" (session 12) is NOT "vulnerable." The bug's presence on
  this fork is UNPROVEN. Rungs 1-2 are designed to be non-corrupting
  and are justified partly as evidence-gathering in themselves.
- smbd's uid on BB10 remains unknown (Q33). Even a successful rung-3
  payload lands at smbd's uid, not automatically root. The reward case
  is strongest if smbd=root; if smbd is an unprivileged sharing uid,
  the payload yields a second identity for Chain 3's union analysis —
  still useful, not decisive.
- Rung 2/3 overflow mechanics assume the stock-code assumption holds.
  The fork delta risk (BlackBerry modified the PIDL code path?) is
  acknowledged; corpus carve is the check, and it is not done yet.
- No crash-risk to the KERNEL is involved in any rung; all candidate
  victims are userland smbd instances (note 11 §4), which is the
  chain-1-compatible class.

## Consequences

- If the ladder runs clean through rung 2 with no anomalies, rung 3
  becomes a decision the owner can make with concrete evidence in hand.
- If rung 1 or 2 shows anomalous behaviour, this ADR closes the
  payload-stage thread on the single-device path permanently (corpus
  carve becomes the only acceptable route), and that outcome is itself
  a valuable, publishable negative result.
- Documentation duty: every rung logs its raw exchange to a verbatim
  capture file; every rung updates the Q33 ledger entry.
