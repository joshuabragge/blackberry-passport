# Research note 38: parallel decode P-1 + P-2 + P-4 — a second
# dispatcher table found, the CMD56 vendor-command call grammar
# decoded with candidate passwords, and the driver's option
# grammar recovered

Date: 2026-12-08 (session 54, OFFLINE — zero device contact)
Binary: downloads/devb-sdmmc-rim-msmsdcc.bin (114,584 B,
cksum 1895783591)
Tool: radare2 6.2.6, arm/thumb, aaa + targeted pdf
Serves: ADR-0013 correction paths P-1, P-2, P-4 (note 53b)

## Decisive observation

| Measurement (offline disassembly) | Interpretation | Route-B check |
|-----------------------------------|----------------|---------------|
| NEW dispatcher found at fcn.0000e340 mapping 12 devctl codes (see table below) — distinct from the previously decoded table (which routed 0xC0301a77) | The driver registers TWO resmgr/devctl dispatch layers; the second exposes a richer code set including a RW-all code 0x42001a75 | Cross-check: note 27's table had 0xC0301a77→0x108d0; e340 instead routes 0xC0201a11→0x108d0 and 0xC0201a12→0x10998 — consistent with 0x108d0 being the shared WP-setter worker |
| 0x42001a75 → fcn.0000da94, a SUB-DISPATCH on request byte r3 ∈ {1, 2, 0x11, 0x15, 0x45} | The "everything else" RW code carries vendor sub-operations; sub-op 0x11 is the richest | Matches the 0x1a7x family type byte (0x1a) from note 27 |
| Sub-op 0x11 (0xdae8..): calls fcn.0000d938 TWICE — first with r1=5, arg2=0x00175063, output buf sp+0x34; then r1=7, arg2=0xe0662d6e, same buf | fcn.0000d938 IS the Toshiba CMD56 vendor-command executor (proven: it formats "…: CMD56 failure" at 0x167b7 via pc-rel 0xda24/0xda2e). Two 32-bit constants 0x00175063 / 0xe0662d6e are the per-op password/auth words; r1 is the op selector (5=transfer-read?, 7=second phase) | NOTE 26's decoded CMD56 shape (512B blocks, arg0=send/arg1=readback, 0xA0=OK/0xE0=ERR) matches: d938 checks `cmp r3, 0xa0` on the response byte at [r4+3] (0xda12) — success sentinel = 0xA0; mismatch → rc=5 (0xda4a) |
| fcn.0000d938 flow: malloc 0x200, memset, build 8-byte header from (r1 op, r2 32-bit word split little-endian into [4..7]), 0x150/0x38 setup, call vendor xfer, check resp byte==0xA0 | The CMD56 request frame: op byte at [0], password word LE at [4..7]; response byte at [+3] must be 0xA0 | Consistent with oscardagrach fuzzer repo notes (arg0=send/arg1=readback per-op passwords) |
| Media-state gate fcn.0000f182 re-decoded: bit0 of [ctx+4] decides — set → accept immediately; clear → call f116(0x13) then CONTINUE to compute unit: ctrl=[req+0xa]*0x2c8, unit=[req+0xb]*0x58, then check [computed+0x1f8] != 0 → accept | The "active disk unit" test is a NON-ZERO DWORD at unit_struct+0x1F8 — a single flag/pointer. If we can learn what populates it (only for uda0 today), P-2 becomes "make boot0's unit struct get that field set" | f182's rc=0 path NEVER touches media; the gate is purely software state in the driver's unit table |
| QNX_usage blob (0x1a698, 2274 B) contains the FULL option grammar: cam {quiet,verbose}, sdmmc {verbose=[level], priority=, busno=}, sdio {verbose, hc=, vid=, did=, idx=, addr=, irq=, dma=, clk=, ~bmstr, ~ac12, ~ac23, bs=, timing=} | P-2 telemetry unlock: the driver accepts `sdmmc verbose=N` — the WP old/new log line (format "%s: switch ext_csd_boot_wp" at 0x16dab) is behind that verbosity | Driver cmdline lives in the boot image (IFS); changing it requires the IFS-injection lane (note 24 §2.1) or a live restart with args (riskier) — both gated |
| String "boot0.01000000-0000-0000-0000-000000000000" at 0x168e8 and "devname hwi_tag_diskpartition" at 0x167c9 | boot0's unit is created from an HWI tag with a GUID-style name — likely set in the xconfig/build config, strengthening P-2 (unit activation may be a config matter) | Worth grepping the IFS image for this tag |

## New dispatcher map (fcn.0000e340, layer-2)

