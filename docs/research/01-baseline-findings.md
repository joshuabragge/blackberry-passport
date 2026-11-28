# Research Baseline

Sources verified via web search, November 2026. Each entry lists what we know,
how confident we are, and where it came from. Anything below "verified" belongs
in `../open-questions.md` instead.

## 1. Device basics

- BlackBerry Passport, model SQW100-1, released September 2014 (Reuters launch
  coverage). Snapdragon 801 (MSM8974), 1440x1440 square display, hardware
  keyboard. Confidence: high.

## 2. The signing-server shutdown (the "official" deadlock)

- BlackBerry gave notice in September 2020 that legacy services (BB7 and
  earlier, BB10, PlayBook OS 2.1 and earlier) would shut down after
  4 January 2022. Among the casualties: the code-signing authority and
  debug-token issuance (PocketJS blog). Confidence: high.
- Consequence: on a *stock* BB10 device, installing an unsigned development
  BAR officially requires a debug token, and nothing issues tokens any more.
  This is the wall the community broke through (next section). Confidence: high.

## 3. Root and unsigned BAR installs (SOLVED by community)

- Project: "BlackBerry 10 root and more", credited to Oleksandr (`bb10root`),
  with contributions/support from guizmox and sw7ft. Site: bb10.root.sx.
- Uses known BB10 vulnerabilities to gain root and bypass the BAR signature
  check, so unsigned `.bar` files install directly. One reported route exploits
  the `install_apk` command path skipping the BAR signature check.
- Publicly verified on 10.3.3.3216 (PocketJS blog, verified on a BlackBerry
  Classic; community signals indicate broader BB10 device coverage).
  Confidence: high that the project exists and works; medium on exact
  Passport coverage (to be confirmed on our own device).

## 4. Hosted Linux on the Passport (L1: DONE by community)

- SW7FT YouTube channel, "Running Linux on Your BlackBerry 10 Device",
  published 2025-05-08: boots a lightweight Debian-based Linux environment
  inside the native QNX shell. No dual-boot, no rooting required per the
  description. Networking via bridging a TCP/IP adapter on the QNX side to
  the Linux image side; serial also possible. Confidence: high (video
  transcript retrieved).

## 5. Android on the Passport and the secure-boot bypass

- Landfill find: BlackBerry Passport *Android 5 prototypes* recovered in
  China. From them the community obtained user-space blobs AND exploits to
  bypass the security boot chain (Jan Ole Helmbold video, 2025-08-24).
- A community LineageOS build ("Hypocrat") runs on the Passport.
- Per the Helmbold video and related commentary: on retail Passports, the
  described route involves replacing/reprogramming the eMMC (hardware route).
  A comment attributed to the project states the prototype bootloaders are
  unlocked, and describes a retail Priv converted the same way (eMMC swapped
  for 64 GB) to run LineageOS 18.1.
- CRITICAL OPEN ITEM: whether any part of the prototype-derived secure-boot
  bypass is usable purely in software on a retail device. The Android
  community (Discord linked from the Helmbold video description) is the best
  source. Confidence: low — unresolved.

## 6. EDL (Qualcomm Emergency Download Mode) on MSM8974

- Every MSM device has EDL implemented in mask ROM (PBL); it enumerates as
  "Qualcomm HS-USB 9008" and speaks the Sahara protocol, accepting an
  OEM-signed firehose programmer which grants raw eMMC read/write
  (Aleph Security, "Exploiting Qualcomm EDL Programmers (1)"). Confidence: high.
- EDL cannot be disabled by OEM software — it is silicon ROM. Entering EDL
  does not require hardware modification (key combos / software-triggered
  reboot reasons are standard on Qualcomm devices; exact trigger on BB10
  untested — open question).
- Shared-programmer observation: leaked MSM8974-era firehose programmers for
  different OEMs have identical SHA-256 hashes (e.g. OnePlus X and Xiaomi Mi 3
  tables in the Aleph post), suggesting some programmers of that era were not
  device-exclusive. Whether a third-party 8974 programmer is accepted by the
  Passport's fuse state is unknown. Confidence: high for the facts cited;
  the Passport-specific acceptance is an open question.

