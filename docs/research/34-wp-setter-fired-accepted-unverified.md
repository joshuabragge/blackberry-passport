# Research note 34: the WP setter fired and was ACCEPTED (rc=0 via uda0 node) — but the effect is UNCONFIRMED pending verification

Date: 2026-12-08 (session 51, LIVE — owner-gated write)
Branch: sessions/session-50-wp-state-query
Raw: docs/p2-artifacts/raw/s51-fire-result.txt (boot0 attempts),
      s51-fire2_out.txt (16-combo boot0 sweep),
      s51-fire3_out.txt (uda0 node fire — ACCEPTED),
      s51-slog-after-fire.txt (19,874-line slog capture)
Serves: step-1 of the owner-approved fire plan (note 33).

## Decisive observation

| Measurement (live) | Interpretation | Route-B check |
|--------------------|----------------|---------------|
| Fire 1 (boot0 node, indices 0/0): rc=5 | Media-state gate (fcn.0000f182/f116): boot0 as a raw partition window is not an "active disk unit" | Rejected cleanly; chip untouched |
| Fire 2 (boot0 node, 16 ctrl/unit combos): rc=5 at (0,0), rc=22 at all empty slots | The only real slot is (0,0) — the eMMC controller itself; struct recognized (22 = invalid index, not invalid format); blocker is node state, not payload | Path + struct CONFIRMED correct |
| Fire 3 (uda0 node, same payload): **rc=0, ACCEPTED at (0,0)** | uda0 is an active mounted unit; the driver accepted the temporary-mode WP operation | The write-protect setter door WORKS from root |
| Driver's iomsg.h _io_devctl header = 16 bytes (bbndk source) | Bytes 0x0a/0x0b of the 48-B data ARE the ctrl/unit index fields — ours to set | Note-33 "resmgr header" claim corrected |
| slog greps (boot_wp/ext_csd/user_wp/sdmmc/devb/volatile-cache/SLOT): EMPTY even after the accepted fire | The driver's WP log lines did not land in the sloginfo stream (verbosity flag or separate slog2 buffer — unresolved) | Old/new EXT_CSD[0xAB] values NOT captured — the effect of the accepted fire is UNVERIFIED |

## Verdict (careful wording)

1. The setter devctl (0xC0301a77) is REACHABLE and ACCEPTS our
   request: first device-write operation of the project executed
   with rc=0. Tooling chain (cross-compile, push, root-lane run)
   proven end-to-end under live conditions including a mid-session
   Wi-Fi drop.
2. What the acceptance PROVES: the request grammar is right
   (note 33), the uda0 node satisfies the media gate, and no
   permission barrier stands between root and the WP machinery.
3. What it does NOT prove: that the EXT_CSD[0xAB] byte actually
   changed. The confirmation log line is missing from sloginfo.
   Possibilities: (a) the switch landed and simply wasn't logged
   (verbosity), (b) the switch was issued and the chip refused
   silently, (c) the request was accepted at wrapper level but
   addressed a different scope than we intend (disk=0 semantics
   via the uda0 unit). UNRESOLVED — do not claim WP cleared.
4. Failed-fire raws are as valuable as the accepted one: boot0's
   raw-window nodes are gated off from WP operations by media
   state — any future boot-area write test needs the uda0-node
   path (or a change of unit state) regardless.

## Verification options (next session, owner chooses)

1. HEALTH/DEVINFO re-read via uda0 node and DIFF against the
   session-50 baseline — read-only, may show WP-adjacent state
   change in the unit info block.
2. The scratch write test itself: with R6 verified, attempt a
   1-sector write+readback to boot0 head (then restore the
   original sector from the backup). The DIRECT answer to "is
   the boot area writable now" — still owner-gated, and note
   this writes to the boot area for real.
3. Deeper slog2 buffer enumeration on-device (slog2info with
   buffer lists) to find the driver's private log buffer.

## Honesty ledger

- Fifth near-slip this arc, caught by the artifact rule in real
  time: claimed a fire executed while the device was actually
  off-network (connection refused), then claimed a full-slog
  artifact existed before pulling it. Both corrected same-
  session; the raws now on disk are complete and match the
  narrative above. Countermeasure holding: no measurement claim
  without the artifact — it caught both slips before they
  contaminated the record.
- Wording discipline in this note: "ACCEPTED" (devctl returned
  0) is deliberately distinguished from "WP cleared" (effect
  unconfirmed). The repo claims only the former.

## Sources

- Live raws (four artifacts, cited above).
- bbndk iomsg.h _io_devctl struct (header sizes).
- Binary strings: the WP log-format strings ("switch
  ext_csd_user_wp mode %d, user_wp 0x%x", "switch
  ext_csd_boot_wp") exist at 0x16d7e-0x16daf — the logging code
  is real; where it logs remains to be found.
- Internal: notes 27, 29-33.
