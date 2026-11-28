# Avenue Catalogue

Candidate approaches for getting FOSS Unix onto the Passport, software-only.
Scored on three axes chosen in ADR-0003: manual effort (lower better),
predicted success, and AI automatability (higher better).

Verdicts: MAIN LINE / BACKGROUND PROBE / RESERVE / MUSEUM.

## A1. Graft — hosted Linux + syscall bridge [MAIN LINE]

Keep the QNX kernel; run stock Linux userland (Debian ARM) on top via a
bridge that translates Linux syscalls to QNX primitives. Extend the proven L1
hosted-Debian result (SW7FT, May 2025) toward a graphical, daily-drivable
environment. Graphics via a "graft host": a BB10-native process that owns a
libscreen/EGL window and presents it to Linux clients.

- Manual effort: low-medium (pure coding, no device surgery).
- Predicted success: high (incremental on proven L1).
- AI automatability: highest of all avenues (codegen + narrow device loop).
- Risks: syscall fidelity walls (modern glibc, futex semantics, graphics
  ioctls); discoverable in first two sprints, fails informatively.

## A2. EDL firehose probe [BACKGROUND PROBE]

Enter Qualcomm EDL (9008) mode and try leaked MSM8974 firehose programmers
read-only with bkerler/edl. Silicon-ROM mode; cannot be OEM-disabled. Success =
software-only full flash access. Cost: minutes. Entry via software reboot
reason from rooted QNX (untested on BB10 — see open questions).

## A3. Autoloader corpus + downgrade test [BACKGROUND PROBE]

Download the historical autoloader corpus (Archive.org), extract signed boot
chains for offline analysis (feeds A6), and test whether a 10.2.x autoloader
downgrade works on 10.3.3 after the anti-theft servers died. Success = signed
write primitive + exploitable old firmware versions. Cost: trivial.

## A4. SD rescue-boot falsification [BACKGROUND PROBE]

Test whether any pre-QNX boot stage scans external storage (prepared microSD).
Almost certainly negative; one evening; would be total if positive.

## A5. Signature emulation and fuzzing [RESERVE, long-running compute]

Dump boot chain via root, emulate SBL/verify routines in QEMU/Unicorn, fuzz
for classic verifier bugs (padding forgery, length confusion, TOCTOU).
Zero device risk; research lottery; heavy AI leverage (LLM-written harnesses,
symbolic execution, SMT).

## A6. Updater pipeline recon [RESERVE]

Locate and analyze the on-device OS-update verifier; test whether root can
stand between it and the writers it invokes. "Become the OEM" endgame
(ADR-0004) depends on this or A5 succeeding.

## A7. escreen enumeration [WARM-BODY TASK]

One evening auditing what BB10 engineering screens can actually do on-device.

## A8. kexec-style runtime takeover [RESERVE, held]

Load a mainline kernel into physical RAM from root and jump, inheriting
initialized hardware state from QNX userland processes. High manual effort,
flaky in-loop debugging, poor AI automatability — this is why it is not the
main line despite being the coolest route to L3.

## A9. TrustZone / QSEE work [RESERVE]

Published 2015-2016 exploitation playbook for this SoC generation; raises
privilege above QNX. Live exploitation, high effort.

## A10. Android-runtime exploit hunting [MUSEUM]

BB10.2.1+'s embedded Android 4.3 runtime as a parser-rich attack surface.
Obsoleted as an entry vector by the bb10root project.

## A11. Linuxulator inversion [FOLDED INTO A1]

Alternative framing of the graft: keep QNX kernel, teach it the Linux ABI
(FreeBSD-Linuxulator analogy). Rather than a separate avenue, treat as a
design option within A1's bridge layer.

## A12. SD-boot scanning [same as A4]

Record kept for numbering continuity; see A4.

## A13. OEM impersonation via modified-but-legitimately-flashed image [ENDGAME COMPOSITE]

If A5 or A6 succeeds: ship a re-customized BB10 image (root persistence,
autostarted Linux launcher/host, Linux userland as data) through the
legitimate autoloader/update path. Uses every other avenue as components.
Victory without defeating a single signature.

## Cross-avenue priority: Discord recon

Highest-information/lowest-cost action overall: contact the Android-on-
Passport community (Discord linked from the Helmbold video description) and
determine whether any part of their prototype-derived secure-boot bypass is
software-usable on retail hardware. If yes, Track B (native boot) is partly
pre-paid. This work is orthogonal to all avenues above.
