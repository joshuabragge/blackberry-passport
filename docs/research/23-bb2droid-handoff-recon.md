# Research note 23: bb2droid + BBAndroids — two halves of a software-only Passport boot route (session 48)

Date: 2026-12-08
Branch: sessions/session-48-bb2droid-recon
Status: DESK RESEARCH COMPLETE (first sweep). All claims below carry
retrieved sources; repos cloned locally under `downloads/` per the
no-binaries-in-repo convention.
Serves: ADR-0010 P2 exit gate (with Q38); roadmap P2 step 1 (WI0
extension). Companion to note 22 (WI0 dossier).

## Decisive observation

Two independent community projects, neither targeting our exact goal,
together supply BOTH halves of a software-only native-boot route for the
retail Passport — a route neither achieves alone and nobody has yet
combined:

| Half | Project | What it proves | Retrieved source |
|------|---------|----------------|------------------|
| (i) Software-only, no-flash "handoff" out of QNX into a foreign kernel | meowingwhitey/bb2droid (Android 12L on BlackBerry Classic, SQC100-1) | BB10 boots normally; a root-side loader under BB10 stops QNX on all cores and jumps to a Linux kernel in RAM; Android runs from microSD; NOTHING is flashed; a watchdog reset returns BB10. Reversible by construction | github.com/meowingwhitey/bb2droid (README, docs/architecture.md, docs/porting.md — retrieved 2026-12-08) |
| (ii) A working Linux kernel + device tree for OUR SoC | BBAndroids (balika011 + Guizmox: LineageOS 18.1 on the Passport) | Linux 3.4 (lineage-18.1 branch, `msm8974pro-pm8941-wolverine*.dts`, `lineageos_wseries_defconfig`) demonstrably drives the Passport hardware (display, touch, keyboard, Wi-Fi) well enough for daily-driver Android 11 | github.com/BBAndroids org + repos cloned to `downloads/android_kernel_blackberry_msm8974`, `downloads/android_device_blackberry_wseries` (retrieved 2026-12-08) |

bb2droid's own README credits balika011/Guizmox's Passport work as
"proof that BB10 hardware can run Android natively" — but their
conversion is eMMC-level (excluded by ADR-0001), while bb2droid's
method is software-only but Classic-only (MSM8960, not our MSM8974).
The unholy combination is unoccupied territory.

## 1. bb2droid in depth (the METHOD half)

Sources: README.md, docs/architecture.md, docs/porting.md, all
retrieved 2026-12-08 from github.com/meowingwhitey/bb2droid at commit
d82253ba (main). Claims below are from those documents, not inference.

### 1.1 The handoff architecture

- BB10 boots untouched from eMMC. A root-side `handoff-loader` under
  QNX: parks CPU1 in a preserved-memory stub, masks interrupts, kills
  MMU/caches on CPU0, jumps to a bare-metal payload that copies kernel
  + ATAGs + ramdisk into RAM and enters the kernel (r0=0, r1=machine id,
  r2=ATAG addr). One-way; restart = watchdog reset back through the
  stock signed chain into BB10.
- Linux runs from microSD only; eMMC never registered. Kernel board
  code is written for "hot takeover": it takes over display, SD slot
  and peripherals in whatever state BB10 left them, without
  re-initializing what it cannot set up.
