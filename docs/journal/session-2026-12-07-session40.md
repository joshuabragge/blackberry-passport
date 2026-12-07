# Session 40 (2026-12-07): the four approved items land — ADR-0011 accepted, ADR-0012 drafted, DT skeleton authored, channel tool operational

Branch: sessions/session-40-adrs-and-dtb. Owner approved all four items.

## Executive summary (plain English)

All four approved items are done. (1) The port strategy is now a signed
decision record: build our Linux from the well-supported public kernel
for this chip, write our own device description for the board, and
follow a stage-gated ladder (compile → console → storage → peripherals →
packaging) with automatic stop points protecting the single phone. (2)
The boot-takeover plan is drafted with three options weighed — the
winner is reusing the flashing path that already worked on this phone
(writing our Linux into the spare boot slot, with the stock system as
automatic rollback), gated on a short evidence checklist before anything
physical. (3) The device description skeleton exists, with every value
marked where it came from — public silicon docs or BlackBerry's own files
— and every gap tied to the exact probe that fills it. No invented
numbers anywhere. (4) The root channel is now one command instead of a
ritual: it health-checks, recovers itself three ways, and tells you
precisely when only a phone power-cycle can help. Deployed live tonight:
it correctly caught and diagnosed a real dead state on its first run.

## What happened
1. ADR-0011 ACCEPTED (owner approval): mainline-first port strategy,
   authored Windermere DT, board-constant harvest rule (cite-or-TODO),
   bring-up ladder B0-B4 with vetoes, ADR-0005 safeguards carried.
2. ADR-0012 PROPOSED: options A (dev-slot swap via proven flash lane -
   working hypothesis), B (QNX kexec - parked, no tool exists in /base),
   C (fastboot retrofit - rejected, no LK). Four-item evidence plan
   before locking; owner gate before first physical boot.
3. port/windermere/{windermere.dts,README.md}: DT skeleton with
   citation discipline; TODOs each name their settling probe
   (console-UART from hwinit2, RAM map from IFS startup decode, eMMC
   details, panel/touch/wlan from extracted /base configs).
4. tools/root_channel.sh deployed (untracked tools/ per convention),
   documented in docs/runbooks/root-channel.md (tracked). Live-tested:
   caught the real channel zombie; owner power-cycle is the one open
   device action.

## Scoreboard
- ADR-0011: ACCEPTED (strategy settled per session 39 verdict)
- ADR-0012: PROPOSED (evidence plan defines next offline work)
- windermere.dts: SKELETONED (B0 target: compiles against chosen mainline)
- root channel: OPERATIONAL (one command; zombie states self-diagnose)
- Open device action: power-cycle the phone to clear the zombie,
  then root_channel.sh up
