# ADR-0013: Boot0 scratch write-and-readback experiment

Status: SUPERSEDED-IN-PLACE (correction 2026-12-08, session 53b —
pre-fire audit found the design non-executable and rule-violating;
see §Correction below. Original design retained for the record.)
Date: 2026-12-08 (session 53)
Depends: ADR-0001 (software-only), R6 (boot-partition backup),
notes 33/34/35 (setter grammar, fire accepted, no observable
change, read-only avenue exhausted)

## Correction (session 53b, BEFORE any fire — owner asked for backup verification first)

The owner chose "verify backup first" and the audit invalidated
this ADR on three independent grounds:

1. **No raw-byte boot0 backup exists.** Note 46 (session 46)
   redefined R6 before it ran: raw dd of /dev/hd* and
   /dev/emmc/boot0 returns ENOTTY — the block-device resource
   manager refuses raw partition reads even to root. R6 landed
   as a PPS state capture + boot_region snapshot. The claim
   "R6 covers restore" in §Safety envelope below is FALSE as
   written. The wp_scratch in-process backup read would itself
   fail ENOTTY, hard-aborting at STEP 2 — the experiment would
   yield NO discrimination between hypotheses (a) and (b).
2. **Standing-rule violation.** Note 37 records the project's
   standing rule: "do not poke raw block devices from the live
   phone" — repeated raw probes historically destabilized the
   service stack (socket-disconnect flapping). wp_scratch as
   designed does exactly that.
3. **The premise "first 4 KiB of boot0 is addressable" was
   never validated.** Sessions 50-51 wrote through the DRIVER's
   devctl surface, never through raw node I/O. The ENOTTY
   evidence suggests raw node I/O is blocked, making the whole
   read-modify-write design moot on this device as configured.

### What survives

- The verdict matrix (refused / match / mismatch) remains the
  right frame for ANY eventual write probe.
- The single-process atomic design remains good practice.
- wp_scratch.c remains a useful artifact for an environment
  where raw node I/O works (e.g. a kernel we control later).

### Paths that remain open for the (a)/(b) discrimination

- **P-1: devctl-mediated write probe.** Determine whether the
  driver exposes a WRITE through its own devctl family (the
  RW codes 0xC0201a76/7c decoded as INFO_RW; candidate for a
  write-behind-handler route). Decode-first, read-only.
- **P-2: raw-access enablement.** Find how the driver's media-
  state gate grants "active disk unit" status (note 34's rc=5
  fix worked via uda0); whether boot0 can be presented as an
  active unit through driver configuration (mount flags,
  driver args, resmgr config) — decode-first, offline.
- **P-3: file-system-layer write.** The fs-qnx6/rcfs stack
  sits ABOVE io-blk; if any boot-partition filesystem object
  is mounted writable and maps to boot0's extents, a file
  write could exercise the WP question through the normal
  kernel write path. Decode-first, offline.
- **P-4: owner-consultation.** Ask whether Toshiba WP state
  after the accepted setter fire is determinable offline via
  the CMD56 vendor-command surface (note 26), avoiding any
  live raw probe at all.

NONE of these fire without a fresh owner gate on a revised ADR.

## Original design (retained, not executable as written)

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
