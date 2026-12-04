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

### LOG 2026-12-04 (cont.) — OWNER PASSED THE ANUBIS WALL: full Nura wolverine page retrieved

Owner pasted the complete wolverine device page (browser read; source:
wiki.postmarketos.org wolverine page, retrieved via Nura mirror by the
owner, 2026-12-04). Decisive contents:

- Status line: "This device is marked as **not booting**. Status:
  **Bootloader unlocked\\***" — the asterisk resolves the Nura-vs-pmOS
  contradiction: BOTH wikis describe the same state. "Not booting" is the
  honest primary status; "Bootloader unlocked*" describes hardware that
  has ALREADY had the eMMC replacement performed.
- Notes section, verbatim: "At the moment, there is only one way to
  unlock the bootloader by replacing the EMMC flash with subsequent
  reflashing."
- BL unlocking section, verbatim: "To unlock the bootloader, you need to
  replace the EMMC chip and then reflash the boot0 and boot1 partitions
  on it. For this, you can use a card reader based on Realtek RTS\\*
  controllers. In my case, it is RTS5139. Check
  https://balika011.hu/blackberry/guides/passport/conversion.php"
- Contributors confirmed: Wilcomder, BotchedRPR. One registered owner
  (DALEK 77, SQW100-1 retail, Stock FW) — NOT claiming a Nura boot.
- Hardware table adds: Synaptics S3501B keyboard, ST LSM330DC gyro,
  ANX7808 SlimPort, BCM4339 WiFi/BT, WCD9320 audio, PM8841 PMI.
- "still at the writing stage" — the page itself is acknowledged
  incomplete; nothing on it documents a software-only boot.

IMPACT: The contradiction hypothesis from the first sweep is now
PRIMARY-SOURCE CONFIRMED for the wiki row: wolverine's "unlocked"
status presumes eMMC-replaced hardware (chip-off, RTS5139 card reader,
reflash boot0/boot1). For OUR retail unit, Q38 now has no documented
software-only precedent at all. Remaining software-only hopes: (1) the
Q13 lane — provisioned root writing raw eMMC/boot partitions from the
running QNX host (undocumented anywhere; the community bypassed it with
soldering instead — possibly because nobody had root+raw-write, which
is exactly Q5(b)'s original framing); (2) an undiscovered BootROM/firehose
acceptance (Q2/Q3 identification). Outreach to Igor/KibefRPR and
balika011 remains the cheapest discriminator for whether (1) was ever
tried. balika011's conversion guide (balika011.hu) is now a primary
source to mine for the boot0/boot1 partition layout we'd need for any
raw-write experiment.
