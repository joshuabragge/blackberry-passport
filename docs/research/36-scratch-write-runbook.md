# Research note 36: scratch-write experiment runbook (session 53)

Date: 2026-12-08 (session 53) — owner-gated
Raw: docs/p2-artifacts/raw/s53-scratch-write.txt (pending fire)
Serves: ADR-0013; closure of the (a)/(b) hypothesis split from
note 35.

## The experiment (single binary, one shot)

wp_scratch (qcc gcc_ntoarmv7le, 13 KB) runs entirely in one
process against /dev/emmc/boot0:

    STEP1 open boot0 O_RDWR
    STEP2 pread 4 KiB head -> RAM + /tmp/boot0_head_backup.bin
          (hard abort if backup incomplete — no write happens)
    STEP3 pwrite 4 KiB seeded pattern to sector 0
    STEP4 fsync, reopen O_RDONLY, pread 4 KiB, memcmp
    STEP5 restore saved 4 KiB, fsync, re-read, verify byte-exact
    VERDICT printed per matrix in ADR-0013

## Pre-fire checklist (all must be checked on the record)

- [ ] Device reachable: port 22 OPEN (root channel up)
- [ ] R6 backup re-verified on the Mac side (cksum match)
- [ ] Binary pushed via devuser SFTP lane (no root needed)
- [ ] Private slog2 buffer snapshotted BEFORE the run (so any
      new io-blk devctl error lines are attributable to this run)
- [ ] Owner explicit OK given for THIS experiment (ADR-0013)

## Post-fire checklist

- [ ] Raw transcript saved to docs/p2-artifacts/raw/
- [ ] Private slog2 buffer re-read AFTER the run (rejected
      writes are timestamp-logged there — note 35 telemetry)
- [ ] Verdict mapped to hypothesis (a)/(b) in this note
- [ ] README milestone + journal entry

## Expected outcomes

| Outcome | Meaning | Consequence |
|---------|---------|-------------|
| STEP3 write refused (errno EIO/EACCES/WP) | WP still ACTIVE — hypothesis (a) | Lane (a) CLOSED; pivot to lane (c) |
| write accepted + readback MATCH | WP CLEAR — hypothesis (b) | Lane (a) PROVEN; stage3 chain install next |
| write accepted + readback MISMATCH | INCONCLUSIVE | HALT; investigate before any retry |
| restore failed | abnormal | Manual recovery path (R6) activated |

## Recovery strategy (owner-visible)

In-process restore runs BEFORE the verdict line prints, and is
byte-verified. If restore itself fails, the R6 full-chip
backup (verified this session) restores boot0 head via the
flash lane (bb10mt), which is independent of this driver.
