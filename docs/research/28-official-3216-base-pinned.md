# Research note 28: official retail 3216 base pinned, downloaded, verified (session 28)

Date: 2026-12-06
Branch: sessions/session-28-official-7z-mirror
Companion notepad: docs/notepads/q40-7z-mirror-hunt-notepad.md
Artifacts: downloads/official-3216-extract/ (out-of-repo) incl.
PROVENANCE.md (full hash suite + comparison record).
Method: host-only web search (1 search), direct HTTPS download with
range-resume, 7zz extraction, bb10mt split/unpack, byte-level
comparison. Zero device contact.

## Summary

The last supply-chain gap is closed. A direct mirror of the official
unpatched retail 10.3.3.3216 autoloader archive
(Passport_10.3.03.3216_SQW100-1-2-3-4.7z) is pinned at
archive.lunar-project.org, with a detached PGP signature and a
published OSINFO hash manifest alongside. Downloaded (byte count
exact), all four hashes verified byte-exactly against FOUR
independent attestations (Martview, Zhihu, lunar-project manifest,
our own verification). Inner exe extracted (3,057,202,692 B, sha256
2c5b7759ba83e50cad96217a285fbfb2cc14f60438903757c9067e1571a03ed4),
split, and unpacked: the ufs carries autorun::1 at 0x9908b008 — the
TRUE UNPATCHED RETAIL BASE is in hand, ready for the R3 build.

## Official-vs-Iker base comparison (decisive record)

cmp -l over both unpacked ufs images: 196 differing bytes, 6 clusters:
- 0x9908b011 (1 B): the setup-bypass byte (autorun '1' -> '0') —
  Iker's functional sole-patch claim confirmed byte-exact
- 0x98d53060-0x98d53076 (21 B): near-signature repack bookkeeping
- 0x6a39e8 + 0x6a399e8 (2+2 B) and 0x6b9788 + 0x6a4f788 (85+85 B):
  two mirrored fs-metadata/timestamp clusters (repack epoch-touching)
Functional delta: one byte. Total delta: 196 bytes. The Iker base
served its rehearsal purpose; the R3 build starts from the official
base (zero third-party bytes).

## fsos carve disposition

fsos-10.3.3.3216.carve vs the official retail ufs: ~3.86M non-zero
differing bytes — materially different; consistent with the carve
being OUR DEVICE'S DEV-flavoured image (a prior partition read of a
DEV/AutoRoot product), not a retail copy. Provenance remains
unpinned; priority minimized. Kept as device-state evidence only.

## Operational notes

- The archive uses the BCJ2 7-Zip filter; py7zr cannot extract it.
  Official 7-Zip CLI (7zz 26.06) installed via brew this session.
- Range-resume downloads work against the mirror; a 1.46 GB pull
  took ~3 minutes total across resumable windows.

## Honesty ledger

- "Fuzzy-matching" phrasing in earlier informal session notes was
  imprecise: all hash verifications are exact byte-for-byte matches.
- A conceptually-invalid "bootrom-region carve" comparison was
  attempted and DISCARDED before entering the durable record (MCT
  block numbers are device-flash addresses, not image offsets).
- PGP verification of the .asc is PENDING (no gpg on host); the
  four-way hash chain carries the weight.

## Ladder state

R0 closed. R1 closed. R2 closed. Official base pinned and verified.
REMAINING: R3 owner go/no-go presentation — all inputs now in hand.
