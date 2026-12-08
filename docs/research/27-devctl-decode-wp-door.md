# Research note 27: devctl decode — the stock driver HAS a userspace WP door (devctl 0xC0301a77)

Date: 2026-12-08 (session 49b/c, OFFLINE static analysis — zero device contact)
Branch: sessions/session-49-wp-probe
Binary: downloads/devb-sdmmc-rim-msmsdcc.bin (114,584 B,
cksum 1895783591 — matches live /proc/boot exactly)
Tooling: radare2 (installed on this Mac), ARM-mode, relocs applied,
emulated xref pass (`aef`) because raw literal scans failed on
PC-relative code (honest note: three earlier decode attempts failed;
the r2 emulation pass cracked it).
Serves: note 24 rung 2 (devctl census); Q38 lane (a); the
IFS-composition ADR; note 26 §3 step 1 CLOSED.

## Decisive finding

The stock eMMC driver exposes a CUSTOM devctl family (type 0x1A)
whose member 0xC0301a77 routes to the boot/user write-protect
switching code — reachable through the STANDARD userspace devctl
path. No privilege check was found inside the dispatch chain; the
gates present are device-state checks (media present / writable).

## 1. The dispatch chain (bottom to top)

```
userspace devctl(fd, DCMD_0x1A_xxxx, ...)
  -> io-blk resmgr layer (fcn.0001133c — timer/queue worker)
     -> fcn.000112b4 (request pump; reads [r5+0xc] queue,
        calls handler per partition-type 0x01/0x81 flag)
        -> fcn.00011060 (THE DISPATCHER: compares [r1+0x24] — the
           dcmd code — against a literal-pool table at 0x1117c)
           -> per-code handlers (see table)
              -> fcn.000100d4 (WP SETTER: EXT_CSD SWITCH, reg 0xAB)
```

## 2. The decoded devctl table (type 0x1A custom family; QNX
DCMD = dir<<28 | size<<16 | type<<8 | nr)

| Code | Dir | Size | Target | Function (decoded) |
|------|-----|------|--------|--------------------|
| **0xC0301a77** | RDWR | 48 | 0x1110e → 0x108d0 | **WP SET**: wrapper validates request (`cmp [r5],3` sub-selectors, per-partition field checks at [r6+0x20]/[r6+0x28]) then calls fcn.000100d4 |
| 0x41081a74 | R | 264 | 0x110ca | device-info: memcpy 0xb8-byte info block from driver state (likely incl. WP state) into user buffer |
| 0x40241a79 | R | 36 | 0x1111e | small per-device query → 0xce78 |
| 0x40241a7a | R | 36 | 0x11126 | small per-device query variant |
| 0xC0201a7c | RW | 32 | 0x1112e → 0xcdd0 | info/health handler (matches `sdmmc_device_*_devctl` strings) |
| 0xC0201a76 | RW | 32 | 0x11106 → 0x10998 | info handler variant (fills [r5+4]/[r6+0x54]/[r6+0x7c]) |
| 0xC0181a78 | RW | 24 | 0x11116 → 0x10c62 | setter/getter (undecoded) |
| 0x80381a7d | W | 56 | 0x1113e → 0x10bfc | setter (undecoded) |
| 0xC0581a7f | RW | 88 | 0x1114e → 0x10ece | config (undecoded) |
| 0xC1481a7e | RW | 328 | 0x11146 → 0x10fb8 | big-structure getter (likely full health/device dump) |
| 0x80200c0a | W | 32 | 0x11156 → 0x10890 | standard-group (type 0x0c) write handler |
| 0x41000c0b | R | 256 | 0x1115e → 0x10d3c | standard-group read |
| 0x80180c1a | W | 24 | 0x11166 → 0x10e38 | standard-group write |
| (default) | — | — | 0x1116e → fcn.0000e340 | generic fallback (also handles e.g. getconfigs) |

## 3. The WP setter decoded (fcn.000100d4 @ 0x100d4)

- Signature takes request struct; compares command selector with
  0x1c (EOT) and validates bit-fields (`ands r5,7`, `cmp r5,2`).
- Loads EXT_CSD shadow byte at offset **0xAB** (BOOT_WP),
  modifies bits per request (`bicne 0xd`, `orr/eor` patterns),
  then calls the SWITCH-command helper (fcn.000077c0) with
  args (1, 3, 0xab, value) — the classic CMD6 write to EXT_CSD.
- Same function handles the USER_WP path (`switch ext_csd_user_wp
  mode %d, user_wp 0x%x` string is in its log statements).
- Log strings `Enabling`/`Disabling` bracket the actual switch.

## 4. Gate analysis (honest limits)

- The wrappers check device state (media present, writable flag at
  [r6+4] bit 0x20, size/alignment of the request), NOT caller
  identity. No uid/euid check was found in the decoded path.
- HOWEVER: devctl requires an open fd on a /dev/emmc node —
  open-time ACLs (the OS-level gating we measured in note 41,
  devuser-denied / root-allowed) still apply. As root we pass.
- Caveat: static decode of one function chain; there may be a
  higher-level check in io-blk's resmgr layer we have not decoded
  (fcn.0001133c partially read: it does timer/queue handling).
- Risk framing for the eventual live test: setting BOOT_WP is a
  WRITE to a sensitive EXT_CSD field. Wrong-field writes or wrong
  arg selection can alter partition behavior. The setter's own
  validation is narrow; we must NOT live-fire 0xC0301a77 without:
  (i) a full struct-layout decode from the wrapper, (ii) the R6
  backup verified, (iii) explicit owner gate.

## 5. Safe first live test (read-only, when owner approves)

DCMD **0x41081a74** (READ, 264 bytes) against an open /dev/emmc/
boot0 fd — its handler copies the driver's 0xb8-byte device-info
block to userspace. If that block contains the EXT_CSD WP shadow,
it answers "what state is our chip's write-protect in RIGHT NOW"
with a single read-only devctl. Secondary safe probes:
0x40241a79 (36 B), 0xC0201a7c (32 B). All are reads from the
driver's state; none issue chip writes.

## 6. What this changes for the lanes

- Lane (a) WP-clear: the software knob EXISTS at devctl level.
  Remaining unknowns: exact request struct for 0xC0301a77 (decode
  of 0x108d0's validation), whether the 032GE4's BOOT_WP bits are
  PERM or PWRON (the QUERY tells us), and whether BOOT_WP bits can
  clear the boot-area protection the conversion PDF documents.
- IFS-composition route synergy: boot-stage code (IFS patch, note
  24 §2.1) could call this same devctl as IFS-stage code — no
  vendor-dialect RE needed at all.
- Lane (c): unaffected; still the no-write fallback.
- Outreach: Hideout question sharpened — "has anyone driven RIM's
  devctl 0xC0301a77-equivalent from QNX?"

## Sources / method

- Offline: r2 aaa + aef (emulated-xref) on the pulled binary;
  decoded by hand from pdr/pdf dumps (dump fragments retained in
  this session's tool log; key addresses: 0x100d4, 0x108d0, 0x11060,
  0x112b4, 0x1133c, literal pools 0x1117c-0x111a0).
- Binary provenance: cksum-verified live pull (note 26).
- Internal: note 24 (rung definitions), note 25 (chip identity),
  note 26 (WP strings, CMD56 protocol), journal session-49b.
