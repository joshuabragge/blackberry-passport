# Live Log: Session 7 — 2026-11-30 (bar-deploy avenue probes, Q28 SOLVED via ssh-rsa signature forcing)

Purpose: crash-recovery log. Resume from the last CHECKPOINT line if the
agent dies mid-cycle. Companion runbook entry: session-2026-11-30.

## Goal of this session

1. Run the PR #7 probe plan: does the dev-mode deploy channel exist and
   can it serve as a root/capability lever (Q29)?
2. Cheap parallel levers: keyboard-interactive auth; verify AutoRoot
   patchdata absence; close Q28 if possible.

## CHECKPOINT 1 — baseline: all three ports OPEN, no owner action needed

- ping 192.168.1.195: 0% loss. Ports 4455, 8000, 22 all OPEN
  (nc probes). Keep-alive/session from session 6 still holding or
  dev-mode services persistent.

## CHECKPOINT 2 — AutoRoot patchdata absence CONFIRMED (read-only qconn)

- /var/etc/ssh/: ONLY ssh_host_rsa_key + .pub (root:nto, Sep 12 2021).
  No authorized_keys2, no sshd_config -> AutoRoot provisioning never
  landed. Closes "maybe patchdata landed" hypothesis.
- /var/rootdata/: does not exist. Same conclusion, independent path.
- /var/etc/system/config/: only debug_host.conf (cgi_update owned).
  No sud.cfg on this device.
- PPS dirs (/var/pps/system/development, .../firstlaunch):
  Permission denied for devuser (ceiling datapoint).
- /apps/: Permission denied for devuser.

## CHECKPOINT 3 — qconn agent service enumeration: launcher ONLY

- Raw qconn protocol probes (port 8000):
  - "?" -> "commands: Info Cmd Service Versions Target BYE Quit"
  - "Info" -> full server info; key facts: NUM_SRVCS=1,
    RELEASE=8.0.0, OS=nto, QCONN_VERSION=1.4.207944,
    MACHINE=MSM8974AA_ES1.1_PVS14SB1_WINDERMEREEMEA_Rev:05,
    HOSTNAME=BLACKBERRY-326A, TIMEZONE=America/Denver.
  - "service launcher" -> OK (the one and only service).
  - "service slogger2"/"screenshots" -> error No such file or directory.
- CONCLUSION for Q29 (partial): the port-8000 qconn agent registers
  ONLY the launcher. No deploy/pkgs service in THIS agent. Bar deploy
  over this agent is dead; bar deploy via the 4455 qconnDoor binary
  protocol remains the untested variant.
- RAW PROBE SAFETY NOTE: naive "(echo ''; sleep 3) | nc ... 4455" hung
  and timed out after 30 s — 4455 is a binary RSA/AES challenge protocol
  (per PocketJS writeup). Do NOT raw-probe 4455 casually; it is also the
  channel the bb10mt keep-alive depends on. Learned, backed off.
- Kernel-release reconciliation: qconn Info, pidin info, and live
  `uname -a` over SSH all say RELEASE 8.0.0 / build 2018-02-21.
  Session-5's "QNX 6.5.0" reading needs correction (was likely a
  misread or a different uname invocation). Noted for journal fix.

## CHECKPOINT 4 — keyboard-interactive auth: REJECTED (negative datapoint)

- tools/ssh_legacy.py with password "1234" (the dev-mode/4455 password):
  keyboard-interactive FAILED (Authentication failed). Password auth
  not allowed (server allows publickey + keyboard-interactive only).
- Conclusion: the dev-mode password used by the 4455 channel is NOT a
  valid SSH credential for devuser keyboard-interactive. Separate
  secrets or separate validation path.

## CHECKPOINT 5 — Q28 SOLVED: publickey auth works via forced ssh-rsa

- tools/ssh_key_login.py (written end of session 6, apparently never
  run) SUCCEEDS: KEX OK, PUBLICKEY AUTH OK, remote exec returns output.
- Root cause of all prior publickey rejections: paramiko's DEFAULT
  userauth signature algorithm rsa-sha2-512 (modern default) is not
  accepted by OpenSSH_6.2. Forcing the userauth pubkey signature to
  ssh-rsa/SHA-1 (t._preferred_pubkeys = ("ssh-rsa",)) makes the server
  accept our key. The comment in ssh_key_login.py had this right.
- Interactive exec verified: id, uname -a, ls of ~/.ssh all return
  real output. File listing shows authorized_keys (1532 B, our
  unrestricted key) AND authorized_keys2 (781 B, restored original
  restricted line) BOTH present — session-6 cleanup item: the stale
  authorized_keys duplicate is still on device, flagged before.

## CHECKPOINT 6 — durable SSH channel exercised for recon (read-only)

Via publickey SSH exec:
- /var/etc/system/config/sud.cfg: does not exist (no sud.cfg lever).
- /var/rootdata: still nonexistent.
- /etc/ssh -> symlink to /var/etc/ssh (host keys only).
- No su/sudo/btool binaries in PATH for devuser.
- /apps: Permission denied. Root FS paths largely as mapped.

