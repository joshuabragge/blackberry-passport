# Research note 35: post-fire verification — DEVINFO diff shows NO WP-state change; the slogger2 private buffer found and it is LEGACY-silenced on the WP paths

Date: 2026-12-08 (session 52, live read-only)
Branch: sessions/session-52-wp-verify
Raw: docs/p2-artifacts/raw/s52-devinfo-uda0-verify.txt,
      s52-devb_slog.txt, s52-slog2list.txt
Serves: note 34 verification options 1+2; closure of the accepted-
fire ambiguity.

## Decisive observation

| Measurement (live, read-only) | Interpretation | Route-B check |
|-------------------------------|----------------|---------------|
| DEVINFO via uda0 (264 B): 29 byte-diffs vs session-50 baseline — ALL zeroed, ALL in offsets 0xb8-0xff; every other region identical (chip string 032GE4, geometry, counters) | Runtime-statistics region cleared (reboot between sessions); NO WP-related field moved. DEVINFO does NOT carry WP state (or it is unchanged) | No evidence the accepted fire altered chip state |
| /dev/shmem/slogger2/ contains a PRIVATE buffer set for the driver: devb_sdmmc_rim_msmsdcc.266272 (slog2info -l parses it, 120 lines) | The driver's log lines go to its OWN slog2 buffer, not the shared stream — explains all the empty sloginfo greps | Confirms why the WP old/new line was never seen: wrong sink |
| Private buffer dump: startup banner "devb-mmcsd-msm8974 1.00A", cam/libcam/fs modules, fsq6 crypto domains, io-blk verbose errors; LAST entries: our 16 rc=22 sweep fires logged as "devctl-buffer returned 22" (15:52:01) and one lone "returned 22" at 16:21:16 | The buffer DOES capture devctl results — but only ERRORS. The 0xC0301a77 fire sequence (15:52 boot0 attempts, later uda0 rc=0 acceptance) produced NO line: successful WP switches are logged at a verbosity BELOW what this LEGACY buffer retains, or not at all | The rc=22s prove the plumbing; the absence of an rc=0 line is consistent with the setter's logging being compile-time (trace) or higher-verbosity gated |
| Buffer header: "SLOGGER_LEGACY" only, severity mostly 0 | This buffer captures legacy slog output only; slog2-native prints (like the WP format strings' severity) may route elsewhere or be dropped | Verbosity path: the driver was started without -v; note 41's pidin captured its args — no verbose flag present |

## Verdict

1. **The accepted fire did NOT produce observable chip-state
   change in any readable location.** DEVINFO is unchanged in all
   non-transient fields; the private buffer logged the failed
   attempts but is silent on the accepted one. Two readings:
   (a) the switch was issued and the chip silently kept its state
   (possible if the WP is permanent — the JEDEC permanent bit
   resists power-on clears), or (b) the switch cleared a power-on
   WP that was ALREADY clear (no-op write, nothing to log). The
   evidence cannot yet separate (a) from (b).
2. **The read-only verification avenue is now EXHAUSTED.** Both
   options from note 34 (structure diff, log hunt) are done,
   with artifacts. No further read-only instrument on this
   driver distinguishes permanent-WP from already-clear.
3. The io-blk devctl-error logging gives us a FREE failed-attempt
   telemetry channel (every rejected fire is timestamp-logged in
   the private buffer) — useful for the scratch-write session.
4. The 15:35:50 boot sequence in this buffer is ALSO the first
   full driver-boot capture: "Enabling volatile cache", BSP init,
   camera/fs stack — worth a side-note for the bring-up docs.

## What remains between us and certainty

Only the direct experiment: the scratch write-and-readback to
boot0 (owner-gated). It answers both surviving hypotheses at
once — if the write succeeds, WP was power-on and is NOW clear
(re-armable); if it fails with a write-protect error, the WP is
permanent and lane (a) is closed for this chip (lane (c)
unaffected). Either way the campaign ends with the truth.

## Sources

- Live raws (three artifacts, cited above).
- Private buffer: /dev/shmem/slogger2/devb_sdmmc_rim_msmsdcc.266272
  (discovered via slog2info option survey; -l filename form).
- Internal: note 34 (verification options), note 32 (read-only
  exhaustion), note 28 (session-50 baseline DEVINFO).
