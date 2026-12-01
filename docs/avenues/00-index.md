# Avenue Catalogue

Candidate approaches for getting FOSS Unix onto the Passport, software-only.
Scored on the three axes chosen in ADR-0003. Sequencing follows ADR-0005;
A1's definition follows ADR-0006.

Verdicts:

- **MAIN LINE** — the L2 effort (A1).
- **A1 CANDIDATE** — a mechanism that could implement A1; one is chosen by
  ADR at the end of Phase 0.
- **L3 THREAD** — the single read-only background thread toward L3.
- **DEFERRED** — not started until Phase 0 completes and an ADR approves it.
- **RESERVE** — held; triggered on a stated condition.
- **MUSEUM** — kept for the record; not pursued.

## Scoreboard

Effort: L / M / H (lower better). Success and AI automatability: L / M / H
(higher better). "Serves" is the progress level the avenue advances.

| ID | Avenue | Effort | Success | AI auto | Serves | Verdict |
|----|--------|--------|---------|---------|--------|---------|
| A1 | Userland atop QNX (umbrella) | M | H | H | L2 | MAIN LINE |
| A14 | System emulation (QEMU-style) | L | H | H | L2 | A1 CANDIDATE |
| A15 | Native POSIX ports (BerryMuch / pkgsrc) | M | H | H | L2 | A1 CANDIDATE |
| A1b | QEMU linux-user on a QNX host | M-H | M | M-H | L2 | A1 CANDIDATE |
| A1c | libc-level shim | H | M | M | L2 | A1 CANDIDATE |
| A1d | Custom syscall bridge | H | L-M | M | L2 | A1 CANDIDATE (last resort) |
| A16 | Boot-chain certificate comparison | L | unknown | H | L3 | L3 THREAD |
| A17 | CVE patch-gap leverage | M | L-M | M-H | G1b (+L3 raw material) | RESEARCH READY — Q30 partial inventory done (note 08 + checklist) |
| A2 | EDL hardware identification | L | L (acceptance) | M | L3 | L3 THREAD (identification only) |
| A3 | Autoloader corpus + downgrade | L / H risk | L-M | M | L3 | DEFERRED |
| A4 | SD rescue-boot scan | L | very L | L | L3 | DEFERRED |
| A5 | Signature emulation and fuzzing | M | L | H | L3 | DEFERRED |
| A6 | Updater pipeline recon | M | L-M | M | L3 | RESERVE |
| A7 | escreen enumeration | L | L | L | L3 | DEFERRED |
| A8 | kexec-style runtime takeover | H | L-M | L | L3 | RESERVE |
| A9 | TrustZone / QSEE | H | L | L | L3 | RESERVE |
| A10 | Android-runtime exploit hunting | — | — | — | — | MUSEUM |
| A13 | OEM impersonation composite | — | — | — | L3 | DEFERRED (composite) |

Scores are judgements from the 2026-11-28 review, not measurements. Revise
them when Phase 0 data arrives.

## A1. FOSS Unix userland atop the QNX kernel [MAIN LINE]

Keep the QNX kernel and run a FOSS Unix userland on top of it, delivering a
graphical, daily-drivable environment (L2). The *mechanism* is deliberately
open (ADR-0006); candidates are A14, A15, A1b, A1c, A1d below, cheapest
first.

Shared critical-path component, needed by every mechanism: a display server
(X11 or Wayland) compiled natively for QNX, software-rendered, drawing into
a libscreen window, with Passport keyboard and touch input mapped. GPU
surface sharing across the QNX/Linux boundary is out of L2 scope.

Earlier versions of this catalogue described A1 as "incremental on proven
L1". That is not established: how SW7FT's L1 works is unknown (Q11), and if
it is full-system emulation, a syscall bridge does not build on it.

## A14. System emulation [A1 CANDIDATE]

Run a full Linux system (kernel + userland) inside an emulator running as a
QNX process. The description of SW7FT's L1 (a Linux image, a bridged network
adapter, a serial console) fits this model (Q11). Lowest effort; already
proven at shell level if Q11 confirms. Main risk: performance — ARM-on-ARM
emulation without hardware virtualization on a 2014 Krait CPU. Hybrid
option: compute in the emulator, display via the native display server over
TCP, keeping drawing at native speed.

## A15. Native POSIX ports [A1 CANDIDATE]

