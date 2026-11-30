# Roadmap

Sequencing per ADR-0005 (L2 critical path first, L3 probes deferred) and
ADR-0006 (A1 mechanism chosen from data; native display server is the L2
critical path). Avenue definitions: `docs/avenues/00-index.md`.

The earlier plan (Sprint 0 with EDL/downgrade/SD probes, Sprint 1 "first ten
syscalls") is withdrawn; see the 2026-11-28 journal entry for the review.

## Gate G1: code execution on device (CURRENT BLOCKING GATE)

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

## Phase 0: ground truth (about 2 weeks; read-only)

Exit criterion: enough measured data to write the A1 mechanism ADR.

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
