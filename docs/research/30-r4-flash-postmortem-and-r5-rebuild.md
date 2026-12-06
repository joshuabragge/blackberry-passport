# Research note 30: R4 flash post-mortem and the R5 corrected build (sessions 30-31)

Date: 2026-12-05/06
Branch: sessions/session-30-r4-flash (with R3 GO recorded 2026-12-06)
Scope: the R4 flash attempt, its failure, the live recovery, the
root cause, and the batch-mode rebuild that fixes the defect.
The owner executed the flash steps at the bench under agent
direction; all decisions per the R3 GO.

## 1. Timeline of the R4 flash attempt (honest, complete)

1. BUILD (all host-side, verified): official retail 10.3.3.3216
   base (4-way attested) unpacked; full AutoRoot v4 patch set applied
   via `qnx6 script` (single pass, all directives OK, fsck clean);
   autorun::1 -> ::0 setup-bypass present (patch.txt includes it);
   packed via `pack -c` to r4-Patched_OS.signed; round-trip unpack
   verified all five components byte-identical; assembled with
   `autoloader create` into a cap-format exe. SHA-256 recorded.
2. FLASH ATTEMPT 1 (autoloader exe form): device was ON (my error —
   BootROM only presents on cold plug); tool sat in "Connecting"
   until window timeout. No device writes.
3. FLASH ATTEMPT 2 (split-pair form, synchronous): timed out at the
   window cap mid-connecting; device state unknown; the phone
   began cycling red-LED (boot loop). LIKELY CAUSE: this window's
   process may have been killed mid-write (cannot be ruled out;
   observed device behaviour consistent with a partially-written
   OS slot).
4. Subsequent manual interlude: a 20-second power hold produced a
   brief boot-screen appearance then relapse to cycling.
5. UNBRICK LOOP attempt 1: split pair; OS wrote 100%; radio failed
   at 0% (USB timeout at the file boundary); reboot command errored
   (LIBUSB_ERROR_OTHER — cosmetic, seen on every successful run).
6. Smart radio retry loop: radio wrote 100% on try 1. Both parts
   now on device. Device continued cycling.
7. FULL RE-FLASH (consistent two-part write): both files 100% in
   one pass. Device STILL cycled after ~8 hours.
   => Conclusion: the flash CHANNEL and the WRITE were fine; the
   IMAGE our manual `pack -c` produced is what the device would not
   boot.
8. RECOVERY: flashed the Iker known-good base (r2-rehearsal
   base.0/base.1 split pair). Both files 100% on try 1. Device
   BOOTED. Owner confirmed OS up. Phone restored.

## 2. Root cause (structural, byte-verified)

Container header comparison (qcfm magic at offset 0):
- Factory container (boots, proven twice today): entry-count
  fields read 8 and 9 at head[0x44] / head[0x84].
- Our manual `pack -c` output (boot-loops): entry-count fields read
  5 and 8 — i.e. the pack verb rebuilt the container with FEWER
  structural entries than the boot chain requires.
- Session 23 had recorded this entry-count delta (08->05, -560 B)
  in the round-trip test and DISMISSED it as cosmetic container
  rebuilding. It was load-bearing. LESSON RECORDED: any container
  rebuild must be accepted against a FACTORY-STANDARD reference,
  not against our own previous pack output.
- Corollary finding: the recovered Iker/known-good base used for
  restoration is the PRISTINE FACTORY image (no root patch payload:
  use.sshd absent from its ufs). The phone is currently running
  retail-pristine 10.3.3.3216 with the original setup flow. This is
  a change from the prior AutoRoot state and is recorded as the
  new device baseline.

## 3. The corrected build (batch mode — the community pipeline)

`bb10mt batch -i <official autoloader exe> -s patch.txt` (run with
patchdata/ present in the working directory, per the session-27
cwd-relative-path lesson) produced:
- Passport_..._os.exe (3,018,732,228 B; sha256 9c00b278...775)
- Passport_..._radio.exe (47,723,084 B; sha256 52cdf1ea...245)
Saved to downloads/ as r5-os-autoloader-patched.exe and
r5-radio-autoloader.exe.

VERIFICATION OF THE CORRECTED BUILD (split of the produced OS
autoloader, then unpack, then byte inspection):
- Container entry-count fields: 8 / 9 — MATCHES the factory
  standard exactly (vs our broken 5 / 8).
- Payload markers all present: use.root @0x2703b045, use.sshd
  @0x2703b065, authorized_keys2 refs x3, sshd_config, Term49.bar
  @0x2703b0a5, autorun::1 == 0 / autorun::0 == 1.
=> Structure now matches the proven-bootable factory layout AND the
root/SSH payload is inside. This is the first image in the project
that satisfies BOTH conditions simultaneously.

## 4. Why batch mode differs from our manual pipeline

The `batch` verb wraps the entire community flow INCLUDING the
cap/autoloader packaging stage that our primitive-by-primitive
approach bypassed. The manual `pack -c` (five-component form)
emits a slimmed container the device's boot chain rejects; batch
re-emits the factory-shaped container (entry count 8/9) with the
patched components inside. The 10.3.2-era rehearsal and sessions
23/27 certified the COMPONENT pipeline only; container acceptance
was never tested on-device until now. Session 30's failed flash
was that test — failed — and this note is the corrected procedure:
**patched images for on-device flashing must be produced via
`batch` (or equivalent factory-shaped packaging), never via
manual `pack -c` of a five-component list.**

## 5. Operational lessons (all new this session)

- Flash procedure on this host: detached nohup wrapper scripts with
  <<<'1234' stdin, retry loops with per-attempt section markers in
  the log and per-section success checks (grep for 100% within the
  attempt's section). This caught the device reliably across its
  boot cycles WITHOUT cold-plug choreography — a boot-looping
  device presents its BootROM on every cycle.
- BootROM "solid green" LED state while powered off + plugged in =
  flash-receptive mode; "blinking red" during active attempts =
  boot cycling; "blinking red" can ALSO be a healthy first-boot
  phase — do not conclude brick from LED alone; read the log.
- bb10mt info probe (25 s timeout, password via stdin) is the cheap
  device-state readout; password margin tracked at every use:
  STILL 10/10 after all of sessions 21-31 activity.
- A mid-write kill of a synchronous flash window (attempt 2) is a
  real hazard of window-capped tooling; the detached-wrapper
  pattern eliminates it. Adopted as standard.

## 6. Device state after this session (new baseline)

- Running: retail-pristine 10.3.3.3216 (no root payload, no
  setup-bypass: the factory autorun::1 is present again). Wi-Fi
  re-joined by owner; dev mode re-enabled by owner.
- Channels: 4455/22/8000 all CLOSED (no AutoRoot daemon, no
  root sshd — expected on pristine retail).
- BootROM rescue path: proven under fire; password 10/10.
- Backup archives intact on host (r1-2026-12-06).
- THE PHONE IS SAFE. The R5 flash decision is a fresh owner
  go/no-go whenever they are ready; the corrected image is built,
  verified, hash-recorded, and waiting in downloads/.

## 7. Next steps

1. Owner go/no-go (new R5 decision) on flashing r5-os-autoloader-
   patched.exe + r5-radio-autoloader.exe using the detached-wrapper
   flash procedure. The previous GO covered the R4 attempt; the
   failed attempt and the new image warrant a fresh confirmation.
2. Post-flash verification plan (R5): device boots; autorun::0
   means no setup wizard; root/SSH payload live (authorized_keys2
   sshd on 22); then channel matrix re-map; then P2 recon with
   REAL root — the project's actual goal — becomes possible.