Compile FOSS software directly for QNX with the BB10 NDK. QNX is POSIX, so
much Unix software ports with modest patching. Prior art: BerryMuch, "a
Power user Unix distribution for Blackberry 10"
(https://github.com/BerryFarm/berrymuch), and the QNX community pkgsrc
project (https://community.qnx.com/sf/projects/pkgsrc/). Native speed.
Not "unmodified Debian binaries", but meets the README's "usable FOSS Unix
environment". Depends on toolchain availability (Q12).

## A1b. QEMU linux-user on a QNX host [A1 CANDIDATE]

Port QEMU's user-mode emulator (which translates Linux syscalls to host
calls) to QNX, using QEMU's BSD-host user mode as a template. Runs
unmodified Linux binaries; dynamic translation catches every `svc` and owns
the TLS register, which sidesteps the two hardest problems of a native
bridge. Cost: translation overhead and a substantial porting job.

## A1c. libc-level shim [A1 CANDIDATE]

Replace the Linux C library (and dynamic loader) with one that calls QNX
directly; binaries stay unmodified except for libc. Native speed. Fails on
static binaries and code that issues raw syscalls. A glibc-ABI-compatible
shim is large. BlackBerry's own Android runtime, which loaded native Android
libraries on QNX, is probable prior art (Q17).

## A1d. Custom syscall bridge [A1 CANDIDATE, last resort]

The original A1 design: translate Linux syscalls to QNX primitives under
unmodified binaries. Structural problems (ADR-0006): Linux `svc` calls land
in the QNX kernel with Linux numbering, so they can only be intercepted by
binary translation (which is A1b) or by slow debug-interface tracing; glibc
expects to own the ARM TLS register, which QNX's kernel manages; futex,
clone/fork and /proc semantics differ. Absorbs the former A11
("Linuxulator inversion") as a design variant.

## A16. Boot-chain certificate comparison [L3 THREAD]

Read-only. From a bb10root shell, read the raw eMMC partition table and dump
the boot-chain images (Q13). Compare their signing certificate chains with
the prototype dumps held by the Android-on-Passport community (Q5). If
retail and prototype chains share a root, the community's eMMC swap may be
needed only because nobody had raw write access — and root may supply it.
Any *write* is brick territory and needs its own ADR.

## A2. EDL hardware identification [L3 THREAD, identification only]

Enter Qualcomm EDL (9008) mode and read the Sahara handshake with
bkerler/edl: hardware ID and OEM public-key hash. Only if entry is purely by
software (Q2) — the Passport battery is sealed, so battery-pull sequences
are excluded by ADR-0001. Programmer acceptance is not expected: the
matching programmer hashes in the Aleph Security tables suggest OEMs that
did not fuse their own key, and BlackBerry very probably did. The PK hash
settles that.

## A3. Autoloader corpus + downgrade test [DEFERRED]

Corpus download and offline extraction (Archive.org) is harmless and may be
done whenever disk and bandwidth allow; it feeds A5, A6 and A16. The
**downgrade test** is destructive and deferred (ADR-0005): bb10root already
gives root, so old vulnerable firmware buys little, and if anti-theft is
tied to dead BlackBerry ID servers the device could be locked permanently.
Needs its own ADR covering anti-theft removal, a checksum-verified recovery
autoloader for the exact hardware variant, and a confirmed lab device.

## A4. SD rescue-boot scan [DEFERRED]

Test whether any pre-QNX boot stage scans a prepared microSD. Near-zero
prior; revisit only if A16 dumps show boot-stage code that references
external storage.

## A5. Signature emulation and fuzzing [DEFERRED]

Emulate boot-chain verification routines in QEMU/Unicorn and fuzz for
classic verifier bugs. Zero device risk, research lottery. Needs boot-chain
binaries first (A16 or A3 corpus).

## A6. Updater pipeline recon [RESERVE]

Locate and analyze the on-device OS-update verifier; test whether root can
interpose between it and the writers it invokes. Only useful for A13 if the
boot chain does not verify the full OS filesystem (Q15).

## A7. escreen enumeration [DEFERRED]

Audit what BB10 engineering screens can do. Some screens may write; lab
device only.

## A8. kexec-style runtime takeover [RESERVE]

Load a mainline kernel into physical RAM from root and jump, inheriting
hardware state left by QNX. This replaces QNX, so it serves L3, not L2
(ADR-0005 corrects ADR-0004 on this). High manual effort, poor AI
automatability. Depends on Q6.

## A9. TrustZone / QSEE work [RESERVE]

2015-2016-era exploitation research for this SoC generation. Live
exploitation, high effort. Research-phase only unless a concrete
key-management target emerges.

## A10. Android-runtime exploit hunting [MUSEUM]

BB10's embedded Android runtime as an attack surface. Obsoleted as an entry
vector by bb10root. (Its value as *prior art* for A1c is a separate matter;
see Q17.)

## A11. Linuxulator inversion [MERGED INTO A1d]

## A12. SD-boot scanning [DUPLICATE OF A4]

## A13. OEM impersonation composite [DEFERRED, composite]

Ship a re-customized BB10 image (root persistence, autostarted Linux host)
through the legitimate update path. Requires A5 or A6 **and** a boot chain
that does not verify the full OS filesystem (Q15). Not needed for L2: the
L2 environment runs as an unsigned app installed via bb10root.

## A17. CVE patch-gap leverage [RESEARCH READY; note 08]

BB10 10.3.3 froze in 2018; its QNX core and bundled services were frozen with
it. Published vulnerabilities against QNX SDP 6.4-7.0-era components therefore
remain nominally unpatched on this build. Full survey in
`docs/research/08-cve-leverage-survey.md`; headline items:

- **CVE-2021-32025** (kernel EoP, SDP 6.4.0-7.0; needs local code execution —
  which devuser SSH now provides). Top lead for G1b.
- **CVE-2021-22156** (BadAlloc, calloc() overflow in the QNX C runtime,
  6.5.0 SP1 and earlier) and **CVE-2021-32024** (BMP codec RCE, 6.4-7.1):
  supporting primitives.
- **MWR Labs Troopers 2014 QNX research**: published methodology + "2
  exploitable kernel bugs" + arbitrary kernel r/w primitive for QNX 6.5 —
  no CVEs, but directly our kernel line under the 6.5.0 `uname` reading.
- Component-level leads pending a listener/binary inventory (Q30): Samba
  version (CVE-2017-7494 class), slinger httpd (CVE-2020-6932), phrelay
  4868 (CVE-2013-2687).

Precondition before any attempt: pin the true kernel identity (Q19 residue:
6.5.0 vs 8.0.0 readings conflict). Kernel-fuzzing probes are crash-risky on
the single device — staged, owner-approved, per ADR-0005 discipline.

## A18. Primitive-composition chains [RESEARCH READY; note 10]

Composition framing: treat each published CVE (notes 08/09) as ONE atomic
primitive at ONE trust boundary, then chain two or three unrelated atoms
across boundaries. Full framework and per-chain detail in
`docs/research/10-cve-composition-framework.md`; headline chains:

- **Chain 1 "DoS-to-race"** (SHORTLIST): deterministic crash atom × race
  window during elevated-service respawn (installsd/compositeservice class).
  Only chain with an on-demand trigger; killed-process races are well-trodden
  ground with public methodology. Serves G1b (+G1a persistence side-effects).
- **Chain 2 "Leak-then-corrupt"** (SHORTLIST, gated on Q19): 3892/9369
  loader-env layout leak × any corrupt atom (22156/32024/1468-class). Under
  the no-ASLR 6.5 reading the leak stage is unnecessary (chain simplifies).
- **Chain 3 "Uid-union"** (CONDITIONAL): browser/WebKit sandbox uid ∪ devuser
  reads; capped by read-union ≠ grant-union boundary; cheap identity sweep
  only.
- **Chain 4 "Qnet hop"** (QUEUED, rides existing Qnet check): 3891 identity
  forgery as a durable G1a entry vector, composed with any local elevation.
- **Chain 5 "Samba crossover"** (REFOCUSED, 2026-12-01 session 11 — was
  QUEUED-behind-banner): the banner landed. Samba **3.0.37** captured via
  authenticated session-setup (note 11); CVE-2017-7494 (SambaCry) is
  BELOW its 3.5.0 floor → closed for this build. The chain refocuses to
  the 2009-2012 Samba 3.0.x CVE corpus on a now-confirmed-reachable,
  credentialed service: flagship candidate CVE-2012-1182 (unauthenticated
  PIDL RPC heap overflow, "3.x before 3.4.16", public Metasploit module)
  plus the smbd-native CVE-2012-0870. Gates: Q33 (smbd uid + RPC
  endpoint reachability). Any overflow payload needs an owner-approved
  ADR first; read-only pipe enumeration is free. Session-10 history: the
  Q32 presence puzzle (MSC-ON suppression) was solved by the owner's
  MSC-OFF toggle — SMB work requires MSC OFF (runbook rule).
- **Chain 6 "Desktop-role flip"** (BACKLOG): invert the direction — use the
  desktop's trusted role in the pairing/Samba-over-USB protocols; only
  valuable with a device-bound relay verb; scratch-space rule applies.
- **Chain 7 "Cross-version harvest"** (DEFERRED): diff 2024-2026 QNX advisory
  bug classes against the BB10 fork's actual binaries (A16/A3 corpus); best
  long-term AI-automation workload; sequenced after Q30 parser-reachability
  facts.

Parent avenue: A17 remains the ATOM-hunting avenue; A18 composes its atoms.
Q31 opened alongside (crash-atom victim identification; procfs version
bracket) — see open-questions.md.

## Cross-avenue: Discord recon

Ask the Android-on-Passport community (Discord linked from the Helmbold
video description) whether retail and prototype boot chains are signed
under the same root, and why their retail route needs an eMMC swap rather
than a raw write. Feeds A16 and Q5. Sending messages is the owner's call.
