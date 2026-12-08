#!/bin/bash
# Session 49: note-24 rungs 1-2, READ-ONLY device probes.
# Rung 1: chip identity + EXT_CSD write-protect state (via root lane).
# Rung 2: QNX eMMC driver devctl surface census (offline analysis prep).
# Convention: raw artifacts to docs/p2-artifacts/raw/; root lane =
# u_root ksh, SLOW-TYPED, reads only. NO writes of any kind.
set -u
REPO="$(cd "$(dirname "$0")/.." && pwd)"
MAIN_TOOLS="/Users/joshuabragge/Projects/blackberry-passport/tools"
STAMP="$(date +%Y-%m-%d)"
RAW="$REPO/docs/p2-artifacts/raw"
mkdir -p "$RAW"
OUT="$RAW/s49-wp-probe-$STAMP.txt"

{
echo "===[0] root channel status"
"$MAIN_TOOLS/root_channel.sh" status

echo "===[1] RUNG 1: eMMC chip identity (CID-equivalent)"
# /dev/emmc node info; QNX shows device geometry via 'show' utilities
# and driver names via pidin. All READS.
"$MAIN_TOOLS/root_channel.sh" exec "pidin info" 
"$MAIN_TOOLS/root_channel.sh" exec "ls -la /dev/emmc/"

echo "===[1b] driver devctl candidates (root lane, u_root ksh)"
# Slow-typed root session, one command per line, reads only:
# 1. driver identification
#   pidin ar
# 2. block device attributes (capacity, readonly flags if exposed)
#   for each of: boot0, boot1, os0, os1, radio0, dmi0, nvram0, cal_work0:
#     dd if=/dev/emmc/<node> of=/dev/null bs=512 count=1
#     (existence+read probe; boot-area nodes are the WP question)
# 3. EXT_CSD-class query attempt (driver-dependent):
#   - devctl/getconf on hd devices; 'mount' listing for ro flags
#   - /base/scripts/hwinit2_qc8974.sh read (driver init hints)

echo "===[2] RUNG 2 host-side prep: devctl grammar extraction"
# Offline from already-backed-up FS: enumerate devctl usages in
# QNX block/storage headers from the official-3216-extract (downloads/).
grep -rn "DCMD_" "$REPO/downloads/official-3216-extract" \
  --include="*.h" 2>/dev/null | grep -i "disk\|mmc\|sd\|block\|storage" | head -50
} 2>&1 | tee "$OUT"
echo "RAW SAVED: $OUT"
