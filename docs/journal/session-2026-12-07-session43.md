# Session 43 (2026-12-07): the boot-region bookkeeping is located — nvram PPS service holds the selector state

Branch: sessions/session-43.

## Executive summary (plain English)

We picked up exactly where session 42 left off: find where the phone
records which system it should boot. The answer is a set of small
status files managed by the device's "nvram" (permanent settings)
service. Reading them tells us the phone is currently booted into
slot 0 (the main system), the next boot is also pointed at slot 0,
the alternate region has a boot-budget counter of zero, and the radio
(modem) side agrees. We also captured the full factory identity
record (BootROM build, security flags, serial numbers).

Why this matters: this closes the last unknown about HOW the slot
state is stored and read. Combined with session 42's finding of the
official switching tools, the "dual-system" plan now has both halves:
the sanctioned switch (boot_region -c) and the place the state lives
(/pps/system/nvram/* + nvresmgr). We still will not touch the switch
until the go/no-go gate (ADR-0012) is passed with backups verified.

Safety notes: reads only tonight — zero writes, the -c verb untouched,
all live commands restricted to cat/ls on PPS objects.

## Live readings (root lane, u_root ksh via tools/root_slow.py)

- /pps/system/nvram/osregion (CURRENT):
    ActualBootRegion:n:0, RequestedBootRegion:n:0,
    RequestedBootCount:n:5, MaxBootCount:n:0, BootStatus::Success.,
    BootUp::booted, PerimeterBootUp::booted,
    TimeStamp::Mon Dec  7 02:41:18 2026 GMT (today's boot)
- /pps/system/nvram/osregionhistory0 (LAST COMPLETE CYCLE):
    ActualBootRegion:n:0, RequestedBootRegion:n:0, RequestedBootCount:n:1,
    TimeStamp::Wed Feb 21 20:43:30 2018 GMT (factory OS's final boot stamp)
- /pps/system/nvram/radioregion: radio slot 0, ErrCode 0, Success
- /pps/system/nvram/deviceinfo: full identity dump (secure device,
    BootromID 0xff008974, hardware 0x87002c0a, OSID 0x051d0001, BSN,
    PIN, IMEI, serials — archived as evidence artifact)

Raw captures: docs/p2-artifacts/s43-pps-boot-region-reads.txt

## Answers this settles

- boot_region -r semantics: -r sets/updates the requested-region record
  via the nvram PPS service (nvresmgr) rather than printing to stdout;
  its data store IS /pps/system/nvram/osregion. This closes session 42's
  remaining open item (a) for ADR-0012 evidence item 3.
- Slot model on this unit: single-active-slot (region 0), alternate
  region present but boot count 0 — consistent with the "extra region
  count 1" probe from boot_region -p in session 42.
- dmi0-offset-0 disproof from session 42 stands: selector state is not
  raw-visible in dmi0 head sectors; it is serviced by nvresmgr/PPS.

## Corrections during the session

- One regression to record honestly: devuser (non-root) reads of
  /pps/system/nvram/* and dot-file persistent handles (.osregion etc.)
  all returned Permission denied — session 42's "devuser-lane PPS
  reads are unrestricted" assumption does NOT hold for the nvram
  service. The root lane (tools/root_slow.py) was used instead. The
  session-42 note's lane guidance for nvram is corrected here.

## Scoreboard

- Selector state store: FOUND (/pps/system/nvram/osregion et al.)
- Writes tonight: ZERO (reads only; -c verb untouched)
- ADR-0012 prerequisites remaining: os-slot container dossier
  (offline, unchanged) + owner gate.

## Next steps

1. Offline: os-slot container dossier from R5 split images — the
   remaining gating deliverable for ADR-0012's go/no-go.
2. ADR-0012 update commit referencing this evidence (optional but
   recommended at merge time).
3. windermere.dts: no change (selector is firmware/OS-level, not DT).
