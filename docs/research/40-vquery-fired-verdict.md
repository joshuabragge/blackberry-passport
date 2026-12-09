# Research note 40: the vendor query FIRED, rc=0 — the answered discriminators and what it leaves open

Date: 2026-12-08 (session 55b, live — ADR-0014 executed)
Branch: sessions/session-55b-vquery-verdict
Raw: docs/p2-artifacts/raw/s55-vquery-uda0.txt,
     s55-devb-pre.txt, s55-devb-post.txt (buffers identical)
Serves: ADR-0014; note 35 (a)/(b) discriminator; note 38 grammar.

## Decisive observation

| Measurement (live, read-only, via root lane) | Interpretation | Route-B check |
|----------------------------------------------|----------------|---------------|
| 0x42001a75 via uda0: **rc=0**, 512 B returned. Header: `11 00 00 00 | 01 00 00 00 | 01 00 00 00 | 01 00 00 00 | 7c 00 00 00 | 38 00 00 00`, rest zeros | The driver ran its sub-op **0x11** (header word 0x11 = the sub-op echo from ctx[0xC0]) — the d938 double-CMD56 sequence (op5/pass 0x175063, then op7/pass 0xE0662D6E). Both vendor exchanges succeeded; results: 01 00 00 00 (op5), 01 00 00 00 (op7 second word), 7c 00 00 00 (=124), 38 00 00 00 (=56). All consistent with note-38 decode: 3 result bytes copied per call + record fields | Sub-op header echo matches decode exactly — the grammar is confirmed live, candidate password semantics consistent (labeled inference pending 0xA0 paper trail) |
| R1_CTXA8 (0x40011a46): rc=0, `20 00 00 00 01 ...` | ctx+0xa8 = 0x20 (32): a live driver-context value — capability/status word, 0x20 = bit5 (removable/media-present class flags) | Matches the caps-gate bit patterns of note 29 |
| R1_CTXB5 (0x40001a45): rc=25 (ENOSYS) | The ctx+0xb5 field read is NOT wired on this node/build | Negative banked; code stayed in the table but is dead on uda0 |
| R16 (0x40101a44): rc=0, `00 81 85 06 e9 cb 00 34 45 47 32 33 30 00 01 11` | 16-byte CSD/EXT_CSD-adjacent record: bytes 6-12 reversed spell ASCII "4EG230" — the REVERSE of the Toshiba product string "032GE4" — confirming this is a raw chip-register readback with byte-swapped ordering; `85 06 e9 cb` matches DEVINFO offset 0x1c (CK_CRC/era word), `81` at [1] aligns with the slice/high-capacity bits | Cross-checks against DEVINFO baseline (session 50) — same identity fields, live-verified |
| slog2 private buffer: pre == post, 10 lines, boot banner only | The vendor sequence raised NO error, NO warning — silent success; also confirms the driver restarted cleanly since the last session (new pid 1286148, fresh boot 22:00:53) | Consistent with note 35: successes are below LEGACY retention; only rejected ops log |

## What the numbers mean (honest parse)

- `01` results from both CMD56 ops: for Toshiba GEN_CMD frames the
  first response datum being 0x01 maps to the 0xA0-OK class (note
  26 semantics); **both exchanges were ACCEPTED by the chip**.
- `7c` (124) and `38` (56): diagnostic counter/register echoes.
  0x38 = 56 decimal is striking (CMD56 itself? block count? a
  health index?) — **cannot be mapped to BOOT_WP/EXT_CSD[173]
  from static analysis alone.** The 512-byte payload frame that
  would carry EXT_CSD (the d5b4 0x200-exchange, sub-ops 0x15/
  0x45) did NOT run: the driver selected sub-op 0x11 per its
  own ctx[0xC0] capability state, and callers cannot steer it.

## Verdict

1. **The vendor lane is REAL, live, and accepted from userspace
   via uda0** — the biggest new capability since the accepted
   setter fire. The driver happily runs its Toshiba CMD56
   exchanges on demand, no permission barrier.
2. **The (a)/(b) WP question is STILL OPEN**: sub-op 0x11's
   results do not visibly include a BOOT_WP state word, and the
   sub-op is driver-chosen (0xC0), so we cannot select the
   0x200-payload exchange (sub-ops 0x15/0x45) that might carry
   EXT_CSD[173].
3. **Three ways forward, ranked**:
   a. ADR-0015 (verbose via IFS): still the highest-value lever —
      unlocks the setter's own old/new WP receipt line.
   b. Driver-args lane: ctx[0xC0] sub-op selection is built at
      init from EXT_CSD fields; if any driver cmdline option or
      hwinfo item feeds those bits, a config change could steer
      sub-op to 0x15/0x45 — decode task queued (offline).
   c. Community outreach: ask whether 0x7c/0x38 have known
      meaning in Toshiba 032GE4 diagnostics (balika011 et al.).

## Ledger

- Device writes: ZERO (read-only vendor query; buffers pre/post
  identical). Probe binary pushed via ROOT sftp (devuser key
  entry had regressed; root key auth fine — new workaround
  documented in journal).
- Raw artifacts: three, all pulled and committed.
- Claim discipline: fired once, pulled immediately, no invented
  intermediate states.
