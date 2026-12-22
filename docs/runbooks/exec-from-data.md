# Runbook — E5: exec-fresh-content from the trusted context (session 68)

**Objective:** determine whether the boot-minted trusted context (uid 0,
all-7 abilities, note 66 census) can `execve` FRESH content on an
unverified mount (`/data`). One decisive measurement; rides the proven
two-reboot boot-window protocol — no new mechanism.

**Owner gate:** the swap + both reboots are owner-gated (census-class
ritual, same as note 66 Round 2 and note 67 Round 4). Steps marked
[GATED] pause for explicit owner approval. All other steps are read-only.

## Verdict matrix (decide BEFORE firing)

| Observation | Meaning | Consequence |
|---|---|---|
| `STAGE2` marker file + banner present | Exec gates the CONTEXT, not content from trusted parents | Boot-window tax is ONE-TIME; stage the E4 loader from `/data` |
| `execve` fails EPERM | Whitelist binds exec CONTENT per-inode, even for trusted callers | Per-iteration mint tax; Lane B (procnto spawn policy) regains gate status |
| Any other errno | New mechanism — decode before concluding | Log verbatim; do not guess |

## Cards (in order)

### CARD 0 — preflight (read-only)

Same as census/note-67 Card 0: channel up, stock sysmond verified
(`cksum 3352101418 310712`), no stash present, no leftover payload.
Abort on any mismatch.

### CARD E5-a — stage stage2 (read-only push)

```
push tools/device-probes/stage2_marker  → /data/exec_stage2   (SFTP push, cksum verify)
push tools/device-probes/exec_from_data → /accounts/1000/shared/downloads/exec_from_data
```
Note the cksums in the live log. `/data` persists across boots (note 63
ledger) — staging survives the reboot that mints the first-stage probe.

### CARD E5-b — swap first stage in  [GATED]

Standard whitelist swap of `exec_from_data` into the whitelisted sysmond
path (rename-stash → cp → chown apps:10089 → chmod 555 → cksum verify),
per `tools/device-probes/whitelist_swap.sh` semantics.

### CARD E5-c — REBOOT #1, the mint  [GATED]

Boot mints the swapped inode trusted (inode-bound model, note 66 Round 1).

### CARD E5-d — fire the probe (in the minted window)

```
root exec: /apps/.../native/sysmond          (exec_from_data)
```
Expected stdout: `E5 START uid=0 ...` then either `STAGE2 ...` (success)
or `execve-failed errno=...`. Side-channel copy lands in
`/accounts/1000/shared/downloads/exec_from_data_report.txt`.

While in the window, piggyback (each < 30 s, read-only):

1. **Qnet check** (overdue since session 9): `pidin ar | grep -i qnet`
   and `ls /dev/qnet`. Either answer closes Q46 permanently.
2. **CPSR read** from the trusted context — one `mrs r0, cpsr` added to
   the probe output (or a tiny one-liner probe). Mode `0x10` = user
   (PL0), `0x13` = SVC. Settles the PL0-vs-SVC question definitively
   before any E4.2 ISR design work.

### CARD E5-e — restore + REBOOT #2  [GATED]

Restore stock sysmond (verify `3352101418 310712`), remove
`/data/exec_stage2_ran` after capture, reboot; verify stock trusted.
Leave `/data/exec_stage2` in place for potential re-runs this session
(it is inert without a caller).

## Abort / edge conditions

- Any cksum mismatch at any step → halt, restore from backup.
- If execve succeeds but stage 2 wedges (no marker within 30 s): record,
  treat as BLOCKED-OTHERWISE, continue to restore.
- Recovery stutter after reboot is known (incident #20): allow ~15 min
  or owner power-cycle; stock re-mints trusted on clean boots.

## After the window

Journal entry (session 68, R1) with the verdict, the Qnet answer, and
the CPSR value; update `docs/open-questions.md` (Q46 close; new Q for
the exec-gate verdict); commit probe sources + runbook + raws.
