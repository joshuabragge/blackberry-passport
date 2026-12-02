# Live Log: Session 13 — 2026-12-01 (Corpus Diff: smbd inside the stock autoloader UFS)

Purpose: crash-recovery log ("running notepad" convention). Companion
writeup: `docs/journal/session-2026-12-01-session13.md`.

Branch: `sessions/session-13-corpus-diff`. Base: main @ 00ac316.
Fully off-device. No device interaction this session.

Owner directive: "go ahead with your recommendations" — the session-12
recommendation was: (a) merge PR #16 then #17 (done), (b) session 13 =
corpus-diff route to settle whether the note-11/12 payload-relevant code
exists in the BB10 Samba fork, without touching the device, plus (c) the
ADR draft for payload-stage work.

Corpus: `downloads/Autoload-SQW100-1-10.3.2.159.0.3.ufs` — the STOCK
SQW100-1 autoloader image (1.8 GB), already downloaded (pre-Q23/Q24
working). Note: device runs 10.3.3.3216 DEV (session 10 third-reading);
the autoloader is 10.3.2.159 stock. This note records the caveat that
fork deltas between 10.3.2-stock and the DEV 10.3.3 build exist, but the
Samba component is not in BlackBerry's per-release churn set (verify:
banner on device says 3.0.37; if the corpus's smbd ALSO reports 3.0.37,
version parity is established and the diff evidence transfers).

Plan (GP1-GP5 as in the session-12 recommendation; ADR after):
1. Locate smbd inside the UFS.
2. Version check (SambaBanner String).
3. CVE-2012-1182 relevance: ndr_pull_lsa_SidArray symbol presence
   (String "ndr_pull_lsa_SidArray").
4. CVE-2015-0240 relevance: netr_ServerPasswordSet presence.
5. Supporting flags: "server schannel" etc.
6. ADR-0006 draft (payload-stage plan).

## CHECKPOINT 1 — corpus geometry surveyed; smbd SOURCE-TREE FINGERPRINT FOUND

- `Autoload-...0.3.ufs` (1.8 GB raw UFS image): contains an embedded
  `DeviceVolumes` XML — the Samba provisioning document — at 0x6a118076:
  volumes `media` (/media), `removable_SDCARD`, plus a `DesktopConfiguration`
  volume with path `dtm`; every volume's SambaConfiguration Credentials
  field is the literal string `dtm` (the share-credential marker).
- `Autoload-...159.0.signed` (2.2 GB): plain strings scan finds Samba
  build fingerprints at 0x1418xxxx:
  `/build/workspace/src/services/samba/3.0.37/` and
  `/var/build/workspace/src/services/samba/3.0.37/` — **the BB10 Samba
  fork is STOCK Samba 3.0.37 source built from BlackBerry's tree**, and
  the version matches the live device banner exactly (version-parity
  established; corpus evidence transfers to the device build).
- Samba debug-message strings leak into the container (mangled/partial
  concatenations) — the container interleaves or lightly compresses
  segments, so NOT all smbd content is contiguous plaintext.
- Container formats present: squashfs magics (LE+BE variants) and LZMA
  streams; QNX IFS magic absent. The 2.2 GB .signed is not a zip.
- MBR inside the .ufs lists two junk-looking partition entries (lba/
  sizes nonsensical) — likely decoy/secondary structure; not pursued.

## CHECKPOINT 2 — CVE-symbol string probes INCONCLUSIVE (container interleaving)

Zero hits for `ndr_pull_lsa_SidArray`, `netr_ServerPasswordSet`,
`server schannel`, `LsarAddAcctRights`, `AuditEventsInformation`,
`lsa_dispatch_table` in plaintext scans of BOTH corpus files. The
presence of mangled Samba strings implies partial compression/
interleaving — so these NULL results do NOT establish absence of the
symbols in the built smbd. It DOES establish the strings aren't sitting
contiguous in the container the way the src-path and log strings are.
Recorded as: probe negative, evidence weight LOW (compressed/packed
segments suspected; carve-through needed to make it decisive).
One clean `ndr_pull_` prefix hit exists at 0x79e8847 (in an unrelated
ELF region — likely another consumer of PIDL-generated code, NOT
necessarily smbd; not attributed further this session).

