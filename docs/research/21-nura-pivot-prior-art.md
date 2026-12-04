# Research note 21: Nura endgame pivot — prior-art sweep and evidence base (ADR-0010)

Date: 2026-12-04
Branch: docs/nura-endgame-pivot
Status: COMPLETE — evidence base for ADR-0010; owner decisions recorded.
Sessions: this note consolidates the 2026-12-04 chat strategy sessions
(LLMtary evaluation, community-tool sweep, second sweep, plan-of-attack,
four-question decision session).

## Decisive observation

| Fact | Measurement | Interpretation |
|------|-------------|----------------|
| True root on BB10 is community-productized | bb10-root.sx Autoroot v3/v4: patched-autoloader reflash, root on first boot, `batch` single-step mode, native Linux/macOS build scripts | G1b (root) is solvable by provisioning, not exploitation — supersedes the exploit-first framing of sessions 8-18 |
| Setup wizard bypass is byte-solved | `autorun::1` → `autorun::0` single-byte patch, corroborated by michioxd tutorial + Zhihu write-up (executed on a Passport, 2026-11); our own `tools/autoroot_v4/patch.txt` contains the identical replace line | The onboarding wall (note 08) is solved at image level; no device-side wizard interaction needed |
| The Passport has a live Linux-port community | Nura wiki All-devices list: windermere/wolverine, armv7, 2014-09-24, "Bootloader unlocked"; pmOS wiki wolverine page: contributors Wilcomder, BotchedRPR, "Not booting" | Two wikis DISAGREE on boot status; neither is verified for our unit — the pivot's biggest external unknown (Q39) |
| Community boot route is likely eMCm-write-dependent | Android-conversion community (Balika 2023 security break; LineageOS conversion shipping) historically reaches raw flash via eMMC chip replacement | The claimed "bootloader unlocked" does NOT imply a software-only boot path; Q38 must settle the write path before P3 is committed |
| The CVE runway is real but no longer load-bearing | Q37/note 20: live 10.3.3.3216 smbd VULNERABLE to CVE-2012-0870; ADR-0009 rung 1 (benign chain) executed clean | Held as owner-gated insurance (ADR-0010 §5), not pursued unless P1 fails or P2/P3 needs a root write path |
| EDL entry is unresolved and may be hardware-gated | bkerler/edl supports MSM8974 (OnePlus One precedent), but Passport EDL entry method is unverified; test-point entry would violate ADR-0001 | EDL stays a background identification lane (Q2/Q3), never a recovery assumption |

Route B (if this note is challenged): verify each row against primary
sources before the P1/R0 rung executes; any row failing verification
reopens the corresponding Q-item rather than voiding the pivot.

## 1. Prior art discovered (external)

1. **bb10-root.sx / Autoroot v3-v4** (Oleksandr): pre-rooted autoloaders
   for OS 10.3.3.3216 incl. Passport; v3 with `root_v3.sh` (Linux/macOS)
   and `root_v3.ps1`; v4 adds single-step `bb10mt batch` patching, SSH
   key persistence across flashes, upgrade-without-reflash (Patreon).
   Caution: version-match warning — flash must match installed stock
   (our unit: 10.3.3.3216 DEV train, Q24; retail 3216 already in
   `downloads/` per note 20).
2. **Setup-bypass lineage**: michioxd tutorial (Sachesi split → hex edit
   → DBBT rebuild with patched cap.exe); Zhihu write-up 2026-11 (full
   pipeline incl. bb10mt split/unpack, radio repack, HxD edit);
   IkerXD1437 prebuilt Retail SetupBypass autoloader — already
   hash-verified in our manifest (note 20).
