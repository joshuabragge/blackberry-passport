# Open Questions Ledger

Each entry: question, why it matters, cheapest way to resolve, status.
Statuses: OPEN / TESTING / ANSWERED / WONTFIX / DEFERRED (per ADR-0005).

## Q1. Does bb10root work on the Passport specifically?

Verified on 10.3.3.3216 on a Classic. Our device is the same firmware family.
Why: everything downstream depends on root.
Cheapest test: run it. Status: OPEN (Phase 0, step 2).

## Q2. Can EDL mode be entered from software on BB10?

Standard Qualcomm technique is software-set reboot reason from a root shell;
untested on BB10/QNX. Alternative: USB key combos (still software-only — no
disassembly). Battery-pull sequences are EXCLUDED: the Passport's battery is
sealed, and opening the device would violate ADR-0001.
Why: gates A2 entirely.
Cheapest test: probe from rooted shell. Status: OPEN (Phase 0, step 10 gate).

## Q3. Will the Passport's EDL accept a third-party MSM8974 firehose programmer?

Superseded in scope by ADR-0005: A2 is identification-only (HWID, OEM PK
hash). Aleph Security documents identical programmer hashes across OEMs on
this SoC, which suggests those OEMs did NOT fuse their own key; BlackBerry
very probably did. The PK hash from the handshake settles the question
without uploading any programmer.
Why: programmer acceptance is no longer the goal; identifying the fuse state
is.
Cheapest test: read-only Sahara handshake via bkerler/edl. Status: OPEN
(Phase 0, conditional on Q2).

## Q4. Does anti-theft downgrade enforcement survive offline?

Beta-era announcements said anti-theft blocks 10.3.3 -> 10.3.2 downgrades;
the enforcement mechanism's dependence on dead BlackBerry ID/activation
servers is unknown.
Why: gates the A3 downgrade test. Also a RISK: if enforcement survives and
cannot be cleared, a downgrade could lock the device permanently.
Cheapest test: one autoloader downgrade on the lab device — but deferred by
ADR-0005 until a dedicated ADR covers anti-theft removal, a
checksum-verified recovery autoloader for the exact variant, and a confirmed
sacrificial lab device. Status: DEFERRED.

## Q5. Is any part of the prototype-derived secure-boot bypass software-usable?

The Android-on-Passport community holds prototype bootloaders/exploits;
their published route to retail devices currently involves eMMC replacement
but the exact software/hardware split is undocumented in our sources.
Sharpened per the 2026-11-28 review, two specific sub-questions:
(a) Are retail and prototype boot chains signed under the same root key?
(b) Why does their retail route need an eMMC swap rather than a raw write —
    is it because nobody had raw write access from root?
Why: if (a) and (b) both resolve favourably, a software-only L3 route may
exist via A16.
Cheapest test: ask the community (Discord linked from the Helmbold video
description); owner sends messages personally. Status: OPEN (Phase 0, step
9; also feeds A16).

## Q6. How far does QNX MAP_PHYS go for a bb10root-rooted process on 10.3.3?

QNX docs say physical mapping = total compromise, but BB10 may layer extra
checks (see Q19 on the kernel version and abilities question).
Why: foundational for A8 (runtime takeover), and for read-only boot-chain
dumping (Q13/A16).
Cheapest test: map a known physical address read-only, verify contents.
Status: OPEN (Phase 0, step 7).

## Q7. Do any pre-QNX boot stages scan external storage?

No evidence either way in our sources.
Why: a signature-checkless boot medium would be total (A4).
Cheapest test: instrument boot logs with prepared microSD. Status: DEFERRED
with A4 (ADR-0005); revisit if A16 dumps show boot-stage code referencing
external storage.

## Q8. What can BB10 escreens actually DO (write surface)?

Community generators prove access; functionality depth unaudited.
Why: potential factory backdoor.
Cheapest test: systematic enumeration on lab device. Status: DEFERRED with A7
(ADR-0005).

## Q9. Syscall fidelity limits of a custom bridge (A1d)?

Which modern-userland expectations (glibc, futexes, TLS register ownership,
/proc semantics) break first. ADR-0006 demoted the custom bridge to last
resort; this question only matters if A1d is reached.
Cheapest test: only reached in Phase 2. Status: DEFERRED (kept for A1d).

## Q10. What exactly does the on-device OS-update verification pipeline do?

Which processes verify, what they check, in what order, whether root can
interpose.
Why: gates A6 and A13.
Cheapest test: binary recon on the 10.3.3 corpus from A3. Status: OPEN
(reserve; see also Q15, which bounds its value).

## Q11. How exactly does SW7FT's L1 work?

SUBSTANTIALLY ANSWERED (2026-11-28, see docs/research/02-q11-l1-mechanism.md):
the BerryCore `bb10-linux` package ships mini-rv32ima (RISC-V userspace
emulator) + a RISC-V kernel Image + a QNX network bridge. The L1 is emulated
RISC-V Linux inside a rooted QNX process; console is ttyS0-style; memory
256 MB. Remaining residue: on-device performance measurement, and confirming
our device reproduces the same behaviour (Phase 0 step 3).

The May 2025 video shows a script (`run_dune`) booting a Debian-based
environment with root login, a network bridge ("bridging a TCP/IP adapter on
the QNX side to the Linux image side"), and optional serial. The MECHANISM is
never stated: full-system emulation (its own Linux kernel)? chroot?
Something else? The baseline's phrase "incremental on proven L1" assumed we
knew this. We do not (flagged by the 2026-11-28 review; verified against the
transcript).
Why: determines whether A14 is already proven, and which A1 mechanism has a
working base. Possibly answerable by asking SW7FT directly (Discord, Patron
community) before we reverse-engineer anything.
Cheapest test: ask; else reproduce and inspect the image/scripts on our own
device. Status: OPEN (Phase 0, step 3 — blocking for the A1 mechanism ADR).

## Q12. Where do we get the BB10 NDK / QNX toolchain?

BlackBerry developer downloads are gone or archived; the NDK (Momentics, and
the native-packager/deploy CLI tools) is prerequisite for ALL A1 mechanisms
(A14 needs a native host app; A15 needs cross/native compilation; A1b/A1c
need both). Candidate sources: Internet Archive, BerryMuch's documented
toolchain (GCC 4.6.3 per its README), BerryCore releases, QNX SDP evaluation
archives, community mirrors.
Why: gates Phase 0 step 4 and all of Phase 1.
Cheapest test: search archives; ask BerryCore/BerryMuch maintainers.
Status: OPEN (Phase 0, step 4).

## Q13. Can root read the raw eMMC (partition table, boot-chain partitions)?

Unverified that a bb10root shell can open the raw block device or map boot
partitions read-only. READ ONLY — no writes (ADR-0005; any write is brick
territory and needs its own ADR).
Why: gates A16 (the L3 thread) and feeds Q5(b).
Cheapest test: read-only block-device open and dump attempt from the root
shell. Status: OPEN (Phase 0, step 7).

## Q14. Does root survive a reboot, and how is it re-established?

bb10root's persistence model (survives restart? needs a re-run at each boot?
how long does re-exploitation take?) is undocumented in our sources.
Why: an L2 environment that dies on reboot is not "daily-drivable"; the L2
acceptance test assumes we can relaunch quickly.
Cheapest test: reboot after rooting, observe. Status: OPEN (Phase 0, step 2).

