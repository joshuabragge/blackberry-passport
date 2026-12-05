# Running Notepad: Q40 DEV-3216 obtainability hunt (session 22)

Name: Q40 DEV-3216 obtainability running notepad (work named per owner
convention). Branch: sessions/session-22-q40-dev3216-hunt.
Purpose: close Q40 input (a) — is a DEV-signed 10.3.3.3216 autoloader
obtainable with verified provenance? — plus inputs (b) and (d) that
became checkable mid-session. Host-only; zero device contact.

## LOG 2026-12-05 — web sweep (budgeted: 4 searches + 1 extraction)

### Searches performed
1. "BlackBerry 10.3.3.3216 developer autoload SQW100-1 download" —
   landed on bb10mt.info/swap (AutoRoot v4 blog page) — BONUS: contains
   root_v3.sh (macOS/Linux root script) download link. Skipped reading
   further to conserve budget.
2. "BlackBerry 10.3.3.3216 autoloader dev vs retail difference" —
   CrackBerry forums + bb10mt.info/swap: AutoRoot v4 page explicitly
   separates "autoloader with AutoRoot" (built on DEV-signed OS) vs
   "retail" variants; BBForums quote: DEV OS autoloaders were never
   publicly released in 3216-era (only 10.3.3.498 dev_beta leaked) —
   consistent with what IA hosting shows.
3. "site:archive.org blackberry 10.3 autoloaders SQW100-1 dev beta" —
   confirmed IA "blackberry10-autoloaders" collection tops out at
   10.3.3.498 dev; no 3216 dev image hosted (matches session-21 note
   but now double-confirmed).
4. "BlackBerry DEV OS 10.3.3 3216 autoloader leaked beta download
   SQW100-1" — MSFN/"Telefoonhouder"-style mirrors (crackyducky patch
   sites) catalogued only retail 3216; Moto G slabs; no DEV-3216 hits.

### Extraction performed
- bb10mt.info/swap (AutoRoot v4 official page), via web_extract on
  search-1 hit: page confirms AutoRoot v4's flashed images are
  "officially signed DEV OS" builds bundled with bb10mt batch
  processing + patchdata; page hosts the root_v3.sh Linux/macOS
  script link; page's downloadable bundle is the exact
  bb10mt_aarch64_darwin-family binary we already run (patched2 build
  in tools/). Page mentions "version 4 fixed macOS support" — this is
   our patched2 lineage. (Page is public web; no private data sent.)

### Session-live local checks (host-only)
- tools/autoroot_v4/bb10mt_aarch64_darwin_patched2 (v0.6.0.0-beta4):
  `batch` verb EXISTS and takes --input + --script (required params).
  So the ADR-0010 standing-rule community-state item "Autoroot v4
  batch mode" is CONFIRMED PRESENT in our own toolchain. Optional
  params not yet enumerated (--help-complete reserved for R2).
- IkerXD1437 archive inner-exe hash VERIFIED: extracted member
  sha256 = 944c04fe7f3112081be368d0a3c523170a3621b1f6d784eda9f650
  2a760221db = README-claimed value EXACTLY. Archive is byte-intact
  as published. (Temp extraction removed; 3GB freed.)
- Note: we hold BOTH the Iker exe (3,057,202,736 B, hash-verified)
  AND the same-byte-count Passport_...exe from Nov 19 in downloads/
  (mtime 2026-11-19 17:49): SHASUM CHECK PENDING — if identical to
  the Iker member hash, our older download is provenance-linked to
  the Iker release (dup, safe to delete one; saves 3GB).

## Synthesis so far (input (a) answer forming)

- No public DEV-signed 10.3.3.3216 autoloader is hosted anywhere we
  can find (IA, patch-mirror ecosystems, forums): DEV 3216 exists
  only as the AUTOROOT v4 PATCHED OUTPUT — i.e., the "DEV" branding
  our unit shows is consistent with a prior-owner AutoRoot v4 flash
  (patched official image + patchdata), NOT with a leaked standalone
  dev OS. TWO independent corroborations: (i) forums: no 3216 dev
  release ever leaked; (ii) AutoRoot page: its bundles ARE the
  DEV-signed-with-patch output.
- IMPLICATION for Q40: the DEV-flavour candidate is not "obtain a
  leaked dev image" but "BUILD IT OURSELVES" — bb10mt unpack -> apply
  patchdata (our tools/autoroot_v4 patch set) -> pack -> flash,
  exactly the R2 dry-run pipeline, with the Iker exe as the
  hash-verified official-retail BASE image it was built from (his
  patch is autorun-only; ours would add the root/SSH patch set).
- This flips Q40 from "which do we obtain" toward "retail base +
  our own patch set = DEV-equivalent flavour, reproducible end to
  end with verified hashes at every stage". Supply-chain rule
  SATISFIABLE if we patch from the hash-verified official base.

## Open items carried
1. Shasum our older Nov-19 .exe vs the Iker member hash (dupe test).
2. (c) fsos carve completeness/flavour verification (unchanged).
3. R2 prep: enumerate bb10mt batch --help-complete fully.

## LOG 2026-12-05 (b) — dupe test RESULT

- downloads/Passport_10.3.3.3216_Retail_SetupBypass_by_IkerXD1437.exe
  (standalone, mtime 2026-11-19): sha256 = 944c04fe7f3112081be368d0
  a3c523170a3621b1f6d784eda9f6502a760221db — BYTE-IDENTICAL to the
  zip member and to the README-claimed value. The standalone exe IS
  the Iker release. Dupe confirmed; one copy (the zip, 2.0 GB) can be
  deleted at owner discretion to reclaim space; the exe + its
  attestation trail suffice. Both copies hash-recorded.
- Net effect on inventory: exactly ONE candidate base image family:
  retail 10.3.3.3216 (SetupBypass-patched by Iker, hashes verified at
  zip, member, and standalone level). No DEV-3216 autoloader is
  obtainable anywhere we can reach; DEV flavour must be BUILT (R2
  pipeline) from a verified base per the synthesis above.
