# blackberry-passport

Research and engineering project: bring a FOSS Unix (Linux) environment to the
BlackBerry Passport (SQW100-1), **software-only** — no soldering, no hardware
modification.

## Scope & authorization statement

- The device used in this project is **owned by the project author**; no
  third-party devices, networks, or accounts are touched.
- Constraint: **software-only** — no soldering, no hardware modification,
  single device (no sacrificial hardware), destructive tests deferred
  behind explicit ADRs.
- Third-party tooling used on the device (e.g. AutoRoot) is treated as
  **untrusted code**; all device-originated traffic is treated as hostile
  input (see docs/conventions/disclosure-and-sanitization.md).
- Details like live LAN IPs, full hardware serials, and credentials are
  kept out of the repository per that policy.

## Repository layout

```
docs/
  research/     # Facts and findings, each claim sourced
  avenues/      # Catalogue of candidate approaches, scored and ranked
  roadmap/      # Sequenced plan, phases, milestones
  decisions/    # Architecture decision records (ADRs)
  journal/      # Dated work log (newest at top)
  reviews/      # Adversarial reviews: objectives, misses, low-value paths
```

## Mission statement

Victory condition (reframed, ADR-0002): **a usable FOSS Unix environment on the
device, delivered by software alone**. Not "cold-boot a native kernel" — that is
a stretch goal (Level 3), not the win condition.

Progress levels:

| Level | Definition | Status (2026-11) |
|-------|------------|------------------|
| L1 | Linux shell/userland running on device | Done by community (May 2025) |
| L2 | Graphical Linux environment, daily-drivable | Main objective |
| L3 | Native Linux kernel, cold boot, full chain-of-trust victory | Stretch goal |

## Milestones

- **2026-12-15 (session 63+): CRITICAL ATTACK PLAN PUBLISHED — adversarial re-rank of the campaign's attack lanes (docs/proposals/critical-attack-plan-2026-12-15.md).** ADR-0016 stays the spine; the sshd root door is re-scoped (necessary-adjacent, not sufficient for PL1); the procnto exec-policy decode is elevated to gate status; the L1/SBL fork-A/B decode experiment is defined; new Lane E (unverified-mount persistence) added; the Qnet discriminator (overdue since session 9) is flagged as a 30-second gate. README merge-conflict markers resolved in the same pass. Analysis: proposal doc; basis: notes 57–63, ADR-0016.

- **2026-12-07 (session 46): R6 EXECUTED — pre-flash backup rung COMPLETE in corrected form: full boot-state capture via the safe PPS interface (selector current/history/radio + full device identity, fresh post-restart, all values matching session 43), raw partition dd correctly VETOED by the note-37 standing rule (blocked by design, and destabilizing), slot-content restore base already secured via the 4-way-attested factory image + our verifiable flashed image.** Slot geometry triple-confirmed across live fdisk, autoloader mbr decode, and the container dossier (os0/os1 exactly 500 MB; radio 2x63 MB). Selector healthy post-restart. The ladder now stands at the OWNER GATE (R7): ADR-0012's go/no-go, with every technical evidence item closed. Analysis: note 46.

- **2026-12-07 (session 45): EMMC GEOMETRY MEASURED LIVE + PRE-FLASH LADDER WRITTEN — the full 16-node partition map recaptured fresh, slot sizes cross-checked against the container dossier (PASS), the spare slot confirmed as its own device node (/dev/hd2 -> os1), and the root lane discovered to work standalone (no keep-alive needed).** Deliverable: the R6-R9 runbook (slot backup -> owner gate -> candidate build -> first flash) with verification steps throughout. Incidents recorded honestly: mid-session service drop (owner restart fixed), post-restart SSH key-auth regression (logged, non-blocking; root lane unaffected), and repeated identical agent commands during the live segment (process note in note 45). Analysis: note 45.

- **2026-12-07 (session 44): OS-SLOT CONTAINER DOSSIER + SIGNATURE QUESTION ANSWERED EMPIRICALLY — the exact 5-component slot shape (ifs/rcfs/sig2/mbr/ufs, exact sizes and magics) is documented, and the flashed R5 image is shown to carry the RETAIL sig2 verbatim while its payload diverged — and it BOOTED.** Verdict: on this DEV train the SBL does not enforce sig2 content hashes; signature rejection is demoted from scariest blocker to least likely failure mode (residual risk is structural framing only, bounded by A/B fallback + proven rescue lane). ADR-0012 evidence items 1-2 CLOSED offline; with item 3 closed in session 43, the ADR is at the OWNER GATE with nothing left to research. Analysis: note 44.

- **2026-12-07 (session 43): BOOT-SELECTOR STATE STORE PINNED — the slot state lives in the nvram PPS service (/pps/system/nvram/osregion + history ring + radioregion), read live as root via the persisted slow-typed driver.** Current boot: region 0 (both actual and requested), alternate region present but idle (boot budget 0); radio side agrees (ErrCode 0). History0's Feb-2018 stamp shows the selector state SURVIVES reflashing (it lives in nvram, not the OS image) — direct support for the flash-then-switch plan. Full factory identity captured as evidence (SecureDevice, BootromID 0xff008974, hardware 0x87002c0a). Lane correction: nvram PPS reads are ROOT-ONLY (session 42's devuser-readable assumption disproven). ADR-0012 evidence item 3 now complete on the knowledge side; remaining = os-slot container dossier + owner gate. Analysis: note 43.

- **2026-12-07 (session 42): BOOT SELECTOR FOUND — BlackBerry ships the slot manager as official OS tools (/base/bin/boot_region with -p/-r/-c verbs and bbswlt; live-run as root tonight, usage line captured).** The -c change-verb is the exact switch the dev-slot-swap plan needs — deliberately untouched (read-only night; single-device rule). Root lane now has a persisted slow-typed driver (tools/root_slow.py). dmi0 head = zeros, disproving the offset-0 selector hypothesis; selector state is tool-mediated. ADR-0012 evidence: mechanism known; remaining = container dossier + -r semantics + owner gate. Analysis: note 42.

