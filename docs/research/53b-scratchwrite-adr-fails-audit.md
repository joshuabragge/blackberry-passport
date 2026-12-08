# Research note 53-addendum: the scratch-write ADR fails its own
# audit — raw block I/O is standing-rule blocked and R6 holds no
# boot0 bytes

Date: 2026-12-08 (session 53b, OFFLINE only — no device contact)
Serves: ADR-0013 correction; owner due diligence before any fire.

## The audit trail

Owner asked "verify backup first" before approving the fire. The
verification yielded three findings:

1. NOTE-46 REDFINITION: R6 was completed as PPS state capture +
   boot_region snapshot + geometry confirmation (note 46 §1-2),
   NOT as raw byte dumps. Reason: raw dd of boot0 fails ENOTTY
   (note 37 §3). No raw-byte copy of boot0 exists anywhere —
   on the Mac, on the device, or in the repo.
2. NOTE-37 STANDING RULE: "do not poke raw block devices from
   the live phone" — repeated raw probes coincided with service
   stack destabilization. ADR-0013's wp_scratch design violates
   this rule by opening /dev/emmc/boot0 directly.
3. UNSURVEYED PREMISE: ADR-0013 assumed "first 4 KiB of boot0
   is addressable" — but every accepted write so far (session
   51's rc=0 fire) went through the DRIVER's devctl interface,
   never through raw node I/O. The ENOTTY pattern strongly
   suggests raw node I/O is blocked, making the read-backup
   step (STEP 2, mandatory, hard-abort-on-failure) fail before
   any write is attempted. The experiment would have produced
   NO hypothesis discrimination — only a third outcome ("raw
   access blocked") that we already had evidence for.

## The Silver lining: the gate did its job

The owner's "verify backup first" reflex caught a design flaw
that would have cost a session and added noise to the ledger,
before any device contact. Logged as a project win.

## Consequence for the campaign

The (a)/(b) hypothesis split (note 35) survives, but the
discriminator experiment as designed cannot run. Four
replacement paths are identified in the corrected ADR-0013:

- P-1 devctl-mediated write probe (decode the RW codes' full
  handler behavior)
- P-2 raw-access enablement via driver configuration
- P-3 filesystem-layer write through mounted boot extents
- P-4 offline WP-state determination via CMD56 vendor surface

All four are DECODE-FIRST (offline disassembly/documentation)
before any device contact; none fire without a revised owner
gate. The immediate next session is offline decoding of P-1/P-2,
which requires zero device interaction.

## Ledger

- ZERO device reads, writes, or connections this session
- ADR-0013 corrected in place (supersession banner + correction
  section); original design retained
- wp_scratch.c remains in tools/device-probes/ tagged as
  non-executable on this device in its current form
