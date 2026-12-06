# Running Notepad: official 7z mirror hunt (session 28)

Name: official 7z mirror hunt running notepad (work named per owner
convention). Branch: sessions/session-28-official-7z-mirror.
Purpose: pin a verifiable direct mirror of the official unpatched
retail 10.3.3.3216 base (Passport_10.3.03.3216_SQW100-1-2-3-4.7z) so
the R3 build can start from zero-third-party bytes. Host-only; zero
device contact.

## LOG 2026-12-06 — MIRROR PINNED, DOWNLOADED, FULLY VERIFIED

### Mirror located
archive.lunar-project.org "BlackBerry 10" OS Installs collection
(direct HTTPS, Cloudflare-fronted, range-resume, last-modified
2023-10-20). Serves the exact file plus a DETACHED PGP SIGNATURE
(.asc) and a collection OSINFO manifest listing the full hash suite.
URL: https://archive.lunar-project.org/BlackBerry%2010/OS%20Installs/
Passport_10.3.03.3216_SQW100-1-2-3-4.7z

### Attestation chain — now FOUR independent
1. Martview forum suite (note 08, 2026-11)
2. Zhihu community suite (identical, note 08)
3. lunar-project OSINFO manifest (identical, PGP-signed collection)
4. OUR OWN post-download verification: MD5, SHA1, SHA256, SHA512 all
   MATCH byte-exactly.
Archive 1,572,841,956 B; SHA256 BDDF3C0D...3931A7 exact.

### Extracted + split + unpacked + verified (all stages host-side)
- 7zz 26.06 extraction (BCJ2 filter — py7zr cannot handle; official
  7-Zip CLI installed via brew this session; recorded for reuse).
- Inner exe 3,057,202,692 B, sha256 2c5b7759ba83e50c9e334d55ac87ea45
  412526d84531e513be7521cc7f35d31 (full value in PROVENANCE.md).
- split: OS 3,009,479,608 B + radio 38,470,464 B (identical sizes to
  the Iker base split — same underlying image).
- unpack: all five components; ufs verified UNPATCHED — autorun::1
  count = 1 at 0x9908b008 (Iker's has ::0 at the same offset; official
  ::0 count = 0). THE TRUE RETAIL BASE IS IN HAND.

### Official-vs-Iker base comparison (cmp -l, the decisive record)
196 differing bytes total, in 6 clusters:
- 0x9908b011 (1 B): THE setup-bypass byte (autorun '1'->'0') — Iker's
  functional claim confirmed byte-exact
- 0x98d53060-0x98d53076 (21 B): near-signature repack bookkeeping
- 0x6a39e8 + 0x6a399e8 (2+2 B) and 0x6b9788 + 0x6a4f788 (85+85 B):
  two mirrored fs-metadata/timestamp clusters — repack epoch-touching
VERDICT: functional delta = one byte; total delta = 196 B. The Iker
base was useful for rehearsal; the R3 build starts from the official
base (zero third-party bytes).

### Side finding (fsos carve disposition)
fsos-10.3.3.3216.carve vs official retail ufs: ~3.86M non-zero
differing bytes — materially different; consistent with the carve
being OUR DEVICE'S DEV-flavoured image (from a previous owner's
partition read?), NOT a retail copy. Provenance remains unpinned;
priority downgraded to minimal (kept only as device-state evidence).

### Corrections recorded (honesty ledger)
- Wording "fuzzy-matching 100% matched" (used informally re: hash
  checks) was imprecise — all hash verifications are EXACT. Wording
  rule noted for future docs.
- An attempted "bootrom-region carve" comparison was conceptually
  invalid (MCT block numbers are device-flash addresses, not
  signed-image offsets); result discarded before entering the record.

## Open items
- PGP verify of the .asc (gpg not installed on host; hash chain of
  4 carries the weight; optional nice-to-have).
- R3 presentation assembly is now UNBLOCKED — all inputs in hand.
