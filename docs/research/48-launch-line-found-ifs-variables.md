# Research note 48: the launch line found — DCONF_DEVB_MMC_ARGUMENT in ifs_variables.sh, one string edit in the unpackable IFS

Date: 2026-12-09 (session 56b, live read-only + offline)
Branch: sessions/session-56-rcfs-crack (amended)
Raws: docs/p2-artifacts/raw/s56-devb-args-live.txt (pidin arg
capture of BOTH driver instances, live via root lane)
Serves: ADR-0015 Phase 1 — the exact patch target.

## Decisive observation

| Measurement | Interpretation | Route-B check |
|-------------|----------------|---------------|
| LIVE pidin arg: TWO devb-sdmmc-rim-msmsdcc instances. pid 266263 = INTERNAL eMMC (blk vnode=8000,cache=64M,...,sdio idx=0 — owns boot0). pid 1286148 = SD-reader instance (cache=10M, sdio idx=1, disk name=sd — the DASH "sdreader" service, hence VAR_DEVB_SD_ARGUMENT) | The VAR knob from note 42 applies ONLY to the SD reader. The boot0-owning internal driver is launched ELSEWHERE | cache=64M matches DCONF string exactly (below) |
| Offline search of the unpacked IFS (395 files): devb-sdmmc-rim-msmsdcc + cache=64M found in proc/boot/ifs_variables.sh | THE LAUNCH CONFIG IS A PLAIN SHELL VARIABLE IN A PLAIN TEXT SCRIPT INSIDE THE IFS — fully in reach of the dumpifs/mkifs pipeline built this session | ifs_variables.sh is the env-var source the boot script sources (matches the IFS_BOARD/LIBC_STRINGS environ pattern seen in .script) |
| The variable: DCONF_DEVB_MMC_ARGUMENT="blk vnode=8000,cache=64M,commit=none,noatime,hookdll=vfs-hooks-rim.so,ra=1024k:512k,devdir=/dev/emmc cam cache,async,user=132:132:562 qnx6 crypto=enable,trim=discard sdmmc cache=on,bs=dname=compat sdio idx=0 block mntperms=0660,mntuid=0,mntgid=132" | Exact stock args confirmed offline == live (byte-identical to pidin). The `sdmmc` option group is the append point: `sdmmc cache=on,bs=dname=compat,verbose=5` (usage blob grammar: sdmmc {verbose=[level]}) | note 38 usage-blob grammar; live args cross-check |
| sanity_ifs_boot.cfg / sanity_ifs_runtime.cfg also reference the driver | sanity checker watches driver presence — patch must not break sanity expectations (flag for compose phase) | to re-read before compose |

## What this buys

The ENTIRE ADR-0015 Phase-1 patch reduces to: unpack IFS
(done), edit ONE string in proc/boot/ifs_variables.sh
(append `,verbose=5` to the sdmmc group of
DCONF_DEVB_MMC_ARGUMENT), repack with mkifs (tool builds and
runs locally), byte-diff vs stock, stage for owner gate.

- No rcfs involvement at all — the compressed-services problem
  from note 42 is BYPASSED (VAR_DEVB_SD_ARGUMENT was the SD
  reader's knob; wrong instance).
- No DASH, no PPS write, no live restart risk.
- Driver verb 5+ emits the "switch ext_csd_boot_wp" old/new
  receipt line (note 38) — the (a)/(b) discriminator — on the
  NEXT setter fire after the patched boot.

## Remaining compose-phase cautions (named, honest)

1. mkifs repack changes IFS size/layout — the rim container
   (.signed) must be rebuilt around it (session-41 lane,
   proven) and sig2 padded (proven non-enforced on DEV train,
   note 44).
2. ifs_variables.sh may be covered by sanity cfg filters —
   verify no checksum gate trips (decode before flash).
3. Spare-slot flash + selector flip remains the delivery
   mechanism (proven reversible; ADR-0015 Phase 2, owner gate).

## Ledger

- LIVE reads this session: pidin arg (read-only), /pps listing
  (read-only), grep of /etc /scripts (read-only, negative).
  ZERO writes to the device.
- Offline: IFS contents mined; launch chain closed end-to-end.
- Raw: s56-devb-args-live.txt banked (both pids, full args).
