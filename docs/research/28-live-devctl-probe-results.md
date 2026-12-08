# Research note 28: live devctl probe results — the custom family WORKS; WP byte not yet isolated

Date: 2026-12-08 (session 50, LIVE device window — read-only)
Branch: sessions/session-50-wp-state-query
Raw: docs/p2-artifacts/raw/s50-wp-query-2026-12-08.txt,
     docs/p2-artifacts/raw/s50-wp-query-full-output.txt
Tool: tools/device-probes/wp_query.c (compiled qcc gcc_ntoarmv7le in
accupara/bbndk, pushed via SFTP, executed as root; READ-ONLY codes
only — the WP setter 0xC0301a77 was deliberately NOT fired)
Serves: note 27 (validation of decoded codes); Q38 lane (a).

## Decisive observations

| Probe | Result | Meaning |
|-------|--------|---------|
| DEVINFO 0x41081a74 on all 10 nodes | EOK, 264-B block, IDENTICAL per node except offset 0x54 (partition size: uda0/user0 ≈ 29.3 GB, boot0/boot1 = 0x2000 sect = 4 MB — the JEDEC boot-area size, confirming per-partition DEVINFO) | The decoded custom devctl family is REAL and reachable from userspace as root. Driver name string "032GE4" at offset 0x10 (matches note 25 chip ID) |
| HEALTH 0xC1481a7e on boot0 | EOK, 328-B block; per-partition fields at 0x08 (type/count), 0x18 (size 0x2000), 0x20 (0x91 = 145 — candidate counter/state byte) | A second readable structure; 0x91 at +0x20 unidentified — needs struct decode |
| QUERY_A/B (0x40241a79/7a), INFO_RW (0xC0201a7c) | rc=48 on all nodes | Rejected uniformly — these handlers likely require request payloads (they are "per-controller/unit" oriented; our bare zeroed buffers lack the [r1+0xa]/[r1+0xb] unit/path indices the wrappers validate) — matches note 27's decode: wrapper indexes unit table via [arg2+0xa]/[arg2+0xb] |
| INFO_RW2 0xC0201a76 | rc=22 (EINVAL) or empty block on radio0 | Variant needs validated input; empty-return observed on radio0 |
| rc=48 constant | Handler at 0x10966 sets `movs r0, 0x30` (=48) as its failure return | 48 is the driver's own "invalid request for this unit" code, not an errno — consistent with wrapper validation failing on zeroed input |

## What this establishes

1. The custom RIM devctl family decoded in note 27 is REAL, LIVE, and
   USERSPACE-REACHABLE: root + fd on /dev/emmc node is enough to
   exchange 264-B/328-B structures with the eMMC driver. No
   privilege wall, no crash, no adverse device effect (read-only
   codes; device stayed up and responsive throughout).
2. The DEVINFO block is per-partition (sizes prove it) and carries
   the chip identity ("032GE4") — it is the driver's own device
   descriptor, exactly what the info_devctl string promised.
3. The WP-state byte was NOT located this session: DEVINFO's
   0xb8-byte tail (driver state) contains timestamps/counters;
   the QUERY/INFO_RW codes that likely carry it require proper
   request payloads (unit indices) we now know how to construct
   ([buf+0xa]=ctrl-idx, [buf+0xb]=unit-idx per note 27 wrapper
   decode).

## Next steps (ranked)

1. Extend wp_query with VALIDATED request buffers for
   QUERY_A/INFO_RW (fill [0xa]=0, [0xb]=0-2 per the wrapper's
   muls/idx pattern) and re-run — the WP/current-state fields
   likely live there. Still read-only (they're R/RW queries).
2. Struct-decode the DEVINFO/HEALTH blocks against the driver
   binary's handler code (0x110ca, 0xcdd0) to name every field —
   offline, zero risk.
3. Only after 1-2 yield the current WP state: draft the
   owner-gated setter package (0xC0301a77) with the fully decoded
   request struct + R6 verified + owner OK (ADR-0005).

## Safety accounting

- Device writes: NONE. Only devctl QUERY codes (R/RW-direction
  query handlers; zero input buffers).
- The WP setter was compiled nowhere near firing; wp_query.c
  contains no setter code by design.
- Device remained healthy throughout (channel up, probe returned,
  outputs pulled cleanly).

## Sources

- Live: s50 raw files (above); wp_query.c build/run transcript in
  session-50 journal entry.
- Internal: note 27 (devctl codes + wrapper decode), note 25 (chip
  ID cross-check), note 24 (rung definitions), journal session-49
  (root lane, SFTP push precedent), session-9 live-log (bbndk
  compile pipeline).
