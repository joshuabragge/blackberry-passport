# Roadmap

REVISED 2026-12-04 (ADR-0010): the endgame is now **Nura
(postmarketOS-family Linux) booting on this Passport, software-only, and
maintained long-term**. The former main line (A1 graft toward L2,
ADR-0006) becomes the FALLBACK track, intact but dormant. Sequencing per
ADR-0010; single-device safeguards per ADR-0005 remain binding. Avenue
definitions: `docs/avenues/00-index.md`.

Superseded plan history: Sprint 0 with EDL/downgrade/SD probes (withdrawn
2026-11-28, see journal); the A1/L2-first sequencing of ADR-0005
(superseded in turn by ADR-0010's victory condition; the original text is
preserved in the ADR bodies).

## The three gates (ADR-0010)

- **P1 gate (G1b via provisioning):** true root on the device, obtained by
  the controlled flash ladder R0-R4. R0 (Q40 flavour decision) and R1
  (backup) are host-side/read-only and start immediately.
- **P2 gate (boot path):** a VERIFIED software-only path to write/boot a
  Nura-family kernel on this unit (Q38), with the wolverine port's real
  state known (Q39). Negative answer at this gate invokes the fallback
  track; it does not sink the project.
- **P3 gate (bring-up):** the wolverine port building and booting from
  our own pmbootstrap tree, with the long-term maintenance role begun.

The former G1a (devuser exec) remains MET and is the only sanctioned
device channel until R4 completes. G1b via exploitation is PARKED
(ADR-0009 insurance rule).

## Legacy Gate G1 status (superseded by the P-gates, retained for record)

REVISED (2026-11-29 session 6) into two criteria:

- G1a (MET): arbitrary code execution on device, as devuser, over Wi-Fi
  via the qconn launcher (port 8000, held open by a bb10mt connect
  keep-alive). Fragile (dies with the keep-alive) but proven and
  repeatable. NOTE: qconn does NOT spawn as root on this device — the
  session-5 "root" claim is corrected; all its evidence was
  world/devuser-readable material.
- G1b (OPEN): ROOT execution. Blocked by devuser-privilege ceiling in
  the qconn launcher and dev-mode sshd that rejects our key for unknown
  reasons (Q28). Candidate levers, cheapest first: keyboard-interactive
  auth with the real dev-mode password; debug-sshd ground-truth log;
  AutoRoot patchdata levers (sud.cfg etc.) — which themselves need root
  unless applied through the designed 4455 channel; bar-deploy
  capability escalation via the dev-mode deploy service (Q29, see
  research note 07).

Original problem statement (retained for the record): every on-device
`.bar` install fails universally (Q25), so no code can be installed by
the normal route. Until G1 opens, Phase 0 steps 2-5 and the
device-validation half of step 8 are blocked. Attack G1 with cheap route
discriminators before any deep tool archaeology. Tracked with misses and
rankings in `docs/reviews/`.

## L2 acceptance test

Written before Phase 1 implementation (ADR-0006). Draft — refine in Phase 0
once L1 performance is measured:

- [ ] Launch from a single home-screen icon to a usable desktop in under 30 s.
- [ ] Terminal, text editor, and a web browser usable at native 1440x1440.
- [ ] Physical keyboard types into Linux apps, including modifiers;
      touchscreen works as a pointer.
- [ ] Interactive redraw feels responsive (target: 20+ fps scrolling a
      terminal or editor).
- [ ] Networking works over Wi-Fi from Linux apps.
- [ ] Survives device sleep/wake and backgrounding without losing state.
- [ ] One hour of light use costs no more battery than a comparable native
      BB10 app workload (measure the baseline first).

## P1: provisioned root via controlled flash (ACTIVE — ADR-0010 ladder)

Host-side and read-only until R3 inclusive. Artifacts (patches, built
images, backups) stay OUT of the repo (`downloads/` convention).

1. [ ] **R0 — flavour and ground truth (Q40):** inventory obtainable
       10.3.3.3216 flavours (retail vs DEV-signed); decide against the
       connection-channel matrix (research/connection-channel-matrix.md)
       — provisioning is the replacement for the channels a retail flash
       would destroy. Confirm current image state (Q24 evidence refresh).
       Also: community-state check (ADR-0010 standing rule) — bb10.root.sx
       Autoroot v4 `batch` mode, root_v3.sh on macOS.
2. [ ] **R1 — backup (Q23 open part):** irreplaceable-data backup via a
       read-only channel (mass-storage copy if the mount can be revived,
       else root-SFTP after R4 at the cost of sequencing risk — note
       the tension in the journal); re-verify the BootROM-rescue recovery
       path end-to-end on the current state.
