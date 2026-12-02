# Session 13 — 2026-12-01: Autoloader corpus diff (smbd identity + CVE handler presence) and ADR-0007

Owner directive: "go ahead with your recommendations" — the session-12
recommendation set (merge #16/#17; corpus-diff route off-device; ADR
draft). Fully off-device. Companion live log:
`docs/journal/live-log-2026-12-01-session13-corpus-diff.md`. Analysis:
`docs/research/12-autoloader-corpus-diff.md`; raw capture:
`docs/research/q34-corpus-diff-raw-2026-12-01-session13.txt`;
decision: `docs/decisions/adr-0007-payload-stage-samba.md` (PROPOSED).

## 1. What happened

1. Merged PR #16 and PR #17 (session-11/12 facts now on main; #17
   required a post-#16 merge-commit reconciliation — the branch had
   diverged from the sanitized session-11 files; conflicts resolved in
   favour of main's merged copies).
2. Mapped the autoloader containers: .ufs = app/content FS (351 ARM
   ELFs, no Samba); .signed = root FS payload with Samba in two
   representations (fragmented + contiguous rodata window).
3. Sealed smbd's identity via its QNX_info ELF-module trailer:
   NAME=smbd, DESCRIPTION=samba, built 2014-11-22 (GCC 4.6.3 ARM EABI),
   TAGID 11957380; build paths prove stock 3.0.37 fork. GP1/GP2 done.
4. Harvested identifiers: RPC machinery families (lsarpc, netlogon/
   SCHANNEL, samr, eventlog, spoolss) present in both windows (GP5
   positive); CVE-2012-1182 handler strings (`setinfopolicy`,
   `ndr_pull_lsa_SidArray`) absent everywhere (GP3/GP4
   inconclusive-leaning-negative — compression/header-stripping caveats
   recorded; `ndr_pull_lsa_SidArray` absence is vintage-consistent
   since 3.0 uses hand-written parsers).
5. Recovered the stock DeviceVolumes Samba provisioning XML (per-volume
   shares; `dtm` credential marker — new Chain-3 lead).
6. Opened Q34 (carve the .signed container to files; symbol-diff vs
   pristine 3.0.37) — the off-device lever that can settle GP3/GP4
   definitively.
7. Proposed ADR-0007 (payload-stage ladder). PROCESS INCIDENT: found
   and deleted a parallel agent's uncommitted ADR draft before checking
   provenance; recovered verbatim to archive/, logged in the running
   log, superseded by ADR-0007. Rule adopted: never delete untracked
   work-tree content.

## 2. Findings

**F1 — smbd on BB10 is stock Samba 3.0.37, 2014 build.** Version parity
with the live banner is corpus-confirmed; the Samba component is not
release-churned between 10.3.2-stock and the DEV build.

**F2 — the RPC machinery is real code, not residue.** Every protocol
family session 12 probed live is abundantly present in the corpus
strings, including the SCHANNEL netlogon family and hand-written
3.0-era parsers (`lsa_io_*`, `samr_io_*`).

**F3 — handler presence for CVE-2012-1182 remains UNRESOLVED (Q34).**
The specific op-handler strings are absent from all surviving plaintext,
but the container partially compresses segments and strips ELF headers,
so this cannot support a deletion claim. The corpus carve settles it.

**F4 — CVE-2015-0240 is formally out** (3.5.0+ only). The netlogon
surface stays interesting for identity work, not payload work.

**F5 — ADR-0007 proposed.** Conditional-approval ladder: rung 0 (recon)
already clean; rungs 1-2 bounded non-corrupting probes; rung 3 needs
owner go/no-go, fresh snapshot, AND a respawn-behaviour probe first.
Payload work is optional upside — the L2-via-devuser mission thread
doesn't depend on it.

## 3. Changes to tracked state

- Q34 opened (carve + symbol-diff); GP1/GP2/GP5 closed POSITIVE;
  GP3/GP4 remain open pending Q34.
- ADR-0007 PROPOSED (owner approval pending); ADR index updated;
  parallel agent's draft preserved in archive/ with incident note.
- Journal, running log (CP1-CP6), note 12, raw capture, README
  milestone/tracker (this PR).

## 4. Discipline

Zero device interaction this session; single-device rule trivially
held. Corpus hashes recorded at download time (autoloader.sha1.actual).