| Code | Handler | First-read meaning |
|------|---------|--------------------|
| 0x42001a75 | 0xda94 | RW-all vendor sub-dispatch (CMD56 lives here) |
| 0x40011a46 | 0xe3ec | read 1 byte: ctx+0xa8 |
| 0x40001a45 | 0xe3da | read 1 byte: ctx+0xb5 |
| 0x40101a44 | 0xe3be | read 16 bytes |
| 0x41081a74 | 0xd828 | DEVINFO (matches note 27) |
| 0xc0081a42 | 0xe1dc | write-8 handler |
| 0xc0181a14 | 0xe25e | write-0x18 handler |
| 0xc0201a11 | 0x108d0 | WP setter worker (shared with note-27 table) |
| 0xc0201a12 | 0x10998 | second RW32 handler |
| 0x42001a75 dup path | 0xe406 | default → ENOSYS-style rc |

## Addendum (same session, continued decode)

### The d550/d5b4 CMD56 pairing — full grammar

`fcn.0000d550(device, cmdword)` is the LOW-LEVEL vendor-command
runner. Its flow, fully decoded:

1. Lock (0x75ca), allocate 0x200 scratch
2. Build a 0x3E-byte frame with **fixed secret 0xEFA C62EC**
   (loaded from literal pool; first pass r3=0xEFACEC... precise
   value 0xEFAC62EC at 0xd5b0), via frame-builder 0x766a
3. Issue through xfer (0x7690) with 1000 ms timeout, retry
   pattern (0xa→0x3598 = sleep 10ms, rc 0xc on bail)
4. Second pass rebuilds the frame with **r7 (the caller's
   command word)** as the auth/param word, re-issues
5. Free, return rc

`fcn.0000d5b4` = the Toshiba "secure area / SD register"
command sequence. It calls d550 FOUR times with distinct
command words:

| Call site | Command word (r1) | Role (inferred) |
|-----------|-------------------|-----------------|
| 0xd5ee | 0x1CCEE | phase A (guard/probe?) |
| 0xd5fe | 0xCCEE  | phase B (unlock?) — follows rc=0 gate |
| 0xd662 | 0x2CCEE | phase C (re-lock arm?) |
| 0xd66a | 0xDECCEE | phase D (commit?) |

Between B and C it builds a 0x200-frame with a 0x158-offset,
0x11-length command (0x766a args r1=0x158, r2=0x11) and issues
an R/W with 0x400/0x200 payload args (0x7674: r1=0x400,
r3=0x200) — this smells like a **0x200-byte payload exchange**
(a sector-ish read/write through the vendor surface), then a
copy to the caller's buffer (0x35d4 = memcpy).

The success sentinel for the whole d938-class flow is 0xA0 at
resp[3] (0xda12 `cmp r3, 0xa0`), rc=5 otherwise — the exact
0xA0=OK/0xE0=ERR convention note 26 established for Toshiba
CMD56.

### Layer-2 dispatcher: complete table (fcn.0000e340)

Every code now mapped, including the two new read helpers:

| Code | Handler | Direction | Decoded behavior |
|------|---------|-----------|------------------|
| 0x42001a75 | 0xda94 | RW | vendor sub-dispatch (CMD56 lives here) |
| 0x40011a46 | 0xe3ec | R | copy 1 byte: ctx+0xa8 |
| 0x40001a45 | 0xe3da | R | copy 1 byte: ctx+0xb5 |
| 0x40101a44 | 0xe3be | R | copy 16 bytes |
| 0x41081a74 | 0xd828 | R | DEVINFO 264 B (note 27 match) |
| 0xc0081a42 | 0xe1dc | W | 8-byte setter |
| 0xc0181a14 | 0xe25e | W | 0x18-byte setter |
| 0xc0201a11 | 0x108d0 | W | WP setter worker (shared) |
| 0xc0201a12 | 0x10998 | W | second RW-0x20 setter |

### Sub-op map of 0xda94 (for 0x42001a75)

| Sub-op (req byte) | Path | Behavior |
|--------------------|------|----------|
| 0x11 | 0xdb0e | d938 ×2 with password words 0x00175063 then 0xE0662D6E (op r1=5 then r1=7); copies 3 result bytes to out |
| 0x15 | 0xdcc4 | d5b4 full 4-phase Toshiba secure sequence; copies 4 bytes (sp+0x44..0x47) to out |
| 0x45 | 0xdc7c | 0x7800 single-shot with r1=1 guard → 0x85f0 xfer; copies 4 bytes (sp+0x8b..0x94) |
| 1, 2 | 0xdb08 → ENOSYS | rejected |

Sub-ops 0x11/0x15/0x45 are ALL read-flavored (result bytes
copied TO the devctl out buffer); no block-write path found in
this layer. The 0x200-byte payload exchange inside d5b4 is the
closest thing to data movement — prime P-4 target for a
read-only WP-state query.

### Correcting one inference from the main note

The two constants 0x00175063/0xE0662D6E (sub-op 0x11) and the
four 0xCCEE-family words are DIFFERENT classes: the former are
passed as d938's r2 (frame password slot), the latter as
d550's r1 (per-call command word paired with the FIXED secret
0xEFAC62EC). Both reach the same CMD56 xfer; the four-argument
flow (op,password) vs (cmdword,fixed-secret) distinction is
the key structural fact for crafting any future read-only
query. Labeled inference until a live 0xA0 confirms.