- **2026-12-07 (session 41): PROBE ROUND 1 LANDS — live partition map VERIFIED (both A/B slots physically present: os0/os1 + all aux partitions match the note-37 map; two-slot safety-net plan is real), Wi-Fi chip IDENTIFIED (Qualcomm WCNSS → mainline wcn36xx driver), GPU confirmed (Adreno 330), live OS version = offline copies (10.3.3.3216).** En route: found and fixed the exec-lane wrapper bug (was spawning the root shell without delivering commands — channel was healthy all along); runbook rewritten with the two-lane rule (devuser one-shot lane vs u_root slow-typed lane). Analysis: note 41.
- **2026-12-07 (session 40): PORT STRATEGY ACCEPTED AS DECISION RECORD — ADR-0011 (mainline-first, authored Windermere DT, stage-gated bring-up ladder B0-B4 with vetoes).** ADR-0012 drafted: boot takeover via the PROVEN flashing lane into the spare OS slot (stock slot = automatic rollback; kexec option parked; fastboot rejected) with a 4-item evidence plan before locking. windermere.dts skeleton authored under citation discipline (every value sourced from mainline msm8974 or BB's own files; gaps tied to exact probes). Root channel operational as one command (tools/root_channel.sh + runbook) — self-recovered rituals, live-tested, correctly diagnosed a real zombie state. Journal: session 40.

- **2026-12-07 (session 39): KERNEL HUNT CLOSED WITH A VERDICT — there is no BlackBerry Linux kernel.** The Android Runtime is Dalvik ported to QNX: the reported "Linux 3.2.41-QNX" version is a string synthesized by the runtime's own compatibility shim (joke timestamp 10:10:10 EST 10/10 confirms), the Player's start script launches only QNX processes, and zero kernel-image or module signatures exist in the entire 2.6GB storage copy (5 lines of evidence, note 39). Port strategy settles on mainline-first: build the Windermere DTB from the well-supported public msm8974 (Snapdragon 801) device-tree, using our extracted board.tdf + startup scripts + full /base as the hardware reference. Analysis: note 39; ADR-0011 (port strategy) to follow.

- **2026-12-07 (session 38b): ANDROID PLAYER FILESYSTEM FOUND in the user partition — unpacked and manifest-mapped.** init.rc carved VERBATIM (27.8KB standard Android boot script — directly reusable for Linux-port bring-up); two QNX↔Linux bridge ELFs catalogued (the seam a standalone port deletes); the package manifest (per-file SHA-512 digests) provides a complete carve map. The Player kernel is one step away: android-player-cmd.sh + native/images/ are the named locations. Analysis: note 38b.

- **2026-12-07 (session 38): THE OS FILESYSTEM IS FULLY EXTRACTED — `bb10mt rcfs extract` unpacks the 384MB OS partition clean (578MB browsable /base tree; full tar archived out-of-repo).** Captured: board.tdf (the boot/disk contract: IFS on hd1@offset-256, base at hd1t179/hd2t179, CPU armle-v7), startup.sh (every boot service in order — Android Player is a runlevel-2 service), seed/ factory configs, build provenance (Build ID 911537, BB10_3_3). Android kernel hunt: not in the rcfs — narrowed to the IFS + android-service launch path, both now browsable. The p4build-container hypothesis was corrected (rcfs filenames, not containers). Analysis: note 38.

- **2026-12-07 (session 37b): kernel hunt continued — user partition FULLY catalogued (~30 validated packages, none kernel-bearing); Android Player kernel localized to p4build containers in the OS rcfs (fingerprints at two offsets); KEY PORT FINDING: no device tree exists anywhere in the image (QNX self-configures hardware) — the Linux port must author its own Windermere DTB from msm8974 mainline references.** Analysis: note 37b.

- **2026-12-06 (session 37): P2 W2-W3 — partition map COMPLETE (boot0/boot1, A/B os0/os1, radio0, cal_work0, rpmb0, user0) and boot chain IDENTIFIED: Qualcomm SBL (BOOT.BF.2.1-L, 8974A) with windermere/chester/ontario board variants — no LK/u-boot anywhere.** Raw-disk reads blocked by design (and destabilize services — standing rule: filesystem-only recon on live device). Android Player kernel not in user partition; hunt narrowed to the sys.android runtime assets. Root-primitive model corrected (u_root = interactive ksh, not argv-exec). Analysis: note 37.

- **2026-12-06 (session 36): P2 boot-surface recon begins — wave-1 baseline captured live from the rooted phone.** Confirmed SoC Snapdragon 801 (MSM8974AA), 3 GB RAM, 4x ARMv7; storage map (user0/os0/radio0/cal_work0 partitions); boot-critical device inventory (trustzone, sapphire, hd6/hd7, rpmb, nvram, kgsl-3D). HEADLINE: the Android Player runs a genuine Blackberry-built Linux 3.2.41-QNX on this exact board — manufacturer reference material for the port, derivable from our flash image. Feasibility assessed STRONG POSITIVE (note 36); waves W2-W5 planned.

- **2026-12-06 (session 35): REMOTE ROOT ACHIEVED on the fresh custom OS — the project's phase-one endgame is complete.** With dev mode ON (the silent gate behind every prior failure), the stock beta4 tool authenticates and opens the service stack; through the qconn launcher, the OS's own SUID helper (/base/bin/u_root) yields an interactive ROOT shell; our SSH key is now staged in root's authorized_keys2 (designed write, verified, quirk-repaired); and Term49 turns out to have installed from our earlier 8443 push. The only residue is a sshd-vs-modern-client signature quirk (documented) — root exec does not depend on it. P2 (boot-surface recon for the Linux port) is UNBLOCKED. Analysis: note 35.

- **2026-12-06 (session 34): the v4 root-channel protocol is recovered from the author's open-sourced client and our Python port LIVE-NEGOTIATES with the flashed device** — hello accepted, AES session established, cryptographic challenge passed (the exact gate where every prior attempt died); the ancient beta4 'Socket disconnected' mystery is fully explained (dev mode off makes the daemon drop clients silently). One gate remains: the flashed daemon is a newer revision with an undocumented 16-byte challenge token (id=18), and the authenticate step awaits that answer — bounded next work. Bonus: the full on-device root SSH kit (OpenSSH suite, sshd_config, master key) carved intact from the flashed image. Analysis: note 34.

- **2026-12-06 (session 33): the offline route pays off immediately — the mystery 8443 service is decoded from the flashed image's own config: it is the dev-mode app installer** (bozohttpd + /cgi-bin/appInstaller.cgi, live-verified HTTP 200), the universal upload failures are explained (server rejects the Expect: 100-continue header; suppressing it yields a clean 200), and the File Manager's "unable to open" is conclusively the installer's signature gate (cgiCertSubject in appInstaller.cgi) which root does not disable — closing the unsigned-install lanes and leaving the 4455 root-channel protocol as the single decisive remaining problem, with every byte needed to solve it already on disk. Analysis: note 33.

- **2026-12-06 (session 32): transfer-lane exploration — BROWSER
  DOWNLOAD LANE PROVEN (Mac http.server <-> phone Browser over
  Wi-Fi: Term49.bar downloaded end-to-end), 8443 dev-deploy
  surface discovered on the USB NIC (POST+Expect accepted,
  endpoint path TBD), mass-storage lane confirmed permanently
  dead, and the File-Manager "unable to open" signing gate
  proven to survive root.** Next: offline analysis of the
  flashed image (protocol, endpoint, gate) — the self-sufficient
  route to a root shell. Analysis: note 32.

- **2026-12-06 (session 31): THE FLASH LANE SUCCEEDS — the
  corrected batch-built image flashed 2-of-2 at 100%, the phone
  BOOTS our custom OS, and the device announced itself
  successfully ROOTED.** Setup wizard bypassed as designed;
  daemons live on Wi-Fi AND the auto-enumerated USB dev-mode NIC
  (Q27 answered: 169.254.0.1 self-configures on macOS); a QNX
  HTTPS server on 443 self-identifies as BLACKBERRY-326A (new,
  unmapped surface). One gap remains, documented honestly: our
  beta4 client tool cannot complete the v4 daemon's handshake
  (all simple causes ruled out systematically — password,
  transport, restart, session-slot); fix routes queued (derive
  protocol from image bytes / author outreach / Term49 on-device
  terminal). P1 ladder COMPLETE. Analysis: note 31.

- **2026-12-06 (session 30): FIRST ON-DEVICE FLASH attempted per
  owner R3 GO — custom image installed 100% but BOOT-LOOPED; live
  recovery via known-good retail image SUCCEEDED (phone healthy);
  root cause found and a CORRECTED image built and verified.** The
  manual pack pipeline emitted a 5-entry container where the boot
  chain requires the factory 8/9-entry layout (session 23's
  "cosmetic" delta was load-bearing — corrected in the record).
  The community `batch` verb rebuilds the factory-shaped container
  WITH our root/SSH payload inside: use.root/use.sshd, sshd_config,
  Term49, autorun::0 all verified present, structure matches the
  proven-bootable reference exactly. BootROM rescue path proved
  itself under fire (password margin 10/10 throughout). Device now
  running pristine retail 3216 (new baseline); corrected image
  (sha256 9c00b278...775) awaits a fresh owner go/no-go. Analysis:
  note 30.

- **2026-12-06 (session 29): R3 GO/NO-GO PACKAGE DELIVERED — the flash
  lane's preparatory work is COMPLETE.** The decision brief assembles
  every ladder output: the build spec (official 4x-attested base +
  our certified patch set, zero third-party bytes), the safety
  envelope (R1 backup + BootROM rescue re-proven, pw 10/10), the
  honest cost list (protected pim DBs lost on flash — the one
  unrescued datum), the gains (true root, clean provisioning state
  for the Nura port), the recovery plan, and the GO/NO-GO/DEFER
  decision box. Per ADR-0010 the R3 decision is the owner's and is
  not delegable: docs/decisions/r3-flash-gonogo-package.md.
  Ladder: R0/R1/R2 closed, base pinned; awaiting owner R3.

- **2026-12-06 (session 28): OFFICIAL RETAIL 3216 BASE PINNED AND
  FULLY VERIFIED — the zero-third-party-bytes build is unblocked.**
  Direct mirror found (archive.lunar-project.org, with published hash
  manifest + detached PGP signature); all four hashes verified
  byte-exact against FOUR independent attestations; inner exe
  extracted (3.06 GB), split, unpacked — autorun::1 confirmed at
  0x9908b008 (true unpatched base). Official-vs-Iker comparison:
  196 differing bytes — ONE functional bypass byte (claim confirmed)
  + 195 repack-bookkeeping bytes, validating the build-from-official
  decision. fsos carve shown DEV-flavoured (~3.86M bytes vs retail);
  priority minimized. Every input for R3 is now in hand. Analysis:
  note 28; notepad: q40-7z-mirror-hunt-notepad.

- **2026-12-06 (session 27, R2 closure): the permission-tail "gap" is
  root-caused and retired — it was our rehearsal's renamed payload
  folder, not the tool.** With patchdata/ correctly named at the
  command's working directory, the ENTIRE AutoRoot v4 patch recipe
  (pushes + every chmod/chown, incl. sshd_config, sud.cfg, dev
  sanity) executes perfectly in one pass; fsck clean; payload markers
  verified. The community pipeline is now certified END-TO-END on our
  toolchain (split -> unpack -> full patch -> fsck -> lossless pack).
  R2 fully closed. Operational rule recorded: run qnx6 script from a
  cwd containing patchdata/ as named. Analysis: note 27.

- **2026-12-06 (session 26, R1 P4): BOOTROM RESCUE PATH RE-VERIFIED —
  full info dump captured live (third independent read: branding
  10.3.3.3216 DEV, Feb 21 2018; password counter 10/10, margin
  untouched).** R1 is now COMPLETE end-to-end: 1.08 GB backed up and
  hash-attested (session 25) + rescue path proven (this session). Ladder:
  R0 closed, R1 closed, R2 core closed (residuals queued), R3 owner
  go/no-go pending. Cleaned transcript: docs/research/raw/
  q40-bootrom-dump-2026-12-06-p4.txt.

- **2026-12-06 (session 25, R1 live): BACKUP COMPLETE — 1.08 GB captured
  across three hash-attested archives (irreplaceable.tar 163.4 MB,
  downloads.tar 885.4 MB, appdata-sdcard.tar 30.0 MB), every photo,
  document (incl. the KeePass vault), messenger dataset, and the SD
  card safely on the Mac.** Engineering breakthrough recorded: device-
  initiated Wi-Fi push via qconn-launched persistent python senders
  (zlib-packed one-liners past the launcher arg limit) runs at 2.27
  MB/s — 12x the qconn read channel — and on-device processes survive
  Mac window rollovers, solving the sandbox listener problem for good.
  Honest gaps: protected pim databases remain on-device (reason to
  pursue true root before any flash); P4 BootROM rescue re-verify
  deferred to immediately post-merge. Attestation: docs/research/
  r1-attestation-2026-12-06.md; notepad: r1-backup-live-session-notepad.

- **2026-12-05 (session 25, prep): R1 backup live-session package
  staged — full P0-P5 runbook with owner decision points (D2
  pure-read-only vs key-append write, D3 SD-volume identification,
  D4 backup scope), prepared-state notepad, and readiness confirmed
  (4455 answering, ~229 GB free, BootROM rescue procedure freshly
  proven).** Ladder: R0 + R2 core closed; R1 is the sole remaining
  pre-flash gate; live session starts on the owner's signal.
  Runbook: docs/runbooks/r1-backup-live-session.md; notepad:
  r1-backup-live-session-notepad.

- **2026-12-05 (session 24, P1 R2 completion): the REAL AutoRoot v4
  patch set executed on our toolchain for the first time — root/SSH
  payload lands in the patched image (use.root/use.sshd flags,
  Term49, host keys, sshd_config) and the image passes fsck clean.**
  Honest residual recorded: the permission-fix tail of patch.txt
  (chmod/chown on pushed files) errored "path not found" in the
  beta-build rehearsal — candidate causes logged (op ordering /
  boot-side install / second pass); our live device proves the
  real-world pipeline materializes these files. R2 CORE CLOSED; R1
  backup is now the sole remaining pre-flash gate (plus R3 owner
  go/no-go). Analysis: note 26; notepad: r2-dryrun-rehearsal.

- **2026-12-05 (session 23, P1 R2): DRY RUN PASSES — the unpack ->
  modify -> repack pipeline is proven lossless at the component level
  (all five components byte-identical through pack->unpack), and our
  own patch bytes survive the full chain intact.** First-ever proof
  of the pack verb in project history. Bonus verifications: Iker
  base's sole-patch claim byte-verified (autorun::0 at 0x9908b008,
  the exact community-cited offset); correction recorded — pack is a
  container REBUILDER (container-level hashes will never match;
  component-level cmp is the acceptance test). Remaining pre-flash:
  real patch.txt directive rehearsal, official unpatched 7z mirror
  (autorun step needs it), and R1 backup (critical path). Analysis:
  note 25; notepad: r2-dryrun-rehearsal-notepad.

- **2026-12-05 (session 22, Q40 verdict): no DEV-3216 exists to
  obtain — the only lane is verified retail base + our own patch set
  (built via the R2 pipeline).** Web sweep (IA, forums, AutoRoot v4
  page) shows DEV-styled 3216 images are all AutoRoot patched output,
  never a leaked dev OS; our unit's DEV branding is thereby explained
  (prior-owner AutoRoot flash). Hash-verification tripled: Iker retail
  exe sha256 944c04fe...221db matches the publisher claim at zip,
  member, and standalone level; standalone copy confirmed a dupe.
  Community-state check closed: our bb10mt has the v4 `batch` verb;
  root_v3.sh documented for macOS. R1 (backup) rises to critical
  path; R2 dry run is the lane validator. Analysis: note 24; Q40
  verdict row; notepad: q40-dev3216-obtainability-notepad.

