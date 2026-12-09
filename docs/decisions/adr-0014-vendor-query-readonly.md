# ADR-0014: Read-only vendor-query devctl (0x42001a75) probe

Status: PROPOSED (owner approved the read-only query lane 2026-12-08; fire pending device reachability)
Date: 2026-12-08 (session 55)
Depends: ADR-0013 correction paths P-1/P-4 (note 38); note 26
(CMD56 conventions); note 35 ((a)/(b) hypothesis split)

## Context

Note 38 recovered the driver's second devctl dispatcher and
the CMD56 vendor grammar with candidate passwords, entirely
offline. The vendor-query code 0x42001a75 (512-byte RW buffer)
routes into the driver's OWN Toshiba diagnostic sequences —
sub-op selected by driver ctx[0xC0] (a capability bitmask
assembled at init from EXT_CSD fields, 0xc140: `str r0,[r5,
0xc0]` after `r0 = 1 << (4+X)`). The driver itself executes
the CMD56 frames (with its own embedded passwords); the caller
supplies NO chip-mutating bytes. All three live sub-ops are
read-flavored (result bytes copied to the caller's buffer).

## Decision

Fire the read-only vendor-query bundle against uda0 once the
device's SSH lane recovers:

1. `0x42001a75` (512 B) — the vendor query proper
2. `0x40011a46` / `0x40001a45` / `0x40101a44` (1/1/16 B cache
   reads) — driver-context snapshots for interpretation
3. Snapshot the private slog2 buffer before and after (rejected
   ops are timestamp-logged there — note 35 telemetry)

No WP setter codes. No writes to any media. Buffer is zeroed
before each call; results are hexdumped verbatim to the raw
artifact. If the setter's poll path ("er_wp 0x%x" /
"wp 0x%x" strings — these feed the driver's OWN post-switch
logging at 0x16da0 region) appears in the returned data, we
have the boot-WP state read without touching it.

## Safety envelope

- Surface: /dev/emmc/uda0 devctl interface only. No boot0
  node access (raw-I/O standing rule respected — note 37).
- The executed CMD56 frames are the DRIVER'S OWN, already
  exercised during normal enumeration/health polling
  (sdmmc_device_health_devctl uses the same machinery).
  Worst case = a rejected devctl (rc!=0), which the private
  buffer logs and which has been survived 32+ times already
  (session 50 sweep).
- One exception, disclosed: we cannot prove from static
  analysis alone that NO sub-op mutates state. The mitigation
  is that these code paths run during NORMAL driver operation
  (enumeration, health checks), so whatever they do has
  already been done to this chip thousands of times by the
  driver itself. Risk is bounded to "what the driver already
  does at every boot."

## What this buys

- If the 512-byte result contains the EXT_CSD 0xAB (BOOT_WP)
  value or its echo: the (a)/(b) discriminator from note 35
  is answered read-only, with zero writes.
- If all four calls are refused or return emptiness: evidence
  the vendor lane is inert from userspace on this build —
  honest negative result, banks as note 39 verdict.

## Explicitly not in scope

- Firing the WP setter (any mode) — that was note 34's fire.
- Writing anything, anywhere, for any reason.
- Re-attempting the scratch-write test (ADR-0013 original) —
  still blocked by the raw-I/O standing rule.
