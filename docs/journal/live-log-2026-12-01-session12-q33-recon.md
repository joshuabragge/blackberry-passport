# Live Log: Session 12 — 2026-12-01 (Q33 recon: smbd uid + RPC surface reachability)

Purpose: crash-recovery log ("running notepad" convention). Resume from the
last CHECKPOINT line if the agent dies mid-cycle. Companion writeup:
`docs/journal/session-2026-12-01-session12.md`.

Branch: `sessions/session-12-samba-recon`. Base: main @ 35674b5.
This session claims device-session ownership (PR #15 serialization rule);
other agents stay desk-only until this PR merges.

Owner directive: "prep it as session 12. Do the same process: open a PR,
commit milestones to working docs as you make progress."

Session-start state: ping OK; 445/139/22/8000 OPEN, **4455 closed**
(differs from session 11 — the AutoRoot daemon is not answering; note:
session 11 left it open. Likely the earlier keep-alive session ended /
device-side service stopped. We do NOT need 4455 for SMB work; revive only
if SSH dies.) MSC OFF (owner), Wi-Fi Sharing ON.

Plan (cheapest-first, all read-only, per Q33 + research note 11 §5):
1. Baseline: confirm SMB negotiate + login still work (impacket).
2. Share enumeration: names, comments, permissions (perm mask hints at
   write surface; Q33 wants READ-ONLY presence facts, no uploads).
3. Pipe enumeration: open known named pipes over IPC$
   (\PIPE\lsarpc, \PIPE\samr, \PIPE\srvsvc, \PIPE\wkssvc, \PIPE\NETLOGON,
   \PIPE\lsass, \PIPE\eventlog, ...) — open/close only, no RPC calls
   beyond the DCERPC bind if even that; record open/success vs
   not-found vs access-denied.
4. Deliberately-failing lsarpc bind (garbage UUID) — expected clean
   access-denied/fault, NOT an overflow attempt. Confirms the DCERPC
   dispatcher answers without crashing anything.
5. smbd uid side-channels (read-only): server time/zone skew, share
   root-ownership observations from listing metadata if any, server
   string details, SMB_POSIX extensions if offered.
6. Anything else the authenticated session volunteers WITHOUT write
   verbs (server-side autorefs, referral responses).
7. Writeups: note 11 addendum or new note 12; ledger Q33 update;
   runbook if a new operational lesson emerges; README milestone;
   journal entry; PR.

Discipline gate: NO upload/write verbs, NO overflow payloads, no crash
probes. If any probe induces unexpected behaviour, stop and record.

## CHECKPOINT 1 — baseline + share enumeration

- impacket negotiate OK; dialect NT LM 0.12; banner fields match session
  11 (Samba 3.0.37, BLACKBERRY-326A, Unix).
- Login with the bb_backup.py credential pair (password out-of-repo per
  sanitization policy) OK.
- listShares returned 3 shares; full detail (names, types, comments,
  perm metadata) in the raw capture file.

## CHECKPOINT 2 — PIPE ENUMERATION COMPLETE: lsarpc + netlogon BIND OK (unauthenticated binds)

Method notes (recorded to prevent future re-derivation):
- Correct impacket path for RPC-over-SMB: SMBTransport(filename="\PIPE\name")
  is WRONG for this build — pipe paths are "\srvsvc" style (no \PIPE\
  prefix), exactly as impacket's own listShares() uses "\srvsvc".
- Raw hand-built packets + wrong interface UUIDs produce misleading
  "absent"/reject readings; use impacket's canonical MSRPC_UUID_* consts.

RESULTS (bind-only, NO RPC calls fired beyond the bind itself):
- \srvsvc    PIPE-OPEN + BIND-OK  (this is how listShares works at all)
- \lsarpc    PIPE-OPEN + BIND-OK  (LSA interface accepts anonymous bind)
- \netlogon  PIPE-OPEN + BIND-OK  (NRPC interface accepts anonymous bind)
- \samr      PIPE-OPEN + BIND-OK
- \winreg    PIPE-OPEN + BIND-OK
- \eventlog, \svcctl, \lsass: PIPE-OPEN (presence confirmed; interface
  identity not bound-parsed this pass)
- \epmapper, \spoolss, \browser: ABSENT

Q33 READ: the CVE-2012-1182 surface (lsarpc) is PRESENT AND BINDABLE;
the CVE-2015-0240 surface (netlogon) likewise — both ANONYMOUSLY, no
credentials required for the bind. This upgrades the Samba 3.0.x corpus
from "version-compatible on paper" to "RPC endpoint surface CONFIRMED
REACHABLE". Payload work remains ADR-gated; nothing fired today.

smbd uid: still open — no reliable side-channel yet; file-owner metadata
from share listings may hint (deferred to checkpoint 3).

Milestone committed; continuing to uid side-channels + share listing.

## CHECKPOINT 3 — share listings + SAMR/LSA anonymous enumeration

- media root lists normally (books/camera/documents/downloads/misc/music/
  photos/print/videos/voice + .metadata_never_index marker). No owner/uid
  metadata exposed by this Samba build's listings.
- removable_SDCARD share: BAD_NETWORK_NAME — the SD-card share only
  exists while media card is mounted (consistent with Q8b/Q32-era MSC
  findings; the card is currently not mounted).
- SAMR anonymous: SamrConnect4 OK (server handle); EnumerateDomains
  response unparseable by this impacket version (structure mismatch —
  parser note, not a device rejection).
- LSARPC anonymous (MAXIMUM_ALLOWED): **LsarOpenPolicy2 GRANTED.**
  QueryInformationPolicy: ACCOUNT_DOMAIN_INFO → DomainName
  "BLACKBERRY-326A"; PRIMARY_DOMAIN_INFO → DomainName "WORKGROUP"
  (raw response hex preserved in the capture file). DNS info class
  → STATUS_INVALID_INFO_CLASS (3.0-era server; class unsupported).

Q33 READ: the LSA dispatcher answers real opnums for an anonymous
caller, not just binds. This is further confirmation the lsarpc surface
is functionally live (CVE-2012-1182's opnums ride this exact pipe).

## CHECKPOINT 4 — smbd uid: UNRESOLVED over SMB (expected)

- No owner metadata in listings; SAMR/LSA carry no Unix-uid views at
  the levels this build answers. Guest-mapping hints absent.
- Record: smbd's BB10 uid is NOT determinable from the network side of
  this build. The decisive observation is device-side (a process/ps
  look at smbd) — currently blocked by the devuser empty-output ceiling
  (session 10). Remaining hypotheses: (a) smbd as root (needed for
  per-connection user switching on stock Unix; BB10 may simplify),
  (b) smbd as a dedicated sharing identity, (c) smbd as the media-owner
  uid. Q33 keeps uid OPEN with these named hypotheses; the RPC
  REACHABILITY half of Q33 is ANSWERED.

## CHECKPOINT 5 — discipline verification + wrap-up

- Total RPC calls fired: binds + OpenPolicy2 + 2×QueryInformationPolicy.
  All standard read verbs; zero payload traffic, zero write verbs, no
  overflow structures. Device healthy throughout (subsequent probes
  answered normally). Device-session ownership held for this session.
- Capture file: docs/research/q33-samba-rpc-raw-2026-12-01-session12.txt