## Q15. Does the boot chain verify only boot/kernel images, or the whole OS
filesystem?

A13 (OEM impersonation: shipping modified-but-legitimately-flashed content)
only works if the chain does NOT verify everything. Nothing in our sources
establishes the verification scope.
Why: bounds A13 and A6's value; irrelevant to L2 (which runs as an unsigned
app), so purely an L3 question.
Cheapest test: analyze the A3 corpus / A16 dumps. Status: OPEN (deferred
with A13, ADR-0005).

## Q16. Device inventory: how many Passports, which variants, which firmware?

Owner's devices: count, hardware variant (SQW100-1/-3/-4), firmware builds,
and whether a separate sacrificial lab device exists at all. The old plan
assumed one; assumption unchecked.
Why: all destructive-action policies (ADR-0005) require a designated lab
device; variant determines which autoloaders/programmers apply.
Cheapest test: owner inspects devices and reports. Status: OPEN (Phase 0,
step 1 — owner action).

## Q17. How did BB10's Android runtime load native Android libraries on QNX?

If BlackBerry's runtime used a libc-shim-like mechanism to run native
ARM-android binaries atop QNX, it is prior art for A1c. Its architecture is
known publicly in part (runtime-based translation of Android apps) but the
native-library path specifically is unverified in our sources.
Why: cheapest existing evidence for the A1c mechanism choice.
Cheapest test: read the runtime's loader components from our own device
(read-only); community write-ups. Status: OPEN (Phase 0, step 8).

## Q18. Is an x86 BB10 Simulator image still obtainable?

BlackBerry shipped a VMWare-based BB10 simulator for app development. If an
image survives in archives, QNX-side code (display server, bridge host)
could be developed and CI-tested off-device.
Why: removes the device from the inner development loop; large AI-
automation multiplier.
Cheapest test: search Internet Archive, NDK bundles, community mirrors.
Status: OPEN (Phase 0, step 6).

## Q19. Which QNX kernel does BB10 10.3.3 actually run, and does it have the
abilities model?

STRING-LEVEL ANSWER (2026-11-28, see docs/research/04): the device's own
UPnP service (tcp/9000) advertises `Server: QNX/8.0.0`. The review's
contested claim is confirmed at the string level on our own hardware.
Remaining residue: `uname`-equivalent from a root shell (Phase 0 step 7)
to pin the actual kernel line, and `procmgr_ability` presence for Q6.

Our baseline claimed "QNX 6.6-era, predates abilities hardening" with only
medium confidence. The 2026-11-28 review countered that BB10 "reports itself
as QNX 8.0.0" — also unsourced. Either way it is unverified. The version
STRING on the device is the ground truth, and `procmgr_ability`'s presence or
absence is the operative fact for Q6.
Why: determines how much resistance root meets when mapping physical memory
(Q6/A16/A8).
Cheapest test: `uname -a` (or equivalent) from the root shell; check for
`procmgr_ability`. Status: OPEN (Phase 0, step 7).

RESOLUTION (2026-11-29, research note 06 update 3): via qconn root execution, `uname` reports **QNX 6.5.0** (armv7le, build stamp `2024/10/30 09:13:18 EDT 2023` - odd future-ish date, consistent with the DEV-image rebuild picture of Q24). The port-9000 UPnP string `QNX/8.0.0` is a USERSPACE service banner, not the kernel. Status: ANSWERED.

## Q20. Which published QSEE/TrustZone exploitation research applies to our
exact SoC and software?

Baseline section 10 records only that "published exploitation research for
MSM8974-era devices exists (circa 2015-2016), details not re-verified" —
per our own rules this is provisional, not fact.
Why: gates A9 if it is ever triggered.
Cheapest test: locate and read the specific papers/advisories against
MSM8974 + QNX. Status: OPEN (reserve; A9 is research-phase only).

## Q21. How complete is mainline Linux support for MSM8974, really?

Baseline section 12 says kernel/SoC work is "substantially pre-done" by
other device communities (OnePlus One, Sony Xperia Z1 family) — recorded as
"general knowledge, not fully re-verified", which our own convention marks
provisional.
Why: only matters if L3 is pursued via A8 (kexec) or a mainline port; not
needed for L2.
Cheapest test: check mainline/postmarketOS device trees for msm8974 boards.
Status: OPEN (reserve; A8-adjacent).

## Q22. What USB/device state does bb10mt `info` require to respond?

PARTIALLY ANSWERED (2026-11-29, research note 05): bb10mt's network
commands are gated by a hardcoded host-interface preflight
(GETBLACKBERRYINTERFACES) that provably can never succeed on macOS
(Linux-only AF constants + per-entry family split). Any bb10mt command
that consults this preflight exhibits the same instant-fail/hang. For
`connect` this is cracked (binary patch, see note 05). For `info`, the
BootROM path was instead proven end-to-end (research note 03) without
bb10mt's network stack. Residue: does `info` have any use beyond the
cracked paths? Status: MOSTLY CLOSED.

`bb10mt info` (documented as read-only "Show connected device info") hangs
with zero output against the connected, normally-booted SQW100-1 on
10.3.3.2137, while the tool's own --version/--help work. Likely needs a
different device state (development mode, RAM-loader/flash state) or another
transport (the `connect` subcommand takes ip/password/ssh-key).
Why: `info` is our cheapest ground-truth probe (HWID, loader mapping) and is
currently unusable; the flashing commands obviously cannot be tried at all.
Cheapest test: enable Development Mode on the device, retry `info`; then try
`connect` over Wi-Fi with the device password. Status: OPEN (Phase 0).

## Q23. What read-only backup can we take of the single device, and what
restore path exists for it?

No lab device exists, so the restore path defines the safety envelope for
everything else. Pieces identified: (a) stock SQW100-1 10.3.3.2137 autoloader
as firmware-level restore point — locating/downloading needs verification
(nothing downloaded yet); (b) mass-storage-mode file copy for personal data
— blocked because the Passport exposes no mounted volume in its current USB
state (device-side toggle: Settings -> Storage and Access); (c) raw eMMC
image — needs root, Phase 0 step 7 material, not yet available. Host disk has
only ~26 GB free, constraining what we can image locally.
Why: without a verified restore path, no risk-bearing step is justifiable
later; user data on the device is irreplaceable.
Cheapest test: owner enables USB Mass Storage on device; verify mount;
size up irreplaceable-content subset; search for the exact stock autoloader.
Status: OPEN (Phase 0).

## Q25. Why does every on-device .bar install fail with "Unable to install"?

Owner reports that the Files app, long-press context menu, and even
browser-initiated installs ALL fail for EVERY .bar attempted, including
random/trivial ones. This is not a signature problem with one file — the
entire install pipeline is refusing. Working hypotheses (ordered):
(a) the DEV-signed OS (Q24) enforces a stricter/different install policy
than retail; (b) the prior owner's AutoRoot mods damaged the installer
service; (c) device storage or policy state blocks sideloads entirely.
Note: the classic "Files app cannot invoke installer" quirk does NOT fit,
because it should at least attempt installation, not reject every bar.
Why: unlocking .bar install on-device is the gate to Term49 -> BerryCore
-> SSH -> everything else.
Cheapest test: confirm exact error wording variations across entry points;
try installing a PROPERLY store-signed bar if one is obtainable (would
separate signature-validation failure from pipeline failure); try DBBT or
Sachesi over USB from a Windows-class host; or crack bb10mt connect (its
documented purpose includes pushing/installing bars). REVIEW CAVEAT
(2026-11-28): the "no dev-mode deploy service" finding rests on a LAN-port
scan only — Development Mode's deploy service may bind to the USB
self-assigned interface (169.254.x.x), invisible to a LAN scan. Probe
`blackberry-deploy` against the USB interface (44199) before trusting the
"network deploy unavailable" conclusion. Status: OPEN
(blocking Phase 0 steps 3-5).