3. **Android-on-Passport conversion**: Balika security break (2023) →
   Discord community shipping a LineageOS conversion built off leaked
   Android prototypes; retail route historically required eMMC
   replacement (Q5's sharpened questions stand).
4. **Nura / postmarketOS**: Nura wiki (postmarketOS-family
   distribution, pmbootstrap machinery) lists wolverine as booting with
   "Bootloader unlocked"; pmOS wiki page says "Not booting" with
   contributors Wilcomder and BotchedRPR; linked resources: Q30
   keyboard reverse engineering, prototype dumps, Android-porting
   Discord channel.
5. **Tooling confirmations**: Ghidra supports QNX-format binaries
   (built-in QNX loader; complements our committed disasm toolchain);
   Sachesi/DBBT remain the canonical community firmware tools;
   bkerler/edl for MSM8974 firehose work (identification only, Q2/Q3).
6. **LLMtary**: evaluated and DECLINED for this project — its generic
   agentic recon misfits a QNX target whose only SSH path is our custom
   legacy-KEX client; its value (hypothesis generation) is already
   covered by our structured Q-item/verdict methodology. Recorded to
   close the loop on the evaluation, not to adopt.

## 2. Reconciliation with our discovery ledger (M11 basis)

Community-solved before us (catch-up, not discovery):

- Setup-wizard bypass at image level — we byte-solved it independently
  (note 08) but the community published it first.
- Pre-rooted autoloader mechanism — the AutoRoot patchdata in
  `tools//` WAS the community mechanism; we were using its connect
  features while missing that its batch/flash features are the root
  product.
- LineageOS/Android conversion existence — known to us via note 01 but
  underweighted; its boot-security findings are directly reusable.

Plausibly still ours (pending citation check):

- The macOS bb10mt preflight binary patch (note 05) — no public
  equivalent found; community tooling assumed Linux/Windows hosts.
- The qconn/devuser privilege corrections (session 6, notes 04-06) —
  corrections to our OWN earlier claims, not community claims.
- The full CVE-2012-1182/0870 verdict methodology (notes 15-20) —
  community never audited BB10's smbd at binary level; the VULNERABLE
  verdict for the live train is likely novel as a published fact.

## 3. New Q-items opened (see open-questions ledger)

- **Q38**: Is there a SOFTWARE-ONLY path to boot a Nura/pmOS kernel on
  retail/wolverine hardware (vs the eMMC-swap community route)?
- **Q39**: What is the ACTUAL state of the wolverine Nura/pmOS port —
  who booted it, by what mechanism, and is it maintained?
- **Q40**: Which 3216 flavour (retail vs dev-signed) do we flash, given
  Q24 (this unit runs DEV) and the channel-survival requirement?

## 4. Honest misses assessment (feeds review doc M11)

Six sessions (8-18 collectively, sessions 13-18 concentrated) were spent
on CVE ground-truthing against a device whose root problem had a
community-solved provisioning answer. Root causes: (a) search terms
followed OUR avenue names, not the community's product names ("pre-rooted
autoloader", "BB10 root 2026", "Android on BlackBerry"); (b) the
`tools/autoroot_v4/` directory contained the answer's mechanism
(patch.txt `replace autorun::1 autorun::0`) without anyone promoting it
to a plan item; (c) no standing "community-state check" existed at
phase gates. Corrections are codified in ADR-0010 (phase-gate
community-state checks) and the review doc (M11 entry).

## Sources

- bb10.root.sx (Autoroot v2/v3/v4 documentation pages)
- michioxd tutorial: blog.michioxd.ch/blog/02-how-to-completely-skip-initial-setup-in-bbqnx
- Zhihu write-up (2026-11): zhuanlan.zhihu.com/p/2102318248985354571
- Nura wiki: wiki.nura.eco/wiki/All_devices (wolverine row)
- pmOS wiki: wiki.postmarketos.org/wiki/BlackBerry_Passport_(blackberry-wolverine)
- bkerler/edl: github.com/bkerler/edl
- YouTube (community-state corroborators): "Using an Android BlackBerry
  Passport!" and "Run Android on your BlackBerry Passport!" (Jan Ole
  Helmbold, 2025-08) — descriptions name the Discord group and the
  prototype-derived ROMs
- Internal: notes 01, 05, 08, 15-20; Q24, Q35-Q37; tools/autoroot_v4/patch.txt
