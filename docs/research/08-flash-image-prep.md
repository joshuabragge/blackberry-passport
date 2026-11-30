# Research note 08: modified flash-image avenue (setup-skip + baked-in root)

Date: 2026-11-30
Branch: research/flash-image-prep
Status: RESEARCH/PREP — no flashing authorized; host-side work only.
Running log: `docs/notepads/flash-image-prep-notepad.md` (work-in-progress
log; this note is the durable synthesis).
Stacked on: PR #7 (bar-deploy closure), session 8 recon (PR #8).

## 1. Why this avenue exists

Two independent facts recombine into a G1b candidate:

1. **The setup-wizard wall is software and community-solved.** Since
   BlackBerry's server shutdown (2022-01-04, per BlackBerry EOL FAQ), a
   factory-reset BB10 device cannot complete first-launch (BBID
   activation). Community solutions: (a) on-device accessibility/menu
   bypass (no flash; Everything-Blackberry survival guide); (b) firmware
   patch — flip the firstlaunch wizard's autorun flag
   (`autorun::1` -> `autorun::0`) inside the OS image and reflash
   (michioxd tutorial; grave35/bb10-setup-skip; Zhihu write-up, executed
   on a Passport in 2026-11).
2. **Our unit is DEV-signed (Q24).** grave35's README states the repacked
   container's "fake signature is accepted by dev devices"; the Zhihu
   author reports the device BootROM did not reject an unsigned repack on
   a RETAIL unit either (single live observation). If signature
   enforcement is absent, we can modify the OS IMAGE itself — the place
   AutoRoot's patchdata never reached (no root authorized_keys, no
   sshd_config, no sud.cfg on-device) can be baked in at image level.

This reframes the failed bar-deploy avenue: the client-side token gate
(PRS-881) is irrelevant if the SYSTEM image carries the levers.

## 2. Constraints and honest assessment

- **Anti-downgrade**: once on 10.3.3, the device cannot be downgraded
  below 10.3.3 (community-attested). Our verified 10.3.2.159 retail
  autoloader (SHA-1 a680beffe3f939f414cb8133df6e7a279c34e328, IA
  metadata match) is therefore DEAD as a flash target; still useful as a
  DRY-RUN corpus for exercising the unpack/patch/repack toolchain.
- **Target version must be 10.3.3.3216** (currently running; matches
  community-verified patch workflow).
- **Flavor question (Q30-b)**: retail vs dev-signed 3216. Retail may kill
  dev-mode SSH/devuser/AutoRoot — our entire current toolchain. The
  dev-signed variant (if sourceable) preserves it. UNRESOLVED; decision
  gate before any flash.
- **Single-device rule**: a reflash is a one-time destructive event; the
  standing rule requires an owner go/no-go with recovery documented.
  Mitigants: BootROM rescue path proven on THIS unit (HWID dump, loader
  table — sessions 3-4); full pre-flash backup prerequisite; anti-brick
  path = re-flash the official image if the patched one misbehaves.
- **Supply-chain rule**: no third-party prebuilt ROMs (IkerXD1437's
  pre-patched images excluded despite corroboration value). We take the
  official autoloader, verify hashes, apply minimal self-made diffs.

## 3. Identified official target

`Passport_10.3.03.3216_SQW100-1-2-3-4.7z`, 1572841956 bytes, hash suite
dual-attested (Martview forum + Zhihu write-up, identical values):

- MD5    9A66C23CDEED43A603F71094AB717B1A
- SHA1   CCEE714A78192377FA63A651F40F996892044DB6
- SHA256 BDDF3C0DF422F2B594619DC436296DC1210B184A8841F3492DD0DD5FBB3931A7
- SHA512 3ED2A7981F69195B0455AFB71C68469FC00FF482100E97DC9651F1ECB4DC5CEA
  1BDECF83B6B8FD53583E3B2F6C0963BD1DF550943981E1646C392B4B45C6CB2

Mirror: community Google Drive folder (direct URL still to be located);
Internet Archive does not host 3216 (checked).

## 4. Corroborated patch workflow (to be dry-run before any device use)

1. Extract .7z -> autoloader .exe (~2.85 GiB)
2. `bb10mt split` -> OS.signed + Radio.signed
3. `bb10mt unpack -c OS.signed` -> OS.ufs / OS.ifs / OS.mbr / OS.rcfs
4. Patch OS.ufs: search-based locate of `autorun::1` (Zhihu found it at
   0x9908B008 in their copy — MUST relocate by search), flip '1'->'0',
   triple-verify (char, separator intact, global count 1->0 inverse).
5. `bb10mt pack` with fixed component order
6. `cap FILEINFO` sanity (expect "unsigned" trailer — not an error)
7. `cap CREATE` OS+Radio -> final autoloader (modified cap required;
   official cap refuses unsigned; we may instead use bb10mt's own loader
   flow, TBD in dry-run)

Phase-2 candidate diffs (only after setup-skip is proven): inject root
authorized_keys/sshd_config equivalents at image level (the AutoRoot
patchdata that never landed). Each diff = own ADR.

## 5. Impact on the roadmap if pursued

- Success on setup-skip alone: device usable after hypothetical factory
  state (prerequisite for ANY future reflash path — without this, a
  reflash bricks the phone INTO the wizard).
- Success on baked-in-root: G1b achieved via image, sidestepping the
  4455/token hunt entirely. L2 critical path (display probe) unaffected;
  root unlocks kexec/L3 ambitions and all root-measurement items.
- Failure mode: patched image rejected by BootROM => recover by flashing
  official 3216 (assuming flavor question resolved) — recoverable in
  principle, single-device risk NONZERO and must be owner-accepted.

## 6. Ledger impact

- Q30-a opened: 10.3.3 anti-downgrade => 10.3.2 target dead (ANSWERED
  immediately by community attestation; recorded).
- Q30-b opened: dev-signed vs retail 3216 flavor decision gate.
- G1b reopened with this avenue ranked first among root options
  (subject to flavor resolution + dry-run + owner go/no-go).
- Q24 note: dev-signed status is the load-bearing fact for this avenue.
