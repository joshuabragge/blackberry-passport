# Research Note 07: `.bar` Deployment Avenue (Q29) — Root and Capability Levers

Date: 2026-11-30
Status: HYPOTHESIS / PLAN (no device-side results yet)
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
