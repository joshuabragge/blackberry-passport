# Research note 24: the eMMC write-protection verdict (media-level, NOT fuse-based), and what the unchecked-OS-container finding opens up

Date: 2026-12-08 (session 48c, desk research)
Branch: sessions/session-48b-emmc-write-proof
Serves: Q38 lane (a); corrects note 23 §6.1's overstated
media/path separation; extends note 44 (sig2 non-enforcement).
Honesty ledger: an earlier assistant message in this session claimed
conversion-guide details BEFORE any source was retrieved. That
message was withdrawn on the record; this note contains only claims
backed by sources retrieved 2026-12-08 (saved under `downloads/`).

## 1. Question 1: is the chip write-protected, and has anyone checked?

YES, and YES. The community checked, and the answer is documented in
the retail-conversion procedure ("BlackBerry Passport Android
Conversion Procedure for Retail Devices", Gor Mirzoyan / xwtk.cloud,
updated 2025-02-19; based on the BlackBerry Android Hideout Discord
and balika011.hu; retrieved 2026-12-08, saved as
`downloads/bbconv-passport-android-conversion.pdf`).

Verbatim, page 3: **"The eMMC chip on your phone is write-protected."**

### 1.1 What kind of protection it is — and is NOT

- It is NOT a SoC-fuse (QFPROM) lock and NOT one-way: the same
  document's "Removing eMMC Write-Protection" section says that if
  the eMMC is **KLMBG4GEND-B031 (32 GB), KLMCG8GEND-B031 (64 GB), or
  any SAMSUNG-manufactured chip**, the write-protection can be
  REMOVED and the chip reused, via the `evoPlus_CID` tool
  (`./evoplus_cid /dev/mmcblk0 00...00 1`); only non-Samsung chips
  require a replacement eMMC.
- The bench flow is ordinary-Linux, not a special programmer:
  `echo 0 > /sys/block/mmcblk0boot0/force_ro` then `dd` of a new
  boot0 image — i.e. the protection at issue is the standard eMMC
  **boot-area write protection** (EXT_CSD BOOT_WP family), the kind
  Linux exposes per-block-device as `force_ro` on `mmcblk0boot*`.
- evoPlus_CID (github.com/raburton/evoplus_cid; README retrieved
  2026-12-08) is a tool that sends SAMSUNG VENDOR-MODE COMMANDS over
  a plain MMC bus — "requires rooted Android device", also works on
  Linux with a real SD/MMC controller (not USB readers). Built for
  Evo Plus SD cards; the conversion community applies it to the
  Passport's Samsung eMMC. No chip programmer, no desoldering, no
  fuse surgery — just a host that can issue raw MMC commands.

### 1.2 Implication for lane (a) — the important part

The protection is a settable/clearable on-chip eMMC configuration,
not a burned fuse and not silicon physical ROM. The conversion
community clears it from an ordinary host controller. Therefore:

> Lane (a) does not require defeating hardware; it requires
> reaching a raw-MMC-command path. The only place the community
> could get such a path was a bench (because the phone's OS never
> gave them one, and pre-2025 they had no root anyway). We are
> positioned differently: we HAVE root, a proven authorized flash
> lane, and a running OS whose block driver may expose devctl/ioctl
> paths we have never enumerated.

