# Connection channel matrix: host -> Passport SQW100-1

Flat brainstorm/working file for Gate G1 (getting a code-execution / install
channel on the device). Companion to docs/reviews/2026-11-28-objectives-and-
misses.md. WiFi/SMB/LAN services are handled by ANOTHER AGENT — this file
covers everything else, with the USB angle given priority per owner request.

Started: 2026-11-29. Status flags: PROVEN (worked on our device),
BLOCKED (failed so far), UNTESTED (never attempted), HOST-ONLY (no device
dependency), IDEA (design sketch, needs validation).

Host observations this session (2026-11-29, device NOT plugged in):

- Host serial devices `/dev/cu.debug-console` and `/dev/cu.usbmodemCDkbio011`
  are Apple-internal UARTs (ioreg: uart0 / Bluetooth). NOT the Passport.
  Do not chase these when the phone is unplugged.
- en7 = spare Ethernet port carrying 169.254.99.99/16 — leftover from the
  bb10mt BootROM session (Mac-side link-local fix, known-good technique).
- en10 = LAN wireless 192.168.1.109; en1 = wired LAN 192.168.1.72.
  WiFi-angle agent owns everything reachable via 192.168.1.x.
- tools/vendor has libusb 1.0.30 + lzo 2.10 — a custom Python USB tool only
  needs pyusb (pip) plus the vendored libusb, nothing installed system-wide.

---

## 1. Complete channel inventory

Transport families, exhaustive as we can make them:

### A. USB interfaces (least explored — priority per owner)

A1. **USING THE PROFILE SWITCH AS A PORT KNOCKER.** When the phone is on and
unlocked, manually flip Settings -> Storage and Access -> USB connections
between Mass Storage / Windows / Mac modes (each is a distinct USB PID).
Treat every insertion or profile flip as an enumeration event: rescan ioreg
after EACH flip. Rationale: different profiles expose different drivers; the
dev-mode deploy service may hide in one of them. Unplug-plug cycles likewise
resent-descriptors which can matter for stateful gateways. ACTION (owner,
~15 min, zero risk): one profile sweep with an ioreg diff captured per mode.
Confidence: the "mass storage exposes no volume" wall may simply be the
gateway holding the OS partition profile; another PID may expose the full
portal. STATUS: UNTESTED. Cheapest host-side action in this whole file.

A2. **USB SERIAL (CDC-ACM / vendor-serial).** BB10 exposes a debug serial
interface under certain profiles (historically over a proprietary RIM
interface). Scan for /dev/cu.* with RIM vid 0x0FCA after each profile flip
(A1). If a serial node appears: capture banner bytes at 115200 8N1 before
sending anything; ASCII dialogs (like the bb10mt password prompt) may
differ from binary protocols. STATUS: UNTESTED.

A3. **USB NETWORK INTERFACE (NCM/ECM) -> dev-mode deploy port.** THIS is
review action #1 (M3). In Development Mode, BB10 binds its deploy service
to the USB network interface with a self-assigned 169.254.x.x address on
the DEVICE side (memory note: Blackberry-326A reported 169.254.0.1 in dev
mode). A LAN scan cannot see this. Protocol: 1) plug phone with dev mode ON,
2) list interfaces; expect a new enX with host-side 169.254.y.z address, or
bring one up manually, 3) nmap/probe tcp/44199 on the device-side 169.254
address, 4) if open: obtain/install blackberry-deploy (Momentics SDK tool
component, Q12 overlap) and run -installApp with the Term49 bar. FALLBACK:
tethering the phone's Settings -> Network "Mobile Hotspot / USB" feature
can force a USB network interface to enumerate, which may co-locate the
deploy service even if dev mode binding differs. STATUS: UNTESTED — top
priority in this file.

A3b. **Device-developer-mode IP is 169.254.0.1 (memory note).** When dev
mode was ON and USB connected, the device reportedly announced itself at
169.254.0.1 with the en7-side link-local up. FIRST probe on any future USB
connection: ping 169.254.0.1 from the host side, then port-sweep 1-10000
on that address specifically. The 44199 deploy port may be open there while
closed on the LAN IP. STATUS: UNTESTED (cheap, 10 min, zero risk).

A4. **CUSTOM USB TOOL (libusb).** bb10mt proves the bootrom channel works
(with vendored libusb). A custom Python/libusb host tool can enumerate
interfaces on the RUNNING phone (vid 0x0FCA) and bulk-transfer-probe every
endpoint politely (open, one IN token, close). This is the generic version
of A2/A3: map every interface/endpoint the running OS exposes, then identify
protocols by banner/response signature. Deliverable: tools/usb_probe.py,
read-only, abort on write-error. Data feeds: RIM vid 0x0FCA, serial
CF9A6956... known; interface descriptors identify themselves. RISKS: probing
endpoints blind CAN crash services on-device; probe order lowest-interface-
first, one endpoint per power cycle, log everything. STATUS: IDEA — build
only after A1-A3 complete so its target list is informed, not blind.

