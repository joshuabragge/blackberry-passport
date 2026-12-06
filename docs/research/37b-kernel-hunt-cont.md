# Research note 37b: Android kernel hunt — continuation (BAR cataloguing + rcfs leads)

Date: 2026-12-06/07 (night continuation)
Branch: sessions/session-37b-kernel-hunt
Method: offline ufs BAR census (chain-validated central directories)
+ targeted rcfs string scans. Extends note 37 §4.

## 1. User partition BAR census (complete, chain-validated)

All zip archives in the user partition were enumerated by walking
every EOCD and validating the full central-directory chain
(entry count + byte size must both match). Result: ~30 validated
BARs/packages. Notable:

- Browser resource package (216 entries, favicons/templates)
- Phone-number metadata package (721 entries, all small)
- Many 2-entry stubs (META-INF only)
- Office/docx-family packages

CONCLUSION: no archive in the user partition contains a kernel,
DTB, or boot image. The user partition holds apps only.

## 2. Live-device package check (corroborates)

/apps/sys.android.shell.gYABgCWpLq... exists on the live device
with META-INF/, native/ (permission-locked for devuser), public/.
Its public/ contains only an icon. The runtime payload is not
exposed at devuser level — consistent with the offline finding.

## 3. rcfs leads (where the kernel actually lives)

Strings in the OS rcfs (os.0.1.rcfs):
- "android_runtime_status", "Resetting reO.rts" — the QNX-side
  runtime monitor code lives in /base
- p4build fingerprints at 0x3c08a0 ("...p4build.Bt...svnrev")
  and 0x46a93bf ("adsp.p4build", "mp.p4build" — modem firmware
  containers)
- bionic memcpy refs — Android runtime linkage confirmed in /base

The Android Player's kernel is delivered as a runtime asset
(p4build-style) inside the OS partition, not in any conventional
boot image (no ANDROID!/uImage/zImage/gzip-zImage markers, no FDT
DTB magic anywhere in the split image set). Next-session tactic:
parse the p4build container format at the two known offsets, and
enumerate /base assets on the live device (world-readable names)
to find the runtime payload filename.

## 4. Ledger corrections

- Note 37 §4 lead "offline walk around 0x282da000" EXECUTED:
  that region is the browser resource BAR (not the runtime).
- No DTB exists in any image component we hold: QNX uses its own
  hwinventory (hwinit2_qc8974.sh) instead of a device tree; the
  Android Player receives hardware config from the QNX side.
  This materially shapes the Linux port: we must BUILD a DTB for
  Windermere ourselves (msm8974 mainline DTBs are the reference),
  rather than extract BlackBerry's.
