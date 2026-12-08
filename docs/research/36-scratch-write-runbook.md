
## Decisive observation (added at correction, session 53b)

| Measurement (from project record, offline) | Interpretation | Route-B check |
|---------------------------------------------|----------------|---------------|
| note 37 §3: raw dd of boot0 fails ENOTTY even as root | Raw block I/O on this device is blocked by the resource manager | Consistent with hd*/emmc ACL management; no live raw-byte access exists |
| note 46: R6 completed as PPS state capture, NOT raw byte dump | No byte-for-byte boot0 backup exists to verify or restore from | ADR-0013's "R6 covers restore" claim was false; would not have helped |
| note 37 standing rule: raw block probes destabilize the service stack | Opening boot0 directly from userspace is a known-harmful operation | wp_scratch as designed violated this rule |
| session 51 rc=0 fire reached the chip ONLY through devctl | The devctl surface, not raw node I/O, is the sole proven write path | Future write probes must be devctl-mediated (P-1) or driver-config-mediated (P-2) |

## STATUS: BLOCKED (see ADR-0013 correction, session 53b)

The pre-fire audit found this runbook non-executable as designed.
Do NOT fire. Replacement paths P-1..P-4 live in the corrected ADR.
Original design retained below for the record.

> **STATUS: BLOCKED — see ADR-0013 correction (session 53b) and note
> 53-addendum.** The pre-fire audit found raw block I/O is ENOTTY-
> blocked (note 37 standing rule) and R6 contains no boot0 bytes
> (note 46), making this runbook non-executable as designed and
> the ADR's recovery claim false. Do NOT fire. Replacement paths
> P-1..P-4 in the corrected ADR.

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