- Safety engineering worth stealing: build-time disassembly checks
  (privileged writes confined to masked sections; dry-run copy differs
  only by no-op'ing each privileged write), three-layer address
  validation (host-time payload header, loader re-check, payload
  deny-table), rehearsal mode (everything armed=false), preserved-memory
  trace objects readable from BB10 after a reset.

### 1.2 The watchdog problem (the real difficulty)

Three independent watchdogs outlive QNX and each must be serviced or
the phone resets (into BB10 — the failure mode is benign):
- AP watchdog (SoC timer block): ~55 s timeout; payload pets while
  copying; kernel reprograms it.
- PMIC watchdog (PM89xx): petted every 40 s by BB10; paused via a
  stock command at the launch moment; kernel re-arms and pets at 20 s.
- TrustZone watchdog: a stock daemon sends token-based pets every
  480 s; tokens derive from a counter PLUS a hash of the daemon's own
  memory; cannot be switched off. bb2droid recomputes tokens
  read-only and passes the state to the kernel, which keeps petting
  with the stock SCM command every 240 s.
The TZ watchdog profile is FIRMWARE-BUILD-SPECIFIC (identified by
size+SHA-256 of the two stock executables involved) — for us that
means a bespoke reverse-engineering task against OUR 10.3.3.2137/3216
build, identified by bb2droid as "the hardest part of a port".

### 1.3 Porting checklist (what we'd owe for the Passport)

Per docs/porting.md, all measurable READ-ONLY from a rooted BB10 shell:
- RAM map (`tools/ram-map`); preserved-memory region + free-tail
  (reserve object, reset, confirm survival) — our Q13/post-P1 access
  covers this.
- AP/PMIC/TZ watchdog states; BB10-leftover register state
  (`tools/register-dump`); which rails stay on (Classic lesson: the
  SD slot is powered only while BB10 is reading the card).
- Park-and-release of the secondary cores (Passport: FOUR cores vs
  Classic's two — mechanism identical, stub must handle 3 parked
  cores).
- Kernel: their `devices/_template/` skeleton exists for exactly this;
  but their kernel series is MSM8960-locked. This is where BBAndroids
  substitutes in.
- Honest caveat, theirs: "a good deal of the common code still carries
  Classic values". A port is a project, not a config change.

## 2. BBAndroids in depth (the KERNEL half, and the exploit read)

Sources: BBAndroids org page; repos cloned 2026-12-08:
`downloads/passport_stage3`, `downloads/android_kernel_blackberry_msm8974`,
`downloads/android_device_blackberry_wseries`, `downloads/imggen`,
`downloads/lk`. Community provenance: r/blackberry posts by guizmox44
(retrieved 2026-12-08); balika011.hu conversion guide (URL known,
fetch TIMED OUT this session — read owed).

### 2.1 passport_stage3 — "secure boot exploit" decoded

~400 lines of C total. It is a from-scratch REIMPLEMENTATION of the
Passport's PBL (apps-side) and RPM boot stages, hardcoded to MSM8974
physical addresses (PBL region 0xFC010000, stage3 entry 0xFE800000,
loaded at 0xFE820000), which REPLACES the stock authenticators:
- `pbl_authenticate_sbl()` simply sets the SBL1 entry pointer from the
  loaded image header and RETURNS 0 — secure boot is neutered by
  substitution, not by a signature bypass.
- The RPM side enables debug mode (GCC_WDOG_DEBUG 0xFC401780),
  sets BOOT_PARTITION_SELECT (0xFC4BE0F0) = 0x5D1, resets apps, and
  signals the fake PBL to proceed.
- The fake PBL parses the eMMC GPT itself (SBL1 partition found by
  well-known Qualcomm type UUID), loads SBL1, and runs it WITHOUT
  verifying the MBN signature chain.

CRITICAL FINDING for Q38: stage1/stage2/stage3.mbn are written into
BOOT0/BOOT1 partitions (per imggen: boot_file_list = hwi, stage1,
stage2, stage3, bbss, sbl1r, tzr, rpmr, sdir, abootr) — i.e. the whole
chain is delivered via RAW EMMC WRITE. On retail units that write is
only possible after desoldering the chip (hence the eMMC-swap
requirement). So the "exploit" is not a software vector INTO a locked
phone; it is what you flash ONCE the chip is writable. Consistent with
note 22's primary-source finding. HOWEVER — it is decisive evidence
for lane (a) (Q38's raw-eMMC-write-from-QNX lane): the boot partitions
contain NO hardware-enforced write protection that survives the chip
being written; the security is upstream (signed chain + no in-OS write
path), not a fuse locking the media. If provisioned root can write raw
eMMC from QNX, this exact stage1/2/3 chain is what lands.

### 2.2 The kernel we would inherit

- Branch: lineage-18.1 (Linux 3.4, CAF msm8974 base, 32-bit ARM).
- Device tree: `msm8974pro-pm8941-wolverine.dts` +
  `msm8974-wolverine.dtsi` (model "MSM 8974 WOLVERINE"; board-ids for
  wolverine na/vzw/sprint/emea + windermere variants; qcom,msm-id
  <217 0x10000>). Sensors, Synaptics DSX touch/keyboard (firmware
  blobs `passport_display.bin` / `passport_keyboard.bin`), panel,
  battery (BQ28400) — all present in-tree.
- Device tree: `downloads/android_device_blackberry_wseries`
  (BoardConfig: TARGET_KERNEL_SOURCE kernel/blackberry/msm8974,
  config lineageos_wseries_defconfig, cmdline
  `androidboot.bootdevice=msm_sdcc.1`, SELinux permissive).
- Gap analysis for a bb2droid-style handoff: this kernel expects a
  COLD boot from the fake-PBL/aboot chain (LK hands it ATAGs/device
  tree at fixed offsets, base 0x00000000, tags 0x01E00000). The
  bb2droid side needs it to boot HOT from a handoff payload with BB10-
  leftover state — the same adaptation bb2droid itself did to an
  MSM8960 Sony tree. Real work, but bounded: init/clock/pin/pinctrl/
  panel-bringup-on-live-state, not a new kernel.

### 2.3 imggen (partition-layout oracle)

Even if we never flash, imggen is the reference for the boot0/boot1
partition layout (its GPT tables name every partition: sbl1/rpm/tz/
sdi/aboot in user; hwi/stage1-3/bbss/sbl1r/tzr/rpmr/sdir/abootr in
boot) that lane (a) raw-eMMC work (Q13/Q38) must target. It also
contains the retail-vs-prototype discriminator logic (build-info
"secure" flag; wolverine PCB rev < 5 rejected — hardware revision
matters, cf. Q16).

## 3. Impact on the plan

1. **Q38 gains a THIRD lane (c), and it is the strongest yet.** Note
   22 narrowed Q38 to (a) raw eMMC write from QNX host, (b) EDL/
   firehose. Lane (c): bb2droid-style handoff — write NOTHING, boot
   Linux from RAM/microSD under control of a root-side loader. It
   evades the eMMC question entirely, sidesteps ADR-0001 tension,
   and its failure mode is a benign reset into BB10. P2's exit
   question ("does a software-only Nura path exist?") now has a
   credible YES answer that we can defend in the gate ADR.
2. **The kernel gap (session 37b's "no Linux kernel exists" finding)
   is closed for L3 purposes.** Session 39/41 established the BB10
   userland's "Linux 3.2.41-QNX" string is a shim — true then, but
   irrelevant now: BBAndroids' 3.4 lineage-18.1 tree runs on this
   exact SoC and board. The from-scratch-kernel fear is retired;
   the remaining work is hot-boot adaptation, not creation.
3. **Sequencing fits the existing gates.** The handoff loader runs
   AS ROOT — P1 (provisioned root) is already the prerequisite and
   remains the next mile. The measurement checklist (RAM map,
   preserved memory, watchdog profiles) is read-only and can run
   post-P1 in the P2 window; the 10.3.3.2137 TZ watchdog profile
   work parallels A16/Q13 lane (a) recon with the same access.
4. **ADR-0001 audit: lane (c) is CLEAN.** No soldering, no chip-off,
   no flash writes, single device unharmed (reset = BB10 returns).
   The eMMC question only re-enters if lane (c) fails and we fall
   back to lane (a) — which is ALSO software-only in the sense of
   ADR-0001 (write from the running OS, no disassembly) but carries
   real brick risk and needs its own ADR. bb2droid's own risk list
   (watchdog reset as the only reset path; charging unmanaged under
   Linux; weak security on both sides) transfers as our risk
   register for the eventual bring-up ADR.
5. **Outreach sharpened (Q39).** bb2droid's author (meowingwhitey) is
   a second live target alongside Igor/balika011: their porting doc
   explicitly invites new-device ports ("open an issue first"),
   and their Classic values are the template. A Passport port
   proposal to bb2droid, WITH our measurements contributed, could
   offload the hot-boot kernel adaptation to an active expert —
   exactly the M11 community-state lesson applied.

## 4. What this note does NOT establish

- Whether the Passport's four cores park/release identically to the
  Classic's two (assumed by symmetry; untested).
- Whether OUR 10.3.3.2137 firmware's TZ watchdog uses the same token
  design as the Classic's 10.3.3.3216 (probable — same era, same
  vendor — but the profile is per-build by definition and must be
  measured).
- Whether the wolverine device tree's board-id values match OUR
  SQW100-1 hardware revision (imggen's rev table suggests revisions
  matter; Q16 owes an answer).
- That the handoff will work at all on MSM8974: nobody has run
  bb2droid's method on anything but one Classic. It is evidence of
  plausibility, not of success.
- balika011.hu conversion guide contents (fetch timed out; read owed
  before any lane-(a) or outreach step).

## 5. Ranked next actions (all read-only / desk unless marked)

1. Read balika011.hu conversion guide (timed out this session).
2. Q13 lane-(c) pre-work: from the BBAndroids dts + imggen GPT, draft
   the Passport measurement checklist (RAM map, preserved memory,
   AP/PMIC/TZ watchdog) ready to execute the moment P1 lands.
3. Open an issue on meowingwhitey/bb2droid introducing a Passport
   port interest + our assets (root, measurement tooling, kernel
   pointers) — community-state rule M11; also message Igor with the
   lane-(c) framing (was the handoff ever attempted?).
4. Fold lane (c) into the P2 gate ADR draft as the leading candidate
   answer.
5. (Post-P1 only) Execute the read-only measurement checklist on the
   device.

## Sources (retrieved 2026-12-08)

- github.com/meowingwhitey/bb2droid — README, docs/architecture.md,
  docs/porting.md (commit d82253ba)
- github.com/BBAndroids — org page; repos cloned: passport_stage3,
  android_kernel_blackberry_msm8974 (lineage-18.1 branch),
  android_device_blackberry_wseries, imggen, lk
- reddit.com/r/blackberry — guizmox44 posts: "Lineage OS 18.1 -
  Priv and Passport" and "Lineage OS 18.1 on Blackberry Passport"
- balika011.hu/blackberry/guides/passport/conversion.php — URL
  known, fetch TIMED OUT (owed)
- lpcwiki.miraheze.org/wiki/BlackBerry_Passport (via web search
  result text, 2026-12-08)
- Internal: note 22 (WI0 dossier), ADR-0010, ADR-0001, Q5, Q13, Q38,
  Q39, session 39/41 records (fake-kernel string), session 37b
  (kernel hunt)
