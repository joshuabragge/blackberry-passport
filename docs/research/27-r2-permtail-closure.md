# Research note 27: R2 residual closed — permission-tail was a rehearsal cwd artifact (session 27)

Date: 2026-12-06
Branch: sessions/session-27-r2-permtail
Companion notepad: docs/notepads/r2-dryrun-rehearsal-notepad.md
Working files: disposable /tmp copies, deleted post-verification.
Zero device contact.

## Finding

The session-24 "permission-tail semantics gap" is RESOLVED as a
rehearsal-fidelity artifact, not a tool limitation. patch.txt's push
directives use cwd-relative paths ("patchdata/apps", "patchdata/var");
session 24's rehearsal had renamed the payload directory, so pushes
silently placed nothing and the dependent chmod/chown directives
errored "path not found".

## Evidence (this session)

1. Fresh ufs copy + patch.txt run once, cwd=/tmp with patchdata/
   correctly named: ALL directives succeed (pushes, mkdirs, chmod,
   chown — including sshd_config 0644 0:0, sud.cfg 0777 0:0, dev
   sanity 0666). Exit 0. No second pass needed.
2. fsck after patching: CLEAN ("No errors found. Filesystem is clean.").
3. Payload markers re-verified in the patched image: use.root
   (0x2703b045), use.sshd (0x2703b065), AuthorizedKeysFile in
   sshd_config, autorun::0 at 0x9908b008 (Iker patch intact).
4. patch.txt hash identical to the tools/autoroot_v4 original
   (4524d305feb8a096…) — the script was never the variable; the
   working directory was.

## Consequence

- The AutoRoot v4 community pipeline is now certified END-TO-END on
  our toolchain: split -> unpack -> qnx6-script (full directive set
  incl. permission tail) -> fsck-clean -> pack (lossless, session 23)
  -> flashable container.
- Candidate causes (a) op-ordering, (b) boot-side install, (c) second
  pass from note 26 are all retired in favour of (d) cwd-relative
  payload resolution.
- Operational rule recorded: run qnx6 script from a cwd containing
  patchdata/ as named.

## Ladder state

R0 closed. R1 closed. R2 closed (core sessions 23-24 + this closure).
Remaining: official unpatched 7z mirror hunt (zero-third-party-bytes
build prerequisite) and R3 owner go/no-go presentation.