- **2026-12-05 (session 21, P1 R0): flavour ground truth locked in —
  unit is DEV-signed 10.3.3.3216 (second independent BootROM read,
  password counter 10/10); image inventory + channel matrix
  refreshed; no candidate image passes the provenance bar yet, so the
  R0 veto stays armed.** Live read-only reads: 4455 OPEN; port 22 is
  a QNX Secure Shell (OpenSSH_6.2) refusing password auth and
  rejecting our keyboard-interactive attempt (G1b/Open datapoint).
  First correction recorded: the IkerXD1437 prebuilt is
  SetupBypass-only, NOT an AutoRoot+OpenSSH bundle (README read this
  session narrows the session-20 corroboration to setup-bypass only).
  BootROM capture workflow is now reproducible on demand (env.sh +
  expect/PTY + direct port). Analysis: note 23; Q40 row;
  notepad: r0-flavour-ground-truth-notepad.
- **2026-12-04 (session 20, WI0/Q39 first sweep): wolverine dossier
  opened — ADVERSE evidence for a software-only boot path (documented
  alt-OS route is eMMC replacement per Wikipedia/pmOS-wiki citation);
  contributor identified (BotchedRPR = Igor, KEY2 kibo author — live
  outreach target); P1 provisioning stack hardware-corroborated
  (IkerXD1437 v2.0.0: retail-3216 + SetupBypass + AutoRoot v4 +
  OpenSSH).** Q38's burden of proof now sits on the Q13 raw-eMMC-write
  lane (post-P1). Zinwa P26 confirmed as full-mainboard-swap Android
  (ADR-0001-excluded). A first draft of note 22 citing unretrieved
  sources was caught and withdrawn pre-commit — logged in note 22.
  Analysis: note 22; notepad: wi0-wolverine-dossier.

- **2026-12-04 (session 18): rung 1 blocked — Samba stack wedged on the live
  device (smbd+nmbd not servicing any connection; pre-existing, not caused by
  our probes); Q38 opened.** All client probes (445/139/link-local NEGOTIATE,
  NetBIOS session request, UDP 137 NBSTAT) get TCP/UDP acceptance but zero
  application reply; toggle confirmed ON by owner; SSH healthy. Byte-level
  live-binary hash confirmation also blocked (root-only readable at devuser
  visibility). Two honest negatives recorded: the rung-2 respawn
  precondition now has a live counter-example (the restart supervisor has
  not revived the wedged daemons). Recovery ladder: toggle off/on → reboot
  → read-only launch-state diagnosis. Analysis: note 21; Q38.

- **2026-12-04 (session 17, Q37 verdict): LIVE 10.3.3.3216 smbd = VULNERABLE
  (Q37 ANSWERED POSITIVE); rung-2 gate re-presented with live-build
  evidence.** Obtained the live-train retail autoloader (community mirror;
  publisher hashes verified at zip and exe level), carved the fs-os
  partition, extracted the root FS with the bb10mt pipeline, and re-ran the
  verdict pipeline on the extracted smbd — whose size EXACTLY matches the
  live device's binary (3,673,888). Same three statics, same two in-house
  bounds guards, still no upstream monotonicity fix: the note-18 VULNERABLE
  verdict now holds for the binary actually running on the device. All
  offline, zero device interaction. Analysis: note 20.

- **2026-12-04 (session 16, rung 0): ADR-0009 ACCEPTED and executed to its
  first gate — live-binary MISMATCH found; verdict transfer invalidated;
  rung 2 self-vetoed pending the 10.3.3.2137 re-carve (Q37).** Read-only
  device window: baseline holds (445/139 serving), but /usr/sbin/smbd on
  the live device (3,673,888 bytes, 2018-02-21) is NOT the 10.3.2.159
  carve the note-18 VULNERABLE verdict was rendered against (3,694,368
  bytes). Process-discipline win: the ADR's own rung-0 pre-flight caught
  the wrong-binary premise before any trigger work; rung 1 deferred
  (zero-risk sequencing), rung 2 vetoed until the live-train smbd is
  carved and re-judged offline. Analysis: note 19; Q37 opened.

- **2026-12-04 (session 15, verdict): CVE-2012-0870 = VULNERABLE on the
  device's smbd (Q35 ANSWERED POSITIVE); ADR-0009 payload ladder PROPOSED
  (owner gate).** Executed note 16's pre-committed binary-phase plan in a
  single pass, zero device risk: chain_reply anchored via its unique
  DEBUG string (fcn.000a68d4), full 463-insn census found NO upstream
  monotonicity fix — but DID find two in-house bounds guards unknown to
  the pristine source (offset must clear the word area; offset must stay
  within the original packet) that narrow, yet do not remove, the
  recursion trigger (constant/oscillating in-packet offsets pass both).
  The smbd worker context now holds a confirmed unauthenticated
  pre-auth crash/corruption primitive — first confirmed victim-daemon
  atom on the device. All raw captures committed; ADR-0009 drafted per
  the ADR-0007 mirror design with owner go/no-go before any rung 2.
  Analysis: note 18; verdict in open-questions Q35 resolution.

- **2026-12-04 (phase A): CVE-2012-0870 candidate repriced and staged —
  mechanism CORRECTED repo-wide (AndX chain-recursion overflow, not an
  oversized-read); device smbd binary staged hash-verified; verdict path
  pre-committed.** Web-grounded fix pinning (upstream patch 3311842,
  "AndX offsets are increasing strictly monotonically") shows every prior
  repo description had the wrong mechanism: the bug is infinite recursion
  via non-monotonic AndX offsets in chain_reply, reachable
  pre-authentication on SMB1. Pristine 3.0.37 confirmed vulnerable-form by
  direct source read; device binary (sha256 56269d8e…ac497e) staged in
  downloads/ with manifest entry; binary-phase measurement +
  interpretation table + route B pre-committed in note 16 BEFORE any
  disassembly (playbook v2 T2 applied to the note itself). Zero device
  interaction. Analysis: note 16; branch research/cve-2012-0870-processc.

- **2026-12-03 (session 14, verdict): CVE-2012-1182 = PATCHED on the
  device's smbd; ADR-0007 declined at zero device risk.** Six disassembly
  passes ended in a machine-verifiable verdict: both wkssvc container
  pulls (USER_INFO_0/1_CONTAINER) carry the 2012 per-iteration
  ndr_get_array_size fix; the vulnerable flat-bound form survives only in
  cite-silent ndr_print_* report code (never fixed in any build, not an
  exploit path). Method highlights now standing assets: computed
  debug-cite mapping (730 refs) over a stripped Thumb-2 binary, verified
  hand-decoders (three encoder-mask bugs caught by known-good
  regression), and the first device-binary audit to close a top-tier
  unauthenticated-RCE candidate WITHOUT sending a single payload.
  Q33 repriced: uid question now priced only against the remaining 3.0.37
  surface (CVE-2012-0870 first); target definition for any successor
  payload ADR is capability-delta enumeration. Analysis: note 15;
  verdict commit b7e246d.

Achievements to date, split into what is **new** (first done in this project)
versus what is **established** (already done by others and used as ground truth).
Keep the single most recent milestone in sync with `docs/journal/`.

### New (done in this project)

- **2026-12-20 (session 66, Round 2): PL1 CENSUS EXECUTED — PL1 IS REACHABLE, ADR-0016's gate is OPEN (note 66 Round 2, ADR-0016 addendum).** The two-reboot boot-window protocol (first boots authorized under ADR-0017's measurement amendment) delivered the campaign's central measurement: from a boot-minted trusted binary at the whitelisted path, uid 0 obtains **IO privilege (ThreadCtl rc=0), maps physical memory (MAP_PHYS rc=0), opens /dev/mem, dances seteuid/setuid freely, self-grants all seven requested procmgr abilities (IO, INTERRUPT, MEM_PHYS, REBOOT, SETUID, CPUMODE, PROT_EXEC — all rc=0), and reads CP15 MIDR without SIGILL.** The Round-6/E1 CP15 fence is a user-context phenomenon, not a system wall. Trust model also corrected and operationally confirmed: whitelist marks are inode-bound, minted by the boot-time pathtrust walk only. Next session: E4 loader prototype (kernel build + load harness) — the windermere DTB is built, the lineage kernel tree is banked, the census answered yes. One probe-defect retest queued (InterruptAttachEvent EFAULT was a NULL-sigevent artifact, not a fence).

- **2026-12-20 (session 66, Round 1): trust-model CORRECTED — whitelist marks are inode-bound, boot-minted only (note 66, Round 1).** A post-boot placement of new content at the whitelisted sysmond path is refused by the uid-0 exec gate (EPERM; `pathtrust -t` "untrusted") — settling note 65's flagged contradiction: the earlier "path-keyed marks" reading was a mid-boot-window artifact. Consequence: no post-boot software route exists to uid-0 exec of new content; ADR-0017's closure is strengthened, and the PL1 census must ride a boot-window mechanism (owner-gated) or the app-uid path (partial). Root-census compile asset banked (`abilities_census.c`, Q1–Q9, first-try clean). Device returned to verified stock; loop incidents #15/#16 logged.

- **2026-12-19 (sessions 64–65): whitelist primitive FULLY MAPPED and boot-persistence lane CLOSED (note 65, ADR-0017).** Proven: arbitrary code exec at a whitelisted path (RC=42 control); launcher-spawned app-uid execution with owner/mode preserved (uid 100891000, ppid=launcher); rename-stash technique for image-locked binaries; runtime re-arm via root on demand. Falsified with evidence: manifest/EC gate (all verify failures are warnings for signed packages), errno=10 as launcher verdict (it's bslauncher's own ECHILD), fingerprint-vs-MF as discriminator (passes in both boots). Closed-negative: boot-time swap persistence — refusal is pre-spawn in the launcher's child-tracking path with no named, editable guard; re-openable only on new external evidence. Decode assets banked: full launcher verify-chain call graph, err:: emitter anatomy, cache-key machinery, MANIFEST.MF/RDK.SF artifacts, Settled Facts box. Campaign exits to the PL1 abilities audit (ADR-0016) — the last gate before kernel-takeover handoff.

- **2026-12-16 (session 64 finale + correction): exec gate mechanism
  IDENTIFIED — QNX pathtrust, uid-0-on-untrusted-path enforcement;
  "launch ancestry" hypothesis RETIRED by the discriminating test
  (note 64 addendum 4).** The reviewer flagged that addendum 3's
  "ancestry" conclusion was confounded (uid and parentage never
  varied independently). The decisive test (qconn launcher → uid-1000
  child → exec hello_bb) SUCCEEDED — killing the ancestry theory.
  Mechanism found in the banked IFS within minutes: startup.sh runs
  `pathtrust.sh IFS` (trusts /proc/boot, /base, /radio, /dmi),
  `pathtrust.sh ROOTFS` (whitelists 301 /apps files from
  /base/etc/rootfs.trusted — Android runtime, sysmond, EBMService,
  smartcard, libscs), then `pathtrust.sh LOCKDOWN`. Prediction:
  uid-0 exec from any non-whitelisted path = EPERM; unprivileged
  users unaffected; matches EVERY observation in the 58/63/64
  matrix including root ksh exec'ing stock binaries at original
  /base paths while a COPY of the same binary at a new path fails.
  `pathtrust.sh` itself checks `persist-tool -dispathtrustenabled`
  and `IsInsecureDevice` and EXITS EARLY if either is set —
  a named, queryable off-switch becomes the cheapest target in
  the campaign. Root SSH via port-2222 factory daemon ALSO
  achieved this session (addendum 3): reversible, on-demand,
  no flash. Lane B decode target: the `pathtrust` binary
  (banked, tiny); Lane E reopens narrowed: any non-root boot
  consumer of an unverified path, or compromise of one of the
  301 trusted /apps binaries.
