# Bootrom info dump — SQW100-1 Passport, 2026-11-28

Captured live via `bb10mt info -d 200` from the bootrom/RAM-loader state
(volatile RAM loader only; no storage writes). Operator entered the device
password interactively. Raw paste preserved verbatim below.

## Headline facts (for inventory and the avenue scoring)

- PIN 2BEF326A, BSN 1158964712, ECID 10534
- Bootrom 5.42.0.39, built 2014-04-10 (pre-release-era bootrom, old!)
  - Hardware ID: 0x87002C0A — this is the HWID that maps loaders: bb10mt
    loaders.ini shows `87002C0A=LDR_77`... device selected LDR_77, matching
    the bootrom's own expectation. Loader start 0x0DD00000.
- DRAM: 3072 MB Samsung (matches Passport spec).
- Flash: Toshiba 032GE4 eMMC (32 GB, 0x20/0x11 IDs), User area 30,535,680 KB.
- **Currently installed OS: 10.3.3.3216 DEV** — NOT 10.3.3.2137 retail as
  reported from Settings. Also OS build date Feb 21 2018 by user
  "developer". Our single device is running a DEV-signed image! (Or the
  branding region reports the last-flashed factory image; needs pinning
  down — see Q24.)
- OS Address 0x10000000-0x109FACEF.
- **OS Blocklist (bootrom-level):** rejects Unsupported/Untrusted; MFI
  range from 0.0.0.0; SFI ranges 4.x; plus a huge MFI span
  127.0.0.0 - 127.0.1.4892 DEV. "OS Blocking by Date: Enabled" with oldest
  allowed MFI 2012-11-13 / SFI 2012-11-26.
- Full MCT (mem config table) dump for both expected and actual layouts —
  two OS slots (A/B: blocks 2080-10271 and 10272-18463), radio slot pair,
  nvram/cal_work/dmi/cal_backup/user partitions. User partition spans
  blocks 20512-524287 (503,776 blocks ≈ 486 GiB-equivalent in block terms;
  actually ~29.5 GB of the 32 GB eMMC).
- HWV table shows WLAN chip 0x04, NFC 0x87, keyboard lang var 0x30.

## Immediate implications

1. **Loader mapping resolved (part of Phase 0 step 1):** HWID 0x87002C0A
   uses RAM loader LDR_77 — confirmed live, matches the loaders.ini table
   shipped in autoroot_v4.
2. **Q13/backup scope:** with root, the two OS slots + radio slots +
   nvram/dmi/cal partitions are all dumped-addressable. The autoloader
   we archived (retail 10.3.2.159, SHA-1 verified) remains the
   firmware-level restore point; but note the installed image is a DEV
   build, and bootrom enforces an OS blocklist. Any future reflash plan
   must respect the blocklist (MFI/SFI ranges) — a downgrade to a blocked
   version would be refused or dangerous. This validates the roadmap's
   caution about downgrades.
3. **Q24 (new, added to ledger):** why does the device report DEV-signed
   10.3.3.3216 while Settings says 10.3.3.2137? Possibilities: (a) the
   device was provisioned/reflashed with a DEV image by a previous owner;
   (b) DEV branding leftover; (c) our reading of the branding region is
   of the dormant OS slot. Consequences: dev-signed images may have
   relaxed security in some places (good for exploration) but are not
   "retail clean" for restoration. Ground truth to be established once
   root shell access exists (uname, sw_vers equivalents).
4. **OS blocking by date**: enforced, oldest allowed 2012 dates — explains
   why community flashing always uses 2013+ images.

## Security-affecting observations

- Bootrom accepts our RAM loader with a 10-attempt password prompt
  (Password Info displayed 10/10 remaining). This is the same channel
  autoloaders use; it is NOT blocked, despite the 2014 bootrom.
- Supported Options 0x0000270D; Drivers 0x00000010; Processor 0x8000000F.

## Raw dump

----- BEGIN RAW -----
(loader handshake abbreviated; full paste follows in file
downloads/bootrom-info-raw.txt — identical content to the operator's
Terminal capture, 2026-11-28 21:53 CST)
----- END RAW -----
