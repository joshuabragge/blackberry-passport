# Research note 22: WI0 — wolverine state-of-the-port dossier (Q39, first sweep)

Date: 2026-12-04
Branch: docs/nura-wi0-boot-recon
Status: PARTIAL — first desk-research sweep (live-sourced); Q39 remains
OPEN with material progress; Q38 gains directly adverse evidence.
Companion running log: `docs/notepads/wi0-wolverine-dossier-notepad.md`.
Serves: ADR-0010 P2 exit gate (with Q38); roadmap P2 step 1 (WI0).

Process note (honesty ledger): a first draft of this note cited sources
that had not actually been retrieved (contributor social-media specifics).
The draft was caught and withdrawn pre-commit; this version contains only
claims backed by sources retrieved 2026-12-04. Logged here because the
repo's evidence rules are the point of this note.

## Decisive observation

| Fact | Measurement | Interpretation |
|------|-------------|----------------|
| The documented Passport alt-OS route is HARDWARE-level | Wikipedia (citing the pmOS wiki and Legacy Portable Computing wiki): the secure bootloader "cannot be unlocked through software"; loading another OS requires removing the soldered eMMC, programming modified boot partitions, and resoldering — the route Balázs Triszka (Balika011) et al. used for LineageOS 18.1 | Strong adverse evidence for Q38 (software-only boot path); raises the probability that the Nura "Bootloader unlocked" row describes eMMC-converted hardware, not retail |
| One wolverine-page contributor is verifiably active in BlackBerry-adjacent porting | BotchedRPR (Igor) authored "kibo", the KEY2 bootloader-unlock payload in the CVE-2021-1931 ecosystem, and previously maintained the official LineageOS 22.2 build for the KEY2 (athena) per stanw47/Blackberry-Key2-Research | A live, competent outreach target exists for Q39; his wolverine-era work is undated from this sweep |
| The commercial conversion is a MAINBOARD swap, not an eMMC trick | Zinwa P26 (multiple independent sources: Liliputing, PhoneArena, XDA official LineageOS thread): Helio G99 mainboard, 12 GB RAM, Android 14; official LineageOS builds for P26 exist | Confirms the retail-hardware alt-OS industry consensus: hardware-level conversion; nothing software-only has emerged commercially |
| Our P1 patch set is hardware-proven by a third party | IkerXD1437 release v2.0.0 "Hybrid Edition": retail 10.3.3.3216 + SetupBypass + AutoRoot v4 (u_root/su) + OpenSSH + Term49 | Independent confirmation that the exact provisioning stack ADR-0010's P1 targets boots and roots on real hardware. Supply-chain rule still applies: we build our own from a hash-verified base, we do not flash third-party prebuilts |
| Wiki contradiction unresolved | Nura wiki All-devices row: wolverine "Bootloader unlocked", page preamble says listed devices "can at least boot Nura"; pmOS wolverine page: "Not booting", contributors Wilcomder + BotchedRPR | Both retrieved verbatim; both about OTHER units. Neither is established for OUR retail SQW100-1 |
| No wolverine package surfaced in pmaports searches | Archived gitlab.com pmaports is read-only; current repo at gitlab.postmarketos.org; searches surfaced no device-blackberry-wolverine package | Absence NOT proven (needs a direct tree check); lean is "one-off boot, no maintained package" |

Route B (if challenged): direct pmaports tree listing (device/ dir) for
blackberry-*; the Nura wolverine device page itself (Anubis-protected
against automated fetch — a human browser passes) and contributor
outreach via the BlackBerry Android Hideout Discord / kibo community.
Both are one-session items and are queued in the notepad.

## 1. What this sweep established (all desk work, zero device interaction)