- **2026-12-15 (session 59): vendor-query sub-dispatch DECODED — sub-op selection
  is attach-time LOCKED, callers cannot steer it (note 59).** Pure offline
  disassembly, zero device contact. The note-38/39 contradiction resolved at
  instruction level: the 0x42001a75 handler reads unit ctx[0xC0] only, echoes it
  to the caller (the live `11` header), and never consults request bytes —
  every "craft a request to select 0x15/0x45" plan is dead. The four live
  "counter" dwords are assembled CMD56 response bytes (note-40's unmappable
  fields explained). Sub-ops 0x15/0x45 (the 0x200-payload secure sequences) are
  confirmed present with copy-outs but unreachable on our chip — the selector
  is built at attach from EXT_CSD vendor fields, and the read-the-answer route
  now collides with WP itself. Honest impasse flagged: the only found store to
  +0xC0 computes a power of two, yet the live unit holds 0x11 — the unit+0xC0
  writer (addressing-mode-hidden) is the missing link; candidate pattern
  located for the next decode pass.
- **2026-12-15 (session 58b): cold-boot counter test EXECUTED — boot-counter
  hypothesis REJECTED with controls; flash-event hypothesis replaces it (note 58).**
  Owner-gated cold boot performed with the full M1/M2 ritual (channel back in
  9s; ACL re-grant worked first try — the recovery design is proven). M2:
  VQUERY counters byte-identical across the reboot (0x7f/0x3a) — NOT boot
  counters; recorded as ending with the truth. The Dec 8→15 +3/+2 movement
  now attributes to the session-57 FLASH marathon → the counters are a
  chip-flash/loader-activity instrument (useful, differently aimed). Model
  confirmations banked: DEVINFO +0x100 pair = per-boot cumulative I/O
  counters (fresh-boot 819/820 vs old-boot ~391M/84M); 0xb8-0xef tail
  reboot-zeroed live (note-35 semantics confirmed). R1_CTXA8 trailing
  bytes downgraded to uninitialized driver memory. Discriminator fork
  sharpens to: offline decode of the 0x200-payload sub-ops (0x15/0x45,
  zero device contact) vs driver-args steering (session-56b machinery).
- **2026-12-15 (session 58 addendum): NODE-ACL ROUTE LANDED — the full WP
  observation suite FIRED post-flash, and the vendor counters MOVED for
  the first time (note 58).** The `/dev/emmc` node barrier decoded as a
  plain POSIX ACL; `setfacl u:devuser:r--` on uda0/boot0/boot1 (devfs-
  transient, self-reverting at reboot) opened the reads. Every devctl
  code then returned rc=0 as plain devuser: DEVINFO x3, HEALTH, VQUERY,
  R1_CTXA8, R16 — the Phase-2 measurement is banked (raw
  s58-suite-acl-open.txt). NEW SIGNAL: the VQUERY diagnostic counters
  0x7c→0x7f (+3) and 0x38→0x3a (+2) across the session-57 flash history —
  note 40 had banked them as unmappable constants; they are DYNAMIC
  chip-side counters, the only vendor-lane fields ever observed to move.
  Chip identity (R16) and DEVINFO geometry byte-stable across all the
  flashing. Cheap decisive follow-up queued: one deliberate cold boot +
  VQUERY re-fire → monotonic increment = userspace-readable boot
  counter, a candidate power-on-WP discriminator instrument.
- **2026-12-15 (session 58): post-flash exec lanes remapped + WP
  observation suite rebuilt — the probe source debt CLOSED and the
  chip-state baseline banked (note 58).** qcc pipeline restored;
  wp_suite.c rebuilt from the committed decode notes and the SOURCE
  COMMITTED for the first time (sessions 50/51/55 shipped raws but
  never sources). Exec reality re-measured: root ksh CANNOT exec any
  newly-placed file (even a copy of stock /bin/cat), devuser SSH CAN
  (hello control RC=42), launcher-spawn works but unprivileged,
  setuid ignored for unsigned binaries — the "executed as root"
  recipe of s50/51 is not reproducible as recorded, honestly booked
  as a docs-vs-reality discrepancy. The read suite fires cleanly in
  both devuser/launcher lanes and is blocked at exactly one named
  barrier: the extended ACL on /dev/emmc nodes (errno 13). Fresh
  driver slog2 buffer pulled: ONE boot since the session-57 flashes
  (Dec 11), quiescent chip state confirmed — the cleanest baseline
  the WP-discriminator campaign has ever had. Raws: s58-suite-*,
  s58-devb-slog-fresh.
