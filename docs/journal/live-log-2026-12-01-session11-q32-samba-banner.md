# Live Log: Session 11 — 2026-12-01 (Q32 discriminator, Samba banner capture, Q31a desk study)

Purpose: crash-recovery log ("running notepad" convention). Resume from the
last CHECKPOINT line if the agent dies mid-cycle. Companion writeup:
`docs/journal/session-2026-12-01-session11.md`.

Branch: `sessions/session-11-samba-banner`. Base: main @ 4be20f9
(post-#14/#15 merge).

Owner directive: "I turned off mass storage. Open a PR for this work and go
ahead with the fully automatable study. be sure to commit milestones to a
running log. you can also test q32 as part of this."

Device-state note (owner action before this session): USB Mass Storage
toggled OFF. Wi-Fi Sharing, Wi-Fi, dev mode: ON (unchanged). This session
holds device-session ownership; no other agent probes the device until
released (PR #15 serialization rule).

## CHECKPOINT 1 — Q32 DISCRIMINATOR FIRED POSITIVE (MSC OFF → SMB listeners alive)

- ping 192.168.1.195: 0% loss, rtts 5.7–10.2 ms (best seen to date).
- Port scan: **445 OPEN, 139 OPEN** (both REFUSED in session 10 with MSC ON),
  plus the usual 22, 4455, 8000 OPEN. Device otherwise unchanged.
- Q32 hypothesis (a) CONFIRMED: **USB Mass Storage ON suppresses the
  Wi-Fi-sharing SMB listener.** One variable changed by owner; both ports
  flipped from refused to open within seconds of the toggle.
- Session 10's SMB mystery is resolved exactly as its F2 predicted.

## CHECKPOINT 2 — RAW SMB1 NEGOTIATE ATTEMPTS FAILED; IMPACKET PATH WORKED

- Hand-crafted SMB1 NEGOTIATE packets (correct 32-byte header, 5 dialects)
  to 445 and 139: connection accepted, ZERO bytes returned, timeout. Same
  silent-drop behaviour session 10 saw. Not diagnostic — the listener does
  not answer this hand-built packet shape (likely NBSS/session-request
  handling differences; 139 needs a proper NBNAME session setup first).
- impacket `SMBConnection` negotiate: **SUCCESS** — dialect "NT LM 0.12"
  (SMB1). The project's existing tooling path (bb_backup.py family) is the
  correct client.
- NOT a device fault; a client-implementation lesson. Recorded to prevent
  future wasted cycles on raw-packet probing: use impacket for SMB here.

## CHECKPOINT 3 — BANNER CAPTURED: **Samba 3.0.37** (Q30 item b ANSWERED)

- impacket `SMB` class low-level login (existing project creds
  from tools/bb_backup.py, domain WORKGROUP — password itself kept
  out-of-repo per the sanitization policy):
  session setup ACCEPTED.
- Negotiate/session-setup response fields:
  - `_SMB__server_lanman = "Samba 3.0.37"` ← the version string (decisive)
  - `_SMB__server_os = "Unix"`
  - `_SMB__server_name = "BLACKBERRY-326A"` (matches qconn HOSTNAME, Q27)
  - `_SMB__server_domain = ""` (empty)
- Authenticated share enumeration succeeded (3 shares visible: media + 2;
  read-only listing, no file operations, no writes).
- Q30 item (b) ANSWERED: the Samba version banner is in hand. First capture
  ever of this build's file-sharing stack identity.

## CHECKPOINT 4 — CHAIN 5 VERDICT (desk, same session)

- **SambaCry (CVE-2017-7494) is OUT OF RANGE**: advisory matrices say
  "Samba since 3.5.0 and before 4.6.4/4.5.10/4.4.14" (sources in note 11);
  3.0.37 < 3.5.0 floor. The note-10 Chain 5 framing ("if in range 3.5.0 →
  <4.6.4...") resolves to the CLOSE branch for SambaCry SPECIFICALLY.
- **But the banner reopens a bigger door**: 3.0.37 is the TERMINAL release
  of the 3.0.x line (1 Oct 2009; fixed CVE-2009-2813/2906/2948). Any CVE
  affecting "Samba 3.x before 3.4.16" or "3.6.3 and all previous" INCLUDES
  3.0.37. Verified candidate: **CVE-2012-1182** (PIDL-generated RPC heap
  overflow, unauthenticated, CVSS 10, public Metasploit module) — in-matrix
  for 3.0.37. Full analysis in research note 11.
- Chain 5 is REFOCUSED: from "SambaCry applicability" to "2009-2012 Samba
  3.0.x CVE corpus on a now-confirmed-reachable, credentialed service".
- SECURITY-RELEVANT: the device accepts weak creds on a LAN-reachable
  17-years-unpatched Samba. Recording; no action beyond the project scope.

## CHECKPOINT 5 — Q31(a) CRASH-ATOM VICTIM-ID STUDY (fully automatable desk work)

Advisory-wording study for the crash-class atoms (sources in note 11 §4):

- **CVE-2025-8090** (MsgRegisterEvent null deref): victim = **QNX NEUTRINO
  KERNEL** ("crash the QNX Neutrino kernel", kernel-context fault). KERNEL-
  VICTIM atom → excluded by default under ADR-0005 single-device rule.
- **CVE-2026-0515** (SchedGet insufficient parameter validation): wording =
  "crash of the QNX Neutrino kernel" → KERNEL-VICTIM atom → same exclusion.
- Both top crash atoms from note 10 §2's table are kernel-victim. Chain 1's
  "crash a respawning USERLAND process" recipe CANNOT use these; the
  Samba-side userland atoms (smbd crash/DoS candidates) become Chain 1's
  only live crash-atom source, contingent on the note-11 version brackets.
- Version caveat preserved: BB10 is a QNX 8.0.0-era FORK; neither CVE's
  matrix lists anything older than SDP 7.0. Presence on our build is
  unproven (that is Q31(a)'s stage-two corpus check, not today's work).

## CHECKPOINT 6 — WRITEUPS + LEDGER UPDATES

- Research note 11 written (banner analysis, Chain 5 refocus, Q31a labels).
- open-questions.md: Q32 → ANSWERED; Q30(b) → ANSWERED (3.0.37);
  Q31(a) first-stage labels recorded; Q33 opened (smbd uid + CVE-2012-1182
  surface on the BB10 Samba fork).
- avenues/00-index.md: Chain 5 status updated.
- README milestones + tracker updated (convention §1).
- Session writeup + this log committed. PR opened.
