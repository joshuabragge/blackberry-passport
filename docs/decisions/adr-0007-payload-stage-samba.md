# ADR-0007: Payload-Stage Work Against the Device's Samba 3.0.37

Date: 2026-12-01
Status: DECLINED (2026-12-03) — premise eliminated by note-15 verdict; see Amendment 1
Related: ADR-0005 (single-device rule), ADR-0006 (A1 mechanism / display
server for L2 — numbering neighbour, unrelated subject), research notes
11-13, Q33, Q34, session 12 RPC recon, session 13 corpus diff

## Context

Session 11 captured the device's Samba banner (**3.0.37**, terminal
3.0.x release, 2009-10-01). Session 12 established the RPC dispatch
surface is **live and anonymously bindable** (\lsarpc, \netlogon,
\samr, \winreg; anonymous LsaOpenPolicy2 + information-policy queries
answered). One published bug class rides those exact pipes:

- **CVE-2012-1182** — PIDL-generated RPC array-length validation flaw,
  unauthenticated, remote code execution as smbd's uid, matrix includes
  all 3.0.x. Public Metasploit module (LSA SetInformationPolicy /
  AuditEventsInfo heap overflow). NOTE: matrix wording says "3.x before
  3.4.16"; 3.0.37 is in range per vendor advisories that enumerate
  3.0.x explicitly.
- ~~CVE-2015-0240~~ — netlogon `ServerPasswordSet`
  free-of-uninitialized-pointer; **3.0.x explicitly NOT affected**
  (SUSE wording: "does only affect Samba 3.5.x or newer"). Ruled OUT
  for this build; retained here only as documentation-complete
  bookkeeping. Session 12's netlogon bind result therefore feeds
  Chain-3/identity work, not payload work.

Session 13 (corpus diff, note 12) confirmed the fork is **stock 3.0.37
source** built 2014 from
`/var/build/workspace/src/services/samba/3.0.37/`, with the RPC
machinery families present in both string windows. The specific
CVE-2012-1182 handler strings (`setinfopolicy`,
`ndr_pull_lsa_SidArray`) were NOT found in the container's plaintext
layers, and `ndr_pull_lsa_SidArray` is expected-absent on 3.0 (3.0 uses
hand-written `lsa_io_*` parsers, not pidl — so its absence is
vintage-consistent, not removal evidence). The container
interleaves/partially compresses segments (squashfs/LZMA magics; smbd's
ELF header stripped, .shstrtab + QNX_info trailer survive), so
string-absence carries LOW evidentiary weight. Binary-grade resolution
requires carving the .signed container (Q34).

The question: may payload-stage work (deliberately malformed RPC
structures up to and including overflow attempts) run against the
single, irreplaceable device?

## Decision

**CONDITIONAL APPROVAL** — payload-stage work may proceed under the
staged ladder below, provided every condition holds at each rung. Any
condition breach halts the ladder; resumption needs a fresh read of
this ADR. Rung 3 additionally requires an explicit owner go/no-go
recorded as an amendment to this ADR.

## The staged ladder

1. **Rung 0 (COMPLETE, sessions 11-12):** passive recon — banner,
   share enum, pipe binds, anonymous LSA reads. Clean.
2. **Rung 1 — malformed opnum probes (harmless):** well-formed DCERPC
   requests with invalid parameter combinations against lsarpc ops the
   3.0.x dispatcher rejects cleanly (wrong info classes, bogus
   handles). Expected: STATUS_INVALID_INFO_CLASS-class faults,
   connection alive. Purpose: characterize the dispatcher's error
   discipline — a proxy for unexpected-input handling. Stop condition:
   any disconnect, hang, or nonstandard fault.
3. **Rung 2 — bounded-overflow probes:** SetInformationPolicy
   AuditEventsInfo structures sized to FAIL the array-length check
   (too small to corrupt). Expected: clean fault or sane error. Stop
   condition: any behaviour change on the device.
4. **Rung 3 — full payload attempt:** only if rungs 0-2 are entirely
   clean, only after a fresh read of this ADR, only with a fresh
   owner go/no-go amendment, and only with the device freshly
   snapshotted per the Q23 recovery-path plan.

## Conditions (checked before every rung)

1. **Health baseline:** 22/445/139/8000 answering; ping <20 ms; SMB
   login works. Recorded pre- and post-rung (runbook: MSC OFF
   required for SMB).
2. **No device state changes** during a rung (no MSC toggles, no
   dev-mode changes, no service restarts).
