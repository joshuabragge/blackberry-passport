# Playbook: AI-Assisted Vulnerability Research on the Passport

Status: ACTIVE — standing methodology for any agent working exploit/code-analysis
avenues on this device.
Owner sign-off basis: owner directive 2026-12-02 ("best-practice approach …
document it so future agents can clearly look at it and remember to leverage it").
Complements ADR-0005 (single-device rule), ADR-0007 (payload gating),
note 10 (composition framework).

## Purpose

This is the project's standing recipe for turning "we can reach a service"
into "we know whether it is exploitable, and what exploiting it costs" —
while never risking the single irreplaceable device before the answer is
known. Future agents: read this before starting ANY exploit-avenue task,
and record deviations from it in your session log.

## The ladder (run in order; never skip a rung)

1. **Free intel sweep** (zero device risk)
   - Version fingerprint from banners, trailers, build paths — but treat
     the banner as a HYPOTHESIS, not a fact. Check whether the vendor
     re-released the same version string with security patches after the
     original release (Samba 3.0.37: released 2009-10, re-patched 2010-06
     and 2012-04 — the 2014 device build could be either variant).
   - Harvest every published CVE for the exact component AND vintage;
     note public exploits (EDB, Metasploit) but do not assume they apply
     (see trap 3 below).
   - Capture artifacts + hashes in `downloads/` (gitignored) and record
     provenance in the research note.

2. **Diff-and-fingerprint** (zero device risk)
   - Download pristine vulnerable source AND the patched re-releases.
   - Diff them; convert each patch hunk into a binary-observable
     fingerprint (loop bounds, added constants, renamed symbols, string
     literals). Record the fingerprint list in the research note.
   - Establish which source files are actually COMPILED into the target
     (Makefile/objs) and whether server pieces load as plugins — a
     vulnerable function that is never linked or dispatched is not an
     attack surface.

3. **Carve-and-diff vs the device binary** (zero device risk — Q34)
   - Extract the component from the .signed container; symbol/string/
     constant-diff against BOTH pristine and patched builds.
   - Output: patch-state verdict (vulnerable variant / patched variant /
     inconclusive-with-confidence-bounds).

4. **Reachability confirmation** (device session, read-only probes only)
   - Confirm the exact pipe/opnum/service the bug rides is open on THIS
     device (e.g. session 12 sweep). A CVE is not a surface until its
     preconditions are met on the target.
   - Resolve the privilege question of the victim process (what uid does
     a successful exploit land at? Q33-class facts). Payoff, not just
     feasibility, gates the next rung.

5. **Precondition rungs under an approved ADR** (device session, gated)
   - Respawn/recoverability probe FIRST (prove the victim restarts after
     a crash before any memory-corruption attempt).
   - Then the lowest-risk malformed-input rung, per the ADR's conditions
     and kill criteria.

6. **Payload development OFFLINE whenever possible**
   - Build a local replica of the vulnerable service (same version, even
     cross-compiled to the same arch) and develop against it — the device
     is never the debugger. Only the final, rehearsed rung touches glass.

7. **Record every decision point for the owner** (never decide alone)
   - Any irreversible, destructive, or payoff-changing decision is written
     down as an ADR/proposal row and left for owner go/no-go.

## Traps this project has already dodged (do not re-enter them)

1. **Banner-as-fact trap** — "Samba 3.0.37" did not distinguish the 2009
   vulnerable tarball from the 2012 patched re-release. Diff, don't trust.
2. **String-absence trap** — plaintext handler strings absent in a
   partially-compressed container is LOW-weight evidence (Q34 opened for
   exactly this reason).
3. **Public-exploit portability trap** — the Metasploit CVE-2012-1182
   module targets \lsarpc + PIDL LSA code, but Samba 3.0.x serves LSA via
   hand-written parse_lsa.c; the official 3.0.37 fix lands in
   ndr_wkssvc.c. The public exploit path may simply not exist on this
   vintage even when the CVE "includes" it. Check which parser style the
   target vintage actually compiled before burning a device window.
4. **Uncoded-code trap** — a function present in source but not in the
   build objects (or built as an unloaded plugin) is not exploitable.
   Check Makefile/objs and plugin layout.
5. **Empty-output trap** — devuser tools returning empty output is
   AMBIGUOUS between "absent" and "unreadable" (session 10, Qnet check);
   record INCONCLUSIVE, never absence.
6. **Busy-channel trap** — one device session at a time; announce any
   device-state change (priority queue, PR #15 serialization rules).

## Exit criteria for any exploit avenue

- VERDICT: vulnerable-variant confirmed (proceed to ADR rungs), or
  patched/inapplicable (close chain with evidence), or bounded-inconclusive
  (next cheapest discriminator named).
- Every claim sourced; raw captures in `docs/research/`; decision left to
  owner where ADR-0005/0007 require it.
