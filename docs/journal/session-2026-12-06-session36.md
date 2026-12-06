# Session 36 (2026-12-06): P2 begins — boot-surface recon wave 1

Branch: sessions/session-36-p2-boot-recon, after PR #44 (root
achieved) merged. First live recon session using true root on
the fresh custom OS.

## Executive summary (plain English)

We started the actual Linux-port groundwork: reading the phone's
innermost software and hardware facts with root access. Confirmed:
the chip is a Snapdragon 801 (very well supported by mainstream
Linux), 3 GB RAM, four 32-bit ARM cores. The biggest discovery:
Blackberry's own software includes a genuine Linux kernel (built by
them, for the Android Player feature) that already runs on this
exact phone — meaning we have manufacturer-made reference material
for exactly how Linux must be configured to run here. We also
mapped which storage regions hold what (operating system, radio,
calibration data), and inventoried the phone's low-level hardware
devices, including the security components any boot path must
satisfy. Conclusion: the port looks genuinely feasible; the next
waves pull the remaining technical facts (partition layout, boot
chain, and Blackberry's own Linux files from the flash image we
hold).

## What happened
1. PR #44 merged; session-36 worktree adopted for P2.
2. Channel corrections documented (no-PATH ksh quirk; staging-file
   + cat-pull pattern).
3. Wave-1 dump executed: uname, cpuinfo, meminfo, version, mounts,
   /dev inventory — saved to downloads/p2-recon/2026-12-06/.
4. Analysis written to note 36 with port-feasibility assessment
   and the W2-W5 wave plan.

## Scoreboard
- P2 underway: first live dump complete, baseline established
- SoC/RAM/CPU: confirmed (MSM8974AA, 3 GB, 4x ARMv7)
- KEY: Linux 3.2.41-QNX found (Blackberry-built Linux on this SoC)
- Next: W2 partition/boot-chain dump; W3 kernel artifacts