### P-2 final piece: the +0x1F8 writer found — it is the ENUM/ATTACH path

Exactly ONE store to unit+0x1F8 exists in the binary:
0xeb12 inside fcn.0000eaec ("disk config/enable"), itself
called only from fcn.0000fd6c ("disk info refresh"), which is
called from fcn.0000fe7c — the DISK ENUMERATION/ATTACH
function (referenced from fcn.00004ec4 = the cam-disk probe
table at multiple literal sites 0x4ede..0x513c).

fcn.0000eaec's behavior: for each of 8 units, write [ctx+
0x110] to unit[i]+0x1CC, then write [ctx+0x10C] to [ctx+
0x1F8]... i.e., the activation flag at +0x1F8 is set from the
CONTROLLER ctx (offset 0x10C) during enumeration, not
per-unit attach. The 0x2C8 stride loop (8 iterations) matches
the gate's unit math exactly ([req+0xa]*0x2C8).

Implication for P-2: making boot0 an "active unit" is NOT a
runtime devctl matter — +0x1F8 is only populated during
enumeration from controller state. Enabling it for boot0
would require either (i) driver-arg/config changes (IFS lane,
own ADR), or (ii) understanding what ctx+0x10C holds and
whether the enumeration path treats boot0 specially (next
decode step: which units the enum loop covers and what
excludes boot0).

The "%s: switch ext_csd_boot_wp" emission at 0x16dab sits in
this same neighborhood (the fd6c/fe7c complex) — the WP old/
new log line is emitted from the driver's disk-config path,
confirming the verbosity gating (sdmmc verbose=N) finding.## What this buys the campaign

- **P-1 (devctl-mediated write): ANSWERED YES-ISH.** 0x42001a75
  is a genuine read/write devctl (dir bits 0x42) that reaches
  the CMD56 executor. Whether a *block-data* write to boot
  partitions rides through it is the next decode step (the
  sub-op map {1,2,0x11,0x15,0x45} — ops 0x15 and 0x45 are
  UNDECODED and are the prime candidates for block read/write).
- **P-4 (CMD56 WP-state): GRAMMAR + PASSWORDS.** Two candidate
  32-bit auth words recovered (0x00175063, 0xe0662d6e). With
  note 26's 0xA0/0xE0 semantics, an offline-crafted CMD56 that
  queries (not mutates) boot WP may be possible through op
  selectors OTHER than the mutating ones. CAUTION: firing any
  of these remains owner-gated; this note changes nothing on
  device.
- **P-2 (raw-access enablement): MECHANISM FOUND.** The rc=5
  gate is `[unit_struct+0x1F8] != 0`. Next decode step: find
  the writer of +0x1F8 (probably the uda0 attach path) and
  determine whether boot0's unit can get the same treatment
  via config/attach ordering. ALSO: `sdmmc verbose=N` unlocks
  the WP log line — but changing driver args needs the IFS
  lane (own ADR, still pending).

## Next decode steps (all offline, no device)

1. Decode sub-ops 0x15 and 0x45 of 0xda94 (prime P-1 write
   candidates).
2. Find writers of unit_struct+0x1F8 (P-2 activation path).
3. Enumerate all callers of fcn.0000d938 to map every CMD56
   op-selector/password pair in the driver (P-4 completeness).
4. Grep the boot IFS for the boot0 hwi tag (cross-check P-2).

### Sub-op dispatch entry condition (decoded)

Entry to 0xda94 requires `[controller_ctx+0xB8] == 1`
(checked at 0xdaea). The +0xB8 field is populated during
driver init/config (fcn.0000c0e4 at 0xc1be, from an
allocation-helper 0x4300 call with sizes 0x1B8/0x18C) — an
init-time capability, not a per-request flag. The sub-op code
itself is read from `[ctx+0xC0]` (loaded at 0xdaf0), which the
dispatcher copies from the request (`str r3,[r4]` at 0xdaf6
persists it into the request record).

## Ledger

- ZERO device reads/writes/connections this session
- New code coverage: fcn.0000e340 (dispatcher), fcn.0000da94
  (sub-dispatch), fcn.0000d938 (CMD56 executor), fcn.0000d550
  (low-level vendor runner + fixed secret 0xEFAC62EC),
  fcn.0000d5b4 (4-phase Toshiba secure sequence),
  fcn.0000eaec/fd6c/fe7c (attach path + +0x1F8 writer),
  fcn.0000c0e4 (+0xB8 init gate setter)
- Passwords/constants are candidate (inferred from call-site
  args, not yet confirmed against a live 0xA0 response) —
  labeled inference, not fact
- HWI name table (0x2E00-0x2F30, boot0 GUID name at reloc
  0x1B4A0→0x168E8) confirms boot0/hd5 naming is driver-static;
  matches prior sessions' imggen work — no new lever there