A4b. **Reconnaissance WITHOUT probing: descriptor mining.** After each A1
profile flip, dump the FULL config/interface/endpoint descriptor tree
(macOS: USB Prober with Additional Tools, or Python libusb) WITHOUT talking
to any endpoint. Descriptors are free (enumeration data), and knowing which
interfaces exist in which profile is itself evidence — compare profiles for
a "dev" or "usbnet" interface. STATUS: HOST-ONLY prep, UNTESTED.

A4c. **Reproduce the pre-socket failure in bb10mt connect.** Only as part
of the one-timeboxed session (per M6): the tool knows a server-side state
we do not; its precheck criteria (works over LAN 192.168.1.195:4455) reveal
what the device must present before connect works. Go in with a hypothesis
list, not open-ended: (i) it requires the 169.254 USB address only, (ii) it
requires a USB-present session flag, (cheap alternative to disassembly:
strace-equivalent / dtrace on macOS, or just run it while watching lsof +
the routing table). System-call tracing may reveal the precheck in minutes
without any disassembly. STATUS: IDEA, one-session timebox, new cheap trick
(syscall trace) noted.

A5. **BOOTROM PATH (already PROVEN — extend sideways).** The bootrom
handshake (password prompt -> RAM loader -> info dump) is our one PROVEN
write-adjacent channel. Facts: LDR_77 loaded over volatile RAM, HWID
0x87002C0A, 10-attempt password counter showed 10/10. Extensions to probe
READ-ONLY: (i) after loader handoff, request the same info dump commands in
batch form; (ii) the bootrom vendor-command table visible in strings, e.g.
0x7F/OTP/LFK style vendor commands typical of Qualcomm sahara-class flows:
test only on the basis that loader is volatile and RAM-resident (lost on
unplug), with the 10/10 password counter CONFIRMED FULL before ANY new
command test; (iii) NEVER transmit a "write" opcode while single-device
rule stands — record opcodes, do not send. STATUS: PARTIALLY PROVEN,
extension IDEAS under single-device caps.

A6. **BULK MTP/PTP via USB.** MTP is file-level and we already have SMB for
files; not a code-exec channel. Listed only for completeness; skip unless
SMB dies. STATUS: SKIP (redundant with proven SMB, other agent's lane).

### B. Radio / off-host channels (non-WiFi, non-USB)

B1. **Bluetooth.** Unscanned. BB10 has a BT stack; pairing plus a browse of
exposed profiles (OBEX push? PBAP? serial port?) may yield a file-write
vector — and OBEX-received files land in the same broken-installer path
(downloads folder), so value = file staging parity with SMB, not install.
Priority: LOW unless the WiFi agent finds nothing. STATUS: UNTESTED.

B2. **NFC.** The Passport has NFC (_HWV table shows NFC 0x87). Android
Beam-era NFC file push existed on BB10; NFC writes land as user files. Same
value class as B1: staging parity, not install. Also niche: an NFC-triggered
deep-link/intent could hit a different handler than the installer. Spec
draft-level. STATUS: IDEA.

B3. **Cellular data.** Known-state: SIM slot now blocked after prior owner
use history; setting country/military-owned SIM aside. Any consumer SIM
with data plan can give the PHONE outbound internet. Value: lets the device
fetch its own packages (BerryCore bootstrap) without host install tools —
turning the Q25 install problem into "does berrystore's own downloader
work", a DIFFERENT code path than the broken installer. Cost: a SIM and a
plan; setup friction on the device owner's side. STATUS: IDEA (owner
decision, hardware-light, software-only compliant).

### C. Host-side channels (no device involvement)

C1. **Q12 toolchain hunt.** UNCHANGED from review action #3 — search Internet
Archive for Momentics/NDK native SDK, BerryMuch GCC 4.6.3 toolchain
documentation, BerryCore releases, QNX SDP eval archives. Produces
blackberry-deploy + the compiler that builds our own host-built hello-world
BAR (A15 mechanism groundwork). STATUS: OPEN (HOST-ONLY, parallel track).

C2. **.bbenv / developer-token archaeology.** bb10root-era flow required
developer tokens; the 2022 shutdown killed issuance. Prior owners got
Term49 (2021-dual-signed) installed somehow — the prior owner's installed
signature chain itself (visible in the installed bar manifest) proves which
chains the device ACCEPTS. Read-only evidence from the device we already
have protocol to reach (SMB media share is the user side; the installed-app
manifest needs root). Defer until root. STATUS: IDEA, defer-to-root.

C3. **Obtain blackberry-deploy standalone.** Even without the full NDK, the
deploy/debug tools were distributed in SDK bundles; Sachesi/DBBT bundle
their own deploy implementations. A standalone blackberry-deploy binary
(macOS Intel-era but Rosetta-able) or DDPB/Sachesi jar covers A3's client
end without the whole NDK. STATUS: HOST-ONLY search, UNTESTED.

