# Research note 33: setter value-encoding DECODED — fire package fully specified; temporary mode proven set-incapable at instruction level

Date: 2026-12-08 (session 50f, OFFLINE decode — zero device contact)
Branch: sessions/session-50-wp-state-query
Binary: downloads/devb-sdmmc-rim-msmsdcc.bin (live-verified cksum).
Completes: note 30's remaining-20%; note 32 option (i).

## Decisive observation

| Measurement (decoded, instruction-cited) | Interpretation | Route-B check |
|------------------------------------------|----------------|---------------|
| Setter entry: `cmp.w sl, 0x1c; bne 0x101ec` (0x10148); wrapper table lookup `ldrsb sb, [tab+r1+0xbc]` (0x10928) with r1=payload dword0 validated `<=3` (0x10914 `cmp r1,3; it hi`) | Sub-selector = 0x1c + disk-index (4-entry per-LUN table). 0x1c = disk 0 = eMMC boot area; 0x1d-0x1f route to non-WP block-range paths | Request disk-selector field: 0 |
| `ands r5, r5, 7` (0x1014e); ==0 → boot-WP path 0x1015c; 1-2 → user-WP path 0x101b6; >2 → error 0x1e (0x10154 `bgt 0x1031e`) | WP parameter &7 picks target register: 0 → EXT_CSD[0xAB] (BOOT_WP), 1-2 → EXT_CSD[0xAD] (USER_WP); out-of-range is REJECTED, no accidental targets | Value param constrained by driver itself |
| TEMP path (r7 bit0=1, `tst.w r7,1` at 0x1015e): `bic r5, r5, 0xd` then `and r5, 0xfa` (0x1016c-74); PERSIST path (bit0=0): `orr r5, r7` then `and 0xfa` (0x10170) | TEMP mode writes `cached & ~0xd & 0xfa` — computed SOLELY from the chip's current cached byte; requester-supplied bits are NOT incorporated. It can only CLEAR bits 0-3 of EXT_CSD[173], preserving 4-7. The ONLY set-path is PERSIST (`orr requested`), reachable only by clearing the safety bit | Structural safety now proven at instruction level: no temporary-mode request can set any bit |
| Post-SWITCH flow: `beq 0x101ec` on success (0x1018c/0x101cc) → fcn.000075ca → `sub r3, sl-0x1c; cmp 3` → tbb switch → case 0: polling loop with `movs r0, 0xa; blx fcn.00003598` (sleep 10) iterating var_1ch down (0x10270-0x1026c) | The driver POLLS after the switch (10 ms sleeps, bounded retries) — it verifies WP took effect itself | Success isn't fire-and-forget; driver confirms |
| Error/notice logging: `blx fcn.00003824` with r0=0x70800013 (slog code), string refs 0x6be4/0x67f8 region (the "switch ext_csd_boot_wp" / "user_wp" strings), args include old cached byte (loaded pre-switch 0x10162) and post-switch cached byte (0x101a0 `ldrb r3, [r2, 0xab]`) | The driver SLogs old/new EXT_CSD[0xAB] — after the fire, `sloginfo` on device yields the chip's true WP state from the driver's own mouth | This is the WP-state read that no QUERY code could give us |
| Wrapper `ldr r5, [r1, 0x30]`; `ldrb [r1,0xa]/[r1,0xb]` on the resmgr MESSAGE (r1), not our 48-B data | ctrl/unit indices are resmgr-header fields implied by the NODE OPENED, not request bytes. Our earlier index sweeps wrote dead bytes (consistent with observed no-effect) | Payload owns only: dword0 (disk), dword+4 (flags), +8 (start), +0x10 (count) |
| Range validation (0x10940-0x10960): start+off and count+off bounds-checked against unit offset/size; start=0,count=1 passes minimally for any unit | Minimal range spec: start=0, count=1 | Zero range is INVALIDATED by the check (start=0,count=0 fails) — must use count=1 |

## The fire package (specification — NOT executed; awaits owner go)

devctl 0xC0301a77 on /dev/emmc/boot0, 48-byte buffer:
```
buf[0x00..03] = 0        disk selector  (dword; 0 = boot area / LUN 0)
buf[0x04..07] = 1        flags: bit0=1 = TEMPORARY (power-on) mode
buf[0x08..0F] = 0        start = 0
buf[0x10..17] = 1        count = 1 (minimal range that passes validation)
buf[0x18..2F] = 0        reserved/zero
```
(ctrl/unit indices arrive via the resmgr header from the open node.)

Expected outcomes:
- rc=0: SWITCH accepted; sloginfo shows "switch ext_csd_boot_wp"
  with OLD and NEW EXT_CSD[0xAB] → first true WP-state read.
  Effect: WP-status bits 0-3 cleared until next power cycle
  (power-on-scope by construction). If the chip is in a permanent
  lock instead, the SWITCH will report success but the re-read
  poll will show the byte unchanged → that outcome ITSELF answers
  the permanent-vs-power-on question.
- rc!=0 (e.g., 0x16/0x1e/48): rejected in validation or switch;
  nothing changed; we iterate the decode.
- Device side effects beyond EXT_CSD[0xAB]: none — the switch
  targets only that field (arg r3=0xab in the 0x77c0 call).
- Reversibility: a reboot restores power-on WP state (if the WP
  is the reset-cleared flavor — which the fire itself will
  reveal); no firmware, partitions, or data touched.

Follow-on (separate gate, NOT part of this fire): if old≠0 and
new==0: scratch write-and-readback to boot0 head (the actual
"can we write boot area from OS" answer), then re-arm or leave WP
per owner choice.

## Corrections and confidence

- Note 30's struct draft partially superseded: the [+0xa/+0xb]
  request-byte indices are resmgr-header fields, not ours; the
  payload is dword-based (disk/flags/start/count). The flags-bit0
  temp/persist semantics CONFIRMED (note 30 guessed correctly).
- Confidence on the fire spec: HIGH on target register (arg
  0x1c/0xab instruction-cited), HIGH on temp-mode bit-math
  (bic/orr/mask instruction-cited), HIGH on payload field
  offsets (dword0 disk selector validated `cmp 3; it hi` —
  instruction-cited), MEDIUM on range check reading (bounds
  math decoded but not double-checked against a second code
  path). Residual risk: a validation path we have not traced
  rejecting the request — which is fail-safe.
- JEDEC bit names deliberately avoided: driver semantics (what
  the DRIVER writes) are the operative truth; public-spec
  cross-mapping queued as documentation polish, not a blocker.

## Status

Note 32 option (i) COMPLETE. The setter is fully decoded: no
guessed bytes remain in the fire package. Everything read-only
is exhausted; the next device interaction that produces new
knowledge IS the step-1 fire. Awaiting explicit owner go
(device write; ADR-0005 gate; R6 backup verified this session
per journal 50e).

## Sources

- Offline r2 dumps (this session): fcn.000100d4 full body
  (0x100d4-0x10330) in three segments — entry/dispatch, boot/User
  WP switch paths, post-switch switch-table + polling loop;
  correlated with wrapper 0x108d0/call-site 0x10900-0x10988
  (notes 30/31 dumps) and dispatcher map (note 31).
- Internal: notes 27, 29, 30, 31, 32; raws s50-sweep-*-r3.