## Current state / what stands

- DURABLE devuser SSH (publickey) is the new primary channel. No
  keep-alive, no bb10mt dependency for devuser-level work.
- qconn launcher channel intact for quick exec as devuser.
- Root (G1b): still closed. No sud.cfg, no /var/rootdata helpers, no
  su. Next lever candidates: deploy channel over 4455 (binary
  protocol — needs blackberry-deploy or a reimplementation),
  bootloader-path research (avoid — destructive), Term49/btool
  archive archaeology (deployed via patchdata only, absent here).

## Next steps

1. Commit session-7 records (this log, journal, Q28 close, roadmap).
2. Q29 continuation: obtain/reimplement the 4455 deploy protocol OR
   source blackberry-deploy; test -listInstalledApps first (read-only).
3. Bar-avenue decision: with no deploy service in qconn agent, bar
   deploy hinges entirely on the 4455 channel. Rank accordingly.
4. Consider debug-sshd experiment moot for Q28 (solved) but still
   useful to learn AuthorizedKeysFile behaviour — LOW priority now.

## CHECKPOINT 7 — blackberry-deploy HUNT COMPLETE; deploy channel live-probed; Q29 ANSWERED

- Sourced a working toolchain WITHOUT any downloads beyond one Docker
  pull: image `accupara/bbndk:latest` (BBNDK 10.3.1.12 host tools,
  linux/amd64) contains blackberry-deploy v1.5.0, blackberry-connect,
  -nativepackager, -signer, -debugtokenrequest, and the full qcc
  target toolchain. Runs under OrbStack Rosetta emulation on the Mac.
  Env recipe: QNX_HOST=/.../host_10_3_1_12/linux/x86,
  QNX_TARGET=/.../target_10_3_1_995/qnx6, PATH+=$QNX_HOST/usr/bin.
- Built portprobe.bar IN-IMAGE (qcc -Vgcc_ntoarmv7le; minimal ELF;
  nativepackager -devMode; descriptor needs entry="true" asset form).
- LIVE PROBES (all read-only or one failed-install, non-destructive):
  - `-listInstalledApps`: SUCCESS — ~45+ apps listed, mix of dev
    bars, apks, websl bundles. Deploy service fully functional.
  - `-listDeviceInfo`: SUCCESS — PIN 0x2bef326a, hwid 0x87002c0a,
    scmbundle 10.3.3.3216, devmode PPS shows
    debug_token_installed:false, validation_error "no debug token
    found" (code 1).
  - `-installApp portprobe.bar`: `result::failure 881 no debug
    token found`. Clean, exact, reproducible.
- Q29 ANSWERED: bar install on STOCK 10.3.3.3216 is gated SOLELY by
  debug token; official issuance dead; no known offline minting;
  community workaround is root-first-via-autoloader (flash, out of
  scope). Route is circular for root. Residual value: recon verb set
  (listInstalledApps/listDeviceInfo), and theoretical
  installer-parsing privesc surface (bar payload processed by an
  ELEVATED installer that writes to /apps).
- Cross-session consistency: Q28 entry in open-questions.md was
  independently resolved by the debug-sshd experiment with the SAME
  root cause and fix found here via ssh_key_login.py. Two
  independent confirmations; problem closed with high confidence.
- Artifacts: /tmp/bb10-hello/portprobe.bar kept locally (NOT committed
  per repo hygiene; bar is reproducible from note 07 §9 recipe).
  Docker image cached: accupara/bbndk:latest.

NEXT ranked options for G1b (updated): installer-parsing surface
(bar/sandbox filesystem fuzzing of the deploy INSTALL path),
qconnDoor 4455 protocol reimplementation for arbitrary
SERVICE verbs beyond deploy's client vocabulary, or accept
devuser-plateau and pursue L2/L3 goals that devuser permits.

## CHECKPOINT 8 — build-upload-exec PIPELINE PROVEN; Tier-A feasibility set complete

- SFTP confirmed working (paramiko SFTPClient over the legacy
  transport). File transfer no longer needs shell echo tricks.
- Cross-compile in BBNDK container -> SFTP upload -> on-device exec
  proven end-to-end with a FRESH binary (/tmp/probe_up,
  UPLOAD_EXEC_PROBE_OK, rc=0). pathtrust does NOT block /tmp exec
  for devuser.
- Dynamic linking works (8.7 KB dyn binary ran; static fallback
  138 KB available).
- Silent-output trap hit twice: shell &&-chains with comments and
  multiple statements suppress output unpredictably over the
  exec channel — always decompose into separate invocations and
  capture rc explicitly.
- /tmp listing shows parallel-session artifacts (sess8_slog.txt,
  sshd_dbg*.log): consistent with the concurrent session-8 recon
  branch; no conflicts.
- Proposal doc written: docs/proposals/linux-from-devuser-tiers.md
  (Tier A available now; B gap-analysis with display probe as the
  single highest-value next experiment; C root stays parked).

NEXT: owner decision on probes 1-3 (display, home-dir persistence,
network daemon). PR opened for the proposal: [pending].
