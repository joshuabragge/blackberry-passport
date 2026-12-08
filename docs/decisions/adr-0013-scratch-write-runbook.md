# ADR-0013: Boot0 scratch write-and-readback experiment

Status: PROPOSED (awaiting owner gate)
Date: 2026-12-08 (session 53)
Depends: ADR-0001 (software-only), R6 (boot-partition backup),
notes 33/34/35 (setter grammar, fire accepted, no observable
change, read-only avenue exhausted)

## Context

Note 34 logged the first accepted device-write (the WP setter,
rc=0 via uda0). Note 35 proved no read-only instrument can
distinguish hypothesis (a) "WP permanent, chip silently
refused" from hypothesis (b) "WP was power-on-clear, fire was
a no-op". Only a direct write to protected media can settle it.

## Decision

Execute ONE bounded experiment, then stop:

1. Compile a single-purpose binary (wp_scratch) that, in one
   process, atomically: reads and saves the first 4 KiB of
   /dev/emmc/boot0 (to RAM AND /tmp on device), writes a
   4 KiB pseudo-random pattern to sector 0, forces it to
   media, reads it back via a fresh O_RDONLY handle, compares,
   and then RESTORES the saved bytes immediately — verifying
   the restore byte-exact — regardless of the write outcome.
2. Pull the raw transcript to docs/p2-artifacts/raw/.
3. Publish the verdict matrix in note 36 and close the
   campaign question either way.

## Safety envelope

- Surface touched: first 4 KiB of boot0 ONLY (8 sectors at
  LBA 0). Nothing else on the chip is addressed.
- Restore happens INSIDE the same process invocation, before
  the verdict prints — no window where the head is left
  modified unattended.
- The R6 full-chip backup remains the last-resort recovery;
  this experiment does not rely on it, but it covers the case
  where the in-process restore itself is blocked by WP.
- Failure semantics: write-refused => hypothesis (a)
  confirmed, no data touched. Write accepted + readback
  mismatch => INCONCLUSIVE, halt, investigate. Write accepted +
  readback match + restore verified => hypothesis (b)
  confirmed, lane (a) PROVEN.
- The binary hard-aborts BEFORE any write if the backup read
  fails or is short.

## What this buys

- (a)-outcome: campaign ends with the truth; lane (a) closed;
  effort pivots to lane (c) (RAM handoff), unaffected.
- (b)-outcome: write lane to boot partitions proven
  end-to-end from QNX; the stage3 chain install for permanent
  unlock becomes the next owner-gated step.

## Explicitly not in scope

- Writing anything beyond the 8-sector scratch window.
- Any change to boot chain content, sig2, or the OS regions.
- Retrying or re-firing the WP setter in this session.
