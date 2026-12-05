# Research note 25: P1 R2 — dry-run rehearsal verdict (session 23)

Date: 2026-12-05
Branch: sessions/session-23-r2-dryrun
Companion running notepad: docs/notepads/r2-dryrun-rehearsal-notepad.md
Artifacts: downloads/r2-rehearsal/ (out-of-repo, bulky intermediates
deleted post-stage). Zero device contact; single-device rule trivially
held. ADR-0010 R2 veto rule interpreted as: component-level lossless
reproduction + patch-byte survival = pass; container-level hash
divergence alone is expected pack behaviour, not a veto trigger.

## Verdict

**R2 DRY RUN PASSES.** The full unpack -> modify -> repack pipeline
reproduces the OS image losslessly at the component level and
preserves our patch bytes byte-for-byte through the chain.

### Evidence chain (all executed this session, host-side)

1. split of the session-22-verified retail base (Iker exe,
   sha256 944c04fe...221db): OS 3,009,479,608 B + radio 38,470,464 B.
2. unpack -c: five components (ifs/rcfs/sig2/mbr/ufs) extracted.
3. pack -c of the untouched components: succeeds; container is
   rebuilt (560 B smaller; offset tables recomputed) — container-level
   byte identity is NOT achievable and NOT required.
4. **Round-trip acceptance test:** re-unpack of the repacked
   container; ALL FIVE components byte-identical (cmp clean).
   The 10.3.2-era rehearsal had proven split+unpack only; pack is
   now proven lossless where it matters.
5. Patchability survey of the base ufs: autorun::1 == 0,
   autorun::0 == 1 at offset 0x9908b008 (context confirms the
   navigator config). Independently re-derives the community-cited
   offset AND verifies the publisher's sole-patch claim in the bytes.
6. Patch-survival test: `use.sshd` marker injected into a ufs copy
   at a zero-pad, repacked, re-unpacked — marker intact at the same
   offset. Our patch bytes survive the chain.

## Remaining before any flash (per the ADR-0010 ladder)

- **R2 completion item:** run the REAL patch set (patch.txt:
  autorun replace + root/SSH patchdata directives) end-to-end.
  Constraint discovered: the Iker base ALREADY carries autorun::0,
  so the autorun directive can only be exercised against the
  OFFICIAL UNPATCHED retail 3216 base (Passport_10.3.03.3216_
  SQW100-1-2-3-4.7z, doubly-attested hashes recorded, mirror still
  unpinned). Root/SSH directives CAN be rehearsed on the Iker base.
- **R1 backup** is the critical path (Q23): retail-flavoured flash
  destroys the current AutoRoot/dev channels; backup must precede.
- **R3 owner go/no-go** — not delegable, unchanged.

## New-Discovery vs Catching-Up (owner's standing assessment request)

- NEW: pack-verb losslessness proven (first time in project history);
  patch-byte survival proven (first time); Iker sole-patch claim
  byte-verified; community offset independently re-derived; container
  rebuild semantics characterized (pack is a REBUILDER, not a
  concatenator — this corrects the flash-image-prep notepad's
  implicit assumption of byte-identical repack).
- CATCH-UP-GRADE: split/unpack reproduction (matches 10.3.2-era
  results on the new 3216 corpus).

## Honest caveats

- The marker test proves raw-byte survival of patch payloads in the
  ufs image; it does NOT prove the patched-onboarding semantics
  (e.g., that /var/rootdata/use.sshd placement in an arbitrary zero
  pad is where the runtime looks — the REAL patch.txt directives
  place files via proper paths). The R2 completion item above
  addresses this with the real patch set.
- batch verb not exercised (primitives proven sufficient); recorded
  as a deliberate scope cut, not a failure.
