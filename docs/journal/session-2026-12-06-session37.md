# Session 37 (2026-12-06, late): P2 waves 2-3 — partitions mapped, boot chain identified, kernel hunt narrowed

Branch: sessions/session-37-p2-w2-w3.

## Executive summary (plain English)

We mapped the phone's internal storage layout completely: the
bootloader areas, the two alternating operating-system slots
(A/B), the radio, calibration, and user-data regions — all
confirmed live and cross-checked against the files we already hold
from the flash. We identified the phone's boot software: it's
Qualcomm's own low-level bootloader (not the kinds hobbyist phones
usually have), which tells us exactly what any Linux boot must be
compatible with. Attempts to read raw storage directly from the
running phone were blocked by its security design (fine — we
already possess every byte offline), and we learned those attempts
destabilize the phone's developer services, so we've banned them
going forward. The one treasure we chased but haven't caught yet:
the actual Linux kernel that BlackBerry built for the Android
Player. We narrowed where it hides to the Android runtime package's
asset files — the very top target for next session.

## What happened
1. W2: /dev/emmc inventory + /dev/hd mapping captured live.
2. W3: fdisk/dd raw access attempts — blocked (ENOTTY/EPERM);
   service-stack flaps correlated; standing rule recorded.
3. Offline IFS analysis: Qualcomm SBL boot chain identified
   (BOOT.BF.2.1-L 8974A, board codenames windermere/chester/ontario).
4. Kernel-asset hunt: ufs string is the Player's QNX bridge tool,
   not the kernel; no DTB/bootimg in user partition; rcfs gzip
   stream is not a kernel. Leads narrowed to the runtime package
   assets.
5. u_root behavioral model corrected (drops to interactive ksh;
   ignores argv) — note 35 amended by this note.

## Scoreboard
- Partitions: mapped (live + offline corroboration)
- Boot chain: identified (Qualcomm SBL; no LK/u-boot)
- Android kernel image: still hunted — narrowed to runtime assets
- New ops rules: no raw-device pokes on the live phone; pacing for
  interactive root ksh; one-shot reads preferred

