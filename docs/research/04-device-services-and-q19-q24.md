# Research note: device services, SMB bridge, and Q19/Q24 evidence

Date: 2026-11-28 (evening session)
Scope: read-only network interaction with the device over Wi-Fi. Nothing
was written to the device except one file placed in the user-visible
Downloads folder (Term49 bar) — user-filesystem, not OS partition.

## Q19: QNX version string — CONFIRMED at string level

Full TCP port scan (1-10000) of the device (192.168.1.195) found open
ports: 139, 443, 445, 1111, 4455, 9000. Port 9000 is the UPnP/DLNA media
server and answers HTTP with:

    Server: QNX/8.0.0, UPnP/1.0, pvConnect UPnP SDK/1.0, Twonky UPnP SDK/1.1

This confirms the 2026-11-28 review's claim that BB10 reports itself as
QNX 8.0.0 — the same string the baseline had rejected as unsourced.
Confidence: high (captured from our own device). Caveat: a marketing
string is not a kernel-version proof; `uname`-equivalent from a root
shell (Phase 0 step 7) remains the definitive check for Q19 residue.

## Q24: prior-owner evidence from the Downloads folder (read-only listing)

The media share's Downloads folder contains, verbatim: WhatsApp.apk plus
WhatsApp(1..5).apk (all different sizes), WhatsApp-1.apk,
com.discord_9.8, org.thoughtcrime.securesms (Signal) 4.36.2,
net.osmand_4.0.7, com.google.android.apps.maps-9.9.0, Kiwi browser,
Proton Mail android 1.12, Daylio, TickTick, Business Calendar,
F-Droid, Yalp Store, several .pem root certificates, and one
"Super Smash Bros. (U) [!].zip". Every substantive app is an Android-
runtime APK. This strongly corroborates the DEV-signed OS theory in Q24:
the device has been living as an Android-runtime taxi for years, which
fits a hobbyist DEV-image reflash rather than a carrier retail build.

## SMB bridge (Q23 partial unblock)

- macOS 26's native smbfs client CANNOT authenticate to the device's
  Samba (every credential combination rejected; NSMB_CONF forcing SMB1
  did not help). Root cause not diagnosed deeply; probably LM/NTLM
  dialect and capability mismatch in the modern client.
- impacket (Python) negotiates fine with preferredDialect SMB1/NTLM:
  login("BlackBerry", <device password>, domain="WORKGROUP") works.
  Shares: `media`, `removable_sdcard`.
- Consequence: full read/write bridging to the device's user filesystem
  is available from the Mac (and from any Python-capable host), no
  proprietary tooling needed. This satisfies the "copy personal files"
  half of Q23. The raw-eMMC half still needs root.

## Install pipeline observations (Q25 evidence)

- The device exposes NO listener on 44199 (the classic dev-mode deploy
  port) on any interface scanned, despite Development Mode being
  enabled in Settings. Deploy-over-network therefore unavailable.
- Every on-device .bar install attempt fails uniformly ("unable to
  install"), independent of source (Files app, browser, long-press) and
  of file (incl. trivial/random bars). Recorded as Q25; hypotheses:
  DEV-signed OS install policy, prior-owner AutoRoot damage to the
  installer service, or a storage/policy block. Residue: obtaining a
  genuinely store-signed retail-era bar would discriminate signature
  failure from pipeline failure.

## Sources

- All observations gathered first-hand 2026-11-28 over the LAN from the
  Mac; port scan via Python sockets; SMB via impacket; HTTP banners via
  raw sockets. No third-party claims introduced in this note.