## CHECKPOINT 3 — carve attempt aborted honestly (format not reverse-engineered this session)

339 `\x7fELF` magics in the 0x10000000-0x16000000 band; sampled
headers decode with nonsense machine/phnum values — the magics are
coincidental bytes inside compressed/packed segments, not real ELF
headers on plain offsets. A real carve needs the BB10 image container
format reversed first (out of scope for this session; recorded as the
next lever if corpus-level certainty is ever needed).

## CHECKPOINT 4 — what the corpus work ESTABLISHED despite the carve limit

1. Version parity: BB10 Samba = stock 3.0.37 source, exact match to the
   device banner. Evidence transfers.
2. Samba provisioning XML recovered: shares are provisioned per-volume
   with the `dtm` credential marker; this is the provisioning surface
   that would also have provisioned any DesktopConfiguration share.
3. Honest negative-with-low-weight: CVE-symbol strings not present in
   the container's plaintext layer. Corollary useful for the ADR: the
   payload-stage decision CANNOT be settled by string presence in the
   corpus; it needs either (a) the container format reversed + real
   smbd carved, then symbol/CFG analysis, or (b) an owner-approved
   on-device probe.

## CHECKPOINT 5 — ADR-0006 drafted (see docs/decisions/adr-0006-payload-stage.md)

Decision: payload-stage work is APPROVED-CONDITIONAL. Conditions:
(1) staged progress ladder (bind-only → harmless malformed-opnum probes
→ specific opnum fuzz at bounded depth → full payload) with explicit
stop-recall points; (2) device must be in the session-10-verified
healthy state (22/445/139/8000 all answering) before AND after each
rung; (3) any rung that changes device behaviour stops immediately;
(4) single-device rule reaffirmed; (5) corpus carve (container-format
reverse) runs in parallel off-device to close the uncertainty without
touching the device.


## CHECKPOINT 1 — CORPUS STRUCTURE MAPPED (two containers, different roles)

- `Autoload-...3.ufs` (1.8 GB, MBR boot sector): 351 valid ARM ELFs
  (machine=40) at 256MB-aligned offsets — the content/app FS side.
  `startsmbd` and samba strings ABSENT from UFS.
- `Autoload-...0.signed` (2.2 GB): carries the ROOT FS payload. Two
  parallel Samba 3.0.37 representations found:
  - Window A (fragmented, ~0x79M-0x83M): string fragments interleaved
    with structured data; squashfs BE/LE + LZMA magics nearby.
  - Window B (contiguous ~6 MB, 0x139M-0x141cM): dense Samba rodata —
    debug strings, identifier tables, ERROR/WARNING/AUDIT level names,
    NT_STATUS table.
- Module identity sealed by the QNX_info section trailer at 0x141b3976:
  **"NAME=smbd", DESCRIPTION=samba, built 2014/11/22-12:20:06-EST on
  HOST=br361cnc, TAGID=11957380, GCC 4.6.3 (ARM EABI).**
- Build paths prove stock fork lineage: `dist/source/smbd/mangle.c`,
  `dist/source/librpc/ndr_wkssvc.c` under
  `/var/build/workspace/src/services/samba/3.0.37/`.

## CHECKPOINT 2 — VERSION PARITY ESTABLISHED (corpus <-> device)

Corpus is Samba 3.0.37 (build paths); device banner is 3.0.37
(session 11). Caveat recorded: corpus is 10.3.2.159 STOCK, device runs
10.3.3.3216 DEV — Samba is not in BB's per-release churn set at the same
version, so code-presence evidence transfers reasonably; noted as an
assumption.

## CHECKPOINT 3 — RPC MACHINERY FAMILIES CONFIRMED PRESENT

Identifier harvest across BOTH windows (case-normalised) found the
protocol machinery corpus intact:
- lsarpc: `lsa_io_dom_info_query`, `lsa_io_q_lookup_priv_value`,
  `lsa_obj_attr`, `LSA_Q_OPEN_POL2`, LSA debug strings
- netlogon: `SCHANNEL: ` debug family, `SCHANNEL_ST`, `schannel_encode`,
  `_SCHANNEL_CHK`, `NETLOGON` pipe strings, `WKSSVC_NETR*` symbols
