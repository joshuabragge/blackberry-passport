# FLASHING PLAYBOOK — Passport SQW100-1, firmware 10.3.3.2137 (DEV train)

Status: BINDING — consult before EVERY flash (established 2026-12-09,
session 57, after two avoidable failed-flash evenings).
Derived from: notes 30/31 (R4 post-mortem, R5 success), session 57
operations log, note 50 (hash discipline).

## Rule 0: never flash an unproven image without a control plan

R4 lesson + session-57 lesson: an image that passes every OFFLINE
check (parse, checksums, file-fidelity sweep) can still be rejected
by the boot chain. Offline validation is necessary, not sufficient.
Before flashing any newly-COMPOSED image: state what a boot failure
would mean, what the control experiment is, and confirm the restore
container is hash-verified on disk.

## Package shape (BINDING)

- Flash SPLIT `.signed` pairs: OS container + radio container.
- NEVER feed wrapped cap-format autoloader exes to the flash verb —
  they fail at 0% every time (R4 try 1, R5 try 1; three data points).
  Split them first with `bb10mt split`.
- MULTI-FILE MEANS ONE COMMA-SEPARATED `-i` ARGUMENT:
  `-i os.signed,radio.signed` → tool prints "Flashing 2 files..."
  Separate `-i` flags or bare lists → "Flashing 1 files..." (sic) —
  only the FIRST file writes; observed session 57.
- Factory container shape check before flash: qcfm magic
  (0x6d666371) at head; entry counts 8/9 at head[0x44]/head[0x84]
  (R4 post-mortem: manual `pack -c` emits 5/8 and the device
  boot-LOOPS it; batch-built is 8/9 and boots).
- Prefer SURGICAL SPLICES over repacks when modifying an existing
  container: splice component 0 (IFS) at container offset 0x188,
  keep header (0..0x188) and all later components byte-identical.

## Invocation mechanics (BINDING)

- bb10mt flash REQUIRES A REAL TTY. Without one it dies SILENTLY
  with zero output (session 57: six silent failures diagnosed).
  Always run under the PTY wrapper: `python3 /tmp/s57_flash_pty.py`
  pattern (pty.fork + select loop; feeds password 1234 at prompt).
- Run DETACHED (nohup + disown) so tool timeouts never kill a
  live flash. NEVER use blanket `pkill -f bb10mt` while a flash
  may be live — mid-write kills are the R4 hazard. Match PIDs
  precisely, and only before starting a new attempt.
- Exactly ONE flash process at a time. Orphaned instances contend
  for the USB device and wedge the lane.

## Device states & LED semantics (validated R4/R5)

- SOLID GREEN, powered off + USB plugged = flash-receptive BootROM.
- BLINKING RED = boot cycling; also re-presents BootROM every cycle,
  so a flash can catch a cycling device (no cold-plug needed).
- Blinking red IMMEDIATELY after flash can ALSO be healthy first
  boot — do not declare brick from LED alone; read the log.
- LED DARK + no ping/22/4455 = powered off or USB not enumerating.

## USB/physical prerequisites

- Mac-side link-local 169.254.x (en7 = 169.254.99.99/16) up for
  BootROM/network lanes. Direct cable to the Mac, never a hub.
- If USB does not enumerate (system_profiler SPUSBDataType shows
  no RIM/BlackBerry entry), the flasher CANNOT see the device no
  matter what the LED says. Fix physically before blaming tools.
- Cold-plug to enter BootROM: power off fully (hold power 20s),
  THEN plug USB. A warm-off device may present nothing on USB.

## Pre-flight checklist (every flash)

1. Verify restore base hashes: `shasum -a 256 downloads/q41-flash/
   base.0.*` vs docs/p2-artifacts/raw/s56-stock-image-hashes.txt.
2. Verify the candidate files' hashes against their banked values.
3. Confirm no bb10mt processes running: `ps aux | grep bb10mt`.
4. Confirm device state (LED) and USB enumeration.
5. Owner go/no-go (explicit, for every flash — no exceptions).
6. Fire under PTY wrapper, detached; monitor by READING THE LOG
   (`tr '\r' '\n' | grep -vE '^\s*$|^\['` for clean lines).

## Success/failure semantics

- Success marker: "Send signature" + "Done" PER FILE, then
  "Rebooting phone...". The trailing `Init: LIBUSB_ERROR_OTHER`
  is COSMETIC (present on every successful R4/R5 flash).
- Partial write/stall (e.g. 76% freeze): do NOT reflash blind;
  kill precisely by PID, power-cycle device, reflash same pair.
  The loader rewrites from 0%; partial writes are recoverable.
- First boot after flash is SLOW. Give it 10+ minutes before
  declaring a boot loop.
- KNOWN BOOTABLE CONTAINERS (restore options, hash-verified):
  - `downloads/r2-rehearsal/base.0.signed` + `base.1.signed`
    (factory-pristine; NO root/sshd payload — port 22 will NOT
    listen on this image; dev-mode toggle won't change that).
  - `downloads/r5-split/r5-os-autoloader-patched.0.signed`
    + `downloads/r5-radio-autoloader.exe` (sha256 a8e769f4f001…
    / 52cdf1ea…) — ROOTED image, boots, installs sshd/root keys
    via first-boot chain (session 31: proven 2/2 at 100%).

## Known-bad images (do not reflash without redesign)

- mkifs-rebuild candidates (session 56 verbose IFS): boot-cycle
  the device. Suspect: +4KB preboot drift (0x5e20 vs stock
  0x4e20) from every mkifs rebuild. Fix path: 30-byte chunk
  splice inside uncompressed ifs_variables.sh (see note-57 draft)
  keeping startup/preboot byte-identical — NOT yet built.
