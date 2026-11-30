# Research Note 07: `.bar` Deployment Avenue (Q29) — Root and Capability Levers

## 9. SESSION 7 RESULTS (2026-11-30): avenue probed live — resolved

Obtained a working `blackberry-deploy` (v1.5.0, from Docker image
`accupara/bbndk:latest`, BBNDK 10.3.1.12 host tools, linux/amd64 under
OrbStack emulation; env vars QNX_HOST/QNX_TARGET/qcc chain verified).

Deploy-channel results against BLACKBERRY-326A (192.168.1.195,
dev password `1234`):

- `-listInstalledApps`: SUCCESS. Full app inventory returned (~45+
  apps incl. dev-source bars, Android-runtime apks, websl bundles).
- `-listDeviceInfo`: SUCCESS. PIN 0x2bef326a, hwid 0x87002c0a,
  scmbundle 10.3.3.3216. Devmode PPS object exposes the token
  validator fields: debug_token_installed=false,
  debug_token_validation_error="no debug token found", code 1,
  debug_token_timeout=10d.
- `-installApp` with unsigned dev-mode bar (portprobe.bar, built
  in-image with qcc gcc_ntoarmv7le + nativepackager -devMode):
  `result::failure 881 no debug token found`. Reproducible, exact.

CONCLUSIONS:

1. The 4455 deploy service EXISTS and fully speaks the protocol. The
   port-8000 agent having no deploy service (NUM_SRVCS=1) is moot —
   deploy goes through qconnDoor on 4455.
2. The ONLY gate on installing our own bars on this STOCK device is
   the debug token (failure 881). Token issuance servers are dead
   (community-confirmed: PocketJS 2026 post states stock devices are
   in a deadlock; their workaround was rooting FIRST, then unsigned
   bars install without any token).
3. Therefore the bar-install route is CIRCULAR for root on stock
   firmware: bars need a token (unobtainable offline), tokens needed
   signing servers, and the community's own workaround is root via
   pre-rooted AUTOLOADER (flash) — which is out of scope for this
   project (single irreplaceable device, no reflash).
4. Residual live avenue within bar-space: the deploy INSTALLER
   processes attacker-supplied bar payloads with ELEVATED privileges
   (it must — it writes to root-owned /apps, which devuser cannot).
   Installer-side parsing flaws (archive handling, symlink/name
   traversal in MANIFEST/META-INF) would be a root privesc surface.
   This is vulnerability research, untested, and the only remaining
   software-only route from inside bar-space. Ranked AFTER exploit-
   class options elsewhere; CVE-2014-1468 (qconnDoor buffer overflow,
   pre-10.2) shows this service class has had memory-corruption bugs,
   though 10.3.3.3216 is far patched.

VERDICT (Q29): ANSWERED for the practical question — bar install
cannot succeed on stock 10.3.3.3216 without a token, and no offline
token minting exists in the community. The avenue's value is now as
RECON and as an installer-privesc research lead, not as a direct root
lever. G1b pointers shift to: (a) installer parsing weaknesses, (b)
any future community root primitive for 10.3.3 live-patchless, (c)
remaining exotic options (setup-skip/firstlaunch PPS vectors — all
need write access we lack).

