# Research note 36: P2 boot-surface recon — wave 1 baseline (live device)

Date: 2026-12-06
Branch: sessions/session-36-p2-boot-recon
Method: live root recon via the session-35 channel (qconn:8000 ->
/base/bin/u_root -> ksh), output staged to /var/rootdata and pulled
via qconn_shell cat. Raw dump: downloads/p2-recon/2026-12-06/
p2_dump1.txt (repo copy; convention: raw dumps live in downloads/,
kept out of git).

## 1. Operating procedure learned (channel corrections)

- The root ksh via u_root launches with NO usable PATH for most
  utility names and several /base paths 404 on exec: use ABSOLUTE
  paths and verify each binary exists before scripting it.
  Working: /bin/ksh builtin redirections, /bin/cat via qconn_shell,
  /base/bin/uname. NOT working from the ksh: /usr/bin/id,
  /base/bin/id (exec error).
- Command OUTPUT does not return over the interactive channel;
  the reliable pattern is: write to /var/rootdata staging file,
  then `qconn_shell.py exec <host> /bin/cat x <file>` to pull.
- This pattern is codified for all future P2 waves (see note 35
  §3 standing procedure, extended here).

## 2. Wave-1 hardware/OS baseline (live-verified)

- uname -a: QNX BLACKBERRY-326A 8.0.0 2018/02/21 ...
  MSM8974AA_ES1.1_PVS14SB1_WINDERMEREEMEA_Rev:05 armle
  -> SoC: Snapdragon 801 AA (MSM8974), Passport board rev 05
- cpuinfo: 4x ARMv7 rev 4 (v7l)
- meminfo: MemTotal 3145728 kB (3 GB)
- /proc/version: **Linux version 3.2.41-QNX (android-player@
  blackberry.com) (gcc 4.6.3) #1 SMP** — the Android Player runs
  a genuine Linux kernel on this SoC. Its config/build artifacts
  inside the flash image are first-class port references.
- Note: QNX /proc differs (no /proc/partitions, /proc/cmdline).

## 3. Storage map (mounts)

- /dev/emmc/user0 -> / , /data , /sdcard (qnx6) — user partition
- /dev/emmc/os0t179 -> /base (rcfs) — read-only OS
- /dev/emmc/radio0t179 -> /radio (rcfs)
- /dev/emmc/cal_work0 -> /efs (qnx6) — calibration
- App-world rcfs overlays (getroot, carrier_data, tts, asr,
  bluetooth, zoneinfo, wallpaper) mounted from /apps/...

## 4. Boot-surface device nodes (/dev)

Notable: trustzone, sapphire (likely secure-boot/attestation
services), hd6 hd7 hd7t178 hd7t179 (raw disk handles),
ramdrive, nvram, rpmb (replay-protected mmc), kgsl-3D (Adreno
GPU), smmu, ocmem, spmi, ipc_router, qmux (modem IPC),
ser1/ser2, tun0-3 tap0-3 (virtual net already present),
trustzone, ssrestart, mode_reset.

## 5. Assessment: what this means for the Linux port

STRONG POSITIVE. The SoC (MSM8974) is one of the best-documented
ARM chips in mainline Linux (Sony/OnePlus Dragonboard-era
downstream trees, plus Qualcomm's own LK bootloader lineage).
A Blackberry-built Linux 3.2.41-QNX already boots this exact
board (Android Player) -> the DT, peripheral init, and memory
map are all derivable from our flash image + these live probes.
The port problem reduces to: bootloader coexistence (or LK
chainload), a DT for Windermere/Passport, and driver work keyed
to the enumerated /dev inventory above.

## 6. Next waves (planned)

- W2: raw partition table (MBR/GPT via /dev/hd6|hd7), boot chain
  files, IFS/startup scripts, u-boot/LK presence probing.
- W3: Android Player extraction: locate the Linux kernel image
  + config artifacts in the flash image; catalog DTBs.
- W4: live peripheral inventory (PCIe-like buses, GPIO maps via
  slm/pps), sensors, display path (kgsl), touchscreen.
- W5: compile the P2 dossier into ADR-0011 (port feasibility &
  strategy) with mainline-kernel gap analysis.