C4. **Windows-class host (virtualized).** Q25's next-lever list names DBBT/
Sachesi over USB from a Windows host; a UTM/QEMU Windows VM on the Mac
with USB passthrough of the Passport gives that host class without new
hardware. VM USB passthrough of a composite device can be flaky; worth one
evening only if A1-A3 dead-end. STATUS: IDEA, fallback tier.

### D. Media-path recon on the device itself

D1. **Browse the UPnP/DLNA library (port 9000).** PROVEN reachable (we took
the QNX/8.0.0 banner). Beyond banner: fetch its device description XML, and
the ContentDirectory listing. DLNA libraries sometimes leak filesystem paths
beneath the media share; a writable DLNA upload (UploadTargetDirectory?)
could be a staging path. LANE CONFLICT: port 9000 was found via LAN — if
that counts as "wifi angle", leave it for the other agent; otherwise it is
free recon. STATUS: UNTESTED (lane-check first).

D2. **Ask the user to add an email account on the device and mail a bar.**
Daft-sounding but real: the device has a working email client and SMTP
path if the owner adds an account; attachments land in downloads. Same
staging-parity value as B1/B2, but ALSO exercises the "browser-downloaded
bar -> long-press install" path that Q25 already shows failing. LOW value
unless install-path diagnosis specifically wants a fresh entry-point
sample. STATUS: IDEA, near-zero effort, diagnostic-only.

D3. **Deep-link / scheme-handler install.** WebView-styled deep-links
(blackberry://..., or local file open) route through ContentHandler system
services that may differ from the broken installer. Trivial test once ANY
staging path works: place bar in downloads, craft an HTML/anchor page in the
shared documents folder, open it in the browser, tap link with the
custom scheme. STATUS: IDEA (dependent on a working staging path, we have
SMB — could test TODAY via a wifi-transferred file).

D3 is the first idea on this list that bypasses the Files-app long-press
entry point entirely while using only already-working plumbing.

### E. Channels ruled out (do not revisit)

E1. WiFi/SMB/LAN services — other agent's active lane.
E2. Battery-pull EDL, eMMC swap, any hardware mod — ADR-0001.
E3. Autoloader flash to the running phone (dev-signed or otherwise) —
single-device rule; bootrom blocklist constraints documented in note 03.
E4. Signing-server-era requests (tokens/debug bars from RIM infra) —
servers dead since 2022.

---

## 2. Ranked queue (cost, discriminator value)

1. A1+A4b profile-flip descriptor sweep — 15 min, zero risk, may reveal
   a hidden interface class (owner action + host script).
2. A3b ping/port-sweep 169.254.0.1 over USB — 10 min, zero risk.
3. A3 USB dev-mode deploy probe (+C3 obtain blackberry-deploy) — 1 h,
   highest single payoff: if open, installs work and Q25 is moot.
4. D3 deep-link install test via SMB-staged bar — 30 min, uses only
   proven plumbing, tests a different install entry point.
5. C1/C3 host-side toolchain + deploy-tool acquisition — parallel, no
   device dependency.
6. A2 USB serial node hunt during A1 sweep — piggyback on A1.
7. A4c bb10mt syscall trace (NOT disassembly) — minutes, targets the
   pre-socket precheck specifically; only if 1-3 dead-end.
8. B1 Bluetooth / B2 NFC / B3 cellular — staging-parity tier, low priority.
9. A4 custom libusb probe tool — only after A1-A3 so it probes a known
   interface map; blind endpoint probing risks device-side crashes.
10. C4 Windows VM — fallback tier, one evening cap.

NOTE ON CUSTOM TOOL QUESTION (owner): yes, a custom tool is justified —
but AS THE LAST step of the USB sequence, not the first. The descriptor
sweep (A4b) and profile sweep (A1) produce the interface map FOR free;
build tools/usb_probe.py only when there is a named interface and a
named endpoint list to probe, so that probing is surgical rather than
blind. Blind probing is the only way this workstream can damage the
single device, and it is avoidable.

---

## 3. Open technical unknowns this file adds (candidates for the ledger)

U1. Which USB PID/profile does dev-mode deploy bind to? (A3)
U2. Does the device answer on 169.254.0.1 over USB while booted to QNX?
    (A3b — distinct from the bootrom-state en7 session)
U3. Is there any serial (CDC) interface in any USB profile? (A2/A1)
U4. Does the DLNA service expose writable upload targets? (D1, lane check)
U5. Does the BB10 ContentHandler/registry accept bar:// or install:// style
    deep links from the browser? (D3)
U6. What does bb10mt connect check BEFORE opening its socket? (A4c —
    syscall trace first, disassembly only under the existing one-session
    timebox)

Do NOT add these to docs/open-questions.md yet (avoid ledger churn); fold
in the ones still alive after the A1-A3 sweep.
