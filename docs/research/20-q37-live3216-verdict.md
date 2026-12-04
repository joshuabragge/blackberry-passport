# Note 20: Q37 verdict — LIVE 10.3.3.3216 smbd is VULNERABLE to CVE-2012-0870 (same shape as the audited 10.3.2.159 carve)

Date: 2026-12-04
Branch: sessions/session-17-q37-live-train-verdict
Status: VERDICT COMMITTED. Q37 ANSWERED (positive). ADR-0009 rung 2
re-presented to owner with live-build evidence (gate unchanged: owner
go/no-go + fresh snapshot + respawn plan stand).

## Decisive observation

**Measurement.** Live-train smbd obtained and analyzed offline, zero device
interaction:

1. Acquired the 10.3.3.3216 retail autoloader mirror (IkerXD1437 GitHub
   release; stock retail image with only autorun::1→0 changed per the
   published README; zip sha256 7a14ee78…ffd139, inner exe sha256
   944c04fe…21db MATCHES the publisher's stated hash — artifact integrity
   verified at both levels).
2. Carved the fs-os partition (rimh header at exe offset 0x12d30c0, span
   to the radio container at 0xb3ee3400 = 2,998,993,728 bytes; sha256 of
   the exe re-verified before carving).
3. Extracted the root filesystem via the project's bb10mt rcfs pipeline
   (q37-unpack/rcfs-out/). Extracted smbd: **3,673,888 bytes — EXACT MATCH
   with the live device's /usr/sbin/smbd size** (rung-0 note 19 fact).
   BuildID c17bf926…b998c9, sha256 5f4ec65a…4a10e0e (manifest-comment
   recorded).
4. Ran the note-16/18 verdict pipeline unchanged:
   - anchor string `chain_reply: chain packet size incorrect` present at
     .rodata 0x2f9b44; sole citing function fcn.000a6904 (xref 0xa6b48)
   - full-function disassembly (463 instructions) + statics census:
     exactly THREE statics (orig_inbuf 0x38390c, orig_outbuf 0x383910,
     orig_size 0x383914); grep for a fourth slot (0x383918/0x38391c) —
     ZERO hits; NO upstream monotonicity shadow anywhere
   - guard decode identical to the old build: guard 1 `smb_off2 <= 0x1f` →
     exit_server_cleanly("Bad chained packet"); guard 2
     `orig_size >= smb_off2 − 0x20` required → same exit; both absolute
     bounds checks, neither blocks constant/oscillating offsets
   - build cite: process.c line 0x4d8 (1240), path
     dist/samba-3.0.37/source/smbd/process.c — same 3.0.37 base, same
     modestly-modified source train as the old build.

**Interpretation.** The live build's chain_reply is the SAME
custom-hardened-but-not-fixed shape as the 10.3.2.159 carve: the in-house
bounds guards survived the 2015→2018 rebuild unchanged, and the upstream
3311842 monotonicity fix is STILL absent. Constant or oscillating
in-packet AndX offsets pass both guards on every chain link — the
CVE-2012-0870 recursion trigger remains reproducible, unauthenticated,
pre-session-setup, on the binary that is actually RUNNING on the device
(size-verified match with rung-0's live ls).

**Route B.** Not needed (anchor + xref succeeded first pass, same as the
old-build analysis; note-18's pipeline transferred without modification).

## Corroboration and honest caveats

- Size match (3,673,888 = rung-0 live ls) is strong but not a hash match;
  the live binary could in principle differ in content at equal size. A
  byte-level confirmation would require copying the live smbd out over
  the legacy SSH channel (~3.6 MB, read-only, permitted, deferred as
  unnecessary: the IkerXD1437 image is retail-stock except the setup-
  bypass bitflag, and the QNX_info build timestamps extracted match the
  device's Feb-2018 stamp era).
- The analyzed image is the RETAIL train. If this device's history ever
  included a carrier or developer variation, rung-2 planning should
  re-check the live binary hash first (cheap: copy out over SSH and
  compare sha256).
- Zero payload work authorized or performed this session. Rung 2 remains
  gated on: owner go/no-go, fresh snapshot, respawn plan (note 19 F3
  redesigned plan: observe SMB service recovery across a controlled
  trigger cycle, gated identically).

## Raw captures

- 20-live3216-anchor-string-2026-12-04.txt (izz hit)
- 20-live3216-anchor-xref-2026-12-04.txt (axt sole xref)
- 20-live3216-chain-reply-full-disasm-2026-12-04.txt (463-insn pdf,
  clean)
Artifact provenance recorded in docs/sources/manifest.txt comments
(zip + exe hashes; rcfs extract path). Live-train smbd staged at
downloads/smbd_3216 (hash above).

## T1 next command (single, inherited, owner-gated)

Present ADR-0009 rung-2 gate to the owner with this note + note 19
evidence. If GO: (rung-0 completion) fresh device snapshot via the
established backup path + respawn-observation plan (trigger-cycle
observation, recovery-confirmation criteria written BEFORE the cycle);
then rung-1 benign chain; then the owner-gated rung-2 minimal
constant-offset trigger per the ADR ladder. If NO-GO: park with the
standing Q33 capability-delta pricing unchanged.