Artifacts kept (local, not committed): /tmp/bb10-hello/portprobe.bar;
docker image accupara/bbndk:latest cached locally.
Stacked on: session 6 (PR #6); supersedes nothing.
Related: Q25 (sideload failures), Q27/G1b (root), Q28 (publickey rejection).

## 1. Question

Can the development-mode **deploy** channel give us capabilities that
on-device sideloading and qconn devuser exec do not — specifically,
installed-app execution with elevated POSIX capabilities, or eventually
root?

## 2. Why this is NOT the Q25 dead end (reframing)

Q25 established that **on-device UI sideload** fails universally
(browser download -> long-press install -> "unable to install" /
"unable to open"), even for arbitrary BARs. That is one install
channel.

The development-mode **deploy service** is a different channel:
the code path used by Momentics and `blackberry-deploy` to push `.bar`
files to devices with Development Mode enabled. Session 5-6 evidence
shows the device exposes the qconn agent (port 8000) and sshd (22) in
dev mode; the deploy service typically registers in the same qconn
service stack. **Nobody has enumerated the qconn service list or
attempted a dev-mode deploy in this project.** Q25 tested the wrong
channel for this hypothesis.

## 3. Threat model / privilege expectations (honest)

- A deployed `.bar` app runs as its own sandboxed application UID —
  by default NO MORE privileged than devuser, possibly LESS
  (sandboxed: no general shell).
- **Claim vs verified**: "apps can request elevated capabilities in
  bar-descriptor.xml" — UNVERIFIED on this device/OS build. Documented
  in the BB10 era but not tested here. Even where true, capabilities
  granted are those QNX honors (procmgr abilities such as
  `_CS_SETIDs`? `proc_lock_memory`? ability to bind low ports?
  unknown). This is the central fact to verify.
- Framework- or carrier-signed bars would run with high privilege;
  obtaining such signatures requires signing keys we do not have.
  NOT a short-term path; listed for completeness only.
- **Debug tokens**: historically, registering a debug token allowed
  installing unsigned debug builds. Whether token-signing keys can
  still be obtained in 2026 is an OPEN item (see gaps).

## 4. What success at each tier looks like

- Tier A (G1a durability win): a deployed app that simply RUNS
  persistently, replacing the fragile bb10mt-keep-alive + qconn dance.
  Value: durable code exec channel surviving reboots/dev-mode toggles.
- Tier B (capability win): a deployed app able to do things devuser
  cannot — bind 2222, spawn sshd, read restricted paths, mount, write
  to system areas. Unblocks the debug-sshd ground-truth experiment
  (Q28) if binding and daemon-spawn privileges come with the deploy.
- Tier C (G1b): actual root. Long shot via this route on its own;
  would require a deploy-service flaw, signature confusion, or
  capability escalation beyond anything verified.

## 5. Concrete probe plan (cheapest first)

1. **Enumerate qconn services** on port 8000 (read-only): after
   establishing keep-alive, list registered services and flag any
   deploy/app-install/slabs service. Cost: minutes. Outcome either way
   is informative — absence of a deploy service kills the whole
   avenue cheaply.
2. **Port-scan dev-mode surface**: confirm 443/other deploy-era ports
   while keep-alive is live. Read-only (syn scan equivalent: banner
   grabs only).
3. **`blackberry-deploy` archaeology**: locate a copy (NPA
   toolchain archives, SDK mirrors); dry-run `listInstalledApps` or
   `install` against the device with the keep-alive up. Record exact
   error.
4. **Debug-token feasibility** (offline research first): determine
   whether RIM/BlackBerry debug-token request infrastructure still
   exists (csdstudio/signing authority). If gone, find historical
   accounts of offline debug tokens or alternate routes.
5. **Bar content**: assemble a minimal native-app bar (headless) from
   an open-source BB10 sample, signed or debug-token as feasible.
   Sandbox-friendly: writes confined to app sandbox; no system paths
   touched. Single-device rule respected (a failed install is
   non-destructive to the OS; worst observed behavior per Q25 is a
   silent or explicit rejection).

## 6. Known unknowns / gaps (what we're missing)

- qconn service list on THIS device (not enumerated yet).
- Whether dev-mode deploy service exists and authenticates how
  (password? dev token? none?).
- Whether debug tokens can be minted in 2026.
- Whether `blackberry-deploy` binaries are still obtainable (SDK
  archive takedown risk). Historical package names to hunt:
  `bb-native-sdk`, `blackberry-deploy` (part of the NDK/ADB-era
  toolchain, not the Android one).
- Which bar-descriptor capabilities this OS build actually honors.
- Whether an installed app's capabilities can exceed devuser's
  (Tier B) at all — central hypothesis, no evidence yet.

## 7. Constraints / safety

- Software-only, no hardware mods (standing rule).
- Deploy attempts are install-action experiments on the single
  device: keep to one bar at a time, record version/checksum, prefer
  rejections over forced installs; no `wipe` / factory-adjacent
  deploy verbs ever.
- If deploy succeeds, the FIRST app deployed should be inert
  (no-op headless) to validate the channel before anything else.

## 8. Ranking (vs other G1b levers)

Below keyboard-interactive (zero infra) and debug-sshd (already
staged). Medium effort, medium-high durability value, low direct odds
on root. Opened as Q29 to prevent silent death of the idea.
