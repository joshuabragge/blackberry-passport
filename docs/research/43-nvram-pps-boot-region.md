# Research note 43: the boot-region selector state is pinned — /pps/system/nvram/* (nvresmgr) is the backing store

Date: 2026-12-07 (root-lane session)
Branch: sessions/session-43
Related: note 42 (boot selector tools), ADR-0012 (evidence item 3),
notes 37/38 (partition map), runbooks/root-channel.md (two-lane rule).

## 1. The find

Session 42 left one unknown on the selector mechanism: WHERE the
boot-region state lives, given it is not at dmi0 offset 0 (disproven,
zeros). Tonight's PPS sweep of the live device found it:

- **/pps/system/nvram/osregion** — the CURRENT selector record
- **/pps/system/nvram/osregionhistory0..2** — the boot-cycle history ring
- **/pps/system/nvram/radioregion** — the modem-side counterpart
- **/pps/system/nvram/deviceinfo** — full factory identity (bonus capture)

All owned by the nvram-resmgr service (PPS publisher `nvresmgr`),
which mediates the nvram partition through the PPS interface. This is
the service that /base/bin/boot_region and bbswlt sit on top of: the
tools are the sanctioned read/write front end; osregion is the record
they read/update.

## 2. Live readings (root lane, u_root ksh via tools/root_slow.py)

@osregion (current boot):
- ActualBootRegion:n:0, RequestedBootRegion:n:0
- RequestedBootCount:n:5, MaxBootCount:n:0, ActualBootCount:n:5
- BootStatus::Success., BootUp::booted, PerimeterBootUp::booted
- TimeStamp::Mon Dec  7 02:41:18 2026 GMT (today's boot)

@osregionhistory0 (last completed cycle):
- ActualBootRegion:n:0, RequestedBootRegion:n:0, RequestedBootCount:n:1
- TimeStamp::Wed Feb 21 20:43:30 2018 GMT (factory OS's final boot stamp)

@radioregion: ActualBootRegion:n:0, RequestedBootRegion:n:0,
ErrCode:n:0, BootStatus::Success, Version:n:2

@deviceinfo (identity evidence, verbatim in the raw capture):
SecureDevice:b:true, SecureProcessor:b:true, BootromID::0xff008974,
BootromVersion::5.42.0.39, HardwareID::0x87002c0a, OSID::0x051d0001,
ECID::10534, InProduction:b:false, EscreensExtraLock:b:true,
plus BSN/PIN/IMEI/MAC/serial inventory (see raw artifact).

Raw captures: docs/p2-artifacts/s43-pps-boot-region-reads.txt

## 3. Interpretation (labeled as inference where applicable)

- The unit runs a SINGLE-ACTIVE-SLOT model: both actual and requested
  region are 0, and the alternate region exists but carries zero boot
  budget (MaxBootCount:n:0). This matches boot_region -p's "Extra region
  number of regions: 1" from session 42.
- boot_region -r therefore operates on THIS record: "-r" plausibly
  means READ/REPORT via the PPS object (which under ksh-capture prints
  nothing to stdout because the tool publishes/writes to the object
  store rather than the console) — labeled inference; the SAFE reading
  (cat of osregion) gives the identical data without invoking the tool.
- RequestedBootCount 5 vs ActualBootCount 5: the counter pair suggests
  request/confirm bookkeeping around each boot; the history ring
  (osregionhistory0..2) rotates per completed cycle.
- The Feb 2018 stamp in history0 is a strong corroboration that the
  flashed custom OS (our current system) inherited the selector state
  from the factory image, i.e., selector state SURVIVES reflashing —
  it lives in nvram, not in the flashed OS image.

## 4. Lane correction (recorded for the runbook)

- devuser lane: `ls` on /pps/system/nvram succeeds (directory listing
  is world-readable) but `cat`/`cp` of every object INCLUDING the
  dot-file persistent handles (.osregion etc.) returns Permission
  denied. Session 42's next-steps note ("devuser-lane PPS reads are
  unrestricted") is WRONG for the nvram service — corrected here.
- root lane (tools/root_slow.py): all four objects read clean on the
  first attempt. Two-lane rule reaffirmed.

## 5. What this settles for ADR-0012

Evidence item 3 (slot-switch mechanics) is now COMPLETE on the
knowledge side:
- instrument: boot_region -p/-c (+ bbswlt) — session 42
- state store: /pps/system/nvram/osregion (+ history ring, radio
  counterpart) — this note
- current state: region 0 active, region 1 present-but-idle

Remaining before ADR-0012 can lock: (a) os-slot container dossier
(offline, from R5 split images — unchanged, the gating deliverable),
(b) owner gate. The -c change verb remains deliberately untouched
(single-device rule; reserved for the approved flash moment).

## 6. Ledger

- NEW EVIDENCE: docs/p2-artifacts/s43-pps-boot-region-reads.txt
- Lane correction: nvram PPS reads are ROOT-ONLY, not devuser-readable
- Writes tonight: ZERO (reads only; -c verb untouched)
- Question surface: none opened; no blocking unknowns on the selector
  mechanism remain.

## 7. Next steps

1. Offline: os-slot container dossier from R5 split images (gating
   deliverable for ADR-0012 go/no-go).
2. Fold the -r-semantics + state-store resolution into ADR-0012's
   evidence table at next ADR touch.
3. windermere.dts: no change (selector is firmware/OS-level, not DT).
