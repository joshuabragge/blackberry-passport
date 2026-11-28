# Roadmap

Sequencing derived from the avenue scoring (docs/avenues/00-index.md):
portfolio strategy — one main line (graft/A1), three cheap scripted probes,
and reserves held for later.

## Sprint 0 (week 1): infrastructure + probes

1. [ ] Device access: reproduce L1 — root via bb10root project, hosted
       Debian/BusyBox environment running under QNX (per SW7FT method).
2. [ ] Wrap the device interaction loop: `make deploy && make run && make
       logs`. One-command iteration is the foundation for AI-assisted work.
3. [ ] A2: EDL probe (read-only). Document mode-entry method that worked,
       programmer acceptance results, fuse state from handshake.
4. [ ] A3: download autoloader corpus; extract boot chains; set up diff
       tooling. Do NOT flash anything yet except the downgrade test below.
5. [ ] A3: downgrade test — 10.3.3 -> 10.2.x autoloader on the lab device.
       Capture whether anti-theft enforcement survives server shutdown.
6. [ ] A4: SD-rescue scan test. Log pre-QNX boot stage activity with prepared
       microSD inserted. Expect negative; record result either way.
7. [ ] Discord recon: join Android-on-Passport community; establish whether
       the secure-boot bypass is software-usable on retail devices.

## Sprint 1-2 (weeks 2-5): graft skeleton

Acceptance test for sprint completion: run a Debian `coreutils` + `bash`
binary unmodified under the bridge; file I/O and process spawn correct.

1. [ ] Host process skeleton: BB10-native BAR, libscreen window, EGL context,
       BPS event loop.
2. [ ] Bridge v0: first ten syscalls (read, write, open, close, lseek, mmap,
       munmap, brk, exit, getpid) translated to QNX equivalents.
3. [ ] Linux binary loader path (ld.so plumbing, ELF loading).
4. [ ] Weekly falsifiable milestone reviews; capture walls early (glibc
       expectations, futex semantics).

## Sprint 3+: toward L2

- Graphics graft host: EGL/GLES surface shared across the QNX/Linux boundary.
- Input: keyboard matrix + touch events piped from libscreen into Linux evdev
  equivalents.
- Networking: extend the proven QNX<->Linux TCP/IP bridge.
- NFS-root hosted dev loop for fast iteration without flashing.

## Background compute (continuous)

- A5 harness building: emulate boot-chain binaries from the A3 corpus, fuzz
  verification routines. Runs unattended; results reviewed weekly.

## Reserves (triggered on need)

- A8 kexec takeover: start if graft graphics prove impassable.
- A6 updater recon: start if A5 shows promise or A1 stalls.
- A9 TrustZone: research-phase only unless a concrete key-management target
  emerges.

## Standing rules

- Read-only first, always. Destructive actions only after simulation or
  corpus analysis proves success.
- Lab device is sacrificial; nothing irreversible on the daily driver.
- Every result (positive or negative) gets a journal entry the same day.
