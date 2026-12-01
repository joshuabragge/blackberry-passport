# Session 10 — 2026-12-01: USB-MSC device-visible state, SSH revive, and the Wi-Fi-Sharing/SMB contradiction

Owner directive: USB mass storage ON; Wi-Fi/dev mode/"wifi sharing" reported
ON; "do the needful" and prepare a findings PR. Companion live log:
`docs/journal/live-log-2026-12-01-session10.md`.

## 1. What happened (chronological)

1. **Pre-state (before connect):** device pingable at 192.168.1.195
   (ARP a4:e4:b8:19:51:22, seen on Mac interface en10); ports 4455, 9000,
   1111, 5555, 443 OPEN; **22, 8000, 139, 445 all closed/refused**. sshd
   refused connections actively (Errno 61), i.e. the dev-mode sshd was DOWN
   rather than filtered — consistent with a fresh-boot state where the dev
   services had not been (re)started.
2. **USB observation:** a 31 GB FAT32 volume "NO NAME" (disk8s1) appeared on
   the Mac USB bus (via the VIA Labs / RTL9210B hubs) and vanished before the
   planned read-only mount could run. Could NOT be confirmed as the
   Passport's storage (disk went away; no second sighting; no USB MSC gadget
   fingerprint captured). Recorded with a caution marker; see open item.
3. **Designed-tool revive:** `bb10mt_aarch64_darwin_patched2 connect -i
   192.168.1.195 -p 1234 -k ~/.ssh/id_rsa.pub` — SUCCESS. Authenticated
   against 4455, SSH key transferred. Within ~30s: **22 OPEN, 8000 OPEN**
   (dev services up), 1337-1339 still closed (web-inspector cluster absent,
   consistent with its known intermittency).
4. **Devuser SSH reads (publickey, via tools/ssh_key_login.py):**
   - `uname -a`: **QNX BLACKBERRY-326A 8.0.0 2018/02/21-10:54:19EST
     MSM8974AA_ES1.1_PVS14SB1_WINDERMEREEMEA_Rev:05 armle** — consistent
     with the Q30(a) finding; third channel agrees; timestamped exactly to
     the DEV image date (supports Q24 build provenance line).
   - `pidin`, `pidin ar`, ps grep for samba binaries, ls /etc/samba,
     /usr/lib/samba*, /var/etc/smb.conf, cat /proc/net/tcp, cat
     /var/etc/inetd.conf, cat /etc/inittab: **ALL returned empty output
     with exit code 0** under this devuser channel — even commands that
     "should" be readable. This re-confirms the known devuser visibility
     ceiling (session 8/9: pidin and /proc reads EPERM-blank).
5. **SMB discrimination attempts (the session's core question):**
   - nc scan: 445 and 139 **refused**; 137 (UDP probe attempt) nothing.
   - Hand-crafted SMB1 negotiate packet (NETBIOS header + SMB_COM_NEGOTIATE,
     "NT LM 0.12") piped to 445: **zero bytes returned** — connection opens
     then closes without an SMB response, i.e. nothing SMB-speaking is
     bound on 445 from this client.
   - **Finder "Connect to Server" (smb://192.168.1.195): FAILED** — owner
     reported "no luck".
   - Despite owner-confirmed **Settings → Storage and Access → Wi-Fi
     Sharing = ON**.

## 2. Findings

**F1 (new fact): Wi-Fi Sharing ON ≠ SMB listener reachable.** With the
toggle verifiably ON and two independent clients (impersonated via raw
packet + macOS Finder), no SMB response is obtainable. Either the sharing
stack binds only under conditions we haven't met (media-card state? pairing
state? MSC overlap — see F2), or the listener is broken/excluded on this
build's dev-mode configuration. This **downgrades Chain 5 (SambaCry)** in
note 10: not just "version unknown" anymore, but "service not observable"
— effort-to-signal ratio worsened; keep QUEUED but behind a presence
puzzle, not just a version banner.

**F2 (hypothesis, not fact): MSC/Wi-Fi-Sharing mutual exclusion.** The
only session state that changed this boot was USB mass storage ON. Some
BB10 builds disable Wi-Fi sharing while USB MSC is engaged (storage bus
contention). Cheap discriminator for next session: toggle USB MSC OFF and
re-probe 445/139 immediately. If SMB then answers, F2 is confirmed and
the owner's earlier "usb mass storage is on" directive is the root cause
of the 445 refusals we chased today.

**F3 (repeatable pattern, now twice-proven): the 4455-authenticated
`bb10mt connect` revive is reliable post-reboot recovery.** Second
confirmed use (first: session 5). Rediscovery cost today ≈ 10 minutes.
Sufficiently routine now to codify — runbook update proposed (below).

**F4 (ledger-keeping):** uname via the fresh SSH channel reproduces QNX
8.0.0 armle MSM8974AA build 2018/02/21-10:54:19EST — the exact-build match
to the DEV image reinforces Q24/Q19's working conclusion (kernel
generation: 8.0-era, root-gated strings probe still open).

## 3. Open questions raised

- **Q32 (new): Why is SMB unreachable while Wi-Fi Sharing reads ON?**
  Candidate hypotheses recorded in F2. Decision-relevant for Chain 5.
  First discriminator: toggle USB MSC OFF → re-probe 445/139.
- **Q8b refinement:** ~~the phantom 31 GB FAT32 disk~~ **RESOLVED by owner
  confirmation (2026-12-01):** it was the Passport's media card exposed via
  USB MSC. The disappearance before read-only mount remains consistent with
  the note 06 USB-MSC regression; a controlled retest (Passport alone on
  the bus, MSC ON, immediate mount) is still worthwhile for note 06, but
  attribution is no longer in question.
- **Q19 residue:** still root-gated (procnto strings probe remains the
  decisive step; unchanged).

## 4. Runbook codification (proposed edit, this PR)

New runbook snippet: `docs/runbooks/devservices-revive.md` —

> **Post-reboot dev-services revive (proven twice)**
> 1. `source tools/env.sh` (vendored dylibs on PATH).
> 2. `cd tools/autoroot_v4 && ./bb10mt_aarch64_darwin_patched2 connect \
>    -i <device_ip> -p 1234 -k ~/.ssh/id_rsa.pub` (runs >10 s; background
>    it with output to a /tmp log; do not foreground it under tool
>    timeouts).
> 3. Expect within 30 s: port 22 + 8000 open. 1337-1339 are optional
>    extras, not required for SSH/qconn work.
> 4. Verify with `nc -z` then proceed with `tools/ssh_key_login.py`.

## 5. Single-device discipline

No destructive ops: one designed-tool `connect` (key transfer + service
restart — its intended function), read-only SSH probes, one raw SMB
negotiate packet (benign, refused), one Finder attempt. Kernel untouched.
Device healthy at session close (sshd/qconn responding).

## 6. PR linkage

Findings PR branch: `sessions/session-10-msc-samba` (this file + live log
+ runbook snippet + avenue/open-questions ledger updates). Merged-main
baseline: d3d6549.
nippet + avenue/open-questions ledger updates). Merged-main
baseline: d3d6549.
