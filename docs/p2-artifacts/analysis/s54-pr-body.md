# Session 54: parallel decode P-1 + P-2 + P-4 — PR body

Branch: sessions/session-54-decode-parallel (note 38)
Zero device contact — pure disassembly of the pulled driver binary.

## P-1 (devctl write path): mapped, and narrowed

A second dispatcher (fcn.0000e340) exists — 9 devctl codes mapped. Its RW-all code 0x42001a75 reaches a sub-dispatch on ctx[0xC0] in {1, 2, 0x11, 0x15, 0x45}. Key finding: all three live sub-ops are read-flavored — no block-write path exists in this layer. The raw-I/O write route is genuinely closed; the campaign's write question moves fully to the driver's own gates.

## P-4 (CMD56): the full vendor-command grammar recovered

- fcn.0000d938 is THE Toshiba CMD56 executor: frame = op byte + 32-bit password word (little-endian at [+4..7]); success sentinel 0xA0 at resp[3] confirmed in binary (cmp r3, 0xa0 at 0xda12) — exactly note 26's convention.
- Candidate passwords from call sites: 0x00175063 (op 5), 0xE0662D6E (op 7).
- The d550/d5b4 pair: a 4-phase Toshiba secure sequence (command words 0x1CCEE / 0xCCEE / 0x2CCEE / 0xDECCEE + fixed secret 0xEFAC62EC) with a 0x200-byte payload exchange — the prime target for a read-only boot-WP query.
- All constants labeled inference until a live 0xA0 response confirms.

## P-2 (raw-access enablement): mechanism found

The "active disk unit" gate (rc=5 from note 34) is a single flag at unit_struct+0x1F8, written by exactly one store in the whole binary (0xeb12) — during disk enumeration, from controller state. Making boot0 active is a config/enumeration matter, not a runtime devctl.

## Bonus

sdmmc verbose=N confirmed in the driver's usage blob — it unlocks the "%s: switch ext_csd_boot_wp" old/new log line we've been hunting. Applying it requires the IFS-injection lane (its own ADR, still pending).

## Next

Decode 0x85f0 + the 0x158/0x11 payload frame (is it the boot-WP readback?), enumerate the 8-unit loop coverage (why boot0 is excluded), then a revised owner-gated ADR for a read-only CMD56 query — the (a)/(b) discriminator from note 35, achievable with no write to boot media at all.

Doc-lint clean; analysis dumps under docs/p2-artifacts/analysis/s54-*.asm.
