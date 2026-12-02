# Research Note 12: Autoloader Corpus Diff — Samba 3.0.37 Confirmed in the Stock Root-FS Payload; CVE Handler Strings Absent (Calibrated)

Date: 2026-12-01 (session 13)
Status: OFF-DEVICE CORPUS ANALYSIS COMPLETE (fully automatable work stream)
Stacked on: note 11 (banner + corpus plan), note 11 §7 addendum (session 12
RPC reachability), session 13 raw capture
Related: Q33 (uid half open), Q34 (new), Q30(b), ADR-0006 draft, GP1-GP5

## 1. What was examined

Stock SQW100-1 autoloader corpus already downloaded by the project
(pre-Q23/Q24 working set, hash-verified at download time):

- `Autoload-SQW100-1-10.3.2.159.0.3.ufs` — 1.8 GB, MBR boot sector;
  351 valid ARM ELFs (machine=40) at 256MB-aligned offsets. This is the
  content/application FS side. **Samba strings and `startsmbd` are
  absent from the UFS.**
- `Autoload-SQW100-1-10.3.2.159.0.signed` — 2.2 GB data blob (not a
  zip; contains squashfs-BE/LE + LZMA segment magics across regions).
  **This carries the root FS payload**, including the Samba component,
  in two parallel representations:
  - Window A: fragmented Samba string corpus at ~0x79M–0x83M
    (fragments interleaved with structured binary; compression
    signatures nearby).
  - Window B: a contiguous ~6 MB Samba rodata run at 0x139M–0x141cM —
    debug strings, identifier tables, ERROR/WARNING/AUDIT level names,
    NT_STATUS code+name table (pairs interleaved with structured data —
    format confirmed intentional, not corruption).

Caveat carried forward: the corpus is 10.3.2.159 STOCK while the device
runs 10.3.3.3216 DEV. The Samba component reports the identical version
on both (3.0.37), and Samba is not in BlackBerry's per-release churn
set at that granularity, so code-presence evidence transfers with high
confidence — recorded as an assumption, not a fact.

## 2. Module identity sealed (GP1, GP2)

The contiguous window terminates in a QNX ELF module trailer
(.shstrtab + QNX_info + .comment sections, GCC "(GNU) 4.6.3",
"ARM EABI 5" attributes):

    NAME=smbd
    DESCRIPTION=samba
    DATE=2014/11/22-12:20:06-EST
    HOST=br361cnc
    USER=<redacted per policy>
    TAGID=11957380

Build-path strings seal the lineage:
`/var/build/workspace/src/services/samba/3.0.37/dist/source/smbd/mangle.c`
and `.../dist/source/librpc/ndr_wkssvc.c` — **stock Samba 3.0.37 fork
built 2014, distributed in the stock root FS.** Version parity with the
live device banner (session 11) is thereby CONFIRMED at the corpus
level: GP1, GP2 = POSITIVE.

## 3. RPC machinery families present (GP5) — the reachability backend

Harvested identifiers across both windows (controls: hundreds of
sibling debug/format strings prove the windows carry real rodata):

| Family | Evidence found |
|---|---|
| lsarpc | `lsa_io_dom_info_query`, `lsa_io_q_lookup_priv_value`, `lsa_obj_attr`, `LSA_Q_OPEN_POL2`, LSA debug strings |
| netlogon | `SCHANNEL: ` debug family, `SCHANNEL_ST`, `schannel_encode`, `_SCHANNEL_CHK`, `NETLOGON` pipe strings, `WKSSVC_NETR*` |
| samr | `samr_io_q_remove_sid_foreign_domain`, `samr_chgpasswd_user`, `SAMR_ADD_ALIAS`, `SAMR_R_ENUM_DOM_USERS` |
| eventlog/winreg/spoolss | `EVENTLOG_Q_OPEN`, `spoolss_io_q_deleteprinterdriver`, `spool_io_user_level`, `SPOOLSS_NOTIFY_MSG` |
| status tables | `NT_STATUS_OK`, `NT_STATUS_PASSWORD_MUST_CHANGE`, `NT_STATUS_ARRAY_B…` |

