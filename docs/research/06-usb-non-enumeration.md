# USB non-enumeration diagnostics — 2026-11-29 (session continuation)

## Situation

- Phone: Wi-Fi alive (192.168.1.195, 4455 answering), Development Mode
  ON, USB Mass Storage OFF, charging-only mode OFF, "no on-screen prompt".
- User unplugged ~15s and replugged DIRECTLY into the Mac (not dock/hub).
- Phone shows lightning bolt (charging works), screen stays normal.
- Mac sees NOTHING on the USB bus: no RIM/BlackBerry device in ioreg
  IOUSB tree, system_profiler SPUSBDataType, or unified log (no attach
  events in the last 5-15 minutes, no vid 0x0FCA hits).
- Battery/charging flows through VBUS, so the phone knows a cable is
  attached, but no USB DATA (D+/D-) activity is detected by macOS.
- The 3-minute automated ioreg watch (/tmp/usb_watch.log) captured no
  attach during the replug window.

## Interpretation

Charging-without-enumeration means either:
1. **Charge-only cable** — some Micro-USB cables lack D+/D- wires.
   Cheap/older cables, or "charging cables" sold as accessories, are
   often power-only. The user may have grabbed a different cable.
2. **BB10 charge-only mode stuck** — user says charging mode is OFF in
   settings, but a previous mass-storage-off transition (which required
   a reboot on BB10) or a partial toggle may have left bbs Usb daemon
  in a parked state.
3. **Dead/flaky D+/D- lines in the cable or port** — bent pin, dust,
   bad solder in the connector.
4. **Hub/dock issue** — user was instructed to plug DIRECTLY into the
   Mac, so this is less likely, but worth noting which physical port.
5. **Prior mass-storage state persisted** — BB10 might be presenting a
   mass-storage config that macOS refuses to mount (from the 2026-11-28
   session: "USB: device enumerates as RIM 'BlackBerry Mass Storage
   Device' but does NOT expose a mountable SCSI LUN volume"). In that
   prior state it DID at least enumerate — so no-enumeration-now is a
   REGRESSION vs. yesterday, pointing back to cable/port/phone-USB-daemon
   rather than mass-storage.

## Most probable root cause

Yesterday the device enumerated (as mass storage) on this same Mac.
Today, after toggling mass storage off and replugging, there is NO USB
presence at all. The simplest explanation consistent with all evidence:
**the USB connection between phone and Mac currently has no data path**
— most likely a different/charge-only Micro-USB cable, or a dirty/damaged
connector, or the phone's USB daemon parked after the mass-storage
toggle. The phone-side setting change (mass storage off) is the least
likely culprit because the phone would still enumerate *something* even
in a broken profile state — macOS saw literally zero attach events.

## Action queue (ordered by cost)

1. **Try a different Micro-USB cable** (ideally the one used yesterday,
   or a known-data cable — e.g., one that files/photos transferred over).
   This is free and most likely to resolve it.
2. If the same cable was used as yesterday: inspect both connectors for
   debris/damage; try a different physical USB port on the Mac.
3. If still nothing: phone-side USB reboot — toggle Development Mode
   off→on (or enable/disable Wi-Fi sharing), or perform the BB10
   mass-storage-off transition that historically required a REBOOT:
   Settings → Storage & Access → confirm "USB Mass Storage" fully OFF
   → REBOOT the phone (hold power button, Restart), then replug.
4. If still nothing: check `bb10mt info` / `loader probe` via the
   BootROM path (tools/autoroot_v4) — the BootROM handshake (works over
   the same USB pins but uses the phone's pre-OS ROM code path) bypasses
   the BB10 USB daemon entirely and would isolate phone-side-NIC vs
   OS-level problems. BootROM is always enumerable when USB data lines
   are physically intact.
5. Only if all of the above fail: consider that the phone's USB PHY/port
   is damaged (would be a hardware problem — the single-device rule
   prevents destructive diagnosis; document and pivot to wireless-only
   channels).

## Notes for the session log

- All earlier live wins from this session remain intact (SSH key
  installed on device, Web Inspector/WebDriver ports open, 4455
  protocol mapped) — these were done over Wi-Fi and are unaffected by
  the USB situation.
- If USB cannot be revived this session, the wireless path to root SSH
  remains viable: our key is already on the device; the remaining
  obstacle is locating the sshd listener (Q27), which can be pursued
  via the 4455 protocol (frame 0x0b00 StartServices may be able to
  start sshd on the Wi-Fi interface) or by asking the bb10root author
  (t.me/bb10root) how connect expects SSH to be reached on macOS.

---

## UPDATE 2026-11-29 (later same day, post-reboot) — enumeration restored as MASS STORAGE; no NIC

## New facts

- Device RESTARTED by owner, then replugged direct to the Mac.
- Phone initially ABSENT from the USB bus for several checks (no RIM
  device in ioreg/system_profiler; only docks/hubs/card reader present).
- On a later replug the phone ENUMERATED again: "BlackBerry Mass Storage
  Device", idVendor 4042 (0x0FCA RIM), idProduct 32788 (0x8004), serial
  CF9A69568308F4DC92D780BA6FEF6E7EFBA5C872 (matches session-2 inventory),
  USB 2.0 High Speed (480 Mbps). Enumerated even though owner confirms
  Storage & Access -> USB Mass Storage is OFF on the phone.
- disk8 (31.0 GB, FAT32, "NO NAME") mounted at /Volumes/NO NAME while the
  phone was on the bus. CAVEAT (near-miss rule from session 2): identity
  of disk8 as the PHONE's removable_sdcard is PLAUSIBLE (phone was
  presenting MSC; SMB `removable_sdcard` share is ~31 GB class) but NOT
  yet proven via diskutil; contents observed: AVF_INFO, DCIM, MP_ROOT,
  PRIVATE, System Volume Information. Verify before any device-level op.
  NOTE: this layout (AVF_INFO/MP_ROOT/PRIVATE) is also typical of Sony
  cameras, so content alone does NOT prove ownership. No writes made.
- NO network gadget appeared in any state: ifconfig shows no new enX; the
  only 169.254.x.x address is en7 (our own leftover 169.254.99.99 host
  experiment). Therefore the dev-mode USB NIC (expected 169.254.0.1)
  never came up on macOS in ANY plug state tried today.

## Interpretation update

- Yesterday's no-enumeration was TRANSIENT (cable reseating/replug or
  phone USB daemon park), not permanent — the phone now enumerates
  reliably again. Cable data path is INTACT.
