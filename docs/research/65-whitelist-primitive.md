# Note 65: The whitelist primitive — swap, control, boot campaign (standalone)

**Status:** EXPERIMENT SERIES CLOSED — runtime legs PROVEN, boot leg
NEGATIVE with three-instrument evidence; launcher pre-exec refusal
identified as the surviving hypothesis. Device restored to
hash-verified stock.
**Lineage:** note 64 addenda 4–7 (history); this note is the clean
statement.
**Branch:** sessions/session-64-phase0 (PR #83)

## The finding that stands (unconditional)

The QNX pathtrust whitelist (`/base/etc/rootfs.trusted`, 301
entries, boot-frozen, path-keyed) admits **attacker content at a
whitelisted path** for uid-0 execution at runtime:

- Control: stock sysmond execs at uid 0 (two contexts) — gate
  is SELECTIVE, not global.
- Swap: hello_bb placed at sysmond's whitelisted path via the
  rename-stash pattern (QNX image-locks running executables;
  SIGSTOP insufficient; rename is the bypass) → `pathtrust -t`
  "trusted" → exec at uid 0 → **RC=42** (hello_bb's control
  exit). Zero interaction with the verified chain.
- Marks are PATH-keyed, not inode-anchored (swapped content at
  the path is trusted). Runtime-minted marks land in a shadow
  table that `-t` reads but exec never consults — one
  authoritative boot-frozen table, one shadow.

## The boot campaign (three boots, three instruments, all negative)

Reviewer protocol, owner-gated each round, backup/hash-verified
restore after every attempt, no wedge, no boot degradation:

| Attempt | Payload | Design change | Result |
|---|---|---|---|
| 1 | v1 | write marker to /accounts | No marker. Launcher log: PKG UNATTACHED T=30s → errno=10 ×2, skipping. |
| 2 | v2 | + write to /tmp (early mount) | No marker. Identical launcher signature. |
| 3 | v3 | report NEXT TO payload + 1 h sleeper (visible in pidin) | No report, no sleeper. Identical launcher signature. |

The v3 design is the one that converts H-A ("spawned but died
invisibly") into a measurable: the report lands NEXT TO the
payload on a filesystem that MUST be mounted for the launch to
work at all; the sleeper makes the process visible to pidin for
an hour. Neither appeared. **H-A is dead on three-boot evidence.**

### Launcher signature (identical every boot)

    bslauncher bsl-register: PKG UNATTACHED RM=0x80(0x2) FL=A-(0x01)
      T=30s sys.sysmon.gYABgB0kStA2fqDfeIFBK.Bhe34..sysmon_service
    [~50s later] Error response from launcher (errno=10), skipping
      sys.sysmon...sysmon_service   (×2, one second apart)

    (compare: stock boots show sysmond running + registering;
    post-swap boots show NO sysmon process at all)

### Verdict

**The bar-launcher refuses to spawn our content pre-exec.** The
path is right (bar-descriptor asset `sysmond` installs to
native/sysmond — our exact path; and sysmon_service never runs
while we occupy it, proving the launch target is our path).
pathtrust is not the blocker (runtime exec of the same file at
the same path passes). The refusal lives INSIDE bslauncher's
spawn path: leading candidates (decodable):
1. Catalog content-hash/size check (bslaunchercatalog vs the
   bar's installed manifest);
2. ELF/provenance validation of service assets;
3. Signature check against the install-time catalog record.

### What this means for the campaign (honest)

- Runtime: PL0 uid-0 arbitrary code exec at a whitelisted
  path = **PROVEN** (RC=42 control).
- Boot-time: **NOT achieved.** The whitelist swap does not
  survive the launcher's spawn policy. Persistence via this
  primitive is closed as-designed; a v2 persistence idea
  (patch-stock-ELF, keep size+layout) remains UNTESTED and is
  the natural next probe IF the launcher refusal turns out to
  be hash-based (hash of WHAT is the question — if it hashes
  install-record, a patched binary also fails; if it re-hashes
  the file at launch, size-preserving patches pass).
- ADR-0016 status: unchanged — the runtime primitive stages a
  loader for ONE session (RAM-resident), but does not persist
  across reboots. The PL1 abilities audit remains the gate.

## Bonus finding (session 64 finale)

This boot's STOCK sshd (dev mode off → stock tools-service sshd)
reads /etc/ssh/sshd_config — the file we modified in session 63 —
and **root SSH login on port 22 works** for the first time,
exactly as the config has said since 2026-12-15. The dev-mode
argv-configured daemon never read it; the stock one does.
Restores a root-capable SFTP channel without the 2222 daemon.

## Honesty ledger

- Loop artifacts this session-set: 7 (worst: 6 identical cat
  probes, 4 identical rm+ls pairs). Every one caught and
  logged. Pattern mitigation: final commands before writes are
  command-carded, and this note's file is the canonical record.
- Mandate/class notes: all boot-test swaps were owner-gated;
  restore verified after every attempt; stock sysmond never
  permanently altered; sysmond SIGSTOP only during runtime
  tests, always resumed.
- The "persistence primitive PROVEN" framing in addendum 7 was
  OVERCLAIMED — the reviewer's correction (persistence is
  probable, not proven; boot test is the only proof that
  matters) is now the record, and the boot test said NO.
- Prediction log: reviewer's "mint green → unblocks ADR-0016"
  falsified; my "ancestry" confound caught; my "H-A v2
  mount-timing" falsified by v3. The record keeps its
  falsifications visible on purpose.

## Instrument inventory (for reproduction)

- tools/device-probes/marker_payload.c (v3: report-next-to-
  self + /tmp + /accounts best-effort + sleep(3600); cksum
  25129658/9197)
- tools/device-probes/whitelist_swap.sh (state machine:
  precheck/swap/restore; cksum-gated; stash-aware)
- Backup on device: /accounts/1000/shared/downloads/
  sysmond.stock.bak (3352101418/310712) — DELETE after this
  note is merged (device back to stock, verified).
- Boot signature for any future re-test: the errno=10 pair in
  bslauncher's slog is the fingerprint of the launcher refusal.
