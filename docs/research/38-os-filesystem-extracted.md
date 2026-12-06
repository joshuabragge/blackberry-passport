# Research note 38: THE OS FILESYSTEM IS EXTRACTED — bb10mt rcfs extract unlocks /base

Date: 2026-12-07 (autonomous session, owner away)
Branch: sessions/session-38-p4build-extraction
Method: `bb10mt rcfs extract -i os.0.1.rcfs -o /tmp/os-rcfs-out`
(the tool's own rcfs verb — the same one that unpacked the tiny
fs1.rcfs payloads in earlier sessions — works on the FULL OS
image filesystem). Full archive: downloads/p2-recon/2026-12-06/
os-base-extracted.tar.gz (347 MB, out-of-repo per convention).
High-value text artifacts committed under docs/p2-artifacts/.

## 1. The extraction (decisive)

- /base = os.0.1.rcfs extracted clean: 497M usr, 103M lib, 17M bin,
  16M seed, 9.5M etc, 8.2M services, scripts/, opt/, air/, sbin/.
- rcfs magic "rimh" + "fs-os" confirmed as BlackBerry's readonly
  FS; the tool understood it natively. No more blind byte-carving
  for OS content — this is the proper mounting.

## 2. Board Definition File (board.tdf) — the port's hardware contract

    VERSION="1.0.0"  CPU="armle-v7"
    BOARD="qc8960"  BOARD_CONFIG="factory_sfi_hybrid_qc8974"
    HDROOT="hd3"  HDIFS0="hd1"  OFFSET_IFS0="256"
    HDBASE0="hd1t179"  HDBASE1="hd2t179"

=> The IFS (boot kernel+ramdisk) lives on /dev/hd1 at offset 256
(sectors), base OS at hd1t179/hd2t179. This + the /dev/emmc names
(note 37) gives the complete disk contract for the boot chain.

## 3. Boot flow de-risks (startup.sh)

Full startup profiles captured: runlevels 0/1/2/final, every
service in order (bootinfo -> filesystem -> ... -> hwinit2 ->
... -> android ... -> final). The 'android' service sits in
runlevel 2 — the Android Player is a regular slm-launched
service. Migration overrides documented. This is the QNX-side
recipe; for the port, it enumerates every hardware-touching
daemon that must be understood or replaced (mtouch, keypad,
sensorservices, radio, etc.).

## 4. Seed partition decoded

seed/ = bars (preinstalled sys.data.* BARs incl. per-carrier
configs), config, rootfs. The factory configuration inventory is
now browsable.

## 5. Kernel status after this session

Still not located as a standalone image: the rcfs contains no
zImage/boot.img/uImage, and only one large gzip stream (972KB
decompressed -> "GB-Eire" radio-region blob, not a kernel).
Combined with note 37b: the Android Player kernel is in the IFS
(os.0.0.ifs — 10MB, contains the Qualcomm boot chain strings) or
loaded by the 'android' service from a seed/rootfs payload.
NEXT-SESSION TARGETS (ranked):
  a) Parse os.0.0.ifs with the same tool family (bb10mt unpack -c
     handled qcfm containers; check 'ifs' handling) — the IFS is
     the QNX kernel+startup; the ANDROID service script in the
     extracted tree (grep systemd-equivalent for 'android') will
     name the exact kernel file it loads.
  b) grep the extracted /base for the android service's launch
     command and payload paths (services/, scripts/).
  c) seed/rootfs walk.

## 6. Ledger updates

- "p4build container" hypothesis (note 37b) SUPERSEDED: those
  fingerprints were rcfs-internal filenames, not containers. The
  filesystem extraction is the correct access method.
- New asset: docs/p2-artifacts/board-definition/{board.tdf,
  startup.sh, hwinit2_qc8974.sh, boot_epilogue.sh, svnrev}.
- Build provenance: svnrev -> "Build ID: 911537, Branch:
  BB10_3_3".
