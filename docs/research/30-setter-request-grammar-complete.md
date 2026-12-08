# Research note 30: WP setter request grammar — DECODE COMPLETE (round 2 finish; ready-state for the owner-gated write)

Date: 2026-12-08 (session 50c, OFFLINE decode pass — zero device contact)
Branch: sessions/session-50-wp-state-query
Binary: downloads/devb-sdmmc-rim-msmsdcc.bin (cksum 1895783591,
live-verified)
Tooling: radare2 pdr/pdf dumps of 0x108d0 (WP-setter wrapper),
0x10900-0x10988 (call-site validation), fcn.000100d4 (setter body,
prior sessions), cross-correlated.
Serves: note 29 remaining-20% items; the round-3 owner package.

## Decisive observation

| Measurement (decoded from binary) | Interpretation | Route-B check |
|----------------------------------|----------------|---------------|
| Wrapper reads flags [+0x04] bit0; `ite ne` sets sl=1 when bit0 set (0x108fc-0x10904) | bit0 = temporary/PWR_ON scope selector | same-value fire with bit0=1 changes nothing, validates path |
| Setter takes `bic 0xd` when temp flag set (0x1016c) | temporary mode cannot set permanent WP bits by construction | preferred route for step-3 |
| `& 0xfa` final mask (0x10174) | preserves bit4-class state through the switch | confirm before step-3 |
| Validation: 4-LUN table, in-range partition check, rc=22/0x16 error paths | request must name valid ctrl/unit/partition and fit inside it | struct fully specified |

## The request struct (devctl 0xC0301a77, 48 bytes)

From the wrapper decode (0x108d0), the request struct begins with a
standard io-blk CAM header (the [req+0x30] devctl-data pointer is
standard) plus:

```
req+0x0a : u8   ctrl-index   (multiplied by 0x2c8 — controller table stride)
req+0x0b : u8   unit-index   (multiplied by 0x58 — unit table stride)
req+[0x30]->dptr->hdr:  (the devctl payload, r5 = [req+0x30])
   +0x00 : u8   cmd version/type = 1        (r1 = [r5]; consumed at 0x10910)
   +0x04 : u32  flags                        ([r5+4]; bit0 = "temporary/PWR_ON mode" — ite ne at 0x108fc: set → sl=1 meaning PWR_ON; clear → sl=r2 (persistent value))
   +0x08 : u32  value-field A (start sector / cmd-select)  ([r5+8] -> var_10h)
   +0x10 : u64  requested-size / range        (ldrd r2,r3,[r5+0x10])
```

Validation chain (0x10908-0x10988):
1. `fp` = unit caps at [unit+0x20]; `r2` = unit size [unit+0x28]
2. flags bit0 → temporary-scope flag (`sl`)
3. `sb` = diskindex sign byte via table [0x10994]+pc, +0xbc ...
4. call-site bounds check: `(range_end-1)+fp <= size-1` via
   `subs r2,1; cmp r3, r2; ite ls` (0x10940-0x1094c) — request
   must fit INSIDE the partition
5. `cmp r1, 3` / table-lookup cond at 0x10914-0x10928 — diskindex <= 3
   (4 LUNs) → maps to a per-disk wp-mask lookup table
6. Range checks: `subs r1, r3-1; add r1, sl; cmp r1, r2; bhi →
   rc=0x16 (22)` — the request must be in-range (0x1095a-0x10960)
7. Then → fcn.0000e340 path → fcn.000100d4 (the setter) with the
   computed args.

Setter body (from session-49c logs, now fully contextualized):
- sub-mode dispatch on selector (note 29)
- sub-mode 0 (boot WP): reads CACHED EXT_CSD[0xAB] at [cache+0xAB],
  computes `new = old & ~(0xd) | requested-bits` when the
  temporary/PWR_ON flag is set (bicne 0xd path), or
  `new = old | requested` when persistent (orreq path), masks
  `& 0xfa`, issues the SWITCH (fcn.000077c0, args mode=1, access=3,
  field=0xAB, value) = standard CMD6 write to EXT_CSD[173].
