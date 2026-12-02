# Session 12 — 2026-12-01: Q33 recon — RPC surface reachability + smbd uid hunt

Owner directive: prep session 12 (Q33's read-only probes), same process —
PR, running-log milestones. Companion live log:
`docs/journal/live-log-2026-12-01-session12-q33-recon.md`. Analysis lives
as the session-12 addendum to research note 11 (§7).

## 1. What happened

1. **Baseline:** SMB negotiate/login/banner all reproduced session 11
   (Samba 3.0.37, dialect NT LM 0.12). Note: 4455 was CLOSED at session
   start (AutoRoot daemon quiet); not needed for SMB work; SSH (22) alive.
2. **Share sweep (NetShareEnum):** IPC$, media, removable_SDCARD. The
   SDCARD share lists only when the media card is mounted (listing
   returned BAD_NETWORK_NAME — card currently unmounted).
3. **Pipe/bind sweep — the headline result:** \srvsvc, \lsarpc,
   \netlogon, \samr, \winreg all PIPE-OPEN + BIND-OK anonymously;
   \eventlog, \svcctl, \lsass pipe-open; \epmapper, \spoolss, \browser
   absent. Method correction cost two false-negative sweeps (wrong pipe
   path prefix "\PIPE\" and hand-typed UUIDs) — both recorded in the raw
   capture so no future session repeats them.
4. **Anonymous LSA functional probe:** LsarOpenPolicy2 granted;
   QueryInformationPolicy returned ACCOUNT_DOMAIN "BLACKBERRY-326A" and
   PRIMARY_DOMAIN "WORKGROUP" — the dispatcher answers real opnums, not
   just binds.
5. **smbd uid:** no network-side side-channel exists on this build (no
   owner metadata in listings; SAMR/LSA lack Unix-uid levels). Hypotheses
   (smbd=root / dedicated sharing uid / media-owner uid) recorded in
   Q33; decisive observation is device-side, devuser-blocked.

## 2. Findings

**F1 — Q33 reachability half: ANSWERED.** The CVE-2012-1182 dispatch
surface (\lsarpc) and the CVE-2015-0240 surface (\netlogon) are both
reachable and serving anonymous callers at the RPC layer. Payload-stage
work remains ADR-gated (single-device rule; smbd respawn behaviour
unknown). "Reachable" is a stage marker, not proof the bugs exist on
this fork — that only a payload (or a corpus diff of BB10's smbd
binaries) could establish.

**F2 — Anonymous LSA policy reads granted.** Account/primary domain
identities disclose to any LAN peer. Research gift for us; would be an
alarming posture on any other network (recorded in note 11 §7).

**F3 — operational lessons banked:** correct pipe-path form ("\srvsvc",
no \PIPE\ prefix), canonical UUIDs mandatory, impacket parse quirks.

## 3. Changes to tracked state

- Q33: reachability ANSWERED, uid half OPEN with named hypotheses.
- Note 11 §7 addendum; raw capture; running log (CP1–CP5).
- Journal + README milestone/tracker (this PR).

## 4. Single-device discipline

RPC verbs fired: binds ×N, LsarOpenPolicy2 ×1, QueryInformationPolicy ×2
(all standard read verbs). No write verbs, no payload structures, no
crash probes. Device healthy and responsive at close. Session ownership
held throughout.
