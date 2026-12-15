# Research note 61: L1 hash-source hunt — container closed, sig2 bodies not plain hashes; the mechanism question now points at the SBL binary itself

Date: 2026-12-15 (session 61, fully OFFLINE — zero device contact)
Branch: sessions/session-60-verifier-recon (continuation)
Companion: ADR-0016 (runtime kernel-takeover lane, ACCEPTED)
Serves: note 60's decisive-unknown (L1 expected-hash source).

## Observations

| Measurement (offline) | Interpretation | Route-B check |
|-----------------------|----------------|---------------|
| base.0.lst = 67 bytes of bare filenames | No component digests in the .lst — the manifest is not the hash source | Eliminates one candidate cleanly |
| base.0.3.mbr component is NOT a disk map: it is a full **"QNX v1.26b Boot Loader"** x86 boot-sector image (16-bit code, INT-13 class; strings: Unsupported BIOS / RAM Error / Disk Read Error / **Missing OS Image** / **Invalid OS Image** / Unsupported Multi-Boot), partition entry start=24576 size=1024000 sectors, plus structured body @0x2000 (blob-headed, sha256-like fields present) and id-walk tables @0x3000 | The "mbr" slot component ships an actual boot loader — this is boot-chain material INSIDE the flashable container; body @0x2000's hash-dense layout is the best candidate for slot-level digest metadata | NEW attack surface: the loader itself is flashable via L0 |
| Whole-file brute-hash hunt (sha256/sha1/md5/sha512) of stock IFS, rcfs, ufs (streamed), mbr — searched inside: sig2 (full), mbr (full), ufs head, IFS itself | **ZERO matches anywhere in the container** for any component's own digest | The container nowhere stores a plain content hash of its components |
| QNXH-OS-1 / QNXL-OS-1 record bodies: two 64-byte blobs + length fields (0x40-marker, 53, 208) — decoded structurally (note 60), no plain-hash correspondence found | The records are keyed (HMAC-class), asymmetric signatures, or digest other state — NOT recompute-able component hashes | Consistent with note 44's earlier suspicion ("worst case a structural check") |
| sig2 32-byte prefix c166b847... | Likely the certificate/digest anchor — needs the QNXH-body keying to interpret | — |

## Verdicts

1. **Container-closed:** no plain hash of the IFS (or any
   component) exists anywhere inside the flashable container.
   Therefore, IF L1 (note 57's boot-time IFS rejection) is a
   hash check, its reference value is NOT stored in the
   container we flash.
2. **The remaining candidate store is the SBL-side binary**
   (boot0/boot-area territory — the community conversion doc
   rewrites exactly that region) or keyed/signature
   verification with SBL-held key material.
3. **The mbr-component discovery is a new lever:** a flashable
   boot-loader artifact with "Invalid OS Image" logic — whether
   IT participates in L1 is now a decode target. (Caveat, owner
   flagged: the x86-class boot code suggests this component may
   be vestigial for an ARM Snapdragon boot — the structural
   0x2000 blob may be the live part. Neither is decoded yet.)

## The honest fork (unchanged from note 60, now sharper)

- Fork A: L1 = keyed/signature with keys in the SBL → boot-area
  lane stays walled software-only → ADR-0016 runtime lane
  becomes THE path, boot-area work demotes to "nice-to-have".
- Fork B: L1 = recompute-able digest held SBL-side in a
  flashable region → kernel lane reopens via L0 (flash IFS +
  updated reference).

Distinguishing experiment (offline, cheap): full decode of the
SBL region from the banked boot-area images + the mbr component
blob; look for digest-compare loops referencing IFS-load code.

## Next steps

1. SBL/mbr-component disassembly pass (offline; the 0x2000
   blob first — hash-dense fields scream digest table).
2. ADR-0016 lane kickoff: E1 exception-level census probe
   (read-only, root lane), E3 Windermere DTB build (offline).
3. Community outreach package (CMD56 grammar + sig2 record
   structure + boot-loader strings) — the SBL-verification
   question is exactly the kind of thing balika011-class folks
   have bitten through on other trains.

## Honesty ledger

- Device writes: NONE. Device contact: NONE. All work offline.
- The mbr-component = boot-loader reading is high-confidence
  (explicit version strings) but its RUNTIME ROLE on msm8974 is
  unconfirmed — labeled inference, decode queue holds.
- No claim made about which fork is true; the note exists to
  sharpen the next decode pass.

## Sources

- downloads/s57-flash/* (base.0 container split, null-control
  IFS bit-identical to stock — note 57 pipeline validation)
- downloads/official-3216-extract/split/base.0.2.sig2
- tools/ifs_splice/ (chunk-splice context, note 57)
- note 44 (container dossier), note 57 (L1 verdict matrix),
  note 60 (stratigraphy), ADR-0016 (runtime lane)