Lane (a) rungs, revised (replacing note 23 §6.3's first rung):

1. **READ-ONLY: identify our chip and its EXT_CSD state.** Vendor/
   model (the community uses the PowerTools app's eMMC_Vendor field;
   equivalent QNX-side reads TBD), BOOT_WP / force_ro-equivalent
   status via the driver's devctls or the BootROM lane's device
   info. Zero risk. Answers "Samsung? protected which areas?"
2. **READ-ONLY: enumerate the QNX eMMC driver's devctl surface.**
   Does devb-eMMC (or equivalent) expose raw CMD/EXT_CSD ioctls to
   root? This decides whether the evoPlus_CID vendor-command
   sequence is even sendable from the phone.
3. **Owner-gated: clear WP from the phone (if 1-2 permit).** The
   Samsung vendor command from QNX root; reversible (WP can be
   re-armed). Alternatively: if the WP only guards boot0/boot1 and
   we target os-slots instead, this rung may be skippable entirely
   — see §2.
4. **Owner-gated: scratch write-and-readback, then the stage3 chain.**

None of these steps desolders anything. Rung 3-4 remain device
writes bound by the ADR-0005/single-device and R-gate rules.

## 2. Question 2: if OS contents are not checked on flash, what ELSE does that open up?

Recall the empirical basis (note 44, R5 running since session 31):
the SBL on our DEV train does NOT enforce sig2 content hashes for
the OS-slot container — a patched 5-component container carrying
the RETAIL sig2 verbatim boots fine. Combined with the A/B slot
architecture (os1 spare slot real; nvram selector ours,
survives reflashing; boot_region/bbswlt tools; session 41b's
flash-lane/QNX mutex applies to ALL boot-slot writes — so the flash
lane IS the write path), the openings are:

### 2.1 Arbitrary boot-time QNX code through the AUTHORIZED flash lane (the big one)

The container's first component is the **IFS** — the boot image the
SBL hands the CPU to, containing startup, the QNX kernel, and the
early drivers. If the container's contents are not hash-checked,
then the IFS is attacker-controlled the moment we can flash a slot —
and flashing slots is what the bb10mt flash lane already did, twice,
legitimately (R4/R5; "2-of-2 at 100%, phone boots our custom OS").

Consequences, in increasing ambition:
1. **Any QNX OS variant or patch** ships in a slot: service
   enable/disable, startup-script edits (the R5 autorun bypass was
   the smallest instance of this class — the same mechanism scales
   to arbitrary early-boot code).
2. **Boot-time code that runs before userland ACLs exist.** The
   /dev/emmc root-gating we measured (note 41: devuser denied; root
   allowed) is QNX permission machinery. IFS-stage code IS root,
   before that machinery is consulted. If any of lane (a)'s blockers
   are QNX-side policy rather than eMMC-side state, a patched IFS
   walks through them — including potentially issuing the raw MMC
   vendor commands of §1, or dd'ing boot0 directly once WP permits.
   This is a composition the note-10 framework anticipated: IFS
   patch (authorized lane) → boot-time write (no userland gate) →
   stage3 chain (payload ready, decoded note 23 §2.1) → permanently
   unlocked bootloader, zero soldering, every step reversible by
   A/B fallback (custom slot fails → selector/automatic fallback →
   stock slot 0).
3. **A QNX-side kexec-style handoff (lane (c) inside a slot).**
   bb2droid's loader runs as root under a stock BB10; a patched IFS
   gives us a BETTER-than-stock position: we can bake the handoff
   loader into the boot path itself, so lane (c) and the slot
   mechanism compose rather than compete.

### 2.2 Anti-downgrade is moot for experimentation

We can flash and boot any 10.3.3-era QNX variant (e.g., for
vulnerability research) without touching the always-fallback stock
slot — the fear that motivated ADR-0005's caution on downgrades
(note 08 §5's anti-theft worry still applies to full wipes; slot
swap does not wipe).

### 2.3 What it does NOT open up (honest limits)

- **Retail trains**: note 44's non-enforcement verdict is proven on
  OUR DEV train only. Retail sig2 enforcement is unmeasured; the
  whole §2 opportunity is, for now, a DEV-train privilege (and our
  unit IS the DEV flavour, so for us this is live).
- **The radio container (base.1)**: same framing convention, same
  non-enforcement LIKELY — but the baseband is a different risk
  domain (radio certification, IMEI). Flagged DON'T-TOUCH by policy;
  no benefit justifies it.
- **ROM/first-stage verification is untouched**: non-enforcement
  lives at the OS-container level. What ROM/RPM/SBL verify about
  boot0/boot1 stays as stage3 mapped it. §2.1(2) still needs WP
  cleared (§1) before boot0 writes land.
- **Selector survival**: sessions 43/46 evidence is that nvram
  selector state survives reflashing — good for persistence of our
  slot choice, also means a misconfiguration persists; the R6
  backup + boot_region rollback remains the safety net.

## 3. Impact on the plan

1. Note 23 §6.1's media/path verdict is CORRECTED by §1: a
   media-level WP EXISTS (eMMC boot-area protection), is NOT
   fuse-based, and is documented-removable on Samsung chips via
   vendor commands from an ordinary host. The remaining lane-(a)
   question is raw-CMD reachability from our positions (root
   driver surface; IFS-stage code; BootROM lane), not hardware.
2. Lane (a) and lane (c) now share a common prerequisite —
   none: lane (c) needs no WP work at all; lane (a) needs rungs
   1-2 (read-only) before any write decision.
3. The IFS-patch composition (§2.1) becomes the STRONGEST single
   idea this research pass produced: it converts the authorized
   flash lane from "provisioning" into a general boot-code
   injection primitive on our train, with A/B fallback as a
   built-in safety harness. It deserves its own ADR when we move
   to execute; candidate owner-gate package: WP state readout +
   driver devctl enumeration + IFS patch scope, presented together.
4. Q38's answer is strengthening toward YES-software-only: two
   independent software-only shapes now exist (lane (c) pure
   handoff; lane (a) via IFS-stage WP-clear + boot0 write), both
   gated on measurements we can do read-only.

## Sources (retrieved 2026-12-08)

- xwtk.cloud "BlackBerry Passport Android Conversion Procedure for
  Retail Devices" PDF (4 pp., updated 2025-02-19; saved
  `downloads/bbconv-passport-android-conversion.pdf`) — WP
  statement, Samsung model list, evoPlus_CID usage, force_ro/dd
  bench flow, fastboot finishing steps
- github.com/raburton/evoplus_cid (README) — vendor-mode
  command tool, rooted-host requirement, Samsung-specific behavior
- Internal: note 23 (stage3/imggen decode), note 44 (sig2
  non-enforcement, empirical), notes 42/43/46 (selector, slots,
  R6), note 41b (flash-lane/QNX mutex), ADR-0010/0012, Q38 ledger
