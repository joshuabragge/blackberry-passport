# Session 28 (2026-12-06): official 7z mirror hunt — PINNED AND VERIFIED

Branch: sessions/session-28-official-7z-mirror (worktree
wt-session28-7z-hunt), after PR #36 merged. Host-only; zero device
contact.

## Executive summary (plain English)

We found and secured the pristine copy of the phone's operating
system. A well-run community archive hosts the exact official
retail OS package — with its own published checksums and even a
cryptographic signature file alongside. We downloaded it (the
download itself resumable after an interruption), checked every
checksum against four separate attestations, all matching exactly,
then cracked it open and confirmed the one byte that matters: the
setup wizard is still enabled in this copy, i.e. it is the genuine
untouched official base — unlike our rehearsal copy, which had a
hobbyist's one-byte tweak baked in.

Comparing the two copies taught us something worth knowing: the
hobbyist's patch really is just one functional byte, but his
repacking left 195 additional bookkeeping bytes different. Small,
but exactly the kind of third-party residue our provenance rule
was designed to avoid — and now we don't have to accept any of it.

With this, every input for the final flash decision is assembled.
The ladder has one rung left: presenting you the complete go/no-go
package — what we'd flash, what it preserves, what it risks, how
we'd recover, and what stays behind (the protected app databases
that only a true-root future could rescue before flashing).

## What was done

1. Located direct mirror (lunar-project archive) with PGP .asc +
   OSINFO hash manifest published alongside.
2. Downloaded with range-resume (3 windows); all four hashes
   verified byte-exact against 4 attestations.
3. Extracted inner exe (7zz; BCJ2 filter defeated py7zr — CLI
   installed), split, unpacked; confirmed autorun::1 at 0x9908b008
   (true unpatched base).
4. cmp -l official-vs-Iker: 196 bytes / 6 clusters — one functional
   bypass byte + repack bookkeeping; verdict recorded.
5. fsos carve shown materially different from retail (~3.86M B):
   consistent with DEV-flavoured device image; priority minimized.
6. Docs: note 28, Q40 closure input, notepad, this journal,
   README milestone. PROVENANCE.md alongside the artifacts.

## Next steps

R3 presentation assembly (final workitem): flavour rationale,
backup attestation, dry-run evidence, recovery plan, channel
matrix, and the honest cost list (protected pim DBs lost on flash
unless root-first rescue succeeds).