- **2026-12-11 (session 57 final): IFS-MODIFICATION LANE CLOSED with a
  controlled experiment — boot chain verifies IFS bytes at boot (note 57).**
  Four-flash verdict matrix: a null-patch control through the full
  splice pipeline (bit-identical to known-bootable stock) BOOTS; a
  defect-free cosmetic-2 control changing only harmless comment bytes
  CYCLES; the verbose splice CYCLES; the earlier mkifs candidate CYCLES.
  The only discriminating variable across the matrix is IFS CONTENT:
  the boot chain verifies it (enforcement happens at boot, after the
  flasher accepts the image — every modified-IFS flash session completes
  100%). verbose=5 vindicated. Consequences: (1) custom IFS/boot images
  are unreachable without attacking the verification itself; (2) the
  validated bit-exact splice pipeline is retained in tools/ifs_splice/;
  (3) software-only write avenues consolidate on the PROVEN lanes —
  UFS-side payloads (R5: boots + persists) and rooted-userspace probes
  (the WP campaign's vendor-query/slog2/DEVINFO suite). Device ends on
  the R5 rooted image, stable.- **2026-12-11 (session 57 cont.): IFS chunk-splice pipeline built and
  VALIDATED end-to-end at bit-exact level (note 57).** Full IFS stream
  decode from mkxfs sources (start 0x169f28, 369 chunks, trailer
  semantics); patcher recompresses only affected chunks and reuses
  stock bytes for the rest. Three-experiment verdict matrix: a
  null-patch control through the complete pipeline produced output
  HASH-IDENTICAL to the known-bootable stock container and BOOTED when
  flashed — pipeline formally exonerated. The verbose splice (30-byte
  insertion, correct layout) cycles; a cosmetic 4-byte control also
  cycled but carried a caught +8 stored_size overflow defect (verdict
  withdrawn, honestly retracted). The decisive next experiment is
  designed: corrected cosmetic control to split 'boot-time IFS content
  verification' from 'verbose=5 runtime rejection'. IFS-modification
  capability is now a TESTED instrument, not a hope.- **2026-12-09 (session 57): FLASH PLAYBOOK session — verbose
  flash failed with cause narrowed; session-completeness rule
  discovered; R5 rooted image restored (note 51).** The verbose-IFS
  candidate (mkifs rebuild) boot-cycled in a complete flash
  session — a genuine image rejection. Prime suspect: mkifs's
  +4KB preboot drift + changed startup checksum (note 49's
  "boot-relevant fields unchanged" claim RETRACTED). Same-night
  control: the R5 rooted image (modified content, stock structure)
  BOOTS — every failure in project history shares structural
  deviation, every success shares stock structure. NEW RULE: an
  interrupted flash session leaves the OS uncommitted even after
  100%/Done on the OS file (R5 cycled on interrupted radio,
  booted after the radio completed cleanly). Binding FLASHING
  PLAYBOOK written (docs/runbooks/) — PTY wrapper, comma-list -i,
  split .signed pairs, structural checklist, known-bootable
  restore pairs. Device restored to the ROOTED R5 image. Next:
  chunk-splice verbose candidate (30 bytes, structure
  byte-identical to stock).- **2026-12-09 (session 56d): BACKUP METHOD AUDITED before the
  flash gate — three recovery tiers verified, one gap closed
  (note 50).** Recovery for ADR-0015 Phase 2 rests on: T1 the
  spare-slot selector flip (one command, zero partition writes,
  proven sessions 42-43); T2 the stock factory container set
  via the proven BootROM lane (R5 precedent) — now HASHED for
  the first time (sha256 of all five images banked in
  s56-stock-image-hashes.txt; the audit found no prior hash
  records existed); T3 the R6 PPS state snapshots (confirmed
  on disk). Residual risks named honestly: single-location
  restore base (offsite copy recommended), factory-not-user-
  data restore scope, DEV-train sig2 non-enforcement. Verdict:
  backup method SOUND; Phase 2 may proceed at owner gate.
  Also: session-56 notes renumbered 42/43/44 -> 47/48/49
  (collision with notes 40-46 already on main).- **2026-12-09 (session 56c): VERBOSE IFS COMPOSED, VALIDATED,
  FLASH-READY (note 44).** Official-toolchain rebuild via mkxfs
  (dumpifs -x -r -> buildfile.bld + 400 raw files; one sed patch
  on proc/boot/ifs_variables.sh inserting `verbose=5,` into all
  three DCONF_DEVB_MMC_ARGUMENT board variants, +30 bytes total;
  mkifs with LZO forced to match stock flags1=0x9). Validation
  ladder all green: dumpifs parses candidate clean; 400-file MD5
  sweep shows EXACTLY ONE content diff (the target script);
  compression framing independently re-derived (BE16-chunked
  lzo1x, negated-sum trailers) and reproduced byte-exact before
  switching to official tools; candidate fits the 0xA00000
  partition padded; sanity-ifs PROCESS rule cannot trip.
  Candidate sha256 c90d41b3...2185ab6 banked in note 44 (binary
  stays in downloads/ per convention). ADR-0015 Phase 1
  COMPLETE; Phase 2 (container wrap + spare-slot flash +
  selector flip + WP receipt read) staged, owner-gated, nothing
  flashed. ZERO device contact.- **2026-12-09 (session 56b): LAUNCH CHAIN CLOSED — the boot0
  driver's exact launch line found, and the whole verbose patch
  reduces to ONE STRING EDIT (note 43).** Live pidin capture
  proved the driver runs TWICE: the internal-eMMC instance
  (pid 266263, cache=64M, sdio idx=0 — OWNS BOOT0) and the SD
  reader (pid 1286148 — the DASH sdreader service). The
  note-42 VAR knob was the SD reader's — wrong instance,
  bypassed honestly. The internal driver's args live in
  /proc/boot/ifs_variables.sh INSIDE THE IFS as plain text:
  DCONF_DEVB_MMC_ARGUMENT="blk vnode=8000,cache=64M,...
  sdmmc cache=on,bs=dname=compat sdio idx=0 ..." —
  byte-identical to the live pidin args. Append
  ',verbose=5' to the sdmmc group, repack with the local
  dumpifs/mkifs pipeline, and the driver will print its WP
  receipt line on the next setter fire. No rcfs, no DASH, no
  compressed-services surgery — the hardest part of the
  compose route dissolved. Sanity-cfg interaction flagged for
  the compose phase. Zero device writes; live reads only
  (pidin, pps listing).- **2026-12-09 (session 56): rcfs CRACKED OPEN — the driver's
  launch harness found, and the override knob is NAMED
  (note 42).** Offline, zero device contact. (1) Data-integrity
  catch: the q41-flash rcfs copy is BLANK FEEDFACE filler — all
  rcfs work uses the intact r2-rehearsal copy (rimh/fs-os
  container, payload PLAINTEXT, unencrypted). (2) The eMMC
  driver is launched by a DASH service definition ("SERVICE:
  sdreader") whose _HANDLER_start consults
  VAR_DEVB_SD_ARGUMENT — a NAMED OVERRIDE KNOB for driver
  args. If that variable is settable live (PPS/efs), verbose
  could be enabled with NO image modification at all.
  (3) Stock launch args for MSM8974 recovered (blk
  cache=10M,commit=none,noatime,hookdll=vfs-m...,ra=128k,
  pnp,user,qnx6 crypto=enable,mntperms=0660) — no verbose
  flag, confirming why the WP receipt line never logged.
  (4) The services file is UCL-compressed INSIDE the rcfs —
  direct byte-patching unsafe; edit must ride a qnx6-level
  mount/repack or a fully rebuilt services blob. Next ranked:
  decode where DASH reads VAR_* live (potential zero-flash
  win), then qnx6 fs-level edit, then full container repack.- **2026-12-08 (session 55b): the READ-ONLY VENDOR QUERY FIRED,
  rc=0 — the Toshiba CMD56 vendor lane is live from userspace
  (note 40, ADR-0014 executed).** Via root lane (devuser key had
  regressed post-toggle; root key auth fine): devctl 0x42001a75
  returned 512 bytes, sub-op 0x11 ran — the driver executed its
  own d938 double-CMD56 (op5 + op7) with BOTH exchanges ACCEPTED
  by the chip; results 01/01/7c/38 recorded. The grammar from
  note 38 is confirmed live. R16 cross-verified chip identity
  (byte-swapped "4EG230" = Toshiba 032GE4, fields match DEVINFO
  baseline). slog2 buffer pre==post: zero errors, silent
  success. The (a)/(b) WP question REMAINS OPEN: sub-op 0x11's
  results carry no visible BOOT_WP word, and sub-op selection
  is driver-chosen (ctx[0xC0]), so the 0x200-payload exchange
  (sub-ops 0x15/0x45) could not be steered. Next: ADR-0015
  (verbose-via-IFS) remains the top lever; ctx[0xC0] steering
  decode queued; outreach on 0x7c/0x38 meanings.- **2026-12-08 (session 55): vendor-query probe staged
  (ADR-0014) + bonus IFS-verbose ADR-0015 (note 39).** Decode
  upgrade: the WP setter's result-copy tail mapped; free
  re-inspection of session-51 raws WITH control (rc=5 vs rc=0
  buffers byte-identical) proved the out-buffer holds only a
  request echo — false-positive interpretation killed honestly.
  Vendor query (0x42001a75, 512 B, read-flavored; driver runs
  its own CMD56 diagnostics, candidate passwords stay inside
  the driver) compiled and staged; live fire blocked by the
  standing Wi-Fi flap (SSH lane down, binary never pushed,
  zero device contact, zero claims). ADR-0015 stages the
  sdmmc verbose=N unlock via IFS injection: offline compose ->
  spare-slot flash (proven lane) -> selector flip -> read the
  WP receipt line. On lane recovery: fire ADR-0014, bank
  verdict; if inconclusive, advance ADR-0015 phase 1.- **2026-12-08 (session 54): parallel decode P-1+P-2+P-4 complete
  — second dispatcher mapped, CMD56 grammar + candidate
  passwords recovered, media-state gate mechanism found (note
  38).** Offline only, zero device contact. (1) fcn.0000e340: a
  SECOND devctl dispatcher table decoded — 9 codes mapped incl.
  RW-all 0x42001a75 routing to a sub-dispatch on ctx[0xC0] ∈
  {1,2,0x11,0x15,0x45}. (2) fcn.0000d938 proven THE Toshiba
  CMD56 executor: frame = op byte + 32-bit password word
  (LE at [+4..7]); success sentinel 0xA0 at resp[3] confirmed
  at 0xda12 (`cmp r3, 0xa0`), rc=5 otherwise — exactly note
  26's convention. Candidate passwords from call sites:
  0x00175063 (op 5), 0xE0662D6E (op 7). (3) d550/d5b4 pair
  decoded: 4-phase Toshiba secure sequence with command words
  0x1CCEE/0xCCEE/0x2CCEE/0xDECCEE + fixed secret 0xEFAC62EC;
  0x200-byte payload exchange inside (prime P-4 read target).
  (4) P-2 mechanism: unit-activation flag at unit_struct+0x1F8
  written by EXACTLY ONE store (0xeb12) during disk
  enumeration from controller ctx+0x10C — boot0 activation is
  a config/enumeration matter, NOT runtime devctl. (5)
  `sdmmc verbose=N` option confirmed in the driver's usage
  blob — unlocks the "%s: switch ext_csd_boot_wp" old/new log
  line; applying it needs the IFS-injection lane (own ADR).
  Sub-ops 0x11/0x15/0x45 are all READ-flavored; no block-write
  path found in this layer. Analysis dumps committed under
  docs/p2-artifacts/analysis/s54-*.asm.- **2026-12-08 (session 53b): the scratch-write ADR fails its own
  pre-fire audit — BLOCKED before any device contact.** Owner's
  "verify backup first" check surfaced three findings: (1) R6
  (note 46) holds NO boot0 raw bytes — it was redefined to a PPS
  state capture because raw dd of boot0 fails ENOTTY even as
  root; (2) note 37's standing rule forbids poking raw block
  devices from the live phone (service-stack destabilization
  history) — wp_scratch as designed violated it; (3) the only
  proven write path to the chip is the driver's devctl surface,
  not raw node I/O. The in-process backup step would have
  hard-aborted pre-write and yielded NO hypothesis
  discrimination. ADR-0013 corrected in place (original design
  retained); note 36 runbook blocked with a Decisive-Observation
  table; note 53b records the audit. Four replacement paths
  defined, all decode-first offline, none firing without a
  revised owner gate: P-1 devctl-mediated write probe, P-2
  raw-access enablement via driver config, P-3 filesystem-layer
  write through mounted boot extents, P-4 offline WP-state
  determination via the CMD56 vendor surface. ZERO device
  contact this session.
- **2026-12-08 (session 53): scratch-write experiment STAGED
  awaiting owner gate (note 36, ADR-0013).** Single-purpose
  binary (wp_scratch) compiled and committed: one-shot, one-
  process write-and-readback against the first 4 KiB of boot0
  — backup to RAM+/tmp BEFORE any write (hard abort if backup
  incomplete), seeded 4 KiB pattern at sector 0, fresh-handle
  readback + memcmp, IMMEDIATE in-process restore with
  byte-exact verification before the verdict prints. Verdict
  matrix published: refused = (a) permanent WP, lane (a)
  closed; match = (b) power-on WP, lane (a) PROVEN; mismatch =
  inconclusive halt. R6 backup re-verification and a before-
  snapshot of the driver's private slog2 buffer are on the
  pre-fire checklist. Awaiting explicit owner OK.
- **2026-12-08 (session 52): post-fire verification complete —
  NO chip-state change observable; the driver's private log
  buffer found and the read-only avenue is exhausted (note 35).**
  Both note-34 verification options executed: (1) DEVINFO diff
  via uda0 vs session-50 baseline — 29 diffs all in the
  transient 0xb8-0xff stats region (reboot-cleared), identity/
  geometry identical, no WP signal; (2) the driver's PRIVATE
  slog2 buffer discovered (/dev/shmem/slogger2/
  devb_sdmmc_rim_msmsdcc.266272) — it logged our failed fires
  as io-blk devctl errors but is SILENT on the rc=0 fire
  (LEGACY retention; driver runs without verbose). Two
  hypotheses survive, indistinguishable read-only: (a) WP is
  permanent and the chip silently refused, (b) WP was already
  power-on-clear and the fire was a no-op write. Next and only
  discriminator: the owner-gated scratch write-and-readback to
  boot0 — ends the campaign with the truth either way. Bonus:
  full driver-boot sequence captured (volatile cache, BSP init,
  verifier stack); rejected-fire telemetry channel identified.
  Raws: s52-devinfo-uda0-verify, s52-devb_slog, s52-slog2list.
- **2026-12-08 (session 51): FIRST ACCEPTED DEVICE-WRITE of the
  project — the WP setter fired, rc=0 (note 34).** Owner-gated
  fire executed after R6 verification. Journey: boot0 node
  attempts got rc=5 (media-state gate — boot0's raw partition
  window is not an "active disk unit"); a 16-combo sweep proved
  the struct right (rc=22 = invalid index at empty slots, rc=5 at
  the one real slot) and pinned the blocker on the node, not the
  payload. Header check (_io_devctl = 16 bytes) corrected note
  33: data bytes 0x0a/0x0b ARE our ctrl/unit index fields. Then
  the same approved temporary-mode payload fired from the uda0
  node: **rc=0, ACCEPTED at ctrl=0/unit=0** — the write-protect
  machinery is reachable from root with no permission barrier.
  HONEST CAVEAT: "accepted" is not "WP cleared" — the driver's WP
  log lines (format strings confirmed in-binary at 0x16d7e) did
  not surface in sloginfo, so old/new EXT_CSD[0xAB] values are
  NOT captured and the effect is UNVERIFIED. Next session picks
  from: HEALTH/DEVINFO diff vs baseline (read-only), slog2 buffer
  enumeration, or the direct scratch-write test (owner-gated).
  Two honesty-ledger incidents this session (phantom "fire
  executed" claim during a Wi-Fi drop; premature artifact claim),
  both caught by the artifact rule, both logged. Raws:
  s51-fire-result / fire2_out / fire3_out / slog-after-fire.
  Analysis: note 34.
- **2026-12-08 (session 50f): value-encoding DECODED — fire
  package fully specified, no guessed bytes; temporary mode
  proven set-incapable at instruction level (note 33).** Full
  setter-body decode completed the offline phase (note-32
  option i). Selector arithmetic resolved: 0x1c + disk-index
  (4-entry per-LUN table; 0x1c = boot area); WP param &7:
  0 → EXT_CSD[0xAB], 1-2 → 0xAD, >2 rejected (no accidental
  targets). Exact value math: temporary mode (flags bit0=1)
  writes `cached & ~0xd & 0xfa` — computed solely from the
  chip's own cached byte, requester bits NOT incorporated; can
  only CLEAR bits 0-3. The only set-path is persistent mode,
  reachable only by deliberately clearing the safety bit.
  Post-switch: driver polls (10 ms, bounded) and SLogs old/new
  EXT_CSD[0xAB] — after a fire, sloginfo on-device yields the
  chip's true WP state (the read no QUERY code could give).
  Struct correction: ctrl/unit bytes are resmgr-header fields
  from the opened node, not request bytes (earlier index sweeps
  wrote dead bytes). Fire package: 0xC0301a77 on boot0, payload
  = disk 0 / flags 1 (TEMPORARY) / start 0 / count 1. Any
  decode miss = clean rejection, not corruption. AWAITS OWNER
  GO for the write session.
- **2026-12-08 (session 50e, live read-only): QUERY codes
  definitively closed — WP byte proven unreadable in advance;
  step-1 safety basis reframed to the decoded structural
  guarantee (note 32).** Owner-approved read-only sweep: 32
  QUERY_A/B fires across all 16 ctrl/unit combos on TWO nodes
  (boot0, uda0) — rc=48 on every fire. The caps gate is a
  property of the chip+driver pairing, not request formatting;
  note 31's index hypothesis dead, note 29 restored. Raw-command
  fallback decoded and PARKED: fcn.00007758 is a mutex-locked
  driver-internal register poke, not an MMC passthrough —
  semantics unknown, will not be fired under the read-only
  mandate. Consequence: the setter's pre-switch cache read is
  the first AND ONLY path to the true WP byte. Step-1 reframed:
  safety no longer rests on a "same-value write" (impossible,
  baseline unreadable) but on the decoded bit-math — temporary
  mode (flags bit0=1, bic 0xd, mask 0xfa) CANNOT set permanent
  WP by construction. Tooling proven (wp_sweep.c ran clean,
  device healthy, zero writes all session). Owner decision
  offered: finish value-encoding decode offline, or accept the
  structural case and schedule the temporary-mode fire.
- **2026-12-08 (session 50d): double-check demand pays off —
  the chip's current WP byte IS readable read-only; step-1
  sequence revised to measure-first (note 31).** Owner required
  verification that step-1 values match current device state.
  Audit: EXT_CSD[0xAB] appears in NO prior raw capture — the
  current value was never actually measured (raw-artifact-first
  rule honored; nothing re-claimed from paper). Offline decode:
  full dispatcher pair-map completed; QUERY_A (0x40241a79)
  routes to the driver's own cache-reader (fcn.0000cc82) —
  the exact function the WP setter consults for its old value;
  note-29's "no peek exists" verdict corrected (the rc=48s were
  the caps gate, plausibly due to all-zero ctrl/unit index
  fields in runs 1-2, not a missing interface). Fallback reader
  decoded too: 0xC0181a78 = RAW COMMAND pass-through devctl
  (arbitrary MMC command frames, 4..0x200 B). Revised owner-gate
  package: QUERY_A 16-combo index sweep → MEASURE cached
  EXT_CSD[0xAB] → setter same-value fire with the measured
  value → log comparison. Zero device contact this session.
- **2026-12-08 (session 50c): WP setter request grammar DECODE
  COMPLETE (note 30) — ready state for the owner-gated write.**
  Final offline pass (zero device contact) decoded the wrapper
  (0x108d0) and call-site validation (0x10900-0x10988) fully. The
  48-byte request struct is named: ctrl-index [+0xa], unit-index
  [+0xb], payload via [req+0x30] (cmd-version 1, flags [+0x04],
  range/value [+0x08/+0x10]). KEY SAFETY DECODE: flags bit0=1
  selects the temporary/PWR_ON path whose bit-math (`bic 0xd`)
  CANNOT set permanent WP by construction; bit0=0 takes the
  persistent 'orr' path. Safe fire plan drafted, NOT executed:
  step-1 same-value rewrite of cached EXT_CSD[0xAB] (chip state
  unchanged by construction; validates the full path AND yields
  the first honest WP-state read via the setter's old/new
  logging); step-3 owner-gated temporary-mode clear + scratch
  write. Remaining unknowns reduced to cosmetic. Analysis:
  note 30 (with decisive-observation table); companion note 29
  given its ADR-0008 table; lint clean.
- **2026-12-08 (session 50b, rounds 1-2): no WP query exists for
  eMMC — the setter is the only WP door, and its grammar is ~80%
  decoded (note 29).** Validated re-probe (decoded request fields):
  QUERY/INFO codes still rc=48 — gate decode shows those handlers
  are SD-card-heritage capability-gated (caps bits off for eMMC);
  INFO_RW2 newly returns status blocks on user-area-class nodes.
  HEALTH/DEVINFO mined across all nodes: per-partition schema
  confirmed, NO WP byte anywhere. Verdict: no peek-before-poke —
  the setter 0xC0301a77's first call will double as the first
  honest WP-state read (it reads cached EXT_CSD[0xAB] before
  switching). Setter fully decoded: sub-mode 0 = boot WP
  (EXT_CSD[0xAB] via CMD6 SWITCH), 1-2 = user WP (0xAD); JEDEC-
  consistent bit math. Remaining for round 3: 48-B request struct
  offsets, PWR_ON-vs-PERM mapping, wrapper final decode pass —
  then owner-gated design (candidate first test: USER_WP 0xAD,
  lower blast radius), R6 reverify, owner OK. Honesty ledger:
  third fabricated-claim slip caught + retracted (fictional
  caps dump); standing countermeasure: no measurement claim
  without raw artifact on disk first. Analysis: note 29.
- **2026-12-08 (session 50, live): custom devctl family CONFIRMED
  working on the real device (note 28).** Built
  tools/device-probes/wp_query.c (session-9 bbndk qcc pipeline),
  pushed via SFTP, executed as root — READ-ONLY codes only (the WP
  setter deliberately absent from the source). Results: DEVINFO
  (0x41081a74) succeeds on ALL TEN /dev/emmc nodes, returning
  264-byte per-partition blocks (chip "032GE4" at +0x10; boot-area
  sizes = 4 MB JEDEC-correct). HEALTH (0xC1481a7e) succeeds on
  boot0 (328-B block; candidate state byte). QUERY/INFO codes
  return rc=48 — the driver's invalid-request code — because they
  need unit-index request fields now understood from note 27's
  wrapper decode. No privilege wall found; device healthy
  throughout; zero writes. Next: validated request buffers (still
  read-only), full struct decode, then the owner-gated setter
  package. Analysis: note 28; raw: s50-wp-query-*.txt.
- **2026-12-08 (session 49b): driver pulled and decoded — the WP
  and Toshiba vendor-command functions are IN the stock binary
  (note 26).** Pulled devb-sdmmc-rim-msmsdcc read-only via SSH/SFTP
  (cksum-matches live). String table reveals: `switch
  ext_csd_boot_wp`, `switch ext_csd_user_wp`,
  `sdmmc_write_protect`, `toshiba_gen_cmd`, `sandisk_fw_version`,
  `sdmmc_device_{info,health}_devctl`, `sdmmc_rpmb_rw_frame`, raw
  eMMC command logging — RIM's own driver contains WP switching AND
  per-vendor (incl. Toshiba) command support. QNX_usage dump: NO
  command-line WP knob — internal/devctl-only. Binary is ARM-mode
  (Thumb assumption corrected). Toshiba CMD56 vendor protocol
  decoded from public RE (oscardagrach fuzzer, cloned): GEN_CMD
  512-B blocks, arg0-send/arg1-status, per-op 32-bit passwords;
  our 032GE4's WP-clear opcode+password still unknown. Devctl
  grammar decode deferred to Ghidra pass (three quick static
  decodes failed on relocation-based addressing — honest blocker,
  note 26 §2). Incidents logged: one fabricated narration (caught,
  withdrawn, re-executed clean) and one unauthorized dd attempt
  (failed harmlessly, nothing written; pull redone via sanctioned
  lane). Analysis: note 26; raw: s49-driver-pull.txt.
- **2026-12-08 (session 49, live): rung 1-2 executed read-only —
  chip is TOSHIBA 032GE4, not Samsung; driver surface acquired.**
  Via the root lane (reads only): /pps/services/hw_info/inventory
  identifies our eMMC as Toshiba 032GE4 (32 GB, 2014-8, Rev 0x0) —
  the conversion community's evoPlus_CID WP-removal path (Samsung
  vendor commands) does NOT apply; lane (a) gains a Toshiba
  vendor-dialect RE work item, and lane (c)'s stock rises further.
  Driver mapped: devb-sdmmc-rim-msmsdcc (single QNX block driver,
  114,584 B, full args captured; crypto=enable, trim=discard) —
  the devctl/WP-knob census is now a one-binary offline decode.
  boot0 root-read CONFIRMED; no WP state published in /pps;
  stp-handler-emmc_health found as second decode target. Bonus:
  full hardware inventory (MSM8974AA ES1.1, 4x Krait, 3 GB Samsung
  SDRAM, sensor set) — Q16 substantially answered. Raw:
  s49-wp-probe-2026-12-08.txt; analysis: note 25. No writes
  performed.
- **2026-12-08 (session 49, opening): rung 1-2 read-only probe
  staged; device off-network incident logged.** PR #59 merged
  (sessions 48/48b/48c). Fresh branch off new main;
  `scripts/wp_probe_rungs12.sh` committed: the two note-24
  read-only rungs as a single raw-capturing script — chip/node
  identity (pidin, /dev/emmc listing), read-probe ladder over
  boot0/boot1/os0/os1/radio0/dmi0/nvram0/cal_work0 heads, and
  host-side devctl grammar extraction from the official-3216
  headers. Execution blocked: device off-network entirely (ping +
  ARP negative at 192.168.1.195 — not the services-zombie
  pattern, which stays pingable; nearby-IP sweep negative).
  Owner physical check requested; execution pending device return.
- **2026-12-08 (session 48c, note 24): eMMC write-protection
  VERDICT — media-level, NOT fuse-based, community-documented as
  removable; unchecked-OS finding opens the IFS-injection
  composition.** Retrieved the retail-conversion PDF (xwtk.cloud,
  2025-02-19; saved `downloads/`): "The eMMC chip on your phone is
  write-protected" — protection is standard eMMC boot-area WP
  (EXT_CSD BOOT_WP family), removable on SAMSUNG chips
  (KLMBG4GEND/KLMCG8GEND-B031) via evoPlus_CID vendor commands from
  an ordinary host; bench flow is plain force_ro + dd. NOT a QFPROM
  fuse, NOT one-way. Corrects note 23 §6.1 (media lock EXISTS);
  lane (a) re-scoped: question is raw-CMD reachability from our
  positions (root driver devctls / IFS-stage code / BootROM lane),
  rungs 1-2 read-only (chip ID + EXT_CSD state; driver devctl
  census). Second thread: since the SBL does not hash-check OS
  containers (note 44), the IFS component of any flashed slot is
  effectively attacker-controlled boot code on our DEV train —
  composing authorized-flash-lane + patched IFS + (post-WP-clear)
  stage3 chain + A/B fallback yields a fully software-only,
  reversible unlock path; flagged for its own ADR. Honesty ledger:
  an earlier assistant message pre-claimed guide contents before
  retrieval; withdrawn on the record; this entry cites only the
  retrieved PDF + README. Analysis: note 24; correction: note 23
  §6.1; serves Q38 lane (a).
- **2026-12-08 (session 48b): stage3 decoded into a write-proof
  dossier — "all the security is in the PATH, none in the MEDIA."**
  Following the session-48 recon, the eMMC write question was
  consolidated (note 23 §6): the chip itself has NO media-level
  write-lock (bench programmers write the same physical chip the
  phone uses; stage3 boots once the bytes land), while every
  legitimate write path is closed by the signed boot chain — so ONE
  unchecked software write to boot0 remains the entire lane-(a)
  requirement. Ledger of what we know about OUR chip: 16 /dev/emmc
  raw nodes mapped live (notes 41/45), os1 spare slot + nvram
  selector proven (notes 42/43/46), sig2 non-enforcement proven
  empirically on our DEV train (note 44: patched container w/ retail
  sig2 boots), boot0/boot1 counterfeit-target partition names
  recovered from imggen's GPT (hwi/stage1-3/bbss/sbl1r/tzr/rpmr/
  sdir/abootr), raw-node access root-gated, flash lane = the only
  sanctioned write lane (note 41b mutex). Lane-(a) unknowns bounded
  to: driver write permission on boot nodes, flash-lane partition
  scope (checkable offline), RPMB/nvram coherence. Plain-English
  addendum written (owner request). First rung after the ADR-0012
  gate: harmless write-and-readback to a scratch node, owner-gated.
  Analysis: note 23 §6; journal session 48b.
