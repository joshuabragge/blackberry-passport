# Research note 39: THERE IS NO LINUX KERNEL — the Android Runtime is Dalvik-on-QNX. Kernel hunt CLOSED; port strategy confirmed as mainline-first.

Date: 2026-12-07 (continuation)
Branch: sessions/session-39-android-runtime-is-qnx
Verdict strength: HIGH (five independent lines of evidence, all offline)

## 1. The verdict

The BB10 "Android Player" (sys.android.gYABgKAOw1czN6neiAT72SGO.ns)
does NOT boot a Linux kernel. It is a from-scratch QNX port of the
Android userland stack: Dalvik/ART-class runtime, zygote,
servicemanager, binder etc. re-implemented as QNX (Neutrino)
processes. All previous sessions' assumption that "Android Player
runs Linux 3.2.41-QNX (a BB-built kernel)" is FALSE: that string
is FABRICATED by the runtime itself (see evidence #1).

## 2. Evidence (offline, from the ufs copy + extracted /base)

1. FAKE /proc/version: the string "Linux version 3.2.41-QNX
   (android-player@blackberry.com) (gcc version 4.6.3 (GCC) ) #1
   SMP Thu Oct 10 10:10:10 EST 2013" appears at ufs 0x2adb1e2b
   immediately inside a ResourceManager error-message table
   ("Cannot allocate /proc/version info!") alongside a fabricated
   mount-table entry ("/dev/android/extsd ... fuse ... "). The
   literal "#1 SMP Thu Oct 10 10:10:10 EST 2013" (10:10:10 on
   10/10!) is a joke timestamp — a synthesized version string,
   not a kernel build stamp. Second copy (0x2e51f60d) sits in the
   ashmem/proc-shim table ("/proc" "/proc/self" "/proc/self/as"),
   i.e. the /proc emulation library.
2. The Player's own start script (start-android-core.sh, carved
   verbatim, committed) launches ONLY QNX binaries: lowmemory-
   killer, android_resmgr, epolld, logd, binder, shrimp — with
   "waitfor /dev/android/..." waits on QNX resource-manager
   device nodes. There is no kernel boot, no kexec, no second OS.
3. No kernel image exists anywhere: zero ARM zImage magics
   (0x016f2818) in the entire 2.6GB ufs; zero "Booting Linux on
   physical CPU" strings; no bzImage/uImage; the only large gzip
   stream (972KB) is the GB-Eire radio blob.
4. No kernel modules: no .ko files in the Player manifest or the
   extracted /base; no insmod/modprobe anywhere in init.rc or
   scripts.
5. Architecture is consistent: binder/epolld/lowmemorykiller/
   ashmem are the LINUX-KERNEL facilities that a native-QNX
   Android port must reimplement — and each exists here as a QNX
   resource-manager userspace binary (exactly as Dalvik-on-QNX
   would need). The fake Hardware line ("Hardware: BlackBerry")
   in the same shim table seals it.

## 3. Impact on the port plan (this is GOOD news)

- The "extract BB's golden kernel + DTB" strategy (notes 33, 37b,
  38) is retired: there is nothing to extract. Mainline-first is
  no longer the fallback; it is THE strategy, and it is the
  well-trodden path: MSM8974 (Snapdragon 801) is one of the
  best-supported SoCs in mainline Linux (Sony/ZTE OnePlus 2013-14
  devices), with a mature msm8974 DTSI to derive Windermere's DTB.
- What BB's software gives us instead (already in hand):
  - board.tdf (disk/boot layout contract: IFS on hd1@sector-256,
    base at hd1t179/hd2t179)
  - IFS startup code semantics (CPU/PLL bringup, bootrom-log
    cookies, MCT tables — from the boot block strings, decoded
    note 38)
  - startup.sh full service order; hwinit2_qc8974.sh
  - init.rc + start-android-core.sh (userland bring-up recipes)
  - The full extracted /base (578MB) for device/driver reference
    (wpa_supplicant configs, acdb audio calibration windermere_r132,
    touchscreen/keypad params in etc/, etc.)
- Remaining mystery solved en route: "p4build container" (note
  37b) and "PBCD.img kernel" leads were both wrong; PBCD.img is a
  USB-mode accessory image (usr/share/usb/msc/), demoted.

## 4. Amended next steps (mainline-first port)

1. ADR-0011: Port strategy — mainline Linux (LTS armv7) +
   authored Windermere DTB derived from qcom-msm8974 DTSI;
   supersede "kernel-extraction" ADR assumptions.
2. Draft the Windermere DT skeleton (cpus, msm8974.dtsi include,
   eMMC nodes per board.tdf + note 37 emmc map, ramoops/console
   UART per startup strings).
3. Boot-path decision (ADR-0012 candidate): chain from existing
   SBL->IFS with a kexec-style handoff, or sign/boot via dev-mode
   path; research QNX "kexec" equivalents / util kexec port.
4. Persist the standing root-channel runner (tools/root_channel.sh,
   note 35 §3) — the channel dropped twice mid-session today and
   needed the manual relaunch ritual; automating it removes the
   single biggest operational friction.

## 5. Ledger

- CORRECTED (prior notes 33/37b/38 assumption): "Android Player
  runs a BB-built Linux kernel 3.2.41" -> FALSE; runtime is
  native QNX; version string is synthesized by the runtime shim.
- CLOSED: kernel hunt (nothing to find; see evidence).
- NEW artifacts: start-android-core.sh, android_init.rc (both
  verbatim, committed), shim-table offsets recorded above.
