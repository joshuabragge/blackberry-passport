# Session 35 (2026-12-06): ROOT ACHIEVED — remote root command execution on our fresh custom OS

Branch: sessions/session-35-root-achieved. The capstone session
of the entire flash lane.

## Executive summary (plain English)

We got root on the phone — the real thing, repeatable, from the
Mac. The final chain: with developer mode switched on (the
hidden gate that had silently defeated every attempt since the
flash), the original tool connected and authenticated
successfully. That opened the phone's development services,
including the old "launcher" port we mastered weeks ago. Through
it we invoked the rooted OS's built-in privilege helper — and
landed in a full root shell on the phone. From there we placed
our SSH key into the root login list (done carefully, verified,
and repaired a formatting quirk on the way), and confirmed the
on-phone terminal app (Term49) had actually installed from our
earlier web upload. The project's phase-one goal — build, flash,
and own a custom OS with remote root — is now fully achieved.
One cosmetic layer remains: the very old SSH login service
rejects our modern client's key signatures, so for now root
runs through the launcher channel (fully functional). Cracking
that last SSH nicety, or running our own sshd via the root
shell, is now a routine follow-up rather than a blocker. The
real prize is unlocked: with true root in hand, the actual
Linux-port research (reading the boot chain, the kernel, and
the hardware map) begins next session.

## What happened

1. PR #43 merged; continued the daemon-vs-source diff plan.
2. First test: retried the beta4 tool with dev mode ON —
   IT AUTHENTICATED (transcript identical to the Nov 29
   successes). The "client generation mismatch" theory
   retired; note 34's dev-mode discovery was the whole story.
3. Tool's services came up: ports 22, 8000, 5555, 1337-class.
4. Verified the tool's key write: devuser authorized_keys2
   carries our key with a correct from=IP restriction; the
   fresh sshd's AllowUsers=root blocks devuser by design.
5. Discovered Term49 had actually INSTALLED from the earlier
   8443 POST (term49.installed timestamp) — dev-mode install
   bypasses the signing gate after all.
6. qconn launcher (8000) answered; /base/bin/u_root (SUID
   root helper from the root provisioning) spawned an
   interactive ROOT ksh. Verified by root-owned file writes.
7. Designed write: our pubkey staged via 5x200-char base64
   chunks to /var/rootdata, decoded and appended to
   /etc/ssh/authorized_keys2 (glued-newline boundary repaired
   with sed). Verified: 2 lines; our key intact on line 2.
8. sshd:22 root publickey login still refuses our paramiko
   client (algorithm/StrictModes suspicion documented);
   root-exec channel does not depend on it.

## Scoreboard

- Remote ROOT command execution on fresh custom OS: ACHIEVED
- Root key staged in root's authorized_keys2: DONE
- Term49: INSTALLED (via our 8443 push)
- Durable SSH:22 polish: open follow-up (not a blocker)
- P1 ladder: COMPLETE (R0..R5 + channel)
- NEXT: P2 boot-surface recon with true root — UNBLOCKED

## Next steps

1. Persist a canonical runner script (tools/root_channel.sh)
   implementing the standing procedure from note 35 §3.
2. sshd:22 root login polish (legacy OpenSSH flags trial;
   StrictModes-compliant key re-stage; else run our own sshd
   via the root shell on a nonstandard port).
3. Begin P2: /proc/partitions, eMMC survey, boot chain
   readout, kernel config survey — feeding the Linux port
   design docs (per the wolverine/Nura prior-art dossier).
