# Research note 60: the verifier stratigraphy — three enforcement layers mapped, and the ONE unknown that decides the Linux path

Date: 2026-12-15 (session 60, live pulls + offline decode)
Branch: sessions/session-60-verifier-recon
Raw: docs/p2-artifacts/raw/s60-base-verifier.log (633,612 B),
      s60-radio-verifier.log (12,108 B)
Serves: A6/A13 (verifier recon, unchecked-OS lanes); the
note-57 pivot list; goal-anchored prioritization (owner
re-ranked the campaign: verifier lane over WP chase).

## Decisive observations

| Measurement (live pulls + strings/disasm) | Interpretation | Route-B check |
|-------------------------------------------|----------------|---------------|
| `/base/verifier.log` (633 KB) + `/radio/verifier.log` (12 KB) pulled as plain devuser | The manifest files themselves are world-readable; contents fully in our hands | Zero-privilege read lane works on the enforcement machinery |
| Header: `VSIG` magic, LE u32s: 12572 files, 628 softlinks, 5, 0, 190 — then two 20-byte digests and structured records | The slog line "12572 files and 628 soft links" is VERIFIED against the file's own header — format proven | Record-level layout still open (u16-name+SHA1 hypothesis failed; digest-then-id walk found plausible partial records — needs the module disasm to settle) |
| fsf-verifier.so found IN the unpacked boot IFS (`downloads/ifs_unpacked/proc/boot/fsf-verifier.so`, 17.5 KB) — NOT a /base file | The mount-time verifier ships in the boot image; disassembly is fully offline from here | Strings already yielded the behavior (below) |
| Module strings: per-inode hash checks (`Hash fail to MATCH on inode`), SHA-256 via dlopen'd `libhuapi.so`, mount-time only (`(re)mount()`, vnode/vfs funcs), `verifier.log` self-hash check ("Security hash mismatch on validation image") | Enforcement = mount-time hash comparison against the VSIG manifest; manifest itself anchored; algo = SHA-256 via libhuapi | Tamper-evident design, details from full disasm next |
| **On mismatch: `spawnlp` → `/proc/boot/shutdown` — "[Skipping] System Shutdown!"** | The verifier does NOT block file access; it SHUTS THE SYSTEM DOWN on any hash mismatch | Failure mode is total and fast — matches the observed session-57 cycle behavior shape |
| Mount table (s58/s60): fsf-verifier present ONLY on `/base` and `/radio` (rcfs). `/` (user0 qnx6), /data, /apps, /accounts mount with NO verifier | Runtime user-data partition is unchecked; root already achieved there; arbitrary code runs (devuser exec proven) | Consistent with note 24's unchecked-OS finding, now pinned to the exact enforcement boundary |
| The IFS boot-verification (note 57, s57 four-flash verdict matrix) CANNOT be fsf-verifier: the IFS contains the kernel itself; fsf-verifier only mounts /base+/radio after QNX is up | The IFS checker is PRE-QNX (IPL/SBL territory, boot-area images) — a third, separate layer | The boot-time checker's expected-hash source is THE open question |

## The stratigraphy (the campaign map, corrected)

1. **Flash lane (L0):** accepts arbitrary container contents;
   sig2 not enforced on our train (note 44). WE CONTROL
   CONTAINER BYTES. Proven twice (R4/R5).
2. **Boot-time IFS verification (L1):** custom IFS bytes → boot
   cycles (note 57, controlled). Checker = pre-QNX, in the
   boot area. Expected-hash source UNKNOWN — the decisive
   unknown for the whole campaign.
3. **Mount-time verification (L2):** fsf-verifier.so checks
   /base + /radio per-inode SHA-256 vs VSIG manifest;
   mismatch → spawn shutdown. Applies ONLY to the rcfs
   images. /base is read-only anyway (rcfs).
4. **Runtime (L3):** no verification; root achieved (u_root);
   devuser exec of arbitrary binaries works; user0 writable.

## The R5-vs-note-57 tension — checked, resolved cleanly

R5's patched container BOOTS (months of sessions). Note 57 says
IFS modification cycles. Resolution: R5's patch did NOT modify
IFS bytes — the root patch lives in the container's other
components/runtime state, and the boot-time IFS check never
fires. The two findings are consistent. (If R5 HAD patched IFS
bytes and booted, note 57 would be wrong; it did not.)

## Why L1's hash-source question is now THE question

If the SBL compares the IFS against a hash STORED SOMEWHERE WE
CAN WRITE (a container component table, an nvram field, a
manifest record in the flashable container), then the IFS lane
REOPENS: modify IFS → recompute hash → update the stored
location → flash → boot custom kernel = LINUX. If instead the
expected hash is hardcoded in the SBL (boot0, WP-protected,
signed), the lane is truly walled and the honest pivot is
runtime RAM-handoff (bb2droid-style) or community Toshiba-WP
knowledge.

Evidence FOR a writable hash store: the container is a
structured, flashable artifact with component metadata; the
community conversion flow rewrites boot0 wholesale on Samsung
chips implying hash re-generation is feasible; sig2 files sit
BESIDE the components as separate files. Evidence AGAINST:
none yet — nobody has looked, because L1 was only found
empirically (cycle/no-cycle), never decoded.

## Next steps (ranked)

1. **Decode the container structure around the IFS component**
   (the dossier from note 44 + stock images on disk): find any
   hash/length table entry covering the IFS. Zero risk, offline.
2. **If found:** the decisive owner-gated experiment — splice a
   cosmetic IFS change, UPDATE the candidate field, flash to the
   SPARE slot, observe. Boots → the entire note-57 wall was a
   stale table entry, and the kernel lane is OPEN.
3. **Full fsf-verifier.so disasm** (backup track): confirms L2
   details and, more importantly, `libhuapi.so` linkage —
   the SHA-256 implementation the verifier trusts.
4. Community outreach (Toshiba 032GE4 WP + boot-chain behavior)
   with the now-decoded CMD56 grammar as bait.

## Honesty ledger

- Device writes this session: NONE. Two world-readable manifest
  pulls + offline analysis of an already-unpacked artifact.
- The "checker = pre-QNX" claim is inference from layering
  (kernel lives in IFS; fsf-verifier mounts later), labeled
  as such — not yet proven. The s57 cycle observations remain
  the only L1 facts.
- The L1-hash-source hypothesis is untested; this note exists
  to make its test the next decisive step.

## Sources

- s60 raws (two VSIG manifests, cited above).
- fsf-verifier.so (in downloads/ifs_unpacked/proc/boot/, from
  session 56's IFS unpack).
- Mount table: s58 suite raws; note 41 (dev-gating); note 44
  (container dossier, sig2 non-enforcement); note 57 (L1
  verdict matrix); note 24 (unchecked-OS history).