## Q24. Why does the device report OS 10.3.3.3216 DEV while Settings says
10.3.3.2137 (retail)?

Bootrom branding region reports `OS Version: 10.3.3.3216 DEV`, build user
"developer", 2018-02-21. Settings on-device shows 10.3.3.2137. Evidence
accumulating toward "prior owner reflashed a DEV-signed image": Android-
runtime-heavy Downloads inventory (research note 04), AutoRoot listeners
on 1111/4455, no dev-mode deploy port despite dev mode enabled.
Why: determines whether install signatures/policies differ from retail
(Q25 tie-in), and what "restore" even means for this unit.
Cheapest test: root shell -> read OS image metadata directly; or compare
installed-bar author signatures with a known-retail device.
Status: OPEN (evidence leaning DEV-OS).

## Q26. Why did the AutoRoot daemon accept device password "1234"?

(2026-11-29, research note 05): the patched bb10mt connect authenticated
to 192.168.1.195:4455 with placeholder password "1234" and the full
handshake succeeded (AES session, key transfer). Either the
challenge/response validates shape only, or the prior owner left a
trivial password. Why: affects security posture and whether the
handshake proves possession of a secret. Discriminator FIRED (2026-11-29 late): a second random password
("QqRrSs99random") got a connect attempt off, but the result was
INCONCLUSIVE: no auth failure appeared in the log, however the daemon's
4455 listener stopped accepting new sessions during the probe (timeout)
and the probe's output was inconclusive — possibly a single-session-slot
collision with the running keep-alive connect. Retry when no keep-alive
session is active. Secondary evidence (shape-only leaning): the M3
idempotency check observed the daemon behaving normally on subsequent
runs. Status: OPEN (retry with no concurrent session; near-closed on
prior evidence).

## Q27. Where is root sshd reachable, and does dev mode expose a USB
network interface on macOS?

(2026-11-29, research note 05): SSH key installed on device via
AutoRoot's designed mechanism, but full 1-65535 scan of the Wi-Fi IP
shows NO sshd listener. AutoRoot design (patch.txt) starts root sshd
(`use.sshd`), and bb10mt's preflight hunts a host 169.254.x.x interface,
implying USB link-local networking (phone side: 169.254.0.1 per dev-mode
self-report). macOS may not configure the USB NIC the way Windows does.
Why: root SSH is the Phase 0 step 7 entry point. Cheapest test: replug
USB in dev mode (NOT mass storage) and watch for a new enX on the Mac;
then `ssh root@169.254.0.1`. Alternative: speak the 4455 protocol's
service-start frame ourselves (frames 0x0600/0x0200/0x0b00 mapped).
UPDATE (2026-11-29 later, research note 06 update): post-reboot the phone
re-enumerates over USB ONLY as the MSC gadget (idProduct 0x8004) even with
mass storage OFF; no network gadget / new enX appeared on macOS in ANY
state tried. USB-NIC assumption now unproven on macOS; channel pivoted to
4455-over-WiFi (alive again post-reboot: ping OK, 4455 open, 1337-1339
closed until a fresh STARTSERVICES). Root SSH pursuit continues via the
Wi-Fi channel; USB parked pending author confirmation or need.
BREAKTHROUGH (2026-11-29 late, research note 06 update 3): with a
backgrounded bb10mt connect keep-alive session live, port 8000 opens
(QCONN banner) - the QNX qconn debug agent. Its launcher service spawns
processes as ROOT with no further auth (PlayBook-era mechanism). Fingerprint
round-trip proven; root filesystem read via launcher; kernel reported as
QNX 6.5.0. Devuser authorized_keys2 contains our key but with
from=192.168.1.109 restriction (explains all SSH pubkey failures; the sshd
on 22 is the native dev-mode sshd, /var/etc/ssh has only host keys -
AutoRoot patchdata never landed). Root code execution: ACHIEVED over Wi-Fi.
Remaining for full closure: append unrestricted key to
/accounts/devuser/.ssh/authorized_keys2 via qconn; USB NIC question moot.
Status: ANSWERED (Phase 0 step 7 entry point open).

CORRECTION (2026-11-29 session 6): the "spawns processes as ROOT" claim
above is FALSE on this device. Direct privilege probes show qconn
launcher children run as DEVUSER (file-ownership probe; root-owned-600
reads denied; pidin EPERM on /proc/1/as). All session-5 "root" evidence
(uname, root FS listing, authorized_keys2 read) is world/devuser-readable
material. Revised verdict: Wi-Fi qconn gives ARBITRARY CODE EXECUTION AS
DEVUSER (gate G1-partial: execution criterion met, root criterion NOT
met). Also: the unrestricted key WAS successfully appended (byte-exact,
750 B, verified) yet publickey login still fails for reasons unknown —
see Q28. Status of this entry: AMENDED (devuser-exec only).

## Q28. Why does the dev-mode sshd reject our byte-exact public key?

(2026-11-29 session 6): /accounts/devuser/.ssh/authorized_keys2 now
contains our unrestricted ssh-rsa pubkey as a single clean line
(750 B, byte-exact vs the local key, verified via sed -n l / wc / grep).
A duplicate authorized_keys (no "2") is also present. Every conventional
hypothesis is ELIMINATED: content (byte-exact), filename variants,
StrictModes perms (.ssh 700, key 600, home 750, /accounts 755 — all
correct owners), signature algorithm (paramiko rsa-sha2 disabled,
ssh-rsa enforced; legacy KEX group14-sha1 + hmac-sha1 connects fine).
Keyboard-interactive IS advertised; password path never yet tried with
the real dev-mode password. Server: OpenSSH_6.2 QNX_Secure_Shell-20130711,
OpenSSL 1.0.2g. No sshd_config exists on the filesystem, so the running
instance's AuthorizedKeysFile and any restrictions are unknown — it may
not read /accounts/devuser/.ssh at all, or may consult a PPS/service
key store instead. Why: interactive SSH is the durable entry point
(qconn needs the fragile keep-alive). Cheapest test: debug sshd on port
2222 from a devuser-readable host key in /tmp with LogLevel DEBUG3 —
its log names the exact rejection reason. Stage reached: config written
and verified (/tmp/sshd_test.conf); host key upload pending (PEM via
chunked echo is quoting-fragile; line-wise echo + read-back next).
Status: ANSWERED (session 6 late, live-log CP10).

