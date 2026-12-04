# Running Notepad: WI0 wolverine state-of-the-port dossier

Name: WI0 (P2 first work item, ADR-0010; Q39 child).
Branch: docs/nura-wi0-boot-recon.
Purpose: continuous dossier log on the wolverine (Passport) Nura/pmOS
port state. Append-only, newest at bottom. Companion durable doc:
`docs/research/22-wi0-wolverine-state-of-port.md`.
Ground rules: desk research only, zero device interaction; every claim
carries a retrieved source; unverifiable claims go to Q39, never the
note. (Added after a drafting slip on 2026-12-04: an early draft of the
note cited un-retrieved sources; withdrawn pre-commit. The lesson is
this rule.)

## Log

### LOG 2026-12-04 — session 20, first sweep (3 live searches)

1. **Adverse Q38 evidence.** Wikipedia (citing pmOS wiki + Legacy
   Portable Computing wiki): Passport secure bootloader cannot be
   software-unlocked; documented alt-OS route is desolder → program
   eMMC → resolder (Balika011 et al., LineageOS 18.1). Not dispositive
   (root raw-eMMC write from a running device remains unexplored) but
   the burden of proof for a software-only P2 now sits on US.
2. **BotchedRPR identified with live-adjacent work.** Igor; author of
   kibo (KEY2 unlock payload), previously maintained official
   LineageOS 22.2 for KEY2 (athena). Named hubs: XDA, r/blackberry,
   BlackBerry Android Hideout Discord. Wilcomder: unidentified.
   His WOLVERINE work: undated, unconfirmed from this sweep.
3. **Zinwa P26 = full mainboard swap** (Helio G99, Android 14,
   official LineageOS). Hardware conversion industry consensus;
   zero commercial software-only routes surfaced.
4. **IkerXD1437 v2.0.0 Hybrid** = retail 3216 + SetupBypass + AutoRoot
   v4 + OpenSSH + Term49 — hardware-proven instance of our exact P1
   stack (retail flavour; feeds Q40). Supply-chain rule stands: build
   our own from hash-verified base.
5. **Nura confirmed = renamed postmarketOS** (Wikipedia) — pmbootstrap
   machinery, device packages in pmaports. No wolverine package
   surfaced in searches (absence not proven; direct tree check owed).

### Next actions (cheapest first; owner-side items marked OWNER)
- [ ] DIRECT CHECK (Lumo can do next session): list pmaports device/
      tree for blackberry-* packages on gitlab.postmarketos.org.
- [ ] OWNER: read the Nura wolverine device page in a browser (Anubis
      passes humans; our fetcher is blocked) and paste contents here.
- [ ] OWNER: outreach to BotchedRPR/Igor via the BlackBerry Android
      Hideout Discord or kibo community: (a) wolverine Nura/pmOS boot —
      retail or eMMC-converted hardware? (b) what did booting involve,
      which kernel, what works? (c) is the port alive? (d) Q38
      sharpened: is root raw-eMMC write from QNX a plausible
      software-only substitute for the eMMC swap?
- [ ] Discord recon (Android-on-BlackBerry community) for the public
      conversion tools' exact software/hardware split (also feeds Q5).
