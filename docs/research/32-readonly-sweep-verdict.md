# Research note 32: read-only sweep verdict — QUERY codes definitively closed; raw-command handler needs full decode before ANY use

Date: 2026-12-08 (session 50e, live read-only + offline decode)
Branch: sessions/session-50-wp-state-query
Raw: docs/p2-artifacts/raw/s50-sweep-boot0-r3.txt,
      docs/p2-artifacts/raw/s50-sweep-uda0-r3.txt
Serves: owner-approved read-only phase (pre step-1); corrects note 31.

## Decisive observation

| Measurement (live, read-only) | Interpretation | Route-B check |
|-------------------------------|----------------|---------------|
| QUERY_A rc=48 ×16 combos, boot0 AND uda0 (32 fires total, all raws on disk) | The caps gate is index-independent and node-independent: closed for our eMMC | Note 29's original verdict restored: the chip's WP byte is NOT readable via the QUERY codes under any request shaping |
| Gate condition (decode, fcn.0000cd3c): caps byte [state+4] & 0x20 AND 64-bit flags [state+0xf8] & 0x800, both required | Fixed per-driver-instance properties of THIS chip+driver | No request-shaping can open it; the capability is genuinely absent |
| Raw-command handler 0xced0 (0x80381a7d... actually dispatcher maps 0xC0181a78 → 0x11116 → 0x10c62; the 0xced0-frame path via 0x1113e/0x80381a7d) hands the frame to fcn.00007758, which does MUTEX-LOCKED register manipulation (bl 0x74b0 lock, str [ctx+0x2c], 0x5b68; bl unlock 0x74b0), NOT a plain MMC passthrough | "Raw command" is a driver-internal register poke framed by locks, not a generic CMD8 sender | Its semantics are UNKNOWN-adjacent; firing it blind would violate the read-only mandate — OFF the table until fully decoded |
| wp_sweep source compiled+pushed+ran cleanly (32 fires, zero errors, device healthy) | Probe tooling for the family is proven; reusable for the setter session | Same binary pattern can carry the measured-value fire later |

## Verdict

1. The chip's current WP byte CANNOT be read before the setter
   fires. Both QUERY codes are hard-closed by capability bits that
   belong to the chip+driver pairing, not to request formatting.
   This is now triple-verified (runs 1-2 all-zero, run-3 swept
   indices, two nodes).
2. Therefore step-1's "same-value write" CANNOT use a measured
   baseline — that idea is dead in its strict form. The owner's
   double-check requirement is satisfied in the negative sense:
   we have PROVEN the value is unreadable in advance, rather
   than pretending to know it.
3. The setter itself reads the cached EXT_CSD[0xAB] before
   computing — so its first fire remains the first honest WP-state
   read, now the ONLY path to that knowledge.
4. Risk re-assessment for the step-1 fire: the safety argument no
   longer rests on "writing the same value back." It rests on the
   DECODED bit-math: temporary mode (flags bit0=1) takes the
   `bic 0xd` path which CANNOT set permanent WP by construction,
   and the same `& 0xfa` mask preserves the power-on-state bit
   across the write. A temporary-mode fire is structurally
   incapable of bricking permanent state. That is the new basis
   for the owner-gate package.

## What stands between us and the fire

- One decode item remains: the value-encoding of the temporary-mode
  request (which requested bits produce which EXT_CSD[0xAB]
  result under the bic/orr math). Options: (a) finish decoding
  0x10c62/0xced0's downstream, (b) infer from the health handler
  which already reads WP-adjacent state (the EXT_CSD cache copy
  feeding the setter is built somewhere — locate the cache-fill
  routine and read its format), or (c) accept the safety case as
  decoded and fire temporary-mode with value=0 (clear attempt).
- The cache-fill routine is also the last chance for a
  read-only WP read: it populates the cached EXT_CSD the setter
  sees. If its source is a CMD8 read at attach time, the cache
  holds the true byte NOW — but we have no reader for driver
  memory. Dead end unless a devctl mirrors it; none found.

## Status

Read-only phase COMPLETE and honestly negative. Tooling proven.
Next decision for the owner: (i) authorize finishing the value-
encoding decode offline (recommended, zero risk, ~one session),
or (ii) accept the decoded structural-safety case and proceed
to the temporary-mode fire package. The permanent-lock risk is
structurally excluded by the decoded bit-math either way; what
remains is minimizing surprise, not avoiding bricks.

## Sources

- Live raws (on disk, cited above): 32 QUERY fires across 2 nodes.
- Offline: fcn.00007758 decode (mutex/lock pattern, NOT MMC
  passthrough); dispatcher map (note 31); gate condition (note 29).
- Internal: notes 27-31; wp_sweep.c (tools/device-probes/).
