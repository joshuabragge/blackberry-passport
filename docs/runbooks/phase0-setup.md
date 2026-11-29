# Runbook: Phase 0 setup (host tools, read-only stance)

Date: 2026-11-28
Status: tools staged, device not yet touched.

## Decisions this runbook records

- Single device exists (Q16). Therefore, per the roadmap standing rules,
  **no destructive action is authorized at all** until a sacrificial lab
  device is confirmed. Everything so far and everything planned below is
  read-only or host-side only.
- Host tools are stored inside the repo tree but excluded from git via
  `.gitignore` entries (`tools/`, `downloads/`, `build/`, `artifacts/`,
  `*.bar`, `*.ndk`, `*.img`), per owner instruction: "keep everything inside
  our repo but exclude things in the gitignore".

## What is staged

- `downloads/autoroot_v4.zip` — pulled from the project's own site
  (bb10.root.sx, "autoroot v4" blog post), which is the source already cited
  in `docs/research/01-baseline-findings.md` §3 (Oleksandr / bb10root,
  guizmox, sw7ft).
  SHA-256: 151f9f0f86d3083bdec3f87115a69bb04d924f3e61697d58d8a7ee85d1a7191a
- Extracted to `tools/autoroot_v4/`. Contents include `bb10mt_*` binaries
  (macOS arm64/x64 among them) and loader config data.

## What autoroot v4 claims (to be verified before any device use)

Per the source blog post: v4 flow is bb10mt patches an autoloader image;
the resulting patched installer applies root. NOTE: running a patched
autoloader flashes firmware to the device — that is a **write**, i.e.
destructive-class. Postponed until a lab device exists.

Question raised (Q-open, add to ledger): is there a v4 path that is purely
read-only recon (e.g. pulling HWID/build info without flashing)? If yes,
that is compatible with our current stance. If not, autoroot v4 waits.

## Next steps (pending owner input)

1. ~~Owner reads the device OS build from Settings → About and reports it.~~
   DONE: SQW100-1, 10.3.3.2137.
2. ~~Check the build against the loader tables~~ DONE at variant level:
   bb10mt's internal tables cover SQW100-1..-4. Exact HWID-level mapping
   still open (needs `bb10mt info` working — see runbook/Q22).
3. Read-only inventory of the device continues; see Q22/Q23 in
   `docs/open-questions.md`.

## Snapshot / restore-point status (single-device safety envelope)

- Stock firmware autoloader: DOWNLOADED AND SHA-1 VERIFIED —
  `downloads/Autoload-SQW100-1-10.3.2.159.exe`
  (sha1 a680beffe3f939f414cb8133df6e7a279c34e328, matches archive.org
  metadata). RESTORE-POINT CAVEAT (per the 2026-11-28 review, M4): the device
  runs a DEV-signed 10.3.3.3216 image (Q24), so flashing this archived
  *retail 10.3.2.159* image would be a downgrade to something DIFFERENT from
  what is installed — subject to the bootrom MFI/SFI blocklist and date-based
  OS blocking (docs/research/03) and unknown anti-theft enforcement (Q4).
  A restore point for THIS unit's exact image does not exist yet; hunting a
  10.3.3.3216 autoloader and taking a raw eMMC read once root exists (Q13)
  are the corrective actions. Flashing remains a WRITE and stays postponed
  under the single-device rule.
- Personal user data: backing up over SMB (Wi-Fi) via `tools/bb_backup.py` ->
  `downloads/bb-backup/` (gitignored; verified). Camera/documents/photos/misc
  (~160 MB total). NOT COVERED (review M9): app data, settings/accounts,
  authenticator material, messages, and the `removable_sdcard` share —
  no vendor fallback exists (BlackBerry Link defunct). Enumerate the sdcard
  share and record an explicit accept-as-lost list before any risk-bearing
  step.
- Raw eMMC image: still requires root (Phase 0 step 7). Host disk (~26 GB
  free) cannot hold a full ~29.5 GB user-partition image; free space first.
- Settings/app data: BlackBerry Link defunct; not addressed this session.


## Known gaps

- `bb10mt info` hangs in normal USB mode (see Q22). The tool's flashing
  commands are forbidden under the single-device rule anyway.
- No device enumeration beyond ioreg; no mounted device volume yet.
- bb10mt has no documented macOS Gatekeeper allowance procedure; if macOS
  quarantines binaries on first real run, that is another host-side hurdle
  to handle.
- bb10root's older flow (unsigned BAR installs) vs v4's patched-loader flow
  may be different mechanisms; needs reconciliation before anything runs.

