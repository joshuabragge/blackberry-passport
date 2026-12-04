# Research Note 13: Samba 3.0.37 Source Audit & CVE-2012-1182 Fingerprinting (Q34 kickoff, phase A)

Date: 2026-12-02 (session 14)
Author: Lumo (agent), owner-approved order per chat directive 2026-12-02
Methodology: `docs/playbooks/ai-security-methodology.md` (ladder rungs 1-2)
Artifacts (gitignored, `downloads/samba-3.0.37-research/`):
- `samba-3.0.37.tar.gz` — pristine source, sha256
  bb67c0e13d4ccbd84b9200c8739393fdd9b3145b5aad216934dc670f0fcea266,
  fetched from download.samba.org pub/samba/stable
- `samba-3.0.37-2012-patch` — official CVE-2012-1182 patch (samba.org ftp/patches/security),
  upstream commit e11637c2 ("fix array checks", bug #8815)
- `samba-3.0.37-2010-patch` — official CVE-2010-2063 patch (smbd/process.c
  chain_reply smb_off2 validation)

## A. Tarball verification (banner-is-a-hypothesis check)

The current download.samba.org "stable" 3.0.37 tarball contains the
VULNERABLE forms (rung 1 confirmation that pristine-vulnerable reference
material exists):

- `source/librpc/gen_ndr/ndr_wkssvc.c` lines 1353/1356/1388/1391:
  `for (cntr_user0_1 = 0; cntr_user0_1 < r->entries_read; ...)` — the
  exact lines CVE-2012-1182's patch replaces with `ndr_get_array_size(...)`.
  The patch applies cleanly to this tree (patch hunks reference the same
  lines/functions).
- CAVEAT (recorded for honesty): we cannot yet distinguish from the tarball
  alone whether the 2014 BlackBerry build tree used this pristine tarball
  or a patched re-release. That is exactly what rung 3 (carve-and-diff,
  Q34 phase B) settles. The 2012 patch hunk line numbers are offset
  (patch context @@ -1385 vs observed 1353), consistent with upstream patch
  having been cut against a slightly different tree — fingerprinting must
  use semantic content, not line numbers.

## B. Fingerprint list for the Q34 carve (rung 2 output)

### B1. CVE-2012-1182 (wkssvc pidl array-size checks)

The patch changes ONLY loop bounds, 6 sites, 2 containers, in
`librpc/gen_ndr/ndr_wkssvc.c`:

- `ndr_pull_USER_INFO_0_CONTAINER` (patch context @1385): two loops over
  `cntr_user0_1` change bound `r->entries_read` →
  `ndr_get_array_size(ndr, &r->user0)`
- `ndr_pull_USER_INFO_1_CONTAINER` (patch context @1631): same for
  `cntr_user1_1` / `r->user1`

Binary-observable fingerprints (ARM EABI, stripped):
- PRESENT-VULNERABLE marker: `NDR_PULL_ALLOC_N(ndr, r->user0, ...)`
  followed by two compare loops loading `r->entries_read` (a uint32 field)
  — i.e. cmp against a value loaded via a struct offset OTHER than the
  ndr_get_array_size path (which loads through the ndr/ctx).
- PRESENT-PATCHED marker: the same loops with bounds computed from
  ndr_get_array_size — additional function call or inlined ctx load per
  loop head.
- String anchors nearby: "USER_INFO_0_CONTAINER" / "USER_INFO_1_CONTAINER"
  persist in ndr_print functions (ndr_print prints struct names) — useful
  for locating the container code region in a stripped binary even if the
  loops themselves are optimized.

### B2. CVE-2010-2063 (chain_reply smb_off2)

Patch adds `static int orig_size` + bounds validation to
`chain_reply()` in `source/smbd/process.c`. Binary-observable:
PRESENCE of the validation sequence in chain_reply. String anchor:
`chain_reply` may be in .shstrtab/symbols if partially stripped (session 13
noted smbd's ELF header stripped but .shstrtab survives).

## C. Compilation/linkage audit (trap-4 check — is the vulnerable code even in smbd?)

Findings from `source/Makefile.in`:

- Line 222: `LIBNDR_GEN_OBJ = librpc/gen_ndr/ndr_wkssvc.o librpc/gen_ndr/ndr_notify.o`
  — the vulnerable parser IS compiled into core objects (ndr_wkssvc.o).
- Line 346: `RPC_WKS_OBJ = librpc/gen_ndr/srv_wkssvc.o rpc_server/srv_wkssvc_nt.o`,
  built into `bin/librpc_wkssvc.so` (line 1239) — in a default smbd build,
  the wkssvc RPC SERVER side builds as a loadable RPC plugin (dcerpc
  endpoint), like other 3.0.x dcerpc services.

Implication chain for the device target:

1. If the device smbd was built with `librpc_wkssvc.so` present and the
   pipe dispatch loads it, `\wkssvc` may be bindable — session 12 DID NOT
   PROBE `\wkssvc` (sweep covered \srvsvc \lsarpc \netlogon \samr \winreg;
   \epmapper \spoolss \browser absent). Open sub-question Q34a: probe
   `\wkssvc` next device window (read-only BIND-OK vs refused).
2. The Metasploit/EDB public exploit rides `\lsarpc`
   (LsaOpenPolicy2→SetInformationAuditEvents path in pidl-generated LSA
   code). Samba 3.0.x serves LSA from hand-written `source/rpc_parse/parse_lsa.c`
   (present in tree; no gen_ndr srv_lsa in Makefile.in LIBNDR/obj lists)
   — the public module's exact attack path likely DOES NOT EXIST on 3.0.37.
   The CVE still names 3.0.x via the wkssvc path the official patch fixes.
3. Therefore: the realistic exploitation surface for CVE-2012-1182 on this
   build is `\wkssvc` + opnum NetWkstaUserEnum-family containers
   (USER_INFO_0/1_CONTAINER pull) — REQUIRES Q34a probe and the carve
   confirming (a) vulnerable loop form and (b) wkssvc server dispatch
   present (plugin compiled in or statically merged — note session 12 saw
   RPC machinery family strings incl. wkssvc? see phase B raw).

## D. Decisions parked for the owner (answer when convenient)

- D14-1: Approve methodology playbook as standing convention
  (`docs/playbooks/ai-security-methodology.md`)? (proposed: yes)
- D14-2: ADR-0007 disposition amendment — this note argues the
  exploit-development premise should shift from "Metasploit module against
  \lsarpc" to "custom wkssvc-path trigger against \wkssvc (if bindable)",
  pending Q34a + carve. Owner sign-off on the amended rung sequence needed
  before any payload rung.
- D14-3: Open Q34a (wkssvc pipe probe) as a named sub-question of Q34 —
  proposed text in open-questions ledger update (this PR).

## E. Next steps (rung order)

1. ~~Q34 phase B (this agent, off-device): carve smbd from the .signed
   container; locate container code regions via ndr_print string anchors;
   fingerprint vulnerable-vs-patched loop form.~~ DONE — see note 14
   (extraction via bb10mt QCFM/rcfs pipeline; smbd ELF fully recovered) and
   note 15 pending (loop-bound verdict via BBNDK build-and-diff).
2. Next device window (needs owner): \wkssvc BIND probe (read-only, seconds),
   plus Q33 smbd-uid resolution in same window (launch-config evidence now
   leans AGAINST smbd-as-root — see note 14 §C).
3. If vulnerable form + bindable pipe + respawn precondition pass → ADR-0007
   rung go/no-go with owner.

## Sources

- Samba security history (re-releases): https://www.samba.org/samba/history/security.html
- 3.0.37 release notes: https://www.samba.org/samba/history/samba-3.0.37.html
- CVE-2012-1182 official 3.0.37 patch: samba.org ftp/patches/security/samba-3.0.37-CVE-2012-1182.patch (in-repo copy, gitignored)
- CVE-2010-2063 official patch: samba-3.0.37-CVE-2010-2063.patch (in-repo copy, gitignored)
- Pristine source: download.samba.org pub/samba/stable/samba-3.0.37.tar.gz (sha256 above)
- Public exploit path verified: EDB 21850 (Metasploit, sinn3r/juan vazquez)
  binds pipe "lsarpc", dcerpc_handle('12345778-1234-abcd-ef00-0123456789ab'),
  and attacks SetInformationPolicy/AuditEventsInfo — i.e. the pidl LSA
  server path, absent from Samba 3.0.x per tree/Makefile audit (§C).
  https://www.exploit-db.com/exploits/21850
- Third-party 3.0.37 vuln count (~18 known, 3 public exploits):
  cybersecurity-help.cz vdb page (survey-level; to be enumerated in a
  later pass if the primary avenue closes)