## 7. QNX memory access primitives (for the runtime-takeover avenue)

- On QNX, `mmap_device_memory()` with `MAP_PHYS` maps arbitrary physical
  addresses, and works when running as root (OpenQNX forum; QNX docs).
- QNX's own documentation notes that a process able to map arbitrary physical
  memory voids the system's security guarantees.
- BB10 (10.3.3) runs a QNX 6.6-era kernel, predating modern QNX "abilities"
  hardening. Confidence: high for the API facts; medium that BB10's root
  retains unrestricted MAP_PHYS on every mapping (to be tested). The exact
  kernel version is UNVERIFIED — conflicting claims exist (see Q19); ground
  truth to be read from the device in Phase 0.

## 8. Autoloaders (signed firmware writers)

- BB10 autoloaders flash full firmware onto stock retail devices through a
  bootrom handshake ("Connecting to Bootrom"); procedure widely documented
  (multiple guides; Archive.org "BlackBerry 10 Autoloaders" collection,
  56.4 GB). Confidence: high.
- Anti-theft protection was reported to prevent downgrade from 10.3.3 to
  10.3.2 in the beta-era announcement. Whether that enforcement survives
  locally after the January 2022 server shutdown is UNKNOWN — high-value
  open question.

## 9. Engineering screens (escreens)

- BB10 engineering screens are accessible on stock devices; community key
  generators exist (CrackBerry forum app, re-hosted generator on Reddit).
  Reachable via code entry, no server required. Depth of BB10 escreen
  functionality (write capabilities vs read-only diagnostics) unaudited.
  Confidence: high that they are accessible; unknown what they can do.

## 10. TrustZone / QSEE on this SoC generation

- Published exploitation research against QSEE trustlets and the secure-world
  loading mechanisms on MSM8974-era Snapdragon devices exists (circa
  2015-2016). Confidence: medium — existence recalled but specific papers not
  re-verified this session; per project rules treated as provisional and
  tracked as Q20 until the actual sources are pinned.

## 11. Android runtime inside BB10

- BB10.2.1+ ships an embedded Android runtime (Android 4.3-era) to run APKs.
  Abandoned, unpatched since ~2014, processes untrusted APK input on-device.
  Confidence: high it exists; no specific public exploit identified.

## 12. Mainline Linux on MSM8974

- MSM8974 has meaningful mainline/postmarketOS-level support via other devices
  (OnePlus One, Sony Xperia Z1/Z Ultra family). Kernel and driver work for the
  SoC is substantially pre-done by other communities; the Passport-specific
  device tree (panel, keyboard matrix, sensors, radios) is the bespoke part.
  Provisional (general knowledge, not fully re-verified; tracked as Q21).

## 13. BerryMuch / BerryCore: a maintained native FOSS userland for BB10 (NEW, 2026-11-28)

- BerryMuch, "Power user Unix distribution for Blackberry 10"
  (https://github.com/BerryFarm/berrymuch, updated Feb 2026): packaged
  cross-compiled command-line Unix apps for BB10 QNX, GCC 4.6.3 toolchain,
  install via Term49. Confidence: high (repo README).
- BerryCore (https://berrystore.sw7ft.com; GitHub sw7ft/berrystore-public)
  is SW7FT's maintained modernization of the BerryMuch ecosystem: `qpkg`
  package manager, Python 3.14, Git, GCC, SSH, nano, tmux, **claimed X11
  support for graphical Linux applications**, and a Chromium 120 build for
  QNX (claims per project site and the "BerryCore Full System Walkthrough"
  video, 2026). Significance: SW7FT is the SAME author as the L1 hosted-
  Linux demo, and a working X11 stack for QNX would cover most of the L2
  display-server critical path (ADR-0006). Confidence: high that the project
  exists and is maintained; MEDIUM that the X11/Chromium claims hold on the
  Passport — to be validated in Phase 0 step 8 before relying on them.
- Related: a QNX community pkgsrc project exists
  (https://community.qnx.com/sf/projects/pkgsrc/) — secondary evidence that
  native POSIX porting to QNX is a walked path. Confidence: medium (URL not
  re-verified this session).
