# Research Note 14: Q34 Carve — Complete smbd Extraction & Config Analysis

Date: 2026-12-02 (session 14, phase B)
Methodology: playbook rungs 2-3 (`docs/playbooks/ai-security-methodology.md`)
Supersedes (for phase B scope): note 13 §E step 1. Continues into note 15
(binary fingerprint verdict).

## A. Container decomposed cleanly (new capability, no new code)

The `.signed` root-FS payload turned out to be a **QCFM container**, fully
handled by the project's existing `bb10mt` tool — no custom parser needed
(the earlier session-13 "partially compressed container" picture was an
artifact of string-window archaeology on the monolith; the `hsqs` squashfs
magics in the image all failed superblock validation and were coincidental).

Pipeline (all reproducible, zero device interaction):

    bb10mt unpack -c Autoload-...0.signed -o downloads/q34-unpack/
      → .rcfs (root FS payload, 402 MB) + .sig2 + .mbr + .ufs
    bb10mt rcfs extract -i Autoload-...0.0.rcfs -o downloads/q34-unpack/rcfs-out/
      → full file tree including usr/sbin/smbd

Artifacts (gitignored, downloads/q34-unpack/):
- `Autoload-SQW100-1-10.3.2.159.0.0.rcfs` — root-FS payload (402 MB)
- `rcfs-out/usr/sbin/smbd` — **complete ELF 32-bit ARM EABI5, stripped,
  interpreter /usr/lib/ldqnx.so.2, build-id 096c5fb8955c417a0cb77a3ec86c55a9**,
  3,694,368 bytes
- `rcfs-out/lib/dll/cssamba.so` — small companion SHLIB (14 KB, stripped)
- `rcfs-out/scripts/samba/*` — shipped launch + config scripts
- `rcfs-out/seed/rootfs/accounts/1000/_startup_data/sys/samba/smb.conf` —
  seed config (see §C)

## B. smbd binary characteristics

- Sections include .text (0x2d611c), .rodata (0x92f20), .dynsym etc.;
  ELF header INTACT (unlike the fragmented window picture from the
  monolithic scan; session-13's stripped-header observation applied to
  the fragmented Window-A representation only).
- Toolchain matches QNX_info trailer: GCC 4.6.3, ARM EABI5.
- Thumb-2 code (confirmed via literal-consumption decoding).
- Fingerprint strings PRESENT in .rodata: `ndr_print_WKSSVC_NETR*` family
  (≥10 functions incl. NETRGETJOINABLEOUS2), `USER_INFO_0_CONTAINER`,
  `user0`, `entries_read`, `talloc_new: ...gen_ndr/ndr_wkssvc.c:1631`
  (pull-function allocation site), `ndr_wkssvc.c:1394/1395`.
- Fingerprint strings ABSENT: `setinfopolicy`, `NetWkstaUserEnum`
  (name string), `orig_size`, `chain_reply` (function-symbol form; note
  `chain_reply` DOES appear — see below), `ndr_get_array_size` (inlined
  in patched builds, absence is not discriminative by itself).

Line-number map sanity: the :1631 literal corresponds to
`NDR_PULL_ALLOC_N(ndr, r->user1, ...)` inside
`ndr_pull_USER_INFO_1_CONTAINER` in the pristine 3.0.37 tree — i.e. THE
allocation site CVE-2012-1182's patch governs. Presence of that
allocation-site debug string pins the vulnerable pull path as compiled
into this binary. Literal users located at 0x1e3d2/0x1e56e (Thumb).

## C. Shipped configuration — Q33 + respawn precondition answers

From `scripts/samba/smblaunch.sh` (verbatim, committed copy in the
rcfs extract):

    SMBD_ARGS="-s ${SMBCONF} -F -U22:0,22,25,1001,1002 -u22,99,101
               -g0,22,25,99,101,1001-1003 -T /base/scripts/samba"
    CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} /usr/sbin/smbd ${SMBD_ARGS}
    RESTART_PROCESS_OPTIONS="-t 3600 -l 10"

Reading the QNX `slay`-family restart wrapper semantics conservatively:
smbd runs **foregrounded under a restart supervisor** (`-F` foreground,
`-d restart` with 3600 s window and a retry limit), i.e. the process is
expected to be restarted by the wrapper on termination. This is the
mechanism-level answer to ADR-0007's respawn precondition: the shipped
launcher itself restores smbd after death. (Owner may still prefer the
empirical respawn probe before any payload rung; the mechanism argument
is recorded here as supporting evidence, not a substitute.)

**Q33 (smbd uid) evidence:** the `-u`/`-g` argument sets map to QNX
smbd-process uid/gid switch semantics. The values include 22, 25, 99,
101, 1001-1003 — several identities, not a single root or single
devuser mapping. Combined with `cleanup_samba_runtime` chown-ing runtime
dirs to user `samba`, the strongest reading is that smbd **drops
privilege to a dedicated `samba` account (or set) after startup rather
than remaining at root**. Final resolution needs one empirical read
(next device window: `pidin info`/`/proc/<pid>` status of a live smbd),
but the launch configuration now leans AGAINST "smbd runs as root".
If confirmed, CVE-2012-1182 on this build lands at the samba uid, not
root — reshaping the payoff per note 13 §C.3.

Seed smb.conf (`seed/rootfs/.../smb.conf`): workgroup templated by
`smbconf.sh`; `disable spoolss = Yes` (consistent with session-12 spoolss
absence); `security = user` with `null passwords = Yes`,
`map to guest = Bad User`, `guest account = nobody` — consistent with
the anonymous-bind behaviour observed live in session 12. Shares
[media] and [removable_SDCARD] use `root preexec = clean_sessions.sh`
(note the *name*: no evidence it grants root; QNX "root preexec" runs
as the same uid as other preexec on this platform unless configured
otherwise — parked as an open micro-question, Q34b candidate).

## D. Sanitization check

Contents above contain no credentials, serials, IPs, or personal data;
launch args and config keys are stock. Complies with
`docs/conventions/disclosure-and-sanitization.md` §3.

## E. Next step

Fingerprint verdict on the USER_INFO_1_CONTAINER pull loops (patched
`ndr_get_array_size` bound vs vulnerable `r->entries_read` bound) —
continues in note 15 with a cross-compilation diff (build the function
from both source variants under the BBNDK/QCC ARM toolchain and compare
code shape), plus the symbolic-resolution path for the inlined
`ndr_get_array_size`.