GP5 = POSITIVE: the Samba RPC dispatch infrastructure the session-12
live probes exercised is the same machinery the corpus shows in code.

Bonus find (stock provisioning): the **DeviceVolumes XML** — three
volumes (`media`, `removable_SDCARD`, and a DesktopConfiguration volume
sharing path `dtm`), each carrying
`<SambaConfiguration><Credentials>dtm</Credentials></SambaConfiguration>`.
The `dtm` credential/share plumbing is a NEW LEAD for the identity-union
analysis (Chain 3): it suggests a dedicated desktop-sync account
separate from the network-facing credential pair. Logged for later.

## 4. GP3/GP4 verdict — the specific CVE-op handler strings are ABSENT (calibrated)

Probed across BOTH windows, case-normalised:

- CVE-2012-1182 handler family: `setinfopolicy`, `SetInformationPolicy`,
  `audit_events`, `POLICY_AUDIT`, `LSA_…SET…` op tables — **ABSENT**.
- CVE-2015-0240 handler: `netr_ServerPasswordSet`,
  `NetrServerPasswordSet`, any `*PASSWORDSET*` — **ABSENT**.
- `ndr_pull_lsa_SidArray` — ABSENT, and *expected absent*: 3.0-era Samba
  uses hand-written parsers (`lsa_io_*`, `samr_io_*`) rather than
  pidl-generated `ndr_pull_*`. Consistent with vintage, NOT evidence of
  removal.

Calibration (why this is meaningful but not absolute): the windows are
full of sibling identifiers that would co-exist with the probes if
present; both windows carry the same protocol machinery families
named above. The absence signal is therefore real within the surviving
string regions. BUT: window-B images are header-stripped load images
(no `\x7fELF`; section-name table and QNX_info survive), squashfs/LZMA
magics elsewhere in the image prove some regions are compressed, and a
handler function carrying no same-named DEBUG() literal could hide in
either. Stock Samba 3.0.37 DOES contain both handlers (the CVEs are
against it), so the likeliest explanation of string-absence is
BlackBerry's selective debug-string diet — an unresolved middle case,
not proof of absence.

**Verdict: GP3/GP4 = INCONCLUSIVE-LEANING-NEGATIVE.** Machinery
confirmed; named handlers not evidenced in surviving strings; deletion
cannot be claimed without unpacking.

## 5. Q34 opened (follow-up, fully off-device)

Identify the .signed chunk/compression container precisely and extract
the root-FS payload to FILES (smbd, nmbd, libsmb*), then symbol-table
diff against pristine Samba 3.0.37 source (gps://download.samba.org or
Debian's samba_3.0.37.orig.tar.gz mirror) to settle GP3/GP4 definitively.
Entry point: the 2.2 GB .signed's LZMA/squashfs magic offsets mapped
this session; module trailer parsing (QNX_info) gives a completeness
checksum for validating extractions. Success criterion: smbd extracted
as a valid ARM ELF (header reconstructed if needed), `nm -D` /
`readelf --dyn-syms` run, and handler presence/absence settled with a
binary-grade answer.

## 6. Relationship to the live-device picture

Session 12 confirmed the RPC surfaces (\lsarpc, \netlogon) are live and
anonymously bindable. This note adds: the code behind those surfaces is
stock 3.0.37, 2014-built, with the RPC machinery families present and
the CVE-op handler strings un-evidenced in surviving strings. Combined
status for refocused-Chain 5: surface reachable (device, session 12),
machinery present (corpus, this note), handler presence UNRESOLVED
(Q34). Payload-stage work remains ADR-gated (draft: ADR-0006) and the
corpus route can now settle the remaining reachability question WITHOUT
any payload ever being fired — the recommended path before any ADR
approval is even considered.
