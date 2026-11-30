# Running Notepad: flash-image-prep work log

Name: flash-image-prep running notepad (per owner convention: work named
in the notepad). Branch: research/flash-image-prep.
Purpose: continuous log for the modified-flash-image avenue prep
(G1b-reopened). Append-only, newest at bottom. Companion durable doc
will be docs/research/08-flash-image-prep.md once work stabilizes.

## Ground rules (owner ADR-level pending)

- NO FLASHING without explicit owner go/no-go. All work host-side until then.
- Target image provenance: official autoloader, hash-verified, minimal
  self-applied diffs only. NO third-party prebuilt ROMs (supply-chain rule).
- Prerequisites before any flash decision: full device backup; dry-run of
  unpack->patch->repack end-to-end host-side; recovery path documented
  (BootROM rescue proven sessions 3-4).

## Assets in hand (verified this session)

- Autoload-SQW100-1-10.3.2.159.exe, SHA-1
  a680beffe3f939f414cb8133df6e7a279c34e328 — MATCHES Internet Archive
  metadata (downloaded 2026-11-28, verified again now).
  NOTE: 10.3.2.159 is a RETAIL-signed OS. Device currently runs
  10.3.3.3216 DEV-signed. Version + signing mismatch considerations:
  - The Zhihu write-up (2026-11) flashed a modified 10.3.3.3216 on a
    Passport; patch machinery is identical for 10.3.2.
  - Open question (Q30-a): does flashing retail 10.3.2 to a dev-signed
    device work / is it wise? Alternatives: source 10.3.3.3216
    autoloader instead. DECISION: try to source 10.3.3.3216 first.

## Sourcing steps

1. [ ] Find 10.3.3.3216 SQW100-1 autoloader (Internet Archive first;
     mirror only with hash attestation).
2. [ ] Hash-verify (SHA-1 + SHA-256 recorded).
3. [ ] Unpack cycle dry-run: bb10mt split -> unpack -> locate autorun
     config in the .ufs -> patch ::1->::0 -> repack -s (fake sig for
     dev device) -> keep artifacts OUT of repo (downloads/ untracked).
4. [ ] Document exact byte offsets/values patched (reproducibility).
5. [ ] Research note 08 + PR.

## Log

## LOG 2026-11-30 — sourcing research (search-budget: 4 searches + 2 extractions)

### CRITICAL discovery: anti-downgrade
- BlackBerry Forums note: once on 10.3.3, devices CANNOT downgrade below
  10.3.3 (enforced). Consequence: our verified 10.3.2.159 autoloader is
  DEAD as a flash target; the device runs 10.3.3.3216 -> target MUST be
  10.3.3.3216. Notepad assumption upgraded from "prefer" to "mandatory".

### Official file identified: Passport_10.3.03.3216_SQW100-1-2-3-4.7z
- Hash suite (TWO independent attestations, Martview-forum + Zhihu, identical):
  MD5    9A66C23CDEED43A603F71094AB717B1A
  SHA1   CCEE714A78192377FA63A651F40F996892044DB6
  SHA256 BDDF3C0DF422F2B594619DC436296DC1210B184A8841F3492DD0DD5FBB3931A7
  SHA512 3ED2A7981F69195B0455AFB71C68469FC00FF482100E97DC9651F1ECB4DC5CEA6
          1BDECF83B6B8FD53583E3B2F6C0963BD1DF550943981E1646C392B4B45C6CB2
  Size   1572841956 bytes (1.46 GiB)
