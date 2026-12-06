# Research note 38b: Android Player filesystem FOUND in the user partition — init.rc + bridge ELFs captured

Date: 2026-12-07 (autonomous continuation)
Branch: sessions/session-38b-android-player-fs
Method: offline ufs scans (mmap string-census) targeting
Android-unique markers. Extends note 38.

## 1. The Android rootfs is unpacked in the user partition

The sys.android.shell package's installed contents occupy the
region ~0x28400000-0x28580000 of the user partition:
- init.rc recovered VERBATIM (27,835 bytes, AOSP copyright 2012,
  full Android boot script: early-init, services zygote/adbd/
  surfaceflinger, class_start ordering, mount staging, cgroups).
  Saved: docs/p2-artifacts/android_init.rc
- Its package MANIFEST (with SHA-512 digests per file) names:
  native/scripts/android-player-cmd.sh
  native/images/... (image assets)
  native/system/lib/libnetutils.so
  native/system/bin/linker_helper
  native/system/etc/apns-conf.xml ...
- QNX-side bridge binaries: two ARM ELFs at 0x28462000 (147KB)
  and 0x28476000 (35KB), both ldqnx.so-linked (the Player's
  QNX-to-Linux bridge + a helper).

## 2. What this settles and what remains

The Android Player's runtime tree is IN HAND offline: every
Android framework file is carved-able by name+digest from the
manifest. The kernel image itself is not among the strings yet —
but android-player-cmd.sh (the Player's own management script)
and the images/ directory are the two named locations where it
must live or be referenced from. NEXT-STEP (concrete): carve the
native/ tree using the manifest's SHA-512 name/digest list as a
map (all entries enumerable), read android-player-cmd.sh to get
the kernel load path, and/or pull the native/ tree from the live
device as root (devuser is blocked, root reads it fine).

## 3. Boot-surface interpretation (port-relevant)

- init.rc confirms a STANDARD Android boot (zygote, adbd,
  surfaceflinger, standard mount/cgroup staging): the Player is a
  conventional Android userland on the BlackBerry Linux 3.2.41
  kernel. Any mainline-Linux port can reuse this init.rc nearly
  as-is for early bring-up (with the BlackBerry-specific bits
  commented out).
- The two QNX bridge ELFs define the QNX<->Linux IPC seam (how
  the guest talks to the host display/input/battery). For a
  standalone Linux port, this seam is what we DELETE — we aim to
  run the hardware directly. Their exports/imports document the
  service contract the guest expects.

## 4. Ledger updates

- "Kernel in runtime assets" (note 37b) REFINED: the runtime tree
  is in the user partition, unpacked, with a manifest map. The
  kernel-or-its-path is in native/ (android-player-cmd.sh /
  images/) — one carve away.
- New artifact: docs/p2-artifacts/android_init.rc (verbatim).
- ufs Android region catalogued: 0x28400000-0x28580000.