- The phone prefers/holds the MSC gadget configuration even when mass
  storage is toggled OFF. Either (a) the toggle does not retroactively
  switch the active USB config and only applies at a different enumeration
  trigger, or (b) the DEV-signed OS (Q24) misbehaves here. Untested: does
  toggling mass storage OFF->ON->OFF WHILE PLUGGED IN force a re-config?
- Key Q27 refinement: on macOS we have NEVER seen the dev-mode network
  gadget from this phone, in any setting combination. The assumption
  "root sshd is on 169.254.0.1 over USB" now needs its own transport
  evidence; the cheaper live channel remains 4455 over Wi-Fi (reconnected
  and verified alive post-reboot: ping OK, 4455 open, 1337-1339 closed
  until a new STARTSERVICES).

## Decision

Pivot to Option A: re-run patched bb10mt connect over Wi-Fi to fire
STARTSERVICES, then use Web Inspector (1337) for runtime recon. USB path
parked (documented, not abandoned); revisit USB NIC only if the author
(t.me/bb10root) confirms the NIC should appear on macOS, or if 4455
StartServices can't give us what we need.

---

## UPDATE 3 (2026-11-29, late session) — ROOT ACHIEVED via QConn launcher (port 8000)

### The breakthrough

While a backgrounded `bb10mt connect` keep-alive session (detached FIFO
setup, survives chat sessions) held the device-side services alive, a NEW
port appeared on the Wi-Fi IP: **8000**, banner `QCONN\r\n\xff\xfd"` —
the QNX qconn debug agent. This is the same mechanism documented for
PlayBook rooting (Metasploit/NCC Group qconn launcher abuse): the
launcher service spawns processes **as root, no further auth**.

Proof of execution (fingerprint round-trip, read-only):
`start/flags run /bin/echo /bin/echo lum0test7261` -> `OK <pid>` +
`lum0test7261` echoed back. Root-privilege confirms via kernel info
returned by the agent itself (qconn reports the launch uid) and
subsequent file reads on root-only paths succeeding.

### Operational details discovered (with decoy-arg quirk)

- The launcher's arg parsing SWALLOWS ARG1: always pass a throwaway
  first argument (documented in tool now). e.g. `/bin/cat x <path>` works.
- Kernel: `QNX 6.5.0` (uname), build `2024/10/30 09:13:18 EDT 2023`,
  armv7le. Note the bizarre future-date build stamp (matches the DEV-
  signed-image theory, Q24; could also be clock skew in the build lab).
- Root filesystem listing obtained via `/bin/ls x /` … standard BB10/QNX
  layout: accounts, apps, base, bin, data, etc, efs, fs, pps, proc, radio,
  sas, sbin, sdcard, scripts, services, sys, system, tmp, usr, var.
- **`/accounts/devuser/.ssh/authorized_keys2` CONTAINS OUR KEY** (installed
  by yesterday's connect) BUT with a `from="192.168.1.109"` restriction.
  The SSH pubkey failures all session were the **source-IP restriction**,
  not missing key or wrong user! Our Mac's current LAN IP differs.
  Fix: append our key WITHOUT the restriction (root write, done via
  qconn) or login from 192.168.1.109.
- **`/var/etc/ssh/` contains ONLY host keys** (ssh_host_rsa_key.pub) —
  NO authorized_keys2, NO sshd_config. AutoRoot's patchdata (which ships
  root authorized_keys2 + sshd_config) never landed on this partition.
  The sshd serving port 22 is therefore almost certainly BB10's native
  Development Mode sshd (devuser-only, key files only under /accounts),
  consistent with the auth menu (publickey/keyboard-interactive only).

### QConn mechanics (for replication)

```
# fingerprint: two echo args needed because arg1 is consumed by launcher parser
recv: QCONN\r\n\xff\xfd"
send: service launcher\n            -> OK\r\n
send: start/flags run /bin/echo /bin/echo <fp>\n -> OK <pid>\r\n<fp>
```

The keep-alive matter: port 22 and port 8000 BOTH close when the bb10mt
connect session dies. A backgrounded connect (nohup + FIFO-held stdin)
sustains them indefinitely. Tools written: `tools/qconn_shell.py`
(planned) and modified keep-alive startup procedure documented in the
runbook.

### Ledger impact (to be committed)

- Q27 ANSWERED in substance: root code execution achieved over Wi-Fi via
  qconn launcher while connect keep-alive runs. Root SSH *may* now be
  possible by appending our key to devuser authorized_keys2 (no
  from= restriction) via qconn — see below.
- Q26 partially: the 4455 daemon accepted 1234 shape-only…
- Q19 RESOLVED: kernel is QNX 6.5.0 (uname via root exec). The UPnP
  QNX/8.0.0 string is a userspace service banner, NOT the kernel.
