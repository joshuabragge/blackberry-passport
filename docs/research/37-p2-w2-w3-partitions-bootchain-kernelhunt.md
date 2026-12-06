# Research note 37: P2 waves 2-3 — partition map, boot chain, kernel-asset hunt

Date: 2026-12-06 (late)
Branch: sessions/session-37-p2-w2-w3
Method: live probes (qconn:8000 one-shot exec; u_root ksh when
needed) + offline scans of the split R5 image (os.0.0.ifs,
os.0.1.rcfs, os.0.4.ufs). Raw captures in downloads/p2-recon/
2026-12-06/p2_w2.txt, p2_w3.txt, p2_w3b.txt.

## 1. eMMC partition inventory (LIVE, /dev/emmc/*)

    boot0  boot1  cal_work0  dmi0  nvram0  os0 os0t179  os1
    os1t179  radio0  radio0t178  radio0t179  rpmb0  uda0  user0

A/B OS slots confirmed (os0/os1 + t179 "type" handles), dedicated
boot-loader partitions (boot0/boot1), radio partition, calibration
(cal_work0 -> /efs), replay-protected (rpmb0), and userdata (user0).
This matches the autoloader container structure from the flash work
(R2-R5) — the two views now corroborate.

## 2. Boot chain identification (offline, os.0.0.ifs)

The IFS (10 MB) contains the QUALCOMM boot chain, strings:

    QC_IMAGE_VERSION_STRING=BOOT.BF.2.1-L ... 8974A
    OEM_IMAGE_UUID_STRING=Q_SENTINEL_{B870F60F-...} / {9ECE244C-...}
    QualcommPreloadImage, services_image, bootstrap,
    /dev/icbcfg/boot, RAMImage

Plus board codenames in the IFS: windermere (Passport), chester,
ontario. => the boot ROM path is Qualcomm SBL (BOOT.BF.2.1-L for
MSM8974A), NOT LK and NOT u-boot. Any Linux port must satisfy this
SBL's loading contract (or use the boot0/boot1 windows, both of
which we know exist on this device).

## 3. What resisted (honest, with diagnosis)

- fdisk /dev/hd*: "Permission denied"/"Inappropriate I/O control
  operation" even as root — the hd* nodes are ACL-managed raw-disk
  manager handles, not open block devices. No ioctl to root.
- dd of /dev/hd6, /dev/hd7, /dev/emmc/boot0: same ENOTTY error —
  raw partition reads are blocked by the block-device resource
  manager. (Access to raw bytes already exists OFFLINE via our
  image, so nothing is lost; live raw access would only matter
  for dumping rpmb/nvram, which are TASR-relevant and SHOULD stay
  locked anyway.)
- Repeated probes against these raw devices coincided with the
  qconn/4455 service stack restarting (channel "Socket
  disconnected", ports flapping). STANDING RULE: do not poke raw
  block devices from the live phone; treat that as a service-
  destabilizing operation. Recon through filesystems only.
- u_root CORRECTION (corrects note 35 §1.5): u_root does NOT run
  its argv via system(); it IGNORES arguments and always spawns an
  interactive root ksh. The "decoy arg1" model was wrong. Root
  commands therefore run by typing into the ksh (needs inter-char
  pacing; burst typing loses chars) or by one-shot reads at
  devuser level (which reach world/group-readable files).
- Interactive ksh typing loses characters without ~40ms pacing;
  reads (cat/ls) are reliable via qconn one-shot exec.

## 4. Kernel-asset hunt (the evening's big lesson)

- The single "Linux version 3.2.41-QNX" string in the ufs sits
  inside a small ARM ELF (38 KB, ldqnx.so.2-linked) — that is the
  Android Player's QNX-side LAUNCHER/bridge, embedding the /proc
  text it prints, NOT the kernel itself.
- The ufs holds no DTB (no valid 0xd00dfeed structures), no
  ANDROID! bootimg, no uImage header. The Linux kernel and its
  device tree are NOT in the user partition.
- os.0.1.rcfs has exactly one gzip stream (unknown flags — not a
  standard gzip; likely qnx-compressed rcfs internals) — the
  kernel is not obviously there either.
- WHERE THE KERNEL ACTUALLY LIVES (next target): the runtime
  package sys.android's own assets. The patchdata copy of that
  package contains only native/system/xbin/btool (the author's
  addition); the DEVICE's copy mounts fs1.rcfs into the Android
  player's data path. The Android Player kernel+initrd must be
  inside the runtime assets (apps/sys.android.../assets) or in the
  android app package on the user partition. NEXT SESSION: full
  recursive listing of /apps/sys.android*/assets on the LIVE
  device (devuser-readable), plus offline ufs walk targeted at the
  android app package region (~0x282da000 where the
  Package-Name marker sits).

## 5. Board codenames catalogued (for the port's DT work)

windermere (Passport, confirmed live: WINDERMEREEMEA Rev:05),
chester, ontario — from the IFS. These map to BlackBerry's SoC
variants; windermere = msm8974 per uname.

## 6. Scoreboard / next

- Partition inventory: DONE (live + corroborated offline)
- Boot chain: IDENTIFIED (Qualcomm SBL BOOT.BF.2.1-L 8974A)
- Raw device access: BLOCKED (documented; not needed for port
  thanks to offline image)
- Android kernel image: NOT yet located — top next-session target;
  two concrete leads (device assets listing; offline ufs walk)
