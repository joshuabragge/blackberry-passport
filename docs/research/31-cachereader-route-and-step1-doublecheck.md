# Research note 31: cache-reader route found — the chip's true current WP byte IS readable read-only; step-1 double-check requirement satisfied on paper

Date: 2026-12-08 (session 50d, OFFLINE decode — zero device contact)
Branch: sessions/session-50-wp-state-query
Serves: owner directive "double-check those values in step 1 are
what the device currently has" — prep for the owner-gated fire.
Binary: downloads/devb-sdmmc-rim-msmsdcc.bin (live-verified cksum).
Corrections to: note 29 ("poke is the peek" verdict).

## Decisive observation

| Measurement (decoded) | Interpretation | Route-B check |
|-----------------------|----------------|---------------|
| Dispatcher (fcn.00011060) full pair-map decoded: 0x40241a79 (QUERY_A) → handler 0xce78 → calls fcn.0000cc82 | QUERY_A's handler IS the driver's cache-reader — the same function the WP setter consults for its "old value" | Contradicts note 29's "no peek exists": the read path exists |
| Handler 0xce78: calls fcn.0000f182 (media-present?), then fcn.0000cd3c (the rc=48 gate), THEN fcn.0000cc82 (cache read) with output stored at [req+0x28]/0x30 | The read happens — but only after passing the caps gate that returned rc=48 in runs 1-2 | The gate, not a missing interface, is why runs 1-2 failed |
| Gate fcn.0000cd3c: checks [state+4]&0x20 plus [state+0xf8]&0x800 | Capability bits currently off for eMMC boot-area context | Whether they're off because the caps are genuinely absent, or because the request named the wrong LUN/partition, is resolvable: the request's LUN index fields (ctrl [+0xa], unit [+0xb]) were all zero in runs 1-2 |
| Handler 0xced0 (code 0xC0181a78) builds raw command frames: length check (4..0x200), gpio_get_input alloc, frame [cmd>>8][cmd&0xff] + data, fcn.00007758 (queue?) | A RAW COMMAND PASS-THROUGH devctl exists in the family (0xC0181a78) — building arbitrary MMC command frames | Potential independent route to reading EXT_CSD[173]: send CMD8/CMD6-style read directly; also the fallback if the caps gate can't be satisfied |

## What this means for step 1

1. The chip's TRUE current WP byte (cached EXT_CSD[0xAB]) is
   readable via QUERY_A (0x40241a79) **provided the request names
   the correct ctrl/unit indices**. Runs 1-2 used index fields
   all-zero, which passed validation but may have addressed the
   wrong table entries — failing the caps gate (rc=48).
2. Before any setter fire, we fire QUERY_A with a sweep of
   ctrl/unit index pairs (0,0), (0,1), ... (3,3) — 16 combos,
   read-only — and observe which passes the gate. That is the
   "double-check the device's current values" step, executed as
   a real measurement rather than a paper assumption.
3. If no combo passes: the caps bits are genuinely off and the
   raw-command route (0xC0181a78) becomes the fallback reader —
   its handler builds a command frame with arbitrary cmd + data,
   subject to its own length/alloc validation (4..0x200 bytes).
4. Only after a successful read of EXT_CSD[0xAB] does the setter
   fire, using the measured value as the step-1 same-value write.

## Revised step-1 sequence (for the owner-gate package)

1. QUERY_A sweep (16 read-only fires, ctrl/unit indices) →
   capture cached EXT_CSD[0xAB] on first gate pass.
2. If rc=48 everywhere: raw-command reader via 0xC0181a78
   (frame: read EXT_CSD via CMD8 512-byte block) — still
   read-only in effect (chip read command), zero chip-state delta.
3. Setter fire with measured same-value.
4. Compare setter's logged old value vs the QUERY_A-observed
   value — sanity confirmation; then state-read stands as the
   baseline for any future clear operation.

## Corrections to prior notes

- Note 29's verdict "no peek-before-poke via devctl: IMPOSSIBLE"
  is WRONG in its strong form. The reader exists (QUERY_A →
  cache-reader); only the caps gate failed. The weaker verdict
  stands: no WP byte appears in the INFO/HEALTH structures we
  already receive.
- The "requested-value bit encoding" unknown (note 30) shrinks
  further: the same QUERY_A read that yields the cached byte also
  reveals how the driver encodes requests for this unit, since
  the cache-reader is the setter's own source of truth.

## Status

Offline decode complete; step-1 preparation now includes a
measured-read-first phase per the owner's directive. No device
contact this session. Ready for the owner-gated live session:
QUERY_A index sweep → (fallback: raw-command read) → setter
same-value fire → WP-state baseline recorded.

## Sources

- Offline r2 dumps (this session): fcn.00011060 dispatcher pair-map
  (0x11060-0x11130 literal pool + branch targets), handlers 0xce78,
  0xcea2, 0xced0 (partial), gate fcn.0000cd3c (prior).
- Raw runs 1-2 (notes 28/29): rc=48 evidence with zero-index
  requests.
- Internal: note 27 (family codes), note 29 (corrected verdict),
  note 30 (setter grammar).