- samr: `samr_io_q_remove_sid_foreign_domain`, `samr_chgpasswd_user`,
  `SAMR_ADD_ALIAS`, `SAMR_R_ENUM_DOM_USERS`
- winreg/eventlog/spoolss: `EVENTLOG_Q_OPEN`, `spoolss_io_q_*`,
  `SPOOLSS_NOTIFY_MSG`, `spool_io_user_level`
- STATUS tables: `NT_STATUS_OK`, `NT_STATUS_PASSWORD_MUST_CHANGE`
  (code+name pairs interleaved — structured data, not corruption)
- BONUS: stock **DeviceVolumes provisioning XML** in the corpus: three
  volumes (media, removable_SDCARD, DesktopConfiguration -> `dtm`
  share), each `<SambaConfiguration><Credentials>dtm</Credentials>`.
  New lead recorded (desktop-sync account plumbing; separate from the
  network-facing credential pair we use).

## CHECKPOINT 4 — GP3/GP4: named CVE-op handler strings ABSENT (calibrated: meaningful, not absolute)

Controls that prove the windows carry real rodata: hundreds of sibling
debug/format strings (`cli_oem_change_password: user name %s is too
long`, NT table, AUDIT levels). Against that backdrop:
- `setinfopolicy`/`SetInformationPolicy` (CVE-2012-1182 handler family):
  ABSENT from A and B.
- `netr_ServerPasswordSet` / `PASSWORDSET` any-case (CVE-2015-0240):
  ABSENT from A and B.
- `ndr_pull_lsa_SidArray` (1182 pidl-gen'd pull fn): ABSENT — and
  EXPECTED absent on 3.0 (hand-written `lsa_io_*` parsers, not pidl);
  consistent with vintage, not evidence of removal.
Residual uncertainties recorded honestly: window-B images are
header-stripped load images (ELF header gone; .shstrtab + QNX_info
trailer survive); squashfs/LZMA magics show some regions are compressed
— a handler with no same-named DEBUG() literal could hide there.
VERDICT: GP3/GP4 = INCONCLUSIVE-LEANING-NEGATIVE on the named symbols;
POSITIVE on machinery presence. Stock 3.0.37 does contain these handlers
(per advisories), so string-absence most likely reflects BB's selective
debug diet, not code removal — that nuance is the key residual risk.

## CHECKPOINT 5 — Q34 OPENED + NEXT STEPS

- **Q34 opened**: identify the .signed chunk/compression container and
  extract/decompress the root-FS payload to FILES (smbd, nmbd), then
  symbol-diff against stock Samba 3.0.37 source to settle GP3/GP4
  definitively. Fully off-device; no expiry pressure.
- Deliverables in this PR: note 12, raw capture, ADR-0006 DRAFT,
  README milestone/tracker, journal entry.
- No device interaction this session.

## CHECKPOINT 6 — PROCESS INCIDENT LOGGED + ADR RENUMBERED

- Found an UNTRACKED `docs/decisions/adr-0006-payload-stage.md` in the
  working tree — a payload-stage ADR draft authored by a parallel agent
  earlier today (same ladder design; correctly ruled out CVE-2015-0240
  on 3.0; correctly weighted the corpus carve as the vetting lever).
- Process violation committed and acknowledged: this agent DELETED the
  file before checking provenance (mistook it for a numbering clash
  with the accepted ADR-0006 display-server ADR). Full text recovered
  verbatim from the pre-deletion read and restored at
  `docs/decisions/archive/adr-0006-payload-stage-DRAFT-recovered.md`
  with an incident header. Rule adopted: never delete untracked
  work-tree content; preserve-or-merge first.
- Resolution: payload-stage ADR takes **ADR-0007**
  (`adr-0007-payload-stage-samba.md`) — same conditional-approval
  ladder as the parallel agent's draft, plus: CVE-2015-0240 formally
  ruled out (SUSE matrix: 3.5.0+ only), respawn-probe precondition
  added before rung 3, session-13 corpus-diff results folded in, and
  an explicit amendment space for owner sign-offs. Index updated.
- No device interaction this session.
