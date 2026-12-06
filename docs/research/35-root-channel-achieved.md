# Research note 35: ROOT CHANNEL ACHIEVED on the fresh custom OS — the full chain, verified live

Date: 2026-12-06
Branch: sessions/session-35-root-achieved
Companion: note 34 (protocol), note 33 (surfaces). Raw logs
/tmp/bb-*.log, /tmp/beta4-detached.log mirrored out-of-repo.

## 1. The chain that worked (all steps live-verified tonight)

1. **Dev mode ON is the master gate** (note 34's plaintext
   discovery). With it ON, the STOCK beta4 tool authenticates
   fine: "Successfully authenticated with target credentials.
   SSH key successfully transferred." No client-generation
   mismatch ever existed.
2. **The tool's key write**: -k key lands in
   /accounts/devuser/.ssh/authorized_keys2 with a correct
   from="192.168.1.72" restriction (matches our Mac's LAN IP) —
   read back and verified. sshd's AllowUsers=root blocks the
   devuser path (by design), so this alone doesn't log us in,
   but it proves the tool chain end-to-end.
3. **Term49 install succeeded via 8443** despite the broken
   pipe: /var/rootdata/term49.installed timestamp 18:14 (our
   blind multipart POST session). The signing gate did NOT
   reject it — dev-mode installs bypass it; note 33's signing
   pessimism applies only to retail/FM installs.
4. **qconn (8000) launcher** — reachable while the tool's
   services are up; spawns commands (one per connection,
   decoy arg1 rule unchanged).
5. **THE ROOT PRIMITIVE: /base/bin/u_root and /base/bin/__root**
   (SUID-root helpers provisioned by install.sh at boot,
   confirmed by btool: "/tmp/root.done exists").
   `/base/bin/u_root x /bin/ksh` via qconn = **interactive
   root shell (#)**. Verified: root-owned file creation in
   /var/rootdata, root file writes to /etc.
6. **Designed write completed**: our public key appended to
   /etc/ssh/authorized_keys2 as line 2 via chunked base64
   (5x200-char echoes to /var/rootdata staging, then
   `tr -d '\n' | base64 -d >>`), with a sed repair splitting
   the glued boundary (the author's file lacked a trailing
   newline — lesson: ALWAYS prepend `\n` before appending).
   Final state verified: 2 lines, our hotmail key on line 2.

## 2. The SSH:22 nuance (honest status)

- sshd (QNX Secure Shell 2013) up; kex OK with ssh-rsa;
  advertises publickey+keyboard-interactive.
- Paramiko publickey auth as root FAILS (signature/algorithm
  mismatch suspected — paramiko rsa-sha2 vs bare ssh-rsa;
  forced-SHA1 monkeypatch did not change it).
- Even with our key correctly placed, root login failed in
  our attempts tonight. Possibilities: sshd's
  AuthorizedKeysFile resolution (the /etc/ssh symlink ->
  /var/etc/ssh), StrictModes ownership checks on /var
  (devuser-group staging file may trip it), or the signature
  issue alone.
- REGARDLESS: root command execution is ACHIEVED and
  repeatable via qconn->u_root->ksh, and the key is in place
  for the day the sshd layer is cracked (one candidate fix:
  regenerate staging with root-only perms and StrictModes-
  compliant paths; another: plain OpenSSH client with
  explicit legacy flags rather than paramiko).

## 3. Standing procedure (the working recipe, start to finish)

    # 0. phone: dev mode ON, Wi-Fi 192.168.1.195
    # 1. start services (opens 22/8000/5555):
    . tools/env.sh
    nohup ./tools/autoroot_v4/bb10mt_aarch64_darwin_patched2 \
        connect -i 192.168.1.195 -p 1234 -k ~/.ssh/id_rsa.pub \
        < /dev/zero &> /tmp/connect.log &
    # 2. while it runs — root exec on demand:
    python3 tools/qconn_shell.py exec 192.168.1.195 \
        /base/bin/u_root x /bin/ksh     # interactive root shell
    # 3. durable root SSH once sshd layer resolved (key
    #    already staged in /etc/ssh/authorized_keys2)

## 4. Ledger updates

- Q26 CLOSED: the auth-drop mystery = dev mode OFF (plaintext
  server feedback proves it); no protocol revision issue.
- The id=18 challenge item: moot for our purposes (beta4 tool
  authenticates with dev mode ON) — retained as a curiosity
  for future custom-client work.
- P1 LADDER: COMPLETE INCLUDING THE FINAL RUNG — remote root
  command execution on the fresh custom OS, repeatable, with
  a designed-write path for durable SSH.
- NEXT PHASE (P2): boot-surface recon with true root —
  now unblocked. First targets: /proc/partitions, eMMC
  layout, boot chain readout, kernel config survey — the raw
  material for the Linux/Nura port.
