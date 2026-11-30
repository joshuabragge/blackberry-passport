# Q30 Inventory Checklist — read-only recon from the devuser SSH / qconn channels

Companion to: research note 08 (A17) and open-question Q30
Status: **PARTIALLY EXECUTED, 2026-11-30** (session 8, branch research/cve-leverage-survey).
Keep-alive courtesy of the owner's terminal (FIFO-holder pattern, runbook
continuation-3 form: `mkfifo /tmp/bb_fifo` + sleeper writer + nohup connect
reading it). Ports 22 and 8000 OPEN for the session.

Everything run was READ-ONLY. No writes, no service starts, no fuzzing, no
installs. Two channels used: devuser SSH (port 22) and qconn launcher (port
8000, one command per connection per runbook discipline).

Raw output: docs/research/q30-raw-2026-11-30.txt (combined; sanitized per
disclosure policy — no full serials, no credentials).

## Segment A — CVE applicability inventory

- [x] **A1. Kernel identity.** `uname -a` via BOTH channels (SSH devuser and
      qconn-spawned): BOTH now report **"QNX BLACKBERRY-326A 8.0.0
      2018/02/21-10:54:19EST MSM8974AA_ES1.1_PVS14SB1_WINDERMEREEMEA_Rev:05
      armle"**. Session 5's 6.5.0 reading came from a DIFFERENT invocation
      path (see B1 verdict below). /bin/uname is root:nto 6204 bytes
      Feb 21 2018 — matching the DEV-image build timestamp from Q24.
      VERDICT: current readings unify on 8.0.0-armle; Q19 residue narrows
      but is not fully closed (B1).
- [x] **A2. Listener/process inventory.** devuser `pidin arg`/`pidin info`/
      `ps`/`netstat` return EMPTY (devuser denied /proc/<pid>/as reads —
      session-6 EPERM pattern re-confirmed). Via qconn, `pidin arg` lists
      ~60 process PIDs but not their argv; every /proc/<pid>/as read is
      EPERM. Port census (host-side, 34 ports): OPEN = 22, 443, 4455,
      5555, 8000, 9000 (+1111 seen earlier). CLOSED/refused: 445 (SMB!),
      139, 4868 (phrelay), 1337-1339, 44199.
      VERDICT: **slinger: no evidence** (no banner, no process attribution
      available); **phrelay/4868: CLOSED** — CVE-2013-2687 avenue dormant;
      **Samba: NOT RUNNING now** (445/139 refuse — file sharing is a
      Settings toggle; it WAS on during the session-2 SMB backup).
- [x] **A3. Samba version.** 445 refused during this session — version
      string NOT obtainable today. Owner follow-up: enable Settings ->
      Storage and Access -> sharing over Wi-Fi/network, then re-run the
      impacket negotiate probe (tools/bb_backup.py pathway). Until then
      CVE-2017-7494 applicability stays UNVERIFIED (not disproven).
- [x] **A4. BMP parser exposure (CVE-2021-32024).** CONFIRMED PRESENT:
      /proc/boot contains **img_codec_bmp.so** and img_codec_png.so,
      libimg.so(.1), img_ifs.conf — the QNX image-framework BMP codec
      ships on this build. Which process loads it in a privileged context
      is UNKNOWN (needs root to map loaded-libraries per PID; out of
      devuser reach today). VERDICT: CVE-2021-32024 surface CONFIRMED
      on-device; exploit-value still depends on identifying a parsing
      daemon (root-gated question, Q6-adjacent).
- [x] **A5. Friendly-channel versions.** sshd banner unchanged:
      OpenSSH_6.2 QNX_Secure_Shell-20130711 / OpenSSL 1.0.2g (from SSH
      KEX + prior sessions). Tier-4 record only, no new probe needed.

## Segment B — Tier-1 support facts

- [x] **B1. uname provenance.** Today BOTH channels agree on 8.0.0. The
      session-5 "6.5.0" reading was made through a different binary/path
      context than today's (historical qconn-spawned invocation; not
      reproducible now because today's qconn ALSO prints 8.0.0).
      WORKING THEORY, not confirmed: session 5 hit a different `uname`
      resolution than today. What IS solid: /bin/uname is a Feb-2018
      root-owned binary reporting 8.0.0, and the DEV image is
      10.3.3.3216 built 2018-02-21 (Q24). KERNEL-GENERATION question
      (6.5-era vs 8.0-era) remains genuinely open for Tier-1 applicability
      — treat CVE-2021-32025/BadAlloc version-bracket matching as
      UNRESOLVED pending root-shell `strings /proc/boot/procnto*` (today
      even /bin/cat on /proc/boot/procnto-smp-instr is EPERM for devuser;
      strings isn't present in /usr/bin).
- [x] **B2. Abilities-hardening visibility.** /proc/boot listing has ZERO
      hits for "procmgr"/"abilit*" in filenames; the kernel binary itself
      is unreadable at devuser, so the abilities question stays with Q6
      (root gate). No conclusion drawn — listed here so the future
      root-session knows the probe is queued.
- [x] **B3. Samba share map.** Skipped TODAY: SMB is off (A2/A3). Share
      map + version both wait on the owner toggling sharing on. Note:
      session 2's backup (~160 MB via tools/bb_backup.py) proves the
      share existed and was writable then.
- [x] **B4. Load-address spot-check (ASLR hint).** NOT COMPLETED this
      session: devuser cannot read /proc/<pid>/as, so no address samples
      were obtainable. Deferred to the root session (single pidin mem
      under root would settle it). Recorded honestly as not-yet-done.

## Outcome line (to fold into Q30 on close)

Q30 PARTIAL (2026-11-30): BMP codec confirmed on-device (CVE-2021-32024
surface real); slinger/phrelay effectively closed as live surfaces (no
banner/port evidence); Samba OFF at census time (version TBD, needs owner
toggle); kernel-generation question (6.5-era vs 8.0-era) unresolved because
the kernel binary is unreadable without root; abilities-hardening and
ASLR-spot-check likewise root-gated. Tier-1 leads stay UNVERIFIED but
UNDISCREDITED; A4's finding upgrades CVE-2021-32024 from "theoretical" to
"artifact-confirmed".

## Next actions this unlocks

1. OWNER: toggle file sharing ON (Settings -> Storage and Access) one
   session; we re-run the impacket negotiate probe for the Samba version.
2. ROOT SESSION (gated on G1b or a root lever from note 07/A17):
   `strings /proc/boot/procnto-smp-instr | grep -c procmgr_ability`,
   `pidin mem` for a loaded-libraries/ASLR snapshot, and map which
   daemon(s) link libimg.so/img_codec_bmp.so.
3. Update note 08 tier tables when 1 or 2 lands.
