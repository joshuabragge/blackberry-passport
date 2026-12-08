# Research note 25: rung 1-2 live results — chip is TOSHIBA (032GE4), driver surface mapped, WP state pending devctl decode

Date: 2026-12-08 (session 49, live device window — reads only)
Branch: sessions/session-49-wp-probe
Serves: note 24 rungs 1-2; Q38 lane (a); the IFS-composition ADR.
Raw: docs/p2-artifacts/raw/s49-wp-probe-2026-12-08.txt

## Decisive observation

| Fact | Measurement | Interpretation |
|------|-------------|----------------|
| OUR chip is TOSHIBA, not Samsung | /pps/services/hw_info/inventory: eMMC_Vendor::Toshiba, eMMC_ProductName::032GE4, eMMC_Rev::0x0, eMMC_ManufacturingDate::2014-8, 31.27 GB | The conversion community's software WP-removal path (evoPlus_CID) speaks SAMSUNG vendor commands; Toshiba uses a different, undocumented dialect. Lane (a)'s WP-clear rung is priced HIGHER on our unit than the PDF's best case. Exactly the "measure before dreaming" discipline paying off |
| Driver identified: devb-sdmmc-rim-msmsdcc | pidin ar: /proc/boot/devb-sdmmc-rim-msmsdcc blk vnode=8000,cache=64M,commit=none,noatime,hookdll=vfs-hooks-rim.so,... cam cache,async qnx6 crypto=enable,trim=discard sdmmc cache=on ... sdio idx=0 | The eMMC's userspace surface is a single QNX block driver (114,584 B, /proc/boot/) — the devctl census now targets ONE binary, analyzable offline from official-3216-extract |
| boot0 READABLE at root | dd if=/dev/emmc/boot0 of=/dev/null bs=512 count=1 => 1+0 records | Read path confirmed clean (note 41's devuser denial + root success pattern holds); the WP question is write-side only |
| No WP state published | grep -r write.protect /pps/ => empty | WP state is not exported to PPS; it lives in driver/ioctl space — pending offline decode (rung 2 continuation) |
| eMMC health monitored | stp_dispatcher handlers incl. stp-handler-emmc_health, stp-handler-dc-qct | A second in-OS consumer of eMMC state exists (health querying); its plugin (.so) may contain the EXT_CSD read path — another offline-analysis target |
| Full SoC/DRAM identity bonus-captured | inventory: MSM8974AA ES1.1, 4x Krait @2.265GHz, 3GB Samsung SDRAM, sensors r303d/r3gd20/vl6180 | Feeds the windermere DT + ADR-0011 bring-up directly; Q16 (hardware variant) substantially answered |
| nvram_resource_manager uses boot0 alias node | pidin ar: nvram_resource_manager -b /dev/emmc/boot0.01000000-... nvram0 | The GUID-alias node (major 1, minor 13) is nvram's raw-window backing — new wrinkle for selector-state reasoning |

## 1. What rungs 1-2 established

1. **Rung 1 (chip identity): CLOSED.** Toshiba 032GE4 (32 GB, 2014-8). Not
   one of the PDF's Samsung models; evoPlus_CID does not apply. Any
   WP-clear must speak Toshiba vendor commands — dialect RE owed
   (public RE of Toshiba eMMC vendor commands exists in the
   phone-repair ecosystem; targeted search queued). The good news:
   Toshiba WP for this era is generally POWER-ON WP (clears at
   reset) rather than PERMANENT — per the JEDEC standard both are
   possible; WHICH state our chip is in is exactly what the devctl
   decode + eventual direct query must determine.
2. **Rung 2 (driver surface): HALF-CLOSED, target acquired.** One
   driver (devb-sdmmc-rim-msmsdcc) fronts the whole chip; it is in
   /proc/boot/ AND the official-3216-extract (IFS), so devctl
   grammar decode is a pure offline task. The read-probe ladder
   (boot0/boot1/os0/os1/radio0/dmi0/nvram0/cal_work0 heads) is
   designed but deliberately DEFERRED until after the devctl decode,
   to keep the root session short (single-slot rule).
3. **Write-side status: UNCHANGED.** No write attempted, per the
   read-only rule; everything so far is reads. The decision gate for
   any write experiment (scratch-node write-and-readback) remains
   owner-gated and now additionally waits on the Toshiba-WP-state
   answer.

## 2. Impact on the plan

- Lane (a) re-priced: Toshiba vendor-command RE is a new work item
  between us and WP-clear. Two mitigations: (i) lane (c) (handoff)
  is untouched by any of this — its stock rose further; (ii) the
  IFS-composition route (note 24 §2.1) does NOT need vendor
  commands if the driver itself exposes a WP-off devctl — the
  decode will tell us.
- The offline devctl decode (driver binary + stp-handler-emmc_health
  plugin, both in the IFS extract) is the top-ranked next step:
  zero device risk, answers "does root QNX have a WP-clear knob?"
- Q16 largely answered (MSM8974AA ES1.1, 4-core, Toshiba 32GB,
  Samsung 3GB SDRAM, sensor set matches the windermere DT needs).
- Outreach prep gains a concrete question for balika011/Hideout:
  "Toshiba 032GE4 — did any conversion unit carry one, and is its
  boot-WP permanent or power-on?"

## Sources

- Live device reads 2026-12-08 (raw file cited above): /dev/emmc
  listing (root lane), pidin ar driver args, /dev/emmc/boot0 dd
  read-probe, /pps/services/hw_info/inventory, PPS WP-grep.
- Internal: note 24 (rung definitions), notes 41/45 (node map,
  geometry), session-49 journal entry.
- xwtk.cloud conversion PDF (downloads/, retrieved session 48c):
  Samsung-only software WP removal; non-listed chips need
  replacement hardware.
