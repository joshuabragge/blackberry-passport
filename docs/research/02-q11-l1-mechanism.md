# Research note: Q11 partially answered — the community L1 mechanism is a
# userspace RISC-V emulator shipped inside BerryCore (prior-art analysis)

Date: 2026-11-28
Scope: READ-ONLY. This note derives purely from published material: the
public BerryCore repository (github.com/sw7ft/BerryCore, updated 2026-11-24,
retrieved 2026-11-28 as commit snapshot `main` via codeload tarball). No
device was contacted in producing this note.

## Claim (confidence: high for what the package IS; medium for performance
numbers until measured on our hardware)

The "Linux on BlackBerry 10" L1 demonstrated by SW7FT is NOT a native ARM
Linux userland, NOT a syscall bridge, and NOT dual boot. It is a **RISC-V
system emulator (mini-rv32ima) running a RISC-V Linux kernel Image inside
QNX as an ordinary (rooted) process**, with networking provided by a small
native QNX bridge binary.

Evidence (all from the BerryCore main branch, verifiable by anyone):

- Package `bb10-linux-1.0.zip` ships exactly three runtime files:
  - `bin/mini-rv32ima-clean` (27,240 bytes) — the RISC-V emulator binary
  - `bin/qnx-bridge-wget` (13,748 bytes) — the QNX-side network bridge
  - `share/bb10-linux/Image` (6,607,152 bytes) — a RISC-V Linux kernel image
- Launcher `bin/linux` is a POSIX shell script (recovered verbatim) that:
  - resolves `$NATIVE_TOOLS` or defaults to
    `/accounts/1000/shared/misc/berrycore`
  - starts the bridge in the background first
  - prints "BB10 Linux - RISC-V Emulator", "Memory: 256 MB", "Console: ttyS0"
  - implies the VM console is serial-style (ttyS0) rather than graphical
- Exit path is Ctrl+C or `poweroff`, consistent with an emulator owned by a
  terminal session.

## Consequences for the project (per the roadmap)

1. **Q11 (L1 mechanism)**: substantially answered. The mechanism is
   userspace emulation (riscv), i.e. closer to avenue A14 (system emulation)
   than to A15 (native ports) or the A1c syscall-bridge idea. Any "measure
   L1 performance vs native" comparisons should be framed as
   *emulated-RISC-V-Linux vs native QNX*, not *Linux vs Linux*.
2. **Avenue A1 (mechanism choice) and ADR-0006**: the existence proof for
   "desktop-ish Linux apps on the Passport" sits on an emulator. That
   strengthens the case that a native display server alone may not deliver
   the L2 acceptance test unless the CPU-expensive side (browser etc.) also
   runs natively — BerryCore's separate Chromium BAR (Berry Browser beta)
   is the native-application leg of that story.
3. **The X11 claim in baseline §13 remains separate**: BerryCore's CATALOG
   contains an "# X11 Applications" section (e.g. `xeyes|x11`) and 102
   packages total, including gcc, git 2.47.2, tmux, openssh, python-class
   tools — i.e. a substantial native QNX userland EXISTS and is packaged.
   Whether a full X server or only X clients run needs device validation
   (still Phase 0 step 8).
4. **What this does NOT answer**: whether mini-rv32ima performance on the
   Passport's MSM8974 makes the emulated route viable for the L2 acceptance
   test (30 s to desktop, 20+ fps interactivity targets), and whether the
   emulator build is hardened/slow (clean variant suggests a fast build).

## Sourcing

- sw7ft/BerryCore, files listed above, retrieved 2026-11-28.
  Commit snapshot: main branch tarball; exact HEAD at retrieval was
  whatever was published 2026-11-24 or later (per repo updated_at).
- No device interaction; no unstated assumptions carried in.