3. **Single-device rule** (ADR-0005) unchanged and re-affirmed.
4. **Session ownership** per the PR #15 serialization rule: one
   device-session owner; other agents desk-only.
5. **Stop-recall:** any unexpected device behaviour (connection reset,
   service hang, SSH dying, qconn misbehaving) → immediate stop,
   record; no further rungs without owner review.
6. **Parallel corpus safety (Q34):** the container carve proceeds
   OFF-DEVICE in parallel and may veto the ladder — carve proves the
   vulnerable code path absent → ladder retired; proves present →
   strengthens rung-2/3. Either way the corpus answer arrives before
   rung 3.
7. **Respawn probe precedes rung 3:** a benign smbd termination/
   recovery observation must be recorded before any rung-3 payload, so
   the failure mode "smbd wedges instead of respawning" is known
   before it could be triggered maliciously.

## Honest limits recorded

- "Reachable" (session 12) is NOT "vulnerable." Bug presence on this
  fork is UNPROVEN (Q34 pending). Rungs 1-2 are designed
  non-corrupting and are evidence-gathering in themselves.
- smbd's uid on BB10 remains unknown (Q33). Even a successful rung-3
  lands at smbd's uid, not automatically root. If smbd=root: strongest
  G1b candidate in the ledger. If smbd is an unprivileged sharing uid:
  a second identity for Chain 3's union analysis — useful, not
  decisive.
- Fork-delta risk (did BlackBerry modify the LSA parse path?) is
  acknowledged; the corpus carve is the check and it is not done yet.
- No kernel-victim atoms involved in any rung (note 11 §4 labelled the
  QNX crash atoms kernel-victim; smbd is userland) — the
  chain-1-compatible class.
- String-absence of the handler names is not treated as evidence of
  code absence (calibration in note 12 §4).

## Consequences

- Clean rungs 0-2 → rung 3 becomes an owner decision with concrete
  evidence in hand.
- Anomaly at rung 1-2 → payload-stage thread on the device closes
  PERMANENTLY; the corpus carve becomes the only acceptable route, and
  that negative result is itself a publishable outcome.
- Every rung logs raw exchanges to a verbatim capture file; every rung
  updates the Q33 ledger entry and this ADR's amendment space.
- The L2-via-devuser mission thread (PR #15 owner decision) does not
  depend on this thread: payload work is optional upside on the root
  campaign, not the mission.

## Amendment space (owner sign-offs recorded here)

### Amendment 1 (2026-12-03): Ladder retired — premise eliminated, ADR declined

Trigger: note 15 verdict commit (session 14, PR #19, commit b7e246d). The
carve answer ADR-0007's condition 6 anticipated arrived, and it vetoes the
ladder permanently, exactly as written:

**CVE-2012-1182 is PATCHED on the device's smbd.** The QCFM carve recovered
the complete smbd ELF (build-id 096c5fb8…). Six disassembly passes with
computed debug-cite mapping pinned both container pulls in gen_ndr/
ndr_wkssvc.c to machine-verifiable code addresses:

- ndr_pull_USER_INFO_0_CONTAINER @ 0x2b5172-0x2b53e8 (12 debug cites, lines
  1375-1395); twin Buffers loops (backedges 0x2b5360/0x2b53ac) carry the
  per-iteration ndr_get_array_size bound = the 2012 fix.
- ndr_pull_USER_INFO_1_CONTAINER (same structure; backedges 0x2b67bc/
  0x2b6808) — identical patched form.

The vulnerable form (flat entries_read bound) appears ONLY in cite-silent
ndr_print_* functions, which the 2012 fix never touched in any build —
the classic report path, not an exploit path. Q34a's BIND-OK therefore
referred to a functionally patched surface: reachable, but hardened.

**Disposition: rungs 1-3 never run and are retired at zero device risk.**
The ladder's design (this ADR, condition 6) made this the cheapest
possible closure: the off-device carve was authorized precisely because
it could veto. It did. The chain closes CLOSED-CLEAN, not CLOSED-ANOMALY.

**Dependent question transfers, per owner directive (2026-12-03):** Q33's
uid question stays open but is repriced — with the wkssvc exploit path
gone, its payoff question is now purely the smbd-vs-devuser capability
delta for the REMAINING Samba 3.0.37 attack surface (CVE-2012-0870
process.c heap overflow and the note-08 ~18-CVE harvest). "Get code
exec" on this chain is no longer the target definition; "enumerate the
capability delta between the smbd context and devuser" is. A patched-form
verdict did not lose the avenue's residual value; it lost only its
highest-variance branch.