RESOLUTION: the debug-sshd experiment (device-side sshd -d on 2222,
Mac-generated PEM host key uploaded line-wise, config /tmp/sshd_test.conf)
delivered the ground-truth rejection line: "userauth_pubkey: unsupported
public key algorithm: rsa-sha2-512". Root cause was CLIENT-side:
paramiko 5.1.0 picks the userauth signature algorithm from
transport._preferred_pubkeys (separate from the host-key list we had
already restricted); unset, it defaults to rsa-sha2-512, which OpenSSH
6.2 predates and rejects. Fix: set _preferred_pubkeys = ("ssh-rsa",)
(plus the existing ssh-rsa SHA-1 host-key registration, group14-sha1
KEX, hmac-sha1 MAC). Applied permanently in tools/ssh_key_login.py.
PROOF: publickey login succeeded against BOTH the debug sshd (2222) and
the PRODUCTION dev-mode sshd (:22) as devuser, executing remote
commands (uname returned "QNX BLACKBERRY-326A 8.0.0 ... MSM8974AA
WINDERMEREEMEA"). The authorized-key file content, permissions, and
filenames were never the problem. NOTE for Q24/Q19: uname via devuser
shell says 8.0.0 where the earlier qconn-spawned uname said 6.5.0 —
reconcile (different uname binaries / kernel vs utility sources).
Housekeeping consequence: do NOT remove either authorized_keys or
authorized_keys2 until we identify which one the production sshd
actually reads; both must be treated as load-bearing.

## Q29. Can `.bar` installs be made to work via the dev-mode deploy service, and would they grant capabilities beyond devuser?

(2026-11-30, research note 07): Q25 refuted the **on-device UI sideload**
channel (long-press installs fail universally). The development-mode
**deploy** channel (qconn-stack service used by `blackberry-deploy` /
Momentics) is a DIFFERENT code path and has never been tested on this
device. Precondition probe: enumerate the qconn service list on port
8000 for a deploy/app-install service (read-only, minutes). If present,
minimal no-op bar deploy; if it runs, we gain Tier A (durable code exec
channel, replaces fragile keep-alive). Central unverified hypothesis:
whether bar-deploy on this OS build grants elevated QNX capabilities
(Tier B — would unblock the Q28 debug-sshd experiment by allowing
port-bind/daemon-spawn) or even root (Tier C — long shot; requires
deploy-service flaw or capability escalation beyond anything verified).
Known gaps: debug-token signing infrastructure availability in 2026;
`blackberry-deploy` binary archaeology; which capabilities this build
honors. Why: persistence + capabilities are the two deficits of the
current G1a channel. Cheapest test: qconn service enumeration, then a
single dry-run deploy verb with exact-error recording.
Status: ANSWERED (2026-11-30 session 7, live-probed): deploy channel
WORKS over 4455 (`blackberry-deploy` v1.5.0 from Docker image
`accupara/bbndk:latest`); -listInstalledApps and -listDeviceInfo
succeed; unsigned dev-mode bar install FAILS with `result::failure
881 no debug token found` — the debug token is the ONLY gate.
Official token issuance is dead (community-confirmed; signing
servers decommissioned) and no offline token minting method exists
publicly. Bar-install for root on STOCK firmware is therefore
CIRCULAR (bars need a token; the community's own workaround is
root-first via pre-rooted autoloader — a flash, out of scope here).
Residual value: recon channel (listInstalledApps/listDeviceInfo work
perfectly) and a theoretical installer-parsing privesc surface.
Details: research note 07 §9.

## Q30. What component/patch inventory does the device actually run (CVE applicability gate)?

(2026-11-30, research note 08; PARTIALLY EXECUTED same day — see
docs/research/q30-inventory-checklist.md + q30-raw-2026-11-30.txt):

RESOLUTION of item (b) (2026-12-01, session 11, research note 11):
**Samba version = 3.0.37** — captured via authenticated SMB session-setup
(NativeLanMan string, impacket; the bb_backup.py credential pair,
password out-of-repo per sanitization policy).
Below the SambaCry floor (3.5.0) → CVE-2017-7494 CLOSED for this build;
inside the 2012-era PIDL RPC matrices (CVE-2012-1182 "3.x before
3.4.16") and the 3.0-native smbd overflow class (CVE-2012-0870) → see
Q33 for the reachability/uid questions that decide refocused Chain 5.
Prerequisite fact recorded: SMB listeners require USB MSC OFF (Q32
resolution). Status of (b): ANSWERED.

(2026-11-30, research note 08; PARTIALLY EXECUTED same day — see
docs/research/q30-inventory-checklist.md + q30-raw-2026-11-30.txt):
(a) kernel identity: BOTH channels now report QNX 8.0.0 armle
(MSM8974AA_ES1.1_PVS14SB1_WINDERMEREEMEA, build 2018/02/21 — matching the
DEV-image date, Q24); the session-5 6.5.0 reading is attributed (working
theory) to a different binary invocation, but the KERNEL-GENERATION
question (6.5-era vs 8.0-era codebase) stays OPEN — /proc/boot/procnto*
is EPERM to devuser, so the decisive strings probe is ROOT-GATED;
(b) Samba: 445/139 REFUSED at census time (file sharing toggled OFF) —
version UNKNOWN, needs an owner toggle + impacket negotiate re-run;
(c) slinger: no listener/banner evidence — closed as a live surface;
(d) phrelay/4868: CLOSED — CVE-2013-2687 dormant;
(e) BMP codec: CONFIRMED ON-DEVICE (/proc/boot/img_codec_bmp.so,
libimg.so, img_ifs.conf) — CVE-2021-32024 upgraded from theoretical to
artifact-confirmed; which daemon loads it is root-gated;
(f) sshd/OpenSSL banners unchanged (6.2 / 1.0.2g).
Why it still matters: items (a), (b), (e) are the live gates on A17
Tier-1 execution. Cheapest next tests: owner toggles file sharing ON for a
Samba-version probe; the root session (via a note-07/A17 lever) runs the
procnto strings probe and loaded-lib map. Status: PARTIALLY CLOSED
(device-side facts recorded; Samba version + kernel-generation + daemon
attribution remain).

## Q31. Which component dies (and does it respawn) per crash-class atom; and what is the true procfs version bracket?

STAGE-1 (a) COMPLETE (2026-12-01, session 11 / note 11 §4): both tabled
crash atoms are KERNEL-VICTIM by advisory wording — CVE-2025-8090
("crash the QNX Neutrino kernel", CWE-476) and CVE-2026-0515 ("crash of
the QNX Neutrino kernel", CWE-233). Both excluded by default under
ADR-0005. Chain 1's userland-crash requirement is now supplied instead
by the Samba 3.0.x corpus (CVE-2012-0870 smbd crash/corrupt atom;
CVE-2012-1182 crash variant) — victims are a respawning userland daemon,
which is the usable class. Residue: respawn-behaviour facts move to Q33.
(b) procfs version bracket: UNCHANGED (still open, arbitrated against
corpus).

Original entry (2026-12-01, research note 10 — A18 composition chains; child of Q30):
(a) VICTIM IDENTIFICATION: for each crash-class bug (2025-8090, 2026-0515,
others), WHICH component dies — kernel (unusable under ADR-0005 single-
device rule by default) or a respawning userland service (chain fuel)?
First stage desk-only (advisory wording study); device-side confirmation
merges into the root-session daemon-attribution probe for
libimg.so/img_codec_bmp.so (Q30 e). Success = each crash atom labeled with
victim + respawn facts, enabling Chain 1.
(b) PROCFS VERSION BRACKET: note 08 §4.3 rows CVE-2017-9371 at ≤6.5.0 SP1
while note 09 pairs CVE-2019-8998 with it; whether 8998 is in-range for a
6.5-era libc is unresolved. Arbitrate against A3/A16 corpus binaries before
any chain quotes the procfs leak atoms as applicable (affects Chain 2).
Why it matters: Chain 1 (doS-to-race) is the top shortlisted composition
avenue and is gated entirely on (a); Chain 2 quotes procfs atoms contingent
on (b). Cheapest first steps are pure desk work and can start immediately.

## Q32. Why is SMB unreachable while Settings shows Wi-Fi Sharing ON?

(2026-12-01, session 10): owner-confirmed Wi-Fi Sharing toggle ON, device
reachable (4455/22/8000 alive after the designed-tool revive), yet 445/139
REFUSED for the whole session; a raw SMB1 negotiate returned zero bytes and
macOS Finder "Connect to Server" failed. Hypotheses, cheapest-first:
(a) USB Mass Storage ON suppresses the Wi-Fi sharing listener (storage
stack contention) — discriminator: toggle USB MSC OFF and re-probe 445/139
immediately (owner action, seconds); (b) sharing requires the media card
mounted/inserted — WEAKENED by owner confirmation (2026-12-01) that the
card was mounted via USB MSC at the very moment 445 refused, yet the
sharing listener never bound; (c) listener bound only after a share is created
or credentials set; (d) genuinely broken/excluded listener on this DEV
build. Gates Chain 5 (SambaCry applicability): the Samba version banner
cannot be captured until SOMETHING answers on 445/139. Not a root blocker
for any other chain.

RESOLUTION (2026-12-01, session 11): hypothesis (a) CONFIRMED by the
one-variable discriminator. Owner toggled USB Mass Storage OFF; within
seconds both 445 and 139 flipped from REFUSED to OPEN (all else
unchanged: Wi-Fi Sharing stayed ON, same network, same boot). USB MSC
engaged suppresses the Wi-Fi-sharing SMB listener (storage-stack
contention). Operational rule recorded in the runbook: SMB work requires
MSC OFF. Status: ANSWERED.

## Q33. What uid does smbd run as on BB10, and is the CVE-2012-1182 RPC surface reachable?

(2026-12-01, research note 11 — child of Q30; gates refocused Chain 5 and
supplies Chain 1's userland crash-atom class.) The session-11 banner
capture answered Q30(b): the device runs Samba 3.0.37 (terminal 3.0.x
release, unpatched since 2009) and accepts authenticated logins. That
version is BELOW the SambaCry floor (3.5.0), closing CVE-2017-7494
specifically — but it is squarely inside the matrices of the 2012-era
PIDL-generated RPC heap overflows, notably CVE-2012-1182 (unauthenticated,
matrix "3.x before 3.4.16", public Metasploit module) and CVE-2012-0870
(smbd process.c heap overflow, 3.0-native). Why it matters: (1) if the lsarpc
endpoint is reachable, an unauthenticated RPC heap overflow on a
LAN-reachable service is the strongest G1b candidate the ledger has ever
enumerated; (2) the uid smbd lands as decides whether it is root or
"another unprivileged uid" (Chain 3 identity-union feed); (3) its
crash-variant is a smbd-victim (userland, likely respawn) crash atom —
the class Chain 1 needs now that Q31(a) labelled both 2025/2026 QNX crash
atoms kernel-victim. Cheapest first steps (ALL read-only): enumerate RPC
endpoints/pipes over the authenticated SMB session (impacket PIPE opens,
no payloads); a deliberately-failing lsarpc bind (expected access-denied,
not an overflow); file-ownership side-channels for smbd's uid; hunt for
any readable smb.conf. Success = pipe inventory + uid guess, OR recorded
absence of the RPC surface (which closes refocused-Chain-5 reachability).
Any OVERFLOW PAYLOAD work requires an owner-approved ADR first
(single-device rule; smbd respawn behaviour itself unknown).
Status: OPEN (narrowed; empirical uid read still owed; launch-mapping and
visibility-envelope evidence lean against smbd-as-root; payoff-relevant
question shifted to "what does the smbd worker context have that devuser
does not?").

UPDATE (2026-12-03, note 15 verdict commit): CVE-2012-1182 is PATCHED on
this smbd (both wkssvc container pulls machine-verified; see note 15
§E-G). The RPC-overflow branch of this question is CLOSED at zero device
risk — the empirical uid read is now priced ONLY against the remaining
3.0.37 surface (CVE-2012-0870 process.c heap overflow; note-08 ~18-CVE
harvest). Realistic outcome either way, stated up front per owner
directive: smbd is probably not root, so the best case is a
~devuser-tier foothold valued by the capability delta; the target
definition for any successor payload ADR is "enumerate the capability
delta between the smbd context and devuser", not "get code exec".

## Q34a (child of Q34, opened session 14): is \wkssvc bindable on the device?

Opened: 2026-12-02 (research note 13 §C). Research note 13 established that
the realistic CVE-2012-1182 surface on Samba 3.0.x is the wkssvc pipe path
(USER_INFO_0/1_CONTAINER pull in gen_ndr/ndr_wkssvc.c, fixed by the 2012
patch), NOT the public Metasploit module's \lsarpc/SetInformationPolicy path
(3.0.x serves LSA from hand-written parse_lsa.c). Session 12's pipe sweep
covered \srvsvc \lsarpc \netlogon \samr \winreg — \wkssvc was NEVER probed.
On default 3.0.x builds the wkssvc server side builds as a loadable RPC
plugin (bin/librpc_wkssvc.so), so pipe presence is a device-specific fact.
Cheapest test: one read-only PIPE-OPEN/BIND attempt on \wkssvc over the
authenticated SMB session (MSC OFF), seconds of device time, zero risk.
Success = BIND-OK (avenue stays open, feeds ADR-0007 rung planning);
absence = PIPE-NOT-FOUND/refused (closes the wkssvc path; CVE-2012-1182
then has no reachable surface on this build and Chain-5-refocus exits
per note 13 §E).
RESOLVED 2026-12-02 (session 14 device window): \wkssvc PIPE-OPEN +
BIND-OK anonymously (interface 6bffd098-a112-3610-9833-46c3f87e345a,
matching samba-3.0.37 ndr_wkssvc.h). Control \srvsvc BIND-OK, matching
session-12 baseline. CVE-2012-1182 surface REACHABLE pending patch-state
verdict (note 15) and smbd-uid pricing (Q33 narrowed same window).
Raw: q34a-wkssvc-bind-raw-2026-12-02-session14.txt.
Status: ANSWERED (positive).

POST-VERDICT NOTE (2026-12-03): the reachable surface is functionally
PATCHED — note 15 pinned both wkssvc container pulls carrying the 2012
ndr_get_array_size fix. Reachable-but-hardened; the positive bind fed
note 15's evidence chain and is retained as reachability ground truth.

## Q35 (opened 2026-12-04, phase A): is the device smbd's chain_reply vulnerable to CVE-2012-0870?

Opened: 2026-12-04 (research note 16, phase A). Successor pricing target per
ADR-0007 amendment 1 / Q33 repricing: the remaining Samba 3.0.37 surface,
CVE-2012-0870 first. Note 16 corrected the repo-wide mechanism description
(this is an AndX chain-recursion overflow via non-monotonic offsets in
chain_reply, per upstream fix 3311842 — NOT an oversized-packet-length read)
and staged the carved device binary (downloads/smbd, sha256
56269d8e…ac497e, manifest-recorded). Decidable fully OFFLINE from the staged
binary: anchor chain_reply via its unique DEBUG(0) string "chain packet size
incorrect" (route B: construct-reply call-graph), then census the vwv1/AndX
offset reads and any monotonicity guard. Pre-committed interpretation table
lives in note 16 (vulnerable-form / patched-form / mixed / build-diverges
cases with T3 escalation). Any payload-stage work remains gated: new
successor ADR + owner go/no-go + fresh snapshot (ADR-0005 safeguards);
verdict-first, zero device interaction. Next step: the single inherited
next command in note 16 §Open items item 1.
Status: OPEN.

## Q35 RESOLUTION (2026-12-04, phase B / session 15): CVE-2012-0870 surface on device smbd

ANSWERED POSITIVE (note 18). chain_reply located in the carved binary
(fcn.000a68d4) via the pre-committed anchor path (anchor string 0x2f9dd4,
sole xref). Census: exactly three statics (orig_inbuf/orig_outbuf/orig_size),
NO prev-offset monotonicity shadow; two custom in-house bounds guards
(smb_off2 > 0x1f required; orig_size >= smb_off2 − 0x20 required) reject
out-of-packet re-entry but permit constant/oscillating offsets — the
CVE-2012-0870 recursion trigger is NOT blocked. Device smbd = stock 3.0.37
core with in-house hardening around (but not fixing) the AndX chain
recursion. Verdict: VULNERABLE, unauthenticated pre-auth trigger present;
exploit surface narrowed to within-original-packet offsets (1-packet
gadget). Successor gates: ADR-0009 (drafted, PROPOSED) rung ladder, owner
go/no-go required for any rung-2 probe; raw captures note-17 set under
docs/research/raw/16-*. Q33 repricing consequence: the smbd worker context
now has a confirmed crash-atom/corruption primitive — capability-delta
enumeration against devuser rises in priority (see ADR-0007 amendment 1
target definition, unchanged).

## Q36 (opened+answered session 15; renumbered from Q35 post PR #22 collision): can a devuser window get composited by joining a navigator window group?

NUMBERING NOTE: this row and the CVE-2012-0870 Q35 row were opened
concurrently in parallel sessions (PR #22 phase A / this session) and
collided on Q35. The CVE row retains Q35 (opened first, OPEN, inherits
note 16); this display row is renumbered Q36. Numbering collision is a
multi-agent coordination miss — flagged for the misses doc.

Session 9 left display PARTIALLY reachable (API yes, pixels no) with the
window-group hunt as the ranked next experiment. Answered 2026-12-04.
Why it matters: positive would unblock the L2 display server without
root (ADR-0006 critical-path component); negative sharpens the Tier-B
boundary to navigator app-framework registration.
Decisive observation: clean isolated paint run — context, window, OWN
group create+join, buffers (real framebuffer 0x28b44000, STRIDE 5760),
magenta fill, post, VISIBLE, flush — 40 s hold with owner watching.
RESOLVED: NOT VISIBLE on glass (owner confirmed twice). Group creation
and join both rc=0 (own group AND foreign `sys.settings.<token>` group
read from /pps/services/navigator/state). Composition is gated by
navigator app-framework registration, NOT window-group membership.
Session 9 boundary sharpened: the question is no longer "which group"
but "how does a window enter the navigator's registered window chain."
Status: ANSWERED (negative; join avenue closed cleanly, zero device
risk). Raw: docs/research/raw/q35-*.log; analysis: note 17.
Successor questions (ranked, for owner): navigator/BPS registration
probe; PPS navigator-object writability probe (one open() call);
SCREEN_INPUT_PROVIDER_CONTEXT probe; else park display and continue
headless Tier-B.

## Q37 (opened 2026-12-04, session 16 / ADR-0009 rung 0): does the LIVE 10.3.3.2137 smbd carry the CVE-2012-0870 monotonicity fix?

Opened: 2026-12-04 (note 19 F1). Rung-0 decisive fact: the live
/usr/sbin/smbd (3,673,888 bytes, 2018-02-21) does NOT match the carved
10.3.2.159 binary the note-18 VULNERABLE verdict was rendered against
(3,694,368 bytes) — the verdict transfer is INVALIDATED as a premise for
trigger work. BlackBerry rebuilt smbd in the newer train; the in-house
bounds guards may have been strengthened or the upstream fix added.
Decidable fully OFFLINE: obtain the 10.3.3.2137 autoloader (public SW
release), carve per the note-14 q34 pipeline, hash-record in the manifest,
re-run the note-16/18 verdict pipeline (anchor string → sole xref →
census → guard decode). Outcome A: fix present → rung 2 permanently
closed at zero device risk (note-15 pattern); Outcome B: fix absent →
rung-2 gate re-presented to owner with live-build evidence. Sequenced
BEFORE rung 1 (deferred, not cancelled) to avoid burning a device window
on an undecided build.
Status: OPEN. T1 next command: note 19 (final section).

## Q37 RESOLUTION (2026-12-04, session 17 / note 20): LIVE 10.3.3.3216 smbd verdict

ANSWERED POSITIVE (note 20). Live-train smbd obtained from the 10.3.3.3216
retail autoloader (IkerXD1437 mirror; zip + exe hashes verified against the
publisher's stated values), root FS extracted via the bb10mt rcfs pipeline,
and the note-16/18 verdict pipeline re-run unchanged. Result: extracted
smbd = 3,673,888 bytes — EXACT MATCH with the live device's /usr/sbin/smbd
(rung-0 fact). chain_reply anchored (fcn.000a6904, anchor string 0x2f9b44);
full census found the SAME three statics, the SAME two in-house bounds
guards (smb_off2 > 0x1f; orig_size >= smb_off2 − 0x20), and STILL no
upstream 3311842 monotonicity shadow. The live build's chain_reply is
byte-shape-identical to the 10.3.2.159 carve (same process.c line cite,
same guard shapes, addresses shifted by section layout only). Verdict:
VULNERABLE — the CVE-2012-0870 trigger survives on the binary actually
running on the device. ADR-0009 rung 2 re-presented to the owner (gate
unchanged: owner go/no-go + fresh snapshot + respawn plan first). Caveat
recorded: size match is strong but not a byte-level hash match; the
carrier/developer-variation check (copy live smbd out over SSH, compare
sha256) remains a cheap pre-rung-2 confirmation.

## Q38 (opened 2026-12-04, session 18 / note 21): why are smbd+nmbd wedged on the live device, and what restores them?

Opened: note 21 F1/F2. Both daemons silent (TCP 445/139 accept but never
service; UDP 137 no reply) while listeners persist in netstat, Wi-Fi
Sharing toggle confirmed ON, SSH healthy. Wedge predates session 16 (note
19 F4). Launcher analysis (note 14) says smbd runs under a restart
supervisor (-t 3600 -l 10) — the wedge outlasting that window implies
either "stopped, not crashed" state or a dead supervisor; both are
evidence inputs for the rung-2 respawn precondition. Recovery ladder:
Wi-Fi Sharing toggle off/on (runs launcher stop/start) → device reboot →
read-only launch-state diagnosis. After recovery: rung 1 executes
immediately (benign chain), then the rung-2 gate re-presents to the
owner. Related: Q33 (uid/capability), note 19 F3 (respawn observability).
Status: OPEN, blocked on device action (owner).

## Q39 PROGRESS UPDATE (2026-12-04, WI0 first sweep — note 22)

Partial answers, Q39 remains OPEN. Established: BotchedRPR = Igor
(mastodon.social/@botchedrpr), an active 2025-26 pmOS porter (CMF Phone
1: U-Boot w/ UFS + USB gadget, display on 6.17-rc4) — the outreach path
exists. No wolverine package found in pmaports (archived/mirrors); Nura
wiki buckets wolverine as "booting, not packaged". Android conversion
commercialized (Zinwa P26, official LineageOS, HARDWARE conversion kit)
— consistent with Q5(b)/ADR-0001 exclusion. NEW SUB-QUESTION (decisive
for Q38): does the Nura row's "Bootloader unlocked" describe converted
(Android-conversion) hardware rather than a software-unlocked retail
unit? The wolverine Nura device page is Anubis-protected (unread by
us). Two owner-side next actions recorded in
docs/notepads/wi0-wolverine-dossier-notepad.md (read page in browser;
message Igor). Cheapest resolution unchanged: contributor outreach.

## Q39 PROGRESS UPDATE (2026-12-04, WI0 first sweep — note 22)

Partial answers, Q39 remains OPEN. Established (sources retrieved
2026-12-04, see note 22): BotchedRPR = Igor, author of the KEY2 kibo
unlock payload and former maintainer of official LineageOS 22.2 for KEY2
— a live outreach target with BlackBerry-porting competence (hubs: XDA,
r/blackberry, BlackBerry Android Hideout Discord); Wilcomder still
unidentified. No wolverine package surfaced in pmaports searches
(absence unproven; direct tree check owed). The wiki contradiction
stands and gains a reconciliation lead: Wikipedia (citing the pmOS wiki
and Legacy Portable Computing wiki) states the Passport secure
bootloader cannot be software-unlocked and that eMMC replacement is the
documented alt-OS route (Balika011 LineageOS 18.1) — raising the
probability that the Nura "Bootloader unloaded/unlocked" row describes
converted hardware. POSITIVE for P1: the IkerXD1437 v2.0.0 release is
a hardware-proven retail-3216 + SetupBypass + AutoRoot v4 + OpenSSH
build — independent corroboration of the exact ADR-0010 P1 provisioning
stack (retail flavour; feeds Q40; supply-chain rule still requires
building our own). Cheapest resolution unchanged: contributor outreach +
browser read of the Anubis-protected Nura wolverine page.

## Q39 SECOND PROGRESS + Q38 CONTRADICTION RESOLVED (2026-12-04, owner browser read — note 22 amendment)

The owner retrieved the full Nura/postmarketOS wolverine device page
(Anubis passed in-browser; pasted to the WI0 notepad). RESOLUTION: the
wiki contradiction was an artefact of reading one column. The page
states "This device is marked as **not booting**. Status: Bootloader
unlocked\*" — i.e. the unlock asterisk refers to eMMC-REPLACED hardware;
the page's own Notes say "there is only one way to unlock the bootloader
by replacing the EMMC flash with subsequent reflashing", and its BL
section documents the chip-off procedure (Realtek RTS5139 card reader,
reflash boot0/boot1, balika011's conversion guide). So: no software-only
boot precedent exists for wolverine anywhere in the public record we
can now access; the first sweep's adverse-evidence lean is
PRIMARY-SOURCE CONFIRMED. Q38 narrows to two unexplored lanes:
(a) provisioned root + raw eMMC/boot-partition write from the running
QNX host (Q13 — never documented as tried; the community soldered
instead, which is Q5(b)'s framing verbatim), and (b) EDL/firehose
acceptance (Q2/Q3). Cheapest next discriminator: outreach (Igor /
balika011) asking whether lane (a) was ever attempted and why the
conversion chose chip-off. balika011's guide is also now the primary
source for the boot0/boot1 partition layout any raw-write experiment
would need. Q39 remains OPEN only for contributor status/contact;
its wiki-evidence half is ANSWERED.

## Q40 (opened 2026-12-04, ADR-0010; progress 2026-12-05 session 21 / note 23): which 10.3.3.3216 flavour do we flash — retail or DEV — and can each be obtained with verified provenance?

PROGRESS (2026-12-05, session 21 R0 sweep, note 23): ground-truth inputs
materially advanced; Q40 remains OPEN. Established live (second full
BootROM info dump, 2026-12-05, password counter confirmed 10/10):
our unit's branding is 10.3.3.3216 DEV (Feb 21 2018, "developer"),
identical to the 2026-11-28 read — the DEV-signing is NOT a one-off
misreading; two independent live reads agree. Channel matrix refresh:
4455 OPEN; port 22 OPEN (OpenSSH_6.2 QNX_Secure_Shell-20130711,
publickey + keyboard-interactive only; keyboard-interactive as devuser
failed this session — G1b/Open ledge datapoint, host-key fingerprint
cf:1a:b7:5f:d4:05:f9:0e:c4:1c:62:87:48:a7:96:22). Image inventory:
retail 10.3.2.159 (archived) DEAD as flash target (anti-downgrade);
IkerXD1437 retail-3216 prebuilt = corroborative only (supply-chain
rule), inner-exe hash not yet verified; fsos-10.3.3.3216.carve =
partial extraction, provenance unpinned. Open inputs, ranked: (a)
DEV-3216 autoloader obtainability (most decisive — if unobtainable,
retail-with-channel-loss is the only flashable candidate and R1
backup stakes rise); (b) inner-exe hash verify of the Iker archive;
(c) carve completeness/flavour; (d) community-state check
(Autoroot v4 batch mode / root_v3.sh on macOS) per the M11 standing
rule. Veto unfired: no candidate currently passes supply-chain +
flavour-match. Analysis: note 23; notepad:
r0-flavour-ground-truth-notepad.

## Q40 VERDICT (2026-12-05, session 22 / note 24): no obtainable DEV-3216; lane = verified retail base + our own patch set

Q40 input (a) ANSWERED (with (b) and (d) closed alongside): no
DEV-signed 10.3.3.3216 autoloader is obtainable anywhere we can reach
(IA tops out at 10.3.3.498 dev-beta; forums record no 3216 dev
release ever leaked; our unit's DEV branding is consistent with
AutoRoot v4 patched output, whose build date Feb 21 2018 the
BootROM reports verbatim). The only obtainable base is the
hash-verified RETAIL 3216 (Iker exe: sha256 944c04fe...221db,
verified at zip, member, and standalone level; publisher claim
matches; standalone dupe of the zip member confirmed). The DEV
flavour must therefore be BUILT: retail base + our own patch set
(tools/autoroot_v4 patchdata + patch.txt) via the R2 pipeline —
reproducible, hash-recorded, supply-chain-clean at the patch stage.
Implications: R0's flavour decision collapses to "retail base +
own patch set" (the choose-between-flavours framing is retired);
R1 (backup) becomes the critical path (retail-flavoured flash
still destroys current channels; Q23 tension binding); R2 dry run
is the make-or-break validator. Remaining caveats: official
retail 7z mirror (Passport_10.3.03.3216_SQW100-1-2-3-4.7z,
doubly-attested hashes) still unpinned for the zero-third-party-
bytes build; Iker exe acceptable as R2 rehearsal base meanwhile.
fsos carve (c) now LOW priority (retired as a flavour source).
Analysis: note 24; notepad: q40-dev3216-obtainability-notepad.

## Q40 FINAL CLOSURE INPUT (2026-12-06, session 28 / note 28): official retail 3216 base pinned and verified

The last open input for the flash lane is closed: the official
unpatched retail 10.3.3.3216 archive (Passport_10.3.03.3216_
SQW100-1-2-3-4.7z) is pinned at archive.lunar-project.org with a
detached PGP signature + published hash manifest, downloaded, and
verified byte-exactly on all four hashes against four independent
attestations. Inner exe extracted, split, unpacked: autorun::1 at
0x9908b008 confirms the TRUE UNPATCHED RETAIL BASE. Comparison vs
the Iker rehearsal base: 196 differing bytes total, of which ONE is
the functional setup-bypass byte (claim confirmed byte-exact) and the
rest are repack metadata/bookkeeping — validating the decision to
build from the official base (zero third-party bytes). fsos carve
shown materially different from retail (~3.86M bytes) — consistent
with it being our device's DEV-flavoured image; provenance unpinned,
priority minimized. Q40 is now fully answerable at R3: retail base +
our own patch set, provenance-clean end to end. Analysis: note 28;
notepad: q40-7z-mirror-hunt-notepad.

## Q41 (opened 2026-12-07, session 41 / note 41): can a deliberately fabricated, executable-free image be forged through the proven flash lane — and how does the boot chain respond to it?

Why: (a) live falsification of the "hidden second kernel" competing
hypothesis from note 39, using the strongest single evidence line (zImage
census) on the live chain; (b) the ADR-0012 Option A dress rehearsal — the
same container work a Linux payload would need, exercised with an inert
payload first, so the first deliberate non-retail flash is a controlled
experiment rather than a milestone gamble.
Status: OPEN — ladder designed (note 41 §2.2): R0 container dossier (offline)
→ R1 fake-payload fabrication (offline) → R2 forgeability verdict (offline,
sig2/HS-record surface, note-15 disasm toolchain) → R3 slot-selector read
(root channel, read-only) → R4 OWNER GATE → R5 flash+observe with
known-good-restore pre-planned. Every outcome is a verdict; none is wasted.
Analysis: note 41.

## Q42 (opened 2026-12-07, session 41 / note 41): is note 39's mechanism-level finding (fabricated /proc/version, shim resource-managers, fake mount table) actually novel, or just unindexed?

Why: the concept (Dalvik-on-QNX, no second OS) is public since ~2013, but
the mechanism evidence appears in no retrieved source. If novel, note 39 is
a genuine correction to the public record and strengthens the fallback
track's reference-material claim; if merely unindexed, we cite the prior art
and adjust.
Status: OPEN — provisional: plausibly novel at mechanism level (note 41 §1,
raw log 41-pubrecord-websearch-log.md). Settling evidence: targeted
string-level sweeps (exact joke-timestamp "Thu Oct 10 10:10:10 EST 2013",
"Cannot allocate /proc/version info!", android_resmgr) across GitHub code
search, XDA/CrackBerry/BB10 forums, and archived bb10.root.sx mirrors.
Negative results recorded in the raw log as claims are struck or upheld.
Analysis: note 41 §1; raw: raw/41-pubrecord-websearch-log.md.

## Q38 THIRD LANE ADDED (2026-12-08, session 48 — note 23): the bb2droid handoff (lane c)

Desk research on meowingwhitey/bb2droid (Android 12L on the
BlackBerry Classic via a no-flash QNX-to-Linux "handoff") plus the
BBAndroids repos (balika011/Guizmox: LineageOS 18.1 lineage-18.1
kernel + wolverine device tree for OUR SoC) supplies both halves of
a THIRD, stronger lane: (c) write NOTHING — from provisioned root,
run a bb2droid-style loader under BB10 that parks the other cores,
stops QNX, and jumps to the BBAndroids Linux 3.4 kernel in RAM, with
the OS running from microSD. Failure mode is a watchdog reset back
into BB10 (benign; single device safe; ADR-0001 clean — no flash
writes at all). Also established this session: passport_stage3 is
not a software vector into a locked phone but a reimplementation of
the PBL/RPM boot chain neutering secure boot by substitution, whose
stage1-3/bbss/abootr MBNs are written to boot0/boot1 by raw eMMC
write — the thing that NEEDS the chip-off on retail. It is however
decisive lane-(a) evidence: nothing about the media is write-locked;
the security is the signed chain and the absence of an in-OS write
path. Q38's three lanes now: (a) raw eMMC write from QNX (evidence
strengthened), (b) EDL/firehose (unchanged), (c) handoff (leading
candidate — evades the write question entirely). Kernel-gap fear
retired for L3: a working wolverine kernel exists (session 37b's
"no kernel" finding concerned BB10 userland's fake 3.2.41-QNX string,
not this tree). Open sub-questions: OUR 10.3.3.2137 TZ watchdog
profile (per-build, must be measured), four-core park/release (two
on Classic, four here), board-id/revision match for our SQW100-1
(Q16). Details: note 23; outreach targets extended to include
meowingwhitey (bb2droid explicitly invites new-device ports).

SESSION 48B AMENDMENT (2026-12-08, note 23 §6): the eMMC
write-proof dossier consolidates lane (a). Chip facts merged
(ours + BBAndroids): 16 raw /dev/emmc nodes; os1 spare slot and
nvram selector real; sig2 content-hash NOT enforced on our DEV
train (empirical, note 44); boot0/boot1 hold the counterfeit
partitions (imggen GPT: hwi/stage1-3/bbss/sbl1r/tzr/rpmr/sdir/
abootr); raw-node access root-gated; flash lane the only known
write lane (note 41b mutex). Core verdict: no MEDIA write-lock
exists — one unchecked software write to boot0 suffices to
permanently unlock the device (stage3 chain ready-made as the
payload). Lane-(a) unknowns bounded: (i) does the QNX block driver
permit node writes to boot partitions (untested; device-write
gated), (ii) does the bb10mt flash lane cover boot0/boot1
(offline check owed), (iii) RPMB/nvram write coherence. Outreach
question for balika011 sharpened: was a root node-write to boot0
ever tried, or was chip-off chosen by default?

SESSION 48C AMENDMENT (2026-12-08, note 24 — WP verdict retrieved):
the question "is the chip write-protected, and has anyone checked"
is ANSWERED: YES, and YES. The retail-conversion PDF (xwtk.cloud,
2025-02-19, saved downloads/) states the eMMC is write-protected,
removable on SAMSUNG chips (KLMBG4GEND/KLMCG8GEND-B031) via
evoPlus_CID vendor commands from an ordinary host; bench flow is
force_ro + dd. Protection = eMMC boot-area WP (EXT_CSD class), NOT
QFPROM fuses, NOT one-way. Note 23 §6.1 corrected accordingly: a
media-level WP EXISTS; lane (a)'s remaining question is raw-CMD
reachability from our positions (root driver devctls / IFS-stage
code / BootROM lane). New composition recorded: unchecked OS
containers (note 44) + authorized flash lane => patched-IFS boot
code injection on our DEV train, composing with stage3 + A/B
fallback into a fully software-only reversible unlock — flagged for
its own ADR. Q38 leans YES: two software-only shapes, both gated
only on read-only measurements.

