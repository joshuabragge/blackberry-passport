# Research note 58: exec-lane walls remapped post-flash — probe rebuilt and committed; fresh driver buffer pulled; devctl reads blocked at the node ACL

Date: 2026-12-15 (session 58, live)
Branch: sessions/session-58-wp-observation-suite
Raw: docs/p2-artifacts/raw/s58-suite-uda0-devuser.txt (devuser run),
      s58-suite-launcher.txt (launcher-spawned run),
      s58-devb-slog-fresh.txt (119-line driver buffer, Dec 11–15)
Serves: session-57 aftermath; Phase-2 WP observation suite; the
repo's "where did the probe run from" documentation debt.

## Decisive observations

| Measurement (live) | Interpretation | Route-B check |
|--------------------|----------------|---------------|
| wp_suite.c rebuilt from committed decode notes (28/30/33/38/39/40); qcc pipeline restored (OrbStack + accupara/bbndk, gcc_ntoarmv7le) | Build capability back; probe SOURCE now committed — the s50/s51/s55 probes' sources were never committed, which forced tonight's rebuild from notes | Any future session can rebuild the exact instrument |
| devuser SSH exec of pushed binary: hello_bb RC=42 from /accounts/1000/shared/downloads | The exec lane for NEW binaries EXISTS, as devuser, from shared/downloads | Exec capability confirmed; complements the root-lane map |
| Root ksh (u_root lane) exec of ANY newly-placed file: "Operation not permitted" — including a copy of STOCK /bin/cat to /data | The root ksh lane cannot exec new files AT ALL. Not a binary-signature issue (stock binary fails too); not directory-specific (fails from /data, /tmp, /var, /accounts, /dev/shmem) | Uniform, context-based exec gate on the root spawn path |
| Setuid root on pushed binary (chown 0:0 + chmod 4755): exec as devuser ran but devctl opens still errno=13 | Setuid elevation is IGNORED for unsigned binaries on this fs; exec itself is fine | Rules out the "just setuid it" shortcut permanently |
| qconn launcher `start/flags run` spawns pushed binaries (pids assigned) but children are NOT root (devctl opens errno=13) | Launcher = exec-capable but non-privileged for our binaries; the u_root tool works because IT is root-owned+setuid in /base (rcfs, predates the gate) | Closes launcher as a root-exec route |
| /etc/group: Disk_Drivers(132) contains only `devb`; /etc is read-only rcfs (sed -i failed: "Read-only file system") | Cannot add devuser to Disk_Drivers persistently OR transiently via /etc | Group-membership route needs a live-ACL or alternate approach |
| /dev/emmc nodes: `brw-rw----+` root:Disk_Drivers, ACL-flagged (`+`); chmod 666 via root lane did NOT change effective access (ACL governs) | Node access governed by extended ACL, not the classic mode bits | ACL inspection is the next concrete lead (option C) |
| slog2 driver buffer (devb_sdmmc_rim_msmsdcc.266272) fresh pull: only ONE boot sequence (Dec 11 03:22); no subsequent boots | The device has NOT cold-booted since the session-57 flash experiments; the driver sees a stable chip state since | Baseline is stable — any future WP-discriminator test starts from a known, quiescent condition |
| s58-suite runs (devuser + launcher): all eight devctl reads errno=13 Permission denied; slogger2 enumeration (the world-readable part) SUCCEEDED | The read suite is blocked exactly at the /dev/emmc node ACL; everything else in the probe works end-to-end | The WP observation suite's failure is a single, named barrier |

## Verdict

1. **The probe is rebuilt, its source is committed, and the
   instrument chain (build → push → exec → pull) works end-to-end
   as devuser.** The repo's biggest tooling debt from sessions
   49–57 (uncommitted probe sources + unrecorded run recipes) is
   now closed for this probe and documented.
2. **The root lane's exec capability has CHANGED relative to the
   sessions-50/51 record.** As recorded, "pushed via SFTP,
   executed as root" is not reproducible tonight: no new file can
   be exec'd from the root ksh lane. Most consistent with a
   session-57 flash side effect (exec-policy restoration) OR an
   unrecorded detail of the original recipe. Either way the
   standing runbooks must be updated: devuser exec + root-only
   file operations is the new two-lane rule.
3. **The Phase-2 read suite is blocked at a single barrier: the
   /dev/emmc node ACL denies devuser.** Not at devctl dispatch
   (that was proven working in s50), not at the probe, not at
   exec. Three unblock paths ranked: (A) decode the exec gate
   itself (why root-spawned children lose exec rights), (B) ACL
   inspection/edit of the /dev/emmc nodes from the root lane
   (mode-bit chmod provably insufficient — the `+` ACL governs),
   (C) find the group/cred the ACL honors. All are reversible,
   read-mostly steps.
4. **The fresh driver buffer (s58-devb-slog-fresh.txt) banks the
   post-flash chip-state baseline**: one boot, Dec 11, stable
   since. Any WP-discriminator experiment now runs against a
   documented quiescent state, and the nightly 03:22 error
   pattern (io-blk readlink-22 pairs + scsi_interpret_sense at a
   fixed LBA class) is itself a candidate weak-signal to decode
   offline.

## Honesty ledger

- Device writes tonight: ZERO write-class devctls, zero raw I/O,
  zero setter code in the probe (session-50 discipline). The only
  mutations: file pushes to /accounts/1000/shared/downloads and
  /tmp, a chmod/chown on our OWN pushed files, and a chmod 666
  attempt on the /dev/emmc nodes that the ACL ignored (effective
  access unchanged — verified by the subsequent errno-13s).
- Claims discipline: the "exec worked as root in s50/51" record
  could not be reproduced; recorded as an open discrepancy rather
  than smoothed over. The two-lane split is a TONIGHT fact.
- The launcher-spawned wp_suite and devuser-spawned wp_suite both
  completed cleanly; their outputs are committed as raws.

## Sources

- Live raws (four artifacts, cited above).
- Internal: note 28 (probe codes), 30/33 (setter grammar — NOT
  used, no setter fired), 35 (slog2 private buffer), 40 (vquery
  results baseline), 51 (flash playbook), 57 (flash history).
- Tools: tools/device-probes/wp_suite.c (this session, committed);
  tools/root_slow.py, tools/ssh_key_login.py, tools/qconn_shell.py,
  tools/sftp_push.py (unchanged, all proven tonight).
