# Note 67 — E4: jump rehearsal + loader build (ADR-0016 execution)

**Session:** 67 · **Branch:** `sessions/session-67-e4-jump-rehearsal` · **Base:** main @ `40582e2` (PR #85 merged: PL1 gate OPEN)

## EXIT CRITERION (pinned, before scope grows)

**E4.1 measured:** a payload placed via the proven whitelist swap → boot mint
→ uid-0 exec writes a magic+counter into a chosen physical page, enters a
masked spin, the QNX watchdog resets the device cleanly, stock boots back,
and `/dev/mem` read from a root-exec'd probe finds the magic AT THAT PAGE.
One pass = exit. (Reviewer framing: proves MAP_PHYS → write → survival of a
warm reset → clean recovery, with zero Linux complexity on the first try.)

Scope for THIS session: **E4.0 (kernel build staged/attempted, hash-recorded)
+ E4.1 (rehearsal payload: drafted, compiled, owner-gated execution).**
E4.2/E4.3 are next sessions. No device touch beyond the single owner-gated
E4.1 run.

## The ladder (reviewer's framing, adopted)

- **E4.0** — build `msm8974pro-pm8941-wolverine` zImage from the banked
  lineage-18.1 tree (`downloads/android_kernel_blackberry_msm8974`, 3.4.y,
  `lineageos_wseries_defconfig`) against the ALREADY-BUILT factory DTB
  (`docs/p2-artifacts/dtb/wolverine-5-windermere-emea-rev5.dtb`, session 62;
  do not re-derive). Toolchain: ARM GNU/Linux cross-GCC of the era 3.4
  tolerates (linaro 4.x/5.x class), NOT qcc. Output hash-recorded, not run.
- **E4.1** — jump-payload rehearsal (this session's gate; see exit criterion).
  Target page: high physical, outside QNX's working set. Selection evidence
  must be on-disk before the run (memory-map from the IFS/QNX boot data or a
  MAP_PHYS probe sweep read-only first). Success condition: magic readable
  post-reset.
- **E4.2** — MMU-off + secondary-core park + DTB pointer in r0, entry at
  zImage_base+0x8000; milestone = kernel's own early text/panic visible at
  the watched page. **Honest budget: the TZ/RPM/clock wall may surface HERE —
  the kernel may boot, print, and die on the first clock enable. That is a
  result, not a failure.**
- **E4.3** — interactive bring-up (display/touch/radio). Days, not an
  afternoon; separate gates.

## OWNER GATES (do not pass unattended)

1. First jump (E4.1) — one device touch, reboot-bound, census-class ritual
   (swap → boot-mint → exec → restore-verify → revert boot).
2. Any E4.3 work touching radio/display on the daily-driver phone without a
   verified rollback.
3. Persistence decision: loader-in-slot (becomes boot path) vs per-session
   re-arm. Reviewer's recommendation on record: loader-in-slot with
   immediate chain-exec of stock sysmond after handoff (phone keeps working;
   kernel lives or dies without bricking the slot).

## Assets in hand (checked, not assumed)

- Kernel tree: `downloads/android_kernel_blackberry_msm8974` (lineage-18.1,
  linux 3.4.y), defconfig `lineageos_wseries_defconfig`, DTS
  `msm8974pro-pm8941-wolverine-5.dts` (session 62 built the DTB from it).
- DTB: `docs/p2-artifacts/dtb/wolverine-5-windermere-emea-rev5.dtb`
  (210,924 bytes).
- PL1 context measured (note 66): uid-0 exec of whitelisted content,
  ThreadCtl IO, MAP_PHYS, /dev/mem, setuid dance, all-7 abilities.
- Census binary doubles as the E4 loader SKELETON: same placement path,
  same uid, same boot window. The loader is a payload swap, not a new
  mechanism.
- stage3 kit (balika011): QNX-side crt0/main + RPM module — prior art for
  QNX↔bare-metal glue; contains NO prebuilt kernel.

## Toolchain plan (E4.0)

- Linux 3.4.y needs an old ARM GCC. Attempt ladder: linaro 4.9/5.x images →
  Ubuntu 16.04 `gcc-arm-linux-gnueabihf` (5.4) → gcc-arm-none-eabi only for
  E4.1's freestanding payload (any version; it is 20 lines of asm/C).
- Honesty: if the 3.4 build fights the toolchain for more than the session's
  bounded effort (recorded numerically in the ledger), E4.0 outcome is
  "staged, not completed" and the session still exits on E4.1 per the
  pinned criterion.

## Honesty ledger

- Loop rule standing; incident ledger #1–#17 precede this session.
- Device writes this session: census-class only (whitelist swap), one
  owner-gated E4.1 reboot; restore + hash-verify mandatory; no flash.
- Q4 retest (interrupt EFAULT) is NOT scheduled — Linux inits its own
  interrupt controller at boot; the loader bring-up subsumes it if ever
  relevant (reviewer, adopted).

## ROUND 1 (2026-12-20): E4.0 — zImage BUILT; artifacts hashed; the case-collision lesson

### Result

`zImage` **built successfully** from `lineageos_wseries_defconfig` on the
banked lineage-18.1 tree (linux 3.4.y) with gcc 6.3 (Debian stretch
cross-armhf) in a Debian:stretch-slim container:

- `downloads/zImage_wseries_e40` — 5,371,176 B, cksum **1908353682**,
  sha256 **28d5888a5301c0e6deb4e3c979a8ceff…**
- `downloads/Image_wseries_e40` — 20,329,552 B (uncompressed)
- `downloads/System.map_wseries_e40` — 3,173,795 B
- `downloads/wseries_build.config` — the exact .config used

### Build deltas vs vanilla defconfig (recorded for reproducibility)

1. `include/linux/compiler-gcc6.h` created = copy of gcc5.h (3.4.y lacks it).
2. `KCFLAGS=-std=gnu89` — bare-`inline` header stubs (sentelic.h/lifebook.h,
   kgsl iommu) rely on gnu89 inline semantics; gnu11 leaves them undefined.
3. `CONFIG_CRYPTO_AES_ARM_BS=n` — aesbs-core.S predates mandatory IT blocks
   (binutils >2.23 rejects). Nothing else.
4. Firmware blobs not in git (`passport_display.bin`, `passport_keyboard.bin`)
   stubbed with empty files in `firmware/synaptics/` — real firmware gets
   installed from device dumps later if needed.
5. All other configs (including xt_HL/xt_hl, DSCP pair) build clean.

### THE LESSON: macOS case-insensitivity + case-colliding filenames

The tree legitimately contains BOTH `xt_HL.c`/`xt_hl.c` and
`xt_DSCP.c`/`xt_dscp.c` (upstream had both files; the collision pairs are
real and distinct). On the macOS checkout only one of each pair survives,
which is why Mac-side builds failed with "No rule to make target xt_hl.o".
The fix is NOT config changes — it is building inside a case-sensitive
filesystem: the container's local `/build` (ext4), NOT the `/dl` macOS
mount (Docker shares the host's case-folding semantics through the mount).
Script of record: `downloads/e40_build_inside.sh` (clones into /build,
patches, builds, copies artifacts out).

### Process ledger

- Attempt sequence: stretch gcc6 missing-compiler-gcc6 → KCFLAGS gnu89 →
  5 sequential config-iterating build containers → root cause found in
  `git ls-files` (both case variants ARE tracked; the macOS worktree just
  can't hold both) → container-local /build → success. Logged as
  incidents #18 (near-miss: built-in /build tree discarded with the
  container — artifact lost; recovered by re-running with copy-out).
- E4.0 outcome per the honesty rule: **COMPLETED**, not merely staged.

## ROUND 2 (2026-12-20): E4.1 preparation — target page + command cards (no device touch yet)

### Target-page selection rule (must be satisfied BEFORE the run)

The rehearsal writes to a fixed physical page that must NOT collide with
QNX's live working set. Evidence options (in preference order):

1. The QNX page-free report from the boot-time memory map (asimginfo /
   IFS build header shows reserved spans), or
2. A read-only MAP_PHYS probe sweep that reads candidate high pages and
   records which are mapped-but-zero (unused by QNX), or
3. An industry-standard hole: msm8974pro has RAM at 0x80000000.. up to
   2–3 GB depending on the SKU; the top of the second bank (e.g.
   0xB0000000 region) is a candidate IF QNX's memory pool demonstrably
   doesn't reach it — verify with /proc/boot/ps or pidin mem before the
   run.

The probe (phase2 of jump_rehearsal, run FIRST, read-only) confirms the
page's current state; then phase1 writes the magic, spins, and the
watchdog fires.

### Command cards (device interactions, in order)

**CARD 0 — channel + state preflight** (same as census Card 0; abort
conditions same).

**CARD E4.1-a — reader dry-run (read-only, root lane, no swap yet):**
```
cp the rehearsal binary into /accounts (SFTP push, cksum verify)
root exec: jump_rehearsal phase2 <CANDIDATE_PAGE_HEX>
```
PASS = the page reads as zeros (unclaimed); NO WRITE occurs.

**CARD E4.1-b — swap in the writer, owner-gated:**
```
explicit swap steps (mv → stash-verify; cp; chown apps:10089; chmod 555;
cksum verify 782392527...)
```

**CARD E4.1-c — REBOOT #1, owner-gated (THE JUMP):**
```
root exec jump_rehearsal phase1 <CANDIDATE_PAGE_HEX>  (writer runs at uid 0)
→ MAGIC written; cpsid if spin
→ QNX/system watchdog fires; device resets
```
Owner-visible risk: if the watchdog does NOT fire, the device hangs and
the owner power-cycles (proven benign; same class as previous recovery).

**CARD E4.1-d — post-reboot verification:**
```
channel up; verify stock sysmond + pathtrust trusted;
re-place the READER at the whitelisted path (swap, no reboot);
root exec: jump_rehearsal phase2 <CANDIDATE_PAGE_HEX>
```
PASS = `RESULT: MAGIC FOUND`. (Reading a post-reset physical page needs
the page to survive warm reset — true on msm8974 for DRAM retained
across watchdog reset.)

**CARD E4.1-e — full restore:**
```
restore stock sysmond (verify 3352101418 310712); reboot #2;
verify stock trusted + sysmond alive.
```

### ABORT/EDGE conditions

- Reader dry-run shows the candidate page NON-zero → pick a different
  candidate; do NOT write.
- The device does NOT recover from the watchdog within ~2 min → owner
  power-cycle; that outcome is itself recorded (watchdog failure = data,
  not disaster).
- Any checksum mismatch at any restore → halt.

### Owner gate

E4.1-a (read-only dry-run) runs WITHOUT a gate; E4.1-b/c/e (swap + two
reboots) are **owner-gated** — the request goes to the owner once the
candidate page is evidenced and the reader dry-run passes.

## ROUND 3 (2026-12-20): device evidence + PROTOCOL REFINEMENT (one swap cycle serves all three probes)

### Device evidence gathered (read-only)

- `pidin info`: **FreeMem 1844MB/3072MB** — 3 GB RAM, QNX 8.0.0 ARM,
  SMP (procnto-smp-instr).
- No syspage/asinfo readable from the ksh context; `showmem` not present.
- **QNX 8.0 has a `preservedmem` daemon** (`/proc/boot/preservedmem`,
  usage: `preservedmem -n name -U uid:gid -p path -m mode`) — the platform
  natively supports RAM content preservation across reset. Directly
  relevant: a warm-reset DRAM-retention mechanism exists on this build.

### Protocol refinement (fewer device mutations, same measurements)

The dry-run reader needs the SAME context as the writer (uid 0 via
boot-mint) — so separate swap cycles buy nothing. Consolidated plan:

1. Swap `jump_rehearsal` (782392527, 9,077 B) in. ONE reboot (mints trust
   on the rehearsal inode).
2. In the minted window:
   a. Reader dry-run over 3–4 candidate pages (e.g. 0xBFC00000,
      0xBF000000, 0xBE000000, plus one mid-range control) — record which
      read all-zeros. READ-ONLY.
   b. Write phase (`phase1 <page>`) against the cleanest candidate:
      magic + counter + spinner, `cpsid if`, watchdog fires.
3. Post-reset (the SAME inode is still at the path; the fresh boot
   re-mints it trusted): reader again → `RESULT: MAGIC FOUND` = E4.1 PASS.
4. Restore stock + hash-verify + reboot #2. Device pristine.

Total reboots: 2 (same as census). Total swaps: 2 (writer/reader are the
same file — one swap in, one restore).

### Gate request (owner)

Approval requested for: swap + reboot #1, the read+write sequence above
(one spin-induced watchdog reset), post-reset verification, restore +
reboot #2. Abort conditions as in the command cards (Round 2). No flash,
no bootloader writes, stock verified at every step.


