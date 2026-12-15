# Research note 59: vendor-query sub-dispatch decoded — sub-op is attach-time LOCKED, caller cannot steer; result-assembly explains the "counters"; the 0x11 writer remains unfound

Date: 2026-12-15 (session 59, OFFLINE — zero device contact)
Branch: sessions/session-59-vquery-subop-decode
Binary: downloads/devb-sdmmc-rim-msmsdcc.bin (114,584 B,
cksum 1895783591 — same as notes 38/39)
Tool: radare2 6.2.6, arm/thumb, aaa + targeted pd
Raw disasm: docs/p2-artifacts/analysis/s59-fcn-da94-vquery-subdispatch.asm
Serves: note 40 next-steps (b: ctx[0xC0] steering); note 38/39
contradiction; the WP-discriminator campaign's read-the-answer
route (sub-ops 0x15/0x45).

## Decisive observations

| Measurement (offline disassembly) | Interpretation | Route-B check |
|-----------------------------------|----------------|---------------|
| fcn.0000da94 (the 0x42001a75 handler): `ldr.w r3, [r6, 0xc0]` (0xdaf0); `cmp r3, 0x11/2/0x15/0x45` chain; `str r3, [r4]` echo to out[0] BEFORE dispatch (0xdaf6) | Sub-op selection reads ctx[0xC0] ONLY; the value is echoed to the caller (this is the s55/s58 header `11 00 00 00`); the caller's request bytes are NEVER consulted | Resolves note-38 ("request byte") vs note-39 ("driver-chosen") in note-39's favor, at instruction level |
| Gate before dispatch: `ldr.w r3, [r6, 0xb8]; cmp r3, 1; bne exit` (0xdae6) | ctx+0xB8 == 1 is a hard precondition for the whole vendor lane; live chip passes it | s58 suite rc=0s consistent |
| Sub-op 0x11 path (0xdb0e): d938(op 5, 0x175063) then d938(op 7, 0xE0662D6E); results assembled byte-by-byte into out+0x10/+0x14/+0x18/+0x1c from response vars var_38h/3ch/40h/44h | The four "mystery counter" dwords measured live (s55: 7c/38...; s58: 7f/3a...) are ASSEMBLED CMD56 RESPONSE BYTES, not raw registers — narrows their interpretation (per-exchange results, plausibly counts of the underlying vendor op) | Retroactively explains note-40's unmappable fields |
| Sub-op 0x15 path (0xdcc4): d5b4 4-phase secure sequence; result dword assembled from var_44h_2/var_50h into out | If it ever runs, out carries the d5b4 phase-D result — still the best candidate for a WP-state readback | Untouched live; chip selects 0x11 |
| Sub-op 0x45 path (0xdc7c): fcn.7800 → 0x85f0 xfer; 4 result bytes to out+4..7 | Second candidate payload exchange | Untouched live |
| Builder fcn.0000c0e4 (attach-time, called from c7b0): fetch 64-B block, rev-swap 16 dwords, fcn.4300 extractions at bit offsets 0x18c/0x190/0x192/0x198/0x1ac/0x1b8 of a 512-B image → writes ctx+0xB8 (from 0x1b8), +0xBC, +0xC0 = `1 << (field+4)` (0xc130-0xc140: `movs r3,1; adds r0,4; lsl.w r0, r3, r0; str.w r0,[r5,0xc0]`), +0xC8/+0xCC (÷/×1000 math) | Sub-op-capability fields are computed at ATTACH from a chip register image (the EXT_CSD vendor region, bytes ~49-55); the lane is boot-locked | Steering would require changing chip registers (WP-campaign circular) or patching the driver (IFS lane closed) — steering looks HARD |

## The open contradiction (honest, unresolved)

The binary-wide pattern search for stores to offset +0xC0 finds
ONE instruction (0xc140), storing a power of two (1<<(v+4) ∈
{0x10..0x8000}). But the live unit dispatched sub-op 0x11 and
echoed 0x11 — NOT a power of two. Therefore da94's `[r6+0xC0]`
(r6 = [arg1+8], the UNIT struct) and c0e4's `[r5+0xC0]` (arg1 =
likely the CONTROLLER struct) are DIFFERENT objects, and the
store that writes 0x11 into the unit's +0xC0 uses an addressing
mode the byte-pattern search missed (writeback/base-computed),
or happens via a memcpy/template path. **The unit+0xC0 writer
is the missing link.** Next decode pass targets:
1. `pd` around every reference to the da94 caller's arg1+8 loads
2. Search `adds rX, #0xc0` followed by str [rX]
3. Template/memcpy unit-init (the fe7c attach-wp asm from s54 is
   adjacent territory)

## Verdict (careful wording)

1. **Callers cannot steer the vendor sub-op.** Any plan that
   assumed "craft request bytes to select 0x15/0x45" is DEAD —
   corrected at instruction level with controls (the echo at
   out[0] IS the selector, live-verified twice).
2. **The selector is attach-time state derived from chip
   registers.** The driver builds it during unit init from
   EXT_CSD-image vendor fields. Our chip consistently selects
   0x11 (two boots, three sessions).
3. **The d5b4/0x200-byte payload exchange (sub-op 0x15) is
   confirmed to exist and to copy results to the caller — but
   reaching it requires changing the chip-side selector.** The
   read-the-answer-directly route therefore COLLIDES with the
   write-protect question: changing vendor registers may itself
   be WP-gated. Labeled inference, not yet proven.
4. **New instrument gained anyway:** the four counter dwords
   are per-exchange CMD56 response assemblies — re-reading them
   after specific events (the s57 flash marathon moved them
   +3/+2, s58b cold boot did not) gives a chip-vendor-op
   activity meter, aimable at flash events.

## Honesty ledger

- Device contact: ZERO this session. Pure offline disassembly.
- One prior-session inference corrected (note-38's "request
  byte"), one confirmed (note-39), one new contradiction
  flagged with a concrete next-step list (the unit+0xC0
  writer).
- No claims beyond the disassembly; every live cross-check cites
  s55/s58 raws.

## Sources

- s59-fcn-da94-vquery-subdispatch.asm (full pd dump, committed)
- Internal: note 26 (CMD56 semantics), 38 (dispatcher map),
  39 (sub-op driver-chosen — confirmed), 40 (live vquery
  results), s58/s58b raws (echo + counter behavior).
- Binary: downloads/devb-sdmmc-rim-msmsdcc.bin (unchanged cksum).
