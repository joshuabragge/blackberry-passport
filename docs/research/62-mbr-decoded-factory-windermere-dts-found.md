# Research note 62: mbr component fully decoded (no IFS digest — FMT table + verify bitmap); community kernel tree contains FACTORY windermere DTS — runtime lane unblocked

Date: 2026-12-15 (session 62, fully OFFLINE — zero device contact)
Branch: sessions/session-62-sbl-decode-dtb
Serves: note 61's fork A/B discriminator; ADR-0016 E3 (DTB build).

## Decisive observations

| Measurement (offline) | Interpretation | Route-B check |
|-----------------------|----------------|---------------|
| mbr component (base.0.3) complete byte map: [0] x86-class QNX v1.26b boot loader; [0x2000] hash-dense 287-B structured region; [0x3000] ID-walk u32 tables (0x08xx chains); [0x30c0] FMT table (small IDs 0x31–0x3f interleaved with 0x84x/0x85x hash-chain indices, 8 groups + 2 bare 0x3e/0x3f); [0x3144–0x61b8] sparse bit-map (~15 KB, 0xFF-dominant, single-bit entries at regular strides — verify-class or bad-block table); [0x61bc+] zeros | The "mbr" slot component = boot metadata, NOT a plain disk map; contains NO IFS content digest (whole-file brute-hash hunt already negative, note 61) | Consistent: L1's reference value is genuinely not stored in any flashable container component |
| The 0x2000 dense region: header (0x68191122/0x4e2910ca + version 0x21) then digest-class 32-B pair (0x8c1ee8c3...ebf9bfcb), length fields (0x400/0x3e80/0x3503/0x7cff0/0x42c6e — 0x7cff0×8=4,095,984 ≈ rcfs-derived scale; 0x42c6e=273,518 plausibly an image body size), and tag=0x101 endpoint records (0xf9fe, 0xc000/0xbfe5) | Reads as an SBL-class manifest/digest block over OTHER boot components (rcfs-scale lengths), not over the IFS | Decode of the 32-B pair pending — candidate: rcfs digest. REOPENED as a live question (would make SOME container-internal digests real) |
| downloads/android_kernel_blackberry_msm8974 = BlackBerry's own Passport kernel tree (git, commit 211f5a6b "synaptics: firmware updater changes"), with arch/arm/boot/dts/msm8974pro-pm8941-wolverine*.dts listing qcom,board-id **0x87002c0a "windermere emea"** (rev 5 variant in the -5 file) | THE PASSPORT'S OWN BOARD IS A FIRST-CLASS TARGET of its factory kernel: the -5 DTS builds a DTB for windermere EMEA rev5 = this SQW100-1 | ADR-0011's from-scratch DT skeleton is superseded: build DTBs straight from the factory tree (authoritative [BB] sourcing, better than [ML]+authored) |
| msm8974pro-pm8941-wolverine.dts also carries all four windermere board-ids (0x840/0x850/0x860/0x870-02c0a) | Kernel DTS includes our board for the non-rev5 variant too | Two candidate DTBs to build; rev5 (-5) matches the live device's revision string ("WindermereEMEA Rev:05") |

## Verdicts

1. **Container-closed stands (note 61) — with one reopened thread:**
   the IFS has no digest anywhere in the container, but the
   0x2000 block MAY digest the rcfs (lengths match rcfs scale).
   Test EXECUTED (same session): sha256/sha1/md5/sha512-half of
   rcfs (whole, head 0x3e80, body 0x400+), ifs, sig2 — and a
   byte-search of the pair inside rcfs/sig2/ifs — ALL NEGATIVE.
   The 0x2000 digest-class pair corresponds to NOTHING hashed
   plainly in the container. Conclusion: every container-side
   digest-class field is keyed/asymmetric or points at off-
   container state. The L1 question stays: WHERE does the boot
   chain get the IFS expectation? Now pointing squarely at
   SBL-side state (boot-area images — decode pass queued on the
   banked boot-region dumps; balika011's passport_stage3 (in-tree,
   LICENSE + apps + rpm + make_stage3) proves the community can
   REPLACE these stages on this device).
2. **ADR-0016 E3 unblocked at a stroke:** no more from-scratch
   DT authoring — the factory wolverine/windermere DTS files
   ARE the Passport's device trees. E3 becomes "build
   msm8974pro-pm8941-wolverine-5.dtb from the factory tree"
   (bounded compile, toolchain = community qnx65/gcc or any
   arm dtc). The port/windermere skeleton (s48 worktree) folds
   in as documentation of our own recon, no longer load-bearing.
3. **The mbr-component blob decode remains valuable:** if the
   rcfs digest is there and recompute-able, L0 flash-time
   framing rules get tighter (and note 44's "structural only"
   verdict gets refined: structural + component digests).

## Next steps

1. Test the rcfs-digest hypothesis (one offline hash pass vs
   the 32-B pair at mbr+0x2020) — closes or confirms the last
   container-internal digest question. **DONE this session:
   ALL NEGATIVE** (see verdict 1).
2. E3: build the wolverine-5 DTB from the factory tree (E3b:
   full zImage build with windermere-5 defconfig — larger job,
   next session).
3. E1 exception-level census probe on-device (read-only root
   lane) when device session resumes.
4. SBL-side IFS-expectation hunt: decode the banked boot-region
   dump (q40-bootrom-dump files) + passport_stage3 make_stage3
   ELF to learn the boot-chain's image-acceptance criteria.

## Honesty ledger

- Device writes/contact: ZERO. All offline file analysis.
- The "0x2000 block may digest rcfs" is a LENGTH-SCALE
  inference (0x7cff0×8≈rcfs magnitude) — labeled inference,
  test queued, not claimed.
- The factory-DTS-is-board-truth claim is direct evidence
  (explicit board-id comments in BlackBerry's own tree).

## Sources

- downloads/s57-flash/base.0.3.mbr (full byte map, this note)
- downloads/android_kernel_blackberry_msm8974 (git tree,
  wolverine/windermere DTS files, commit 211f5a6b)
- downloads/passport_stage3 (balika011 boot-chain payload kit)
- notes 44/57/60/61; ADR-0011/ADR-0016; ADR-0007-family raws
  (q40-bootrom-dump)
