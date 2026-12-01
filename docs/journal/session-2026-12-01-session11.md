# Session 11 — 2026-12-01: Q32 discriminator, Samba banner capture, Q31(a) crash-atom study

Owner directive: MSC turned off; "test q32... open a PR... go ahead with
the fully automatable study... commit milestones to a running log."
Companion live log: `docs/journal/live-log-2026-12-01-session11-q32-samba-banner.md`.
Research note: `docs/research/11-samba-banner-and-cve-corpus.md`.

## 1. What happened

1. **Q32 discriminator (live, one variable):** with USB Mass Storage
   freshly OFF and nothing else changed, 445 and 139 flipped from
   session-10's REFUSED to OPEN. ping healthy (rtts 5.7–10 ms). Q32
   hypothesis (a) — MSC ON suppresses the Wi-Fi-sharing SMB listener —
   CONFIRMED. Runbook rule made standing: SMB work requires MSC OFF.
2. **Banner capture (live, authenticated):** raw hand-built SMB1
   NEGOTIATE packets were silently dropped (both ports, same as session
   10) — do not raw-probe SMB on this device again. impacket negotiate
   succeeded (dialect NT LM 0.12), login with the project's existing
   backup credentials succeeded, and the session-setup response carried
   the version string: **Samba 3.0.37**, server BLACKBERRY-326A, OS
   "Unix". Q30 item (b) ANSWERED.
3. **Q31(a) crash-atom victim study (desk, web-verified):** both tabled
   crash atoms — CVE-2025-8090 (MsgRegisterEvent) and CVE-2026-0515
   (SchedGet) — are KERNEL-victim per their advisory wording. Both
   excluded from Chain 1 by default under ADR-0005. Chain 1's userland
   crash-atom requirement is now supplied by the Samba corpus instead.

## 2. Findings

**F1 — Q32 ANSWERED.** The one-second owner toggle was the whole
difference. Session 10's "presence puzzle" is closed; SMB is reachable
whenever MSC is OFF and Wi-Fi Sharing is ON.

**F2 — Samba 3.0.37 captured; Chain 5 resolved and refocused.** The
version is BELOW the SambaCry floor (3.5.0): CVE-2017-7494 is closed for
this build — note 10's Chain 5 close-branch fired. But 3.0.37 is the
terminal 3.0.x release (Oct 2009), which places it inside the matrices of
the 2012-era PIDL-generated RPC heap overflows: CVE-2012-1182
(unauthenticated, "3.x before 3.4.16", public Metasploit module,
CVSS 10) and CVE-2012-0870 (smbd process.c, 3.0-native). This is the
first time the ledger holds an unauthenticated remote candidate against
a service we can legitimately reach and authenticate to. Honest caveats
preserved: RPC endpoint reachability unknown, smbd's BB10 uid unknown,
overflow-payload work ADR-gated.

**F3 — Q31(a) stage 1 complete.** The "which component dies" question is
answered for the tabled crash atoms: both are kernel-victim — the class
the project excludes by default. Chain 1's viable crash atoms now come
from smbd-victim bugs, contingent on Q33.

**F4 — Q33 opened:** smbd's uid on BB10 + CVE-2012-1182 RPC surface
reachability; all cheapest steps read-only.

## 3. Changes to tracked state

- Q32 → ANSWERED; Q30(b) → ANSWERED; Q31(a) → stage-1 complete;
  Q33 opened.
- Chain 5: QUEUED-behind-banner → REFOCUSED (3.0.x CVE corpus).
- Runbook: SMB/MSC rule + "use impacket, not raw sockets" made standing.
- Research note 11 added; raw capture preserved.

## 4. Single-device discipline

All probes read-only or credentialed reads (login + share LIST; no file
transfers, no RPC payloads, no writes). No state changes on the device;
MSC left OFF as the owner set it. Device healthy at close (22/445/139/
4455/8000 all OPEN).