3. [ ] **R2 — dry run:** unpack → patch → repack the chosen 3216 image
       host-side, byte-offset verified (reuse the Q37/session-17 carve
       pipeline; `autorun::1` → `autorun::0` plus the root/SSH patch set
       per `tools/autoroot_v4/patch.txt`); record all diffs. Veto: any
       hash divergence.
4. [ ] **R3 — owner go/no-go:** not delegable. Presented with: chosen
       flavour + rationale, backup attestation, dry-run diffs, recovery
       plan, and what channels the flash is expected to destroy/keep.
5. [ ] **R4 — flash + verify:** flash; verify true root (outside devworker
       space), firstlaunch bypass, surviving channels; record a
       pre/post channel matrix. Any anomaly → stop, journal, ADR before
       continuing.

## P2: boot-surface recon (read-only; runs in parallel with P1 host work)

Exit criterion: the P2 gate decision (software-only Nura path exists?).

1. [ ] **WI0 — wolverine state-of-the-port dossier (Q39):** wiki
       histories (Nura "All devices" row vs pmOS page), pmaports/git
       search for the wolverine device package, contributor status
       (Wilcomder, BotchedRPR), Discord, kernel branch. Companion
       running notepad per convention. EXTENDED (session 48 / note 23):
       bb2droid + BBAndroids recon done; kernel located (lineage-18.1
       wolverine tree, cloned under `downloads/`); passport_stage3
       decoded; remaining WI0 sub-items are contributor outreach
       (Igor, balika011, meowingwhitey) and the balika011.hu guide
       read (fetch timed out 2026-12-08).
2. [ ] **Q38 write-path determination:** from provisioned root (post-P1),
       complete the Q13 raw-eMMC/boot-chain survey; determine whether
       retail/wolverine hardware accepts a software-only boot-image
       write, or whether "bootloader unlocked" presumes chip access.
       REVISED (session 48 / note 23): three lanes now —
       (a) raw eMMC write from the QNX host (evidence strengthened:
       stage3 chain proves no media write-lock, only chain-signing
       and the missing in-OS write path stand in the way);
       (b) EDL/firehose acceptance (Q2/Q3, unchanged);
       (c) bb2droid-style HANDOFF (leading candidate): park cores,
       stop QNX, jump to the wolverine Linux 3.4 kernel in RAM, OS
       from microSD — no flash writes at all; failure mode is a
       watchdog reset back into BB10. Prerequisite measurement
       checklist (RAM map, preserved memory, AP/PMIC/TZ watchdog
       profiles for OUR 10.3.3.2137 build) drafted from
       bb2droid's porting doc + the wolverine dts; execution is
       read-only and queued post-P1.
3. [ ] **Q5 (separate item, feeds P2):** record the Android-conversion
       community's answers on signing roots and the eMMC-swap question
       under Q5; A16 certificate comparison continues unchanged.
4. [ ] P2 gate decision recorded in an ADR (even if negative — the
       fallback-track invocation is a decision, not a drift).

## P3: Nura bring-up and long-term maintenance (starts at the P2 gate)

1. [ ] pmbootstrap environment on the Mac mini; build for
       `blackberry-wolverine`; first boot with observable output
       (serial/network path identified in P2).
2. [ ] Feature matrix vs the Nura device columns (USB net, touch, screen,
       wifi, XWayland); pick up unfinished items (Q30 keyboard RE).
3. [ ] Contributor relationships and merge-back (our fixes upstream);
       pursue Community-status promotion criteria.
4. [ ] Long-term maintenance cadence: port builds against current
       pmaports; Q12 toolchain (BB10 NDK / QNX SDP for rescue builds).

## Legacy Phase 0 residue (still open, folded into P1/P2 where relevant)

Exit criterion of the ORIGINAL Phase 0 (enough data for the A1 mechanism
ADR) is superseded; its open steps remain valuable inside the new phases:
Q12 toolchain hunt (P3 step 4), Q13 raw-eMMC survey (P2 step 2), Q16
inventory confirmation (P1 R0), L1 mechanism (fallback track only).

1. [ ] Device inventory (Q16): count, hardware variant (SQW100-1/-3/-4),
       firmware build, which unit is the sacrificial lab device.
2. [ ] Root: run bb10root on the Passport (Q1). Record whether root survives
       a reboot (Q14).