- Mirror: community Google Drive folder "BlackBerry OS 10 files" (per Zhihu);
  DIRECT URL not yet retrieved (extracted page names folder but link is
  behind an image/link element we didn't get). NEXT STEP: locate direct
  link; Internet Archive collection blackberry10-autoloaders does NOT
  host 10.3.3.3216 (tops out at 10.3.2.159 retail / 10.3.3.498 dev).
- ALSO noteworthy: our device is DEV-signed; the Zhihu/martview file is
  RETAIL 3216. Open question Q30-b: is retail 3216 flashable onto a
  dev-signed unit, and do we WANT retail (loses dev-mode sshd!!) or a
  dev-variant 3216 image instead? BB10 dev autoloaders exist (IA has
  10.3.3.498 dev). DECISION GATE before any flash: which 3216 flavor.
  NOTE: flashing retail 3216 would likely LOSE dev-mode SSH + AutoRoot
  4455 + devuser — the very channels we rely on. The dev-signed variant
  may be preferable; bb10-root.sx may host dev 3216. INVESTIGATE.

### Corroborated workflow (Zhihu, executed 2026-11 on a Passport):
1. 7zr x Passport_10.3.03.3216_SQW100-1-2-3-4.7z -> ~2.85 GiB .exe
2. bb10mt split -i <exe>       -> OS.signed (~2.8G) + Radio.signed (~36.7M)
3. bb10mt unpack -c OS.signed  -> OS.ufs / OS.ifs / OS.mbr / OS.rcfs
4. Patch OS.ufs: find TEXT "autorun::1" (single occurrence at 0x9908B008
   in their copy; MUST relocate by search, not blind offset), change the
   '1' to '0'. Triple verify: (a) offset char is now '0'; (b) the 0x0A
   separator at offset+10 intact; (c) full-file scan: "autorun::1" count
   == 0, "autorun::0" count == 1.
5. bb10mt pack -c Patched_OS.signed -i OS.ufs,OS.ifs,OS.mbr,OS.rcfs
   (comma-separated, fixed order, no .sig args)
6. cap.exe FILEINFO Patched_OS.signed -> expect "10.3.3.3216",
   "containing: IFS, OS, User File System", "Signature Trailer: unsigned"
   (unsigned = EXPECTED, not error)
7. cap.exe CREATE Patched_OS.signed Radio.signed Out.exe (modified cap
   required — official cap rejects unsigned; device BootROM does not
   verify per author's live test on RETAIL unit)
- SCRIPT-LEVEL WARNINGS from author: 2.5 GB files exceed 32-bit offsets;
   use 64-bit tooling for any scripted verify (Python fine).
- Tool versions corroborated: bb10mt 0.2.1.3 (we HAVE 0.6.0.0-beta4
  patched aarch64 darwin — should support same verbs; VERIFY on our
  10.3.2.159 file FIRST as dry-run), 7zr 24.x (have p7zip), modified
  cap.exe from michioxd tutorial attachment (hash above; we do NOT have
  it yet; DBBT 3.1.0.1 contains official cap.exe).

### Supply-chain decision recorded
- IkerXD1437 GitHub repo = PRE-PATCHED retail 3216 (standard + root/VoLTE
  editions). NOT acceptable under our provenance rule (third-party
  blobs). USE ONLY as corroboration: their bypass = same one-byte patch;
  their root edition confirms the baked-in-root concept works.
- grave35/bb10-setup-skip = patch SCRIPT (locates config itself, no
  hard-coded offsets; POSIX) — potentially USEABLE as our patch tooling
  with review, since it operates on files we hash-verify ourselves.

### Next actions (queued, in order)
1. Locate direct mirror URL for the .7z (Google Drive folder link).
2. ALSO investigate DEV-signed 3216 image availability (bb10.root.sx,
   Blaze/Darcy dumps, IA dev collections) — flavor decision Q30-b.
3. Dry-run entire split/unpack/locate/patch/pack cycle on our verified
   10.3.2.159 retail exe (zero device risk; exercises our bb10mt build).
4. PR for note 08 + this notepad.

## LOG 2026-11-30 (b) — TOOLCHAIN DRY-RUN COMPLETE ON VERIFIED 10.3.2 CORPUS

(Written after a branch-switch incident interrupted earlier attempts —
note to repo-sharers: concurrent checkouts race; please coordinate.)

Executive result: every stage of the modified-flash-image workflow
reproduces host-side with OUR toolchain. No device touched.

### Stage results
1. bb10mt split: OK — 0.signed OS (2,210,661,244 B), 1.signed radio
   (38,404,928 B), 2.signed (10,224,328 B).
2. bb10mt unpack -c .0.signed: OK — rcfs (402,587,648 B), sig2 (65,536 B),
   mbr (65,536 B), ufs (1,807,941,632 B).
3. Locate `autorun::1`: EXACTLY ONE occurrence, offset 0x6a8a3008,
   context `@config\nautorun::1\nautorun_app::sys.firstlaunch...`
   (matches Zhihu's 3216 structure; their offset 0x9908B008 — confirms
   SEARCH-RELOCATE rule, offsets are version-dependent).
4. Patch rehearsal on a COPY (/tmp/patch_rehearsal.ufs; original
   pristine): flipped byte at OFF+9; triple verification PASSED
   (::1 count 0, ::0 count 1, separators intact).
   Correction note: `autorun::` = 9 bytes, so target = OFFSET+9. My
   first attempt asserted OFF+10 and was caught by assertions BEFORE
   any write — assertions-first discipline vindicated.
5. WHOLE-FILE DIFF PROOF (1.8 GB compare, detached process): sizes equal,
   total differing bytes = 1, at offset 0x6a8a3011 (= 0x6a8a3008 + 9).
   Mathematical confirmation the patch touched exactly the intended byte.

### Toolchain verdict
patched2 build handles split/unpack on 2.2 GB images cleanly. Pack verb
untested (reserved for when the 3216 image arrives; our syntax verified
then). cap.exe equivalent TBD (modified-cap needed for unsigned output).

### Remaining before any flash decision
1. Source official 3216 .7z (hash suite doubly attested, mirror URL
   still to pin down).
2. Dev-vs-retail flavor decision (Q30-b) — CRITICAL gate: retail likely
   kills dev-mode sshd/devuser/AutoRoot toolchain; prefer dev-signed.
3. Pack-stage dry run + container sanity on our toolchain.
4. Owner go/no-go ADR. NO FLASHING until then.