1. **Adverse evidence for Q38 (decisive if it holds).** The most
   authoritative public statement we have found says the Passport
   bootloader cannot be software-unlocked and that eMMC replacement is
   the documented alternate-OS route. Sources: Wikipedia "BlackBerry
   Passport" (retrieved 2026-12-04), citing the pmOS wiki (our own
   retrieval of that page is consistent: mainline "no", "Not
   booting") and the Legacy Portable Computing wiki. This does NOT
   settle Q38 — provisioned-root raw-eMMC write from a running QNX
   host (Q13) remains an unexplored possibility that eMMC-swap
   (chip-off) does not disprove — but it shifts the burden of proof.
2. **Contributor identification (Q39 progress).** BotchedRPR = Igor;
   verifiable, current (2025-26 vintage per the KEY2 research repo)
   BlackBerry-porting activity; authored the kibo unlock payload.
   Wilcomder: not yet identified. Outreach channel: the BlackBerry
   Android Hideout Discord / the kibo/XDA ecosystem named in the KEY2
   research repo.
3. **Commercialization datum (Q38 context).** Zinwa's P26 replaces the
   ENTIRE mainboard (Helio G99) — a stronger hardware intervention
   than even eMMC replacement. The industry has converged on hardware
   conversion; no commercial software-only route has emerged.
4. **P1 corroboration (positive for ADR-0010's P1).** The IkerXD1437
   v2.0.0 release demonstrates retail-3216 + SetupBypass + AutoRoot v4
   + OpenSSH working on hardware — the same provisioning stack P1
   targets, and the same lineage we already hash-verified for carving
   (note 20). Note for Q40: this is a RETAIL flavour build.

## 2. What remains unknown (kept in Q39; do NOT promote to fact)

- Whether the wolverine Nura/pmOS "boot" used retail or converted
  (eMMC-swapped) hardware — the single most decisive unknown for Q38.
- Which kernel branch, what output path (serial/USB-net), what works.
- Whether a device-blackberry-wolverine package exists anywhere in
  pmaports (direct tree check owed).
- Wilcomder's identity and status.
- Whether provisioned root + raw eMMC write (Q13 lane, post-P1) can
  bypass the eMMC-swap requirement — this is OUR potential novel
  contribution and the exact question Igor may be able to shortcut.

## 3. Impact on the plan

- P1 proceeds unchanged (Q40/R0 first) and is STRENGTHENED by the
  IkerXD1437 v2.0.0 hardware corroboration.
- Q38's downside risk is now evidenced, not speculative: the
  documented route is hardware-level. The P2 gate can legitimately
  resolve negative → fallback track (ADR-0006 L2) reactivates. That
  remains a decision point, not drift.
- The Q13 raw-eMMC-write question (post-P1, read-first) is now the
  load-bearing hope for a software-only P2; sequence it deliberately
  after P1 rather than in parallel.

## Sources (all retrieved 2026-12-04 unless noted)

- en.wikipedia.org/wiki/Blackberry_Passport (bootloader/eMMC section,
  Balika011 LineageOS 18.1 attribution)
- wiki.postmarketos.org/wiki/BlackBerry_Passport_(blackberry-wolverine)
  (also retrieved 2026-12-03 sweep: note 21)
- wiki.nura.eco/wiki/All_devices (also retrieved 2026-12-03: note 21;
  Anubis challenge defeated that fetch for deeper pages)
- github.com/stanw47/Blackberry-Key2-Research (BotchedRPR/kibo, KEY2
  LineageOS maintenance, BlackBerry Android Hideout Discord)
- liliputing.com / phonearena.com / xdaforums.com (Zinwa P26 kit,
  mainboard swap, official LineageOS for P26)
- github.com/IkerXD1437/BlackBerry-Passport-10.3.3.3216-Retail-SetupBypass
  (releases v1.0.0/v2.0.0 contents)
- en.wikipedia.org/wiki/Nura_(operating_system) (Nura = renamed
  postmarketOS; pmbootstrap device-package process)
- Internal: note 21, ADR-0010, Q5, Q13, ADR-0001
