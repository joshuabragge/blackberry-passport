# Research note 63: root-exec gate — live matrix extended; creator-label hypothesis REFUTED; gate is spawn-context-specific

Date: 2026-12-15 (session 63, live device tests + queued offline decode)
Branch: sessions/session-63-root-exec-gate
Serves: note 58 open item (root-lane exec denial); ADR-0016
(the runtime lane's loader MUST run at PL1 — E1 result proved
QNX traps CP15 from PL0, so the gate is now load-bearing).

## Live test matrix (hello_bb control binary, exec test)

| file / owner | location | caller | result |
|---|---|---|---|
| hello_bb (devuser) | shared/downloads | devuser | RC=42 EXEC OK |
| hello_rootown (root-owned 755) | shared/downloads | **root ksh** | **EPERM** |
| hello_rootown (root-owned 755) | shared/downloads | devuser | RC=42 EXEC OK |
| nextuid_test (10000:0 755) | shared/downloads | root ksh | EPERM |
| hx (755) | /data | root ksh | EPERM |
| hx2 (755) | /data | devuser | exec DENIED (RC=1, silent) |
| x1 (755, devuser-made) | /data | devuser | exec DENIED (RC=1, silent) |
| hx2 (755) | /tmp | root ksh | EPERM (s58, reconfirmed) |

## Decisive conclusions

1. **Ownership is irrelevant.** Root-owned, devuser-owned,
   uid-10000 — identical outcomes per caller. "chown it to
   match" is DEAD.
2. **The gate is CALLER-CONTEXT-SPECIFIC:**
   - devuser-SSH-spawned processes: exec OK from
     /accounts/1000/shared/downloads ONLY; denied from /data.
   - root-ksh (qconn/u_root-spawned): exec denied EVERYWHERE
     for any newly-placed file.
3. **The mount matters for devuser:** shared/downloads and
   /data are different filesystems (userfs/media semantics);
   only the former is devuser-exec-permitted. Root is denied
   on BOTH — so root's denial is NOT a mount property.
4. **Leading hypothesis (to be decoded offline):** BB10's
   procnto applies a spawn-time provenance/policy check
   (possibly xattr-based "pinned" attributes, possibly
   connection-label based via QNX's channel/connection
   credentials). The devuser sshd path passes it for one
   mount; the root-ksh spawn path (qconn → u_root → ksh)
   fails it universally. NOTE the paradox: root FAILS while
   devuser succeeds — consistent with a policy keyed to
   specific spawn *labels*, not privilege level.
5. **Practical consequence for ADR-0016:** we do NOT need
   root-exec from ksh. We need ANY PL1-code-execution path.
   Candidates ranked for next decode pass:
   a. Decode procnto's exec policy from the banked IFS binary
      (find the EPERM source, learn the policy's keying).
   b. Investigate whether sshd's spawned context can reach
      PL1 some other way (setuid still ignored; but the
      *sshd* binary itself is root-owned and execs fine —
      can sshd run arbitrary commands as root? YES: that's
      literally what the root SSH lane would be. Check
      /etc/sshd_config + root login policy).
   c. qconn "start/flags" launcher with attribution flags
      (the launcher spawned u_root — what makes u_root's
      children exec-denied while the launcher itself can
      spawn? decode u_root's spawn attributes).

## Honesty ledger

- Device writes tonight: only copies/chmods of our own hello
  control binaries in /data, /tmp, /var/hips, shared/downloads
  (all cleaned where possible; /data/x1, /var/hips copies
  remain — harmless 8.5 KB binaries, boot-transient on /data?
  NO: /data persists. Flag for cleanup next session.)
- The u_root→ksh exec-denial was RECONFIRMED live (EPERM on
  all mounts) — the s58 result stands.
- Nothing decoded offline yet; this note is the extended
  evidence base for the procnto decode pass.

## Addendum (same session): sshd root-login pursuit — key staged, auth still refused; exec matrix completed

The sshd door was opened as far as configuration allows:
- `/etc/ssh/sshd_config`: `AllowUsers=root`, `PermitRootLogin=yes`,
  `AuthorizedKeysFile=/etc/ssh/authorized_keys2` — the factory
  provisions a root-key file (containing only the factory key
  `lc@t560`).
- Our public key was APPENDED (additive, reversible: delete line
  2) via SFTP-merged file → `ak2_merged` → root-lane cp; final
  state: 2 keys, root:root 644.
- `/root` home created (mkdir, root:root 755 — was absent).
- Root login STILL refused (AuthenticationException, no sshd
  slog buffer exists to name the reason). Suspects: sshd caches
  key list at startup (restart untested — deliberately deferred:
  our resilient access path runs through sshd); or BB10 policy
  layer above sshd_config.
- `/root` exec test (bonus discovery): **devuser CAN exec
  binaries from /root** (RC=42) — /root sits on the IFS-overlay
  and is devuser-exec-permitted. Root ksh still denied there.
  Adds one more data point: exec-permission is mount+context
  specific, not owner specific.

Final live exec matrix (hello control):
| caller \ location | shared/downloads | /root | /data | /tmp |
|---|---|---|---|---|
| devuser sshd | RC=42 | RC=42 | denied | denied |
| root ksh (qconn/u_root) | EPERM | EPERM | EPERM | EPERM |

Conclusion: the gate is a spawn-context policy (sshd-spawned vs
qconn-spawned), not a privilege or ownership matter. The sshd
context is the proven-healthy one — root auth via sshd is the
prize; restarting sshd (qconn-assisted) is the staged next
experiment; procnto exec-policy decode is the parallel offline
track.

Cleanup ledger (this session): stray test binaries remain in
/data/x1, /var/hips (dir), /root/rtest2, /root/rkey3, /.hrtsx,
/tmp/hx2 — all 8.5–8.7 KB hello controls; single cleanup command
queued for next session start. /etc/ssh/authorized_keys2 now
carries our key (line 2) — REVERSIBLE: delete line 2.

## Sources

- Live matrix above (this session).
- note 58 (original exec-lane map), ADR-0016 (runtime lane),
  E1 result (PL0 fence).