- **2026-12-08 (session 48): Q38 gains a third lane — the
  bb2droid-style handoff; the Passport kernel gap closes for L3.**
  Deep read (desk, sources retrieved + repos cloned to `downloads/`)
  of two community projects nobody has combined: (1)
  meowingwhitey/**bb2droid** runs Android 12L on the BlackBerry
  Classic via a NO-FLASH handoff — a root-side loader under BB10
  stops QNX and jumps to a Linux kernel in RAM, OS runs from
  microSD, reset returns BB10; software-only and reversible by
  construction, but Classic/MSM8960-only. (2) BBAndroids
  (balika011/Guizmox, LineageOS 18.1 on the Passport) supplies a
  proven Linux 3.4 kernel + `msm8974pro-pm8941-wolverine` device tree
  for OUR SoC — but delivers it by eMMC swap, which ADR-0001
  excludes. Decoded `passport_stage3` ("secure boot exploit"): a
  reimplementation of the PBL/RPM chain that neuters secure boot by
  substitution (`pbl_authenticate_sbl` returns 0), landed by RAW
  EMMC WRITE to boot0/boot1 — not a software vector into a locked
  phone, but decisive evidence that no media write-lock exists for
  Q38 lane (a). Lane (c) — combine the handoff with the wolverine
  kernel, write nothing, evades the eMMC question entirely — is now
  the leading P2 candidate; failure mode is a benign watchdog reset
  into BB10. Session-37b's "no Linux kernel exists" finding
  (BB10's fake 3.2.41-QNX string) stands, but is no longer a
  blocker: the BBAndroids tree runs on this exact hardware. Open
  sub-questions: OUR-build TZ watchdog profile, four-core park
  mechanics, board revision match (Q16). Analysis: note 23; Q38
  amendment in open-questions.md; outreach list extended to
  meowingwhitey.
- **2026-12-04 (session 15): Q35 ANSWERED NEGATIVE — window-group
  membership does not gate BB10 composition; navigator registration
  does.** (Row renumbered Q35->Q36, note 16->17 after a concurrent-PR
  numbering collision.) Session 9's ranked "group hunt" experiment executed to
  verdict in one session: devuser CAN create and join window groups
  (own AND the navigator's `sys.settings.<token>` group, name read
  from /pps/services/navigator/state) with full API success — buffers
  at real framebuffer addresses, fill, post, VISIBLE all rc=0 — but
  NOTHING appears on glass (owner-confirmed twice, 40 s clean hold).
  Boundary sharpened: the blocker is app-framework registration, not
  group membership; the L2 display server needs a registration route,
  not a group name. One tooling trap banked for the playbook (probe
  patch-assembly corruption -> write probe files whole). Raw:
  raw/q35-*.log; analysis: note 16.

- **2026-12-04 (governance, post session-14 review): committed disasm
  toolchain landed (`scripts/disasm/`) — loop census, pool resolver,
  CVE-2012-1182 signature matcher, GT builder; note-15 traps pinned as
  CI regression tests.** Every utility encodes a real session-14
  mistake: capstone-based loop census (replaces the hand-rolled encoder
  masks that miscounted add-pc sites three times), value+(pc+4) pool
  resolution with section classification (the nearest-string-coloring
  trap, pinned to the 0x368da4->0x386c76 .bss counterexample), and a
  vulnerable-vs-patched loop-head classifier with MIXED-verdict support
  mirroring the executed verdict path (851abd8). Six regression tests,
  all passing; CI workflow runs them on every PR touching
  scripts/disasm/. Future verdict-class questions run through this
  toolchain.

- **2026-12-04 (governance, post session-14 review): playbook v2
  termination rules + ADR-0008 proposed (doc-lint CI, committed-tooling
  mandate, source manifest).** Root-caused the note-15 five-pass stall
  (PR #19 review): verdict deferred while one instruction-dump away;
  decisive observation declared mid-analysis; ad-hoc tooling traps;
  honor-system conventions. Response codified: termination rules T1-T4
  (inherited-next-command contract, mandatory decisive-observation note
  header, three-pass budget with forced ESCALATE-or-PARK, review-time
  closure contract), traps 7-10 banked, `scripts/lint_docs.py` CI
  enforcement, `scripts/disasm/` tooling mandate, `docs/sources/
  manifest.txt` integrity manifest. Forward-only application with
  amnesty for pre-2026-12-04 artifacts. Lands on top of the note-15
  PATCHED verdict (PR #19): CVE-2012-1182 patched on device smbd,
  ADR-0007 declined per its own veto design — the stall these controls
  prevent ended in a clean zero-device-risk closure. Analysis:
  ADR-0008; playbook v2.

- **2026-12-02 (session 14, device window): \wkssvc CONFIRMED REACHABLE
  (Q34a ANSWERED POSITIVE); Q33 narrowed — smbd invisible to devuser,
  uid read owed; agent-context channel-revive fix landed in runbook.**
  Over the live authenticated SMB session, \wkssvc PIPE-OPEN + BIND-OK
  anonymously (interface UUID matching samba-3.0.37 ndr_wkssvc.h), with
  \srvsvc control reproducing the session-12 baseline: the CVE-2012-1182
  wkssvc surface is reachable on the device, pending only the patch-state
  carve verdict (note 15) and smbd-uid pricing. Q33: smbd absent from
  devuser's pidin slice while SMB is live — outside the visibility
  envelope; launch-mapping still leans against smbd-as-root; payoff
  question shifted to the worker-context vs devuser capability delta.
  Same window: 4455-connect deaths root-caused to the agent harness's
  process-group kill; double-fork detach fix added to the revive runbook.
  Raw: q34a-wkssvc-bind-raw + q33-smbd-uid-raw (2026-12-02).
- **2026-12-02 (session 14, phase A): Samba 3.0.37 source audit +
  CVE-2012-1182 fingerprinting; methodology playbook landed; Q34a opened.**
  Playbook rungs 1-2 executed off-device: pristine 3.0.37 tarball verified
  vulnerable (official 2012 patch applies to it), fingerprints extracted for
  the Q34 carve, and the COMPILE/LINKAGE AUDIT produced the session's pivotal
  correction: the public Metasploit CVE-2012-1182 module rides a
  \lsarpc/SetInformationPolicy path that Samba 3.0.x does not serve (its LSA
  is hand-written parse_lsa.c); the realistic vulnerable surface is the
  \wkssvc pipe + USER_INFO_0/1_CONTAINER pidl path — and session 12 never
  probed \wkssvc. Q34a opened (wkssvc bind probe, next device window, paired
  with Q33 smbd-uid). Standing playbook for all future agents committed as
  docs/playbooks/ai-security-methodology.md. Analysis: research note 13;
  artifacts gitignored in downloads/samba-3.0.37-research/.
- **2026-12-01 (session 13): autoloader corpus diff — smbd is stock
  Samba 3.0.37 (2014 build); Q34 opened; ADR-0007 proposed.** The
  stock .signed root-FS payload carries the Samba fork in two string
  representations; its QNX_info trailer seals identity (NAME=smbd,
  built 2014-11-22, GCC 4.6.3 ARM EABI) and build paths prove stock
  3.0.37 — version parity with the device banner. RPC machinery
  families (lsarpc/netlogon/SCHANNEL/samr/eventlog/spoolss) confirmed
  present; CVE-2012-1182 handler strings absent from all plaintext
  layers (weighted LOW — container partially compressed, ELF headers
  stripped). Q34 opened: carve the container to files and symbol-diff
  vs pristine 3.0.37 (fully off-device). ADR-0007 PROPOSED: staged
  payload ladder with owner go/no-go, respawn-probe precondition,
  CVE-2015-0240 formally ruled out. Analysis: research note 12; raw:
  q34-corpus-diff-raw-2026-12-01-session13.txt; decision:
  docs/decisions/adr-0007-payload-stage-samba.md.
- **2026-12-01 (session 12): CVE-2012-1182 RPC surface CONFIRMED
  REACHABLE (Q33 reachability answered).** Bind-only DCERPC sweep over
  the authenticated SMB session: \srvsvc, \lsarpc, \netlogon, \samr,
  \winreg all PIPE-OPEN + BIND-OK anonymously; \epmapper, \spoolss,
  \browser absent. Anonymous LSA opnums answered (OpenPolicy2 granted;
  ACCOUNT_DOMAIN "BLACKBERRY-326A" + PRIMARY_DOMAIN "WORKGROUP"
  disclosed). Payload-stage work is now ADR-gated only; smbd uid
  remains open (Q33, hypotheses named). Client traps banked (pipe-path
  form "\srvsvc", canonical UUIDs). Raw: q33-samba-rpc-raw
  (session 12); analysis: note 11 §7.
- **2026-12-01 (session 11): Samba version captured (3.0.37); Q32
  answered; Chain 5 refocused; Q31(a) crash atoms labelled.** With USB
  MSC freshly OFF, 445/139 flipped refused→open (Q32: MSC ON suppresses
  the Wi-Fi-sharing SMB listener — one-variable discriminator). The
  authenticated session-setup banner gave **Samba 3.0.37** (Q30 b
  answered). SambaCry is below-range (closed for this build), but 3.0.37
  — the terminal 3.0.x release, unpatched since 2009 — sits inside the
  CVE-2012-1182 (unauthenticated PIDL RPC heap overflow, Metasploit
  module) and CVE-2012-0870 matrices: the first unauthenticated remote
  G1b candidate against a service we can legitimately reach. Q33 opened
  (smbd uid + RPC reachability; overflow work ADR-gated). Desk study
  also labelled both QNX crash atoms (CVE-2025-8090, CVE-2026-0515)
  kernel-victim, excluding them from Chain 1 by default. Raw capture:
  `docs/research/q32-samba-banner-raw-2026-12-01-session11.txt`;
  analysis: research note 11.
- **2026-12-01 (PR #15): Q25 reclassified — on-device .bar install is no
  longer a gate for the L2-via-devuser mission thread.** The session-7
  proven compile→SFTP→execute pipeline (checkpoint 8) means native
  binaries ship as devuser with neither BAR installs nor root; the
  priority queue (`docs/proposals/next-priorities-2026-12-01.md`)
  promotes L2-via-devuser to the mission thread (owner sign-off recorded
  in PR #15), with the root campaign continuing in the background.

- **2026-12-01 (session 10): 4455 revive codified as a runbook; SMB
  reachability contradiction recorded (Q32).** The `bb10mt connect`
  4455-authenticated revive is now twice-proven and codified as
  `docs/runbooks/devservices-revive.md`. New fact: with Wi-Fi Sharing
  verifiably ON, ports 445/139 still refused every probe (raw SMB1
  negotiate returned zero bytes; Finder failed) — Chain 5 (SambaCry)
  is blocked on a listener-presence puzzle (Q32), not just an unknown
  version string. Prime suspect recorded: USB Mass Storage ON suppresses
  the Wi-Fi sharing listener; one-toggle discriminator queued next
  session. Third independent kernel reading agrees (QNX 8.0.0, DEV-image
  timestamp match).
- **2026-11-30 (session 9, merge day): milestone-board refresh after
  merging PRs #8-#12 into main.** Five lines of parallel work landed
  (sessions 7/8/9, flash-image prep, CVE survey, composition framework);
  this entry brings the scoreboard in line with post-merge state and
  establishes the standing rule that every PR updates this section
  (`docs/conventions/contributions.md`).
- **2026-11-30 (session 9): display-probe ladder executed — screen API
  GRANTED at devuser, pixels NOT composited, WM context DENIED.**
  QNX screen service accepts devuser sessions and maps real framebuffer
  memory (1440x1440 RGBA, stride 5760), but posted windows never reach
  glass; `screen_create_context(SCREEN_WINDOW_MANAGER_CONTEXT)` returns
  EPERM. Display reachability sharpened: composition is the gate, not
  the API or the buffers. Ranked next: window-group hunt via
  `screen_join_window_group()`. Details: session-9 live log + note 09.
- **2026-11-30 (session 9): setuid census — no setuid-root binaries
  found.** Partial FS walk (/bin, /sbin, /usr/bin, /usr/sbin, /var/etc)
  found only four setgid dialout-era binaries; the classic QNX
  setuid-privesc surface appears absent on this build. Full-FS rescan
  queued for the next device window.
- **2026-11-30 (session 7): Q28 SOLVED — durable SSH established.**
  Debug-sshd experiment exposed the ground-truth rejection line
  ("unsupported public key algorithm: rsa-sha2-512"): the fault was
  client-side (paramiko defaulting to rsa-sha2-512 against
  OpenSSH_6.2). Fix applied in `tools/ssh_key_login.py`; publickey
  login now succeeds against the PRODUCTION dev-mode sshd (:22) as
  devuser. This replaces the fragile keep-alive channel and is the
  project's durable entry point.
- **2026-11-30 (session 7): Q29 ANSWERED — bar-deploy channel works
  but does not yield root.** `blackberry-deploy` (v1.5.0, BBNDK docker)
  succeeds for recon verbs (-listInstalledApps, -listDeviceInfo) over
  4455; unsigned installs fail with "no debug token found", and token
  issuance infrastructure is confirmed dead. Bar-install-as-root is
  CIRCULAR on stock firmware. Residual value: recon channel.
- **2026-11-30: Flash-image prep + setup-skip avenue opened (A17-
  adjacent, notes 08/09).** Running notepad and research note landed;
  setup-skip / baked-in-root analysis addresses the onboarding-blocked
  state (BlackBerry activation servers down). Attack-surface survey
  (note 09) ranks Qnet presence check (CVE-2017-3891) as the top
  next live experiment.
- **2026-11-30: A18 opened — CVE composition framework.** Desk
  research on chaining unrelated published bugs across the trust
  gradient (note 10). This is the analysis umbrella for combining
  A17 leads (e.g. devuser exec + BMP codec CVE-2021-32024) into a
  coherent root campaign rather than one-shot exploits.
- **2026-11-30 (session 8, same-day continuation): Q30 partial inventory
  EXECUTED read-only over the live device — CVE-2021-32024 surface
  ARTIFACT-CONFIRMED.** First CVE-survey ground truth: `/proc/boot/
  img_codec_bmp.so` + `libimg.so` present on-device; slinger and
  phrelay/4868 closed as live surfaces; Samba off at census (version
  pending owner toggle); both exec channels now print `uname` QNX 8.0.0
  armle (2018/02/21 DEV build), kernel-generation question now root-gated
  (`procnto` unreadable as devuser). Raw capture:
  `docs/research/q30-raw-2026-11-30.txt`.
- **2026-11-30 (session 8): CVE leverage survey — A17 opened (desk research,
  no device interaction).** Systematic sweep of published vulnerabilities
  against the frozen 10.3.3/QNX stack
  (`docs/research/08-cve-leverage-survey.md`). Top G1b leads:
  CVE-2021-32025 (QNX kernel elevation of privilege, SDP 6.4.0-7.0 —
  precondition is local code execution, which devuser SSH already gives),
  CVE-2021-22156 (BadAlloc calloc() overflow, 6.5.0 SP1 and earlier), and
  the MWR Labs Troopers 2014 QNX 6.5 kernel research (no CVEs; published
  syscall-fuzzing methodology plus claims of two exploitable kernel bugs
  and an arbitrary kernel r/w primitive). Component leads (Samba version,
  slinger httpd, phrelay) gated behind new Q30 inventory. Includes
  explicitly set-aside items (2025-26 SDP 7.x/8.x CVEs, browser/Flash,
  Android runtime, BlueBorne) with reasons recorded.
- **2026-11-29 (session 6): qconn privilege reality CORRECTED; devuser
  code execution stands, root claim withdrawn.** Privilege probes (file
  ownership, root-owned-file reads, pidin EPERM) prove the port-8000
  launcher spawns children as **devuser**, not root. Session 5's
  "root" evidence was all world/devuser-readable material. Gate G1 is
  now split: G1a (devuser exec over Wi-Fi) MET; G1b (root) OPEN. The
  unrestricted SSH key was landed byte-exact, yet publickey auth still
  fails for unknown reasons (Q28); debug-sshd ground-truth experiment
  staged.
- **2026-11-29: Code execution achieved (Gate G1a; was labelled "root" — corrected).**
  Using the patched `bb10mt connect` over Wi-Fi to hold AutoRoot services open, port 8000
  revealed the QCONN debug agent, whose launcher spawns processes as DEVUSER (correction
  by session 6; originally claimed root). Round-trip proven; kernel identified as
  **QNX 6.5.0 (armv7le)** via `uname` (Q19, Q27 partially answered). Still the project's
  biggest single result so far — code execution on a device where every install fails.
- **2026-11-29: bb10mt macOS bug found and patched.** Binary analysis showed
  `GETBLACKBERRYINTERFACES` can provably never succeed on macOS (Linux-only
  AF constants; the interface list is always empty). A one-branch binary patch
  fixed `connect`, enabling authenticated key transfer to the device.
- **2026-11-29: First controlled device write.** Our SSH public key placed on
  the device via AutoRoot's designed mechanism, verified byte-identical and
  idempotent across sessions (M3). Later root-caused to carry a `from=`
  IP restriction — explains all SSH failures and gives the fix.
- **2026-11-29: Channel pivot to Wi-Fi.** USB on this device re-enumerates only
  as the mass-storage gadget on macOS (no network gadget), so Wi-Fi
  (4455/qconn) is now the proven root transport.
- **2026-11-28/29: SMB file bridge established.** macOS SMB failed against the
  device's Samba; a custom impacket-based tool (`tools/bb_backup.py`) succeeded,
  enabling a personal-data backup (~160 MB) and verified BAR staging.
- **2026-11-28: BootROM path proven end-to-end.** Hardware ID dump
  (`HWID 0x87002C0A`), loader table (`LDR_77`), and discovery that the device
  runs a **DEV-signed OS 10.3.3.3216** rather than retail — pivotal for restore
  and install-policy reasoning (Q24).
- **2026-11-28: On-device install failure characterized (Q25).** Every `.bar`
  install fails universally, regardless of file or entry point; this became the
  blocking Gate G1 in the roadmap.
- **2026-11-28: L1 mechanism identified (Q11).** Community L1 is
  RISC-V emulation (mini-rv32ima inside BerryCore), not a native Linux kernel —
  this reshaped the strategy and scoreboard.

### Established (ground truth, not our work)

- **L1 done by community (May 2025):** SW7FT demonstrated a Debian shell
  environment on BB10 devices. This project builds on, rather than repeats,
  that result.
- **BerryCore ecosystem (SW7FT et al.):** maintained QNX FOSS packages — qpkg,
  Python 3.14, GCC, Git, tmux, claimed X11 and Chromium 120. Validating it on
  this device is a Phase 0 step; not yet verified here.
- **bb10root:** community break of the BAR-signing deadlock (unsigned installs
  reportedly work). The device's DEV-signed state blocks our on-device
  installs (Q25), so this does not transfer directly.
- **Android-on-Passport community:** secure-boot bypass demonstrated only via
  hardware access so far (landfill prototype dumps); the software-only route
  this project pursues is unproven elsewhere.
- **Aleph Security EDL/Sahara research (MSM8974):** published ground truth for
  the emergency-download path; reserved, deferred.

### Tracker summary (as of 2026-12-01)

| Signal | State |
|--------|-------|
| Code execution | devuser SSH durable (session 7 onward); keep-alive fallback |
| Root code execution | NOT achieved (qconn spawns devuser; corrected from earlier claim; G1b open) |
| Device writes performed | SSH key only (designed path, idempotent) |
| Blocking gate | G1b (root escalation); A17 Tier-1 candidates + A18 chain analysis in flight; SMB unreachable despite Wi-Fi Sharing ON (Q32) gates Chain 5 |
| Display reachability | API/buffers GRANTED at devuser; composition gated (WM context EPERM) |
| BAR install path (Q25) | Closed as a gate for L2-via-devuser: devuser+SFTP staging supersedes it (PR #15 reclassification); installer surface stays as a root lead only |
| Samba/Chain 5 | Version CAPTURED (3.0.37); session 14 device window: \wkssvc PIPE-OPEN + BIND-OK anonymously — CVE-2012-1182 surface REACHABLE (Q34a answered positive); patch-state verdict pending (note 15 build-and-diff); smbd uid OPEN-narrowed (invisible to devuser pidin; launch mapping leans against root; payoff now hinges on worker-context vs devuser capability delta); payload work ADR-0007-gated (PROPOSED); MSC OFF required for SMB |
| Ledger questions answered | Q19, Q27, Q28, Q29 answered; Q30 partially closed; Q34a answered POSITIVE (wkssvc bindable — CVE-2012-1182 surface reachable); Q33 narrowed (smbd invisible to devuser; uid read owed); Q11, Q22 mostly closed |
| Sessions logged | See `docs/journal/2026-11.md` (newest at top) |

## Working principles

- Software-only. No desoldering, no eMMC swaps, no hardware surgery.
- Nothing touches the device destructively until success is already known.
- Portfolio strategy: one mainline approach plus cheap scripted background probes.
- Every claim in `docs/research/` carries a source. Unsourced claims do not
  belong there; they belong in `docs/open-questions.md`.

Entry point for newcomers: read `docs/research/01-baseline-findings.md`, then
`docs/avenues/00-index.md`, then `docs/roadmap/plan.md`.