- sub-modes 1-2 (user WP): same shape, field 0xAD (USER_WP /
  EXT_CSD[171]).
- `0x1e8` = 488 ms timeout on the SWITCH.

## PWR_ON vs PERMANENT distinction — now decoded

The wrapper's `flags bit0` is the critical safety bit:

- **bit0 = 1** → "temporary" mode: the setter takes the
  `bic 0xd` path — it CLEARS the WP-enable/power-on-state bits
  (0x1|0x4|0x8) and does not write the permanent-protect bit.
  Translation: this mode CANNOT set permanent WP; it is the
  reset-cleared (power-on) flavor.
- **bit0 = 0** → persistent mode: `orr` path — can SET WP bits,
  including (depending on the requested value bits) the permanent
  bit. This is the dangerous mode; must not be guess-fired.

JEDEC context (public-spec knowledge, not a retrieved source):
EXT_CSD[173] BOOT_WP bits: bit0 BWS (Boot Write Protect Status) ...
the `0xd`-mask path clearing 0x1|0x4|0x8 matches PWR_ON WP enable
clear; bit4 (0x10) area preserved by `& 0xfa` is PWR_CLRB_PERM...

The precise requested-value encoding (which value bits mean
"clear WP entirely" vs "set PWR_ON WP") is the last ambiguity;
the SAFE fire plan (below) avoids it by design.

## The safe fire plan (draft for the owner gate — NOT executed)

Because the driver keeps a CACHED EXT_CSD copy and the setter reads
the cached byte before computing, a "no-op-ish" first call is
possible:

1. Fire 0xC0301a77 with flags bit0=1 (temporary mode), value = the
   CURRENT cached bit pattern — i.e. a re-write of the same value.
   The cached copy lives at [cache+0xAB]; the driver refreshes its
   cache on successful SWITCH. Effect on the CHIP: a SWITCH writing
   the same byte value the chip already holds = no state change,
   but a full round-trip validation of the ENTIRE path (struct
   offsets, controller/unit indices, table lookups, CMD6 issue).
   Chip state: UNCHANGED BY CONSTRUCTION.
2. Read the response: rc=0 + the setter's log (verbose=1) prints
   the OLD and NEW EXT_CSD[0xAB] values — giving us the FIRST
   HONEST READ of the chip's current WP state (from the horse's
   mouth, via the pre-switch cached copy and the post-switch
   refresh).
3. Only if 1-2 succeed and the owner approves the next step:
   a TEMPORARY-mode CLEAR (bic path, flags bit0=1, value=0) —
   which by the decoded bit-math CANNOT set permanent WP — then
   scratch-write test to boot0 (the actual "can we write"
   answer), then re-set or leave per owner choice.

Step 1 is a write-path exercise with zero chip-state delta. Step 3
is the first real WP modification and stays owner-gated.

## What remains genuinely unknown

- The requested-value encoding for sub-modes (the value bits the
  `bic/orr` math consumes) — the step-1 same-value fire avoids
  needing this before validation.
- Whether the driver's EXT_CSD cache is fresh (synced at boot/attach
  vs after health checks) — the step-1 response logging resolves
  this empirically for our unit.
- Cosmetic: the per-disk WP-mask lookup table's exact contents
  (4 entries, addresses resolvable offline if needed).

## Status

Round 2 DECODE: COMPLETE for the purposes of the owner package.
No device writes were made. Next step is the owner-gated session:
step-1 same-value validation fire → read state → step-3 decision.

## Sources

- Offline r2 dumps (this session): 0x108d0, 0x10900-0x10988.
- Prior: fcn.000100d4 full body (session 50b/49c logs); dispatcher
  table (note 27); run-1/2 raw (notes 28/29).
- JEDEC eMMC BOOT_WP semantics: public spec knowledge, flagged as
  such, not a retrieved source.