3. [ ] Reproduce SW7FT's L1. Identify its mechanism precisely (Q11) and
       measure: CPU benchmark vs native, RAM use, disk I/O, boot time.
       Q11 may be answerable by asking SW7FT directly; the BerryCore
       ecosystem (see step 8) may already contain the answer.
4. [ ] Toolchain (Q12): obtain an archived BB10 NDK / QNX SDP; build a
       native hello-world that opens a libscreen window and handles BPS
       events; install it via bb10root.
5. [ ] Device loop: `make deploy && make run && make logs` around step 4.
6. [ ] Off-device testing (Q18): check whether an x86 BB10 Simulator image
       is obtainable; if so, set it up for CI of QNX-side code.
7. [ ] Read-only recon from the root shell:
       - kernel version string and whether `procmgr_ability` exists (Q19);
       - one read-only `mmap_device_memory` mapping of a known physical
         address (Q6);
       - raw eMMC partition table and boot-chain image dumps (Q13) — reads
         only, never writes.
8. [ ] Survey prior art: BerryMuch build state and package list (A15);
       BerryCore (SW7FT's maintained successor: qpkg package manager,
       Python 3.14, Git, GCC, tmux, claimed X11 support for graphical Linux
       apps, Chromium 120 for QNX — berrystore.sw7ft.com, GitHub
       sw7ft/berrystore-public, updated 2026). If BerryCore's X11 claim
       holds on our hardware, the L2 display-server critical path may be
       PARTLY BUILT already, and Phase 1 shrinks to validation and
       integration. Verify against the actual package list and a live run.
       Also: Android runtime native-library loading model (Q17).
9. [ ] Discord recon (Q5): owner sends the sharpened question framed in the
       avenue catalogue's "Cross-avenue: Discord recon" section (same root
       key? why does retail need an eMMC swap?).
10. [ ] Optional, only if EDL entry is purely software (Q2): read HWID and
        OEM PK hash from the Sahara handshake (A2). No programmer uploads.
11. [ ] Write the A1 mechanism ADR and finalize the L2 acceptance test.

## Phase 1: plain route to L2 (about 4-6 weeks)

1. [ ] Native display server on QNX: software-rendered X11 or Wayland server
       drawing into a libscreen window, damage-based blits. If the BerryCore
       survey (Phase 0 step 8) found a working X11 stack, this becomes
       "validate BerryCore's stack on the Passport and fix what's broken"
       instead of a from-scratch build.
2. [ ] Input: Passport keyboard (including touch-keyboard gestures) and
       touchscreen mapped to display-server input events.
3. [ ] Connect the userland chosen in the A1 mechanism ADR to the display
       server (UNIX socket or TCP across the emulation boundary, as
       applicable).
4. [ ] Networking from the userland (extend the L1 network bridge, or native
       sockets for A15).
5. [ ] Weekly measurement against the L2 acceptance test; record walls in
       the journal the same day.

## Phase 2: performance (only if Phase 1 misses the acceptance test)

Move down the A1 candidate list in `docs/avenues/00-index.md`: system
emulation -> native ports / QEMU linux-user -> libc shim -> custom syscall
bridge. Each step needs an ADR stating which acceptance criterion failed and
by how much.

## L3 thread (background, read-only)

- A16: compare the Q13 boot-chain dumps with prototype dumps (via Discord
  recon).
- A2 identification data, if collected.
- Decision point: if A16 shows a shared signing root **and** a raw write path
  exists, write an ADR proposing a lab-device-only experiment with a
  recovery plan. Until then, no device writes on this thread.

## Deferred (need an ADR to start)

- A3 downgrade test — requires anti-theft removal, a checksum-verified
  recovery autoloader for the exact variant, and a confirmed lab device.
- A3 corpus download — harmless; may proceed whenever convenient (feeds A5,
  A6, A16).
- A4 SD scan, A5 fuzzing, A7 escreens, A13 composite.

## Reserves

- A6 updater recon: if Q15 shows the boot chain does not verify the full OS
  filesystem.
- A8 kexec takeover: L3 only; if Q6 confirms unrestricted physical mapping
  and A16 stalls.
- A9 TrustZone: research-phase only unless a concrete key-management target
  emerges.

## Standing rules

- Read-only first, always. Destructive actions only after simulation or
  corpus analysis proves success — on paper, in an ADR, with a recovery plan.
- Lab device is sacrificial; nothing irreversible on the daily driver. If no
  confirmed lab device exists (Q16), no destructive action is authorized at
  all.
- Every result (positive or negative) gets a journal entry the same day.
- Every claim in `docs/research/` carries a URL or concrete source; anything
  unsourced or unverified lives in `docs/open-questions.md`.
