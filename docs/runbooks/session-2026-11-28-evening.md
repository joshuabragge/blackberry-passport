# Runbook: Phase 0 session 2026-11-28 (evening) — open fronts and status

## State at end of session

Closed:
- Device inventory complete (see docs/research/03-bootrom-inventory.md).
  HWID 0x87002C0A, loader LDR_77 verified live, bootrom 5.42.0.39,
  DRAM 3GB Samsung, eMMC Toshiba 32GB, full partition map captured.
- Installed OS on device reports as 10.3.3.3216 DEV-signed (Q24 open:
  why Settings says 10.3.3.2137; likely previous-owner DEV reflash).
- Retail autoloader restore image downloaded and SHA-1 VERIFIED:
  downloads/Autoload-SQW100-1-10.3.2.159.exe,
  sha1 a680beffe3f939f414cb8133df6e7a279c34e328 (matches archive.org
  metadata). Firmware-level restore point = established (flash = write,
  NOT performed, postponed per single-device rule).
- Q11 answered (L1 = mini-rv32ima RISC-V emulator, BerryCore package);
  see docs/research/02-q11-l1-mechanism.md.
- Bootrom handshake path proven end-to-end interactively (password entry
  at bb10mt prompt, RAM loader transfer, info dump). bb10mt works from
  tools/autoroot_v4 with vendored dylibs via tools/env.sh.

Open front 1 — bb10mt connect over network (blocked):
- Listener on 192.168.1.195:4455 confirmed (accepts TCP, no banner, no
  plaintext, proprietary protocol).
- bb10mt `connect -i <ip> -p 1234 -k <pubkey>` fails instantly with
  "Blackberry phone not found" BEFORE opening any socket (verified via
  lsof: zero sockets created by the process). Same with/without -i.
- Strings show the flow: "Connecting to target %s:4455" ->
  "Authenticating with target credentials" -> AES session key ->
  "Sending SSH key to target". The failure precedes the TCP connect,
  suggesting a local precheck we have not satisfied (undetermined).
- Next lever: disassemble/deep-dive, or find reference docs/issues for
  bb10mt connect usage. Low priority: Open front 2 supersedes.

Open front 2 — file transfer to device (blocked, needs phone-side action):
- USB: device enumerates as RIM "BlackBerry Mass Storage Device" but does
  NOT expose a mountable SCSI LUN volume; owner has toggled mass storage
  with no volume appearing. Suspicion: USB storage gateway refuses while
  the OS holds the profile, or profile negotiation is minimal (bNumConfigs=1,
  class 0 = per-interface). Root-partition file access impossible from host
  regardless; this only exposes /accounts/1000/shared.
- Wi-Fi path: BB10 "Access Using Wi-Fi" (SMB/CIFS server on the device,
  tcp 445 SMB) not yet tried — likely the easiest read/write bridge for
  user files. NOTE: tcp 445 was filtered from our earlier LAN sweep;
  owner should find the phone's CURRENT IP after latest power cycle
  (DHCP changed it once already; sweep showed 4455 still bound at
  192.168.1.195 — so that is probably still right).
- Once ANY transfer route works: copy Term49-all-permissions.bar
  (signature AUTHOR.EC/RDK.EC present; user-side installer works WITHOUT
  root via signed-install path — theory to be tested on device) OR
  install via bb10mt if connect front-1 is cracked first.

Key insight (signatures): Term49 bar carries AUTHOR.EC + RDK.EC dual
signatures dated 2021 — these are BlackBerry-signing-authority artifacts
produced before shutdown. If the device trusts RDK.EC chain, unsigned-era
bars might also install via the DEV-signed OS's looser policy (Q24 tie-in:
DEV-signed OS may have relaxed install policy). Test order if needed:
a) Term49 via mass-storage/WiFi copy + manual install attempt,
b) Term49 via bb10mt connect push,
c) Term49 via BerryBridge over USB/Ethernet (untested on macOS host).

## Decisions recorded

- bb10mt connect is NOT currently the most productive path; file-transfer
  via mass-storage/WiFi + on-device Term49 install is the new primary.
- No further device writes attempted; battery retains >40% charge;
  single-device rule unchanged.
