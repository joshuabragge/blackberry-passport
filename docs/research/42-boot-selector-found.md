# Research note 42: BOOT SELECTOR FOUND — /base/bin/boot_region is the slot-picker instrument

Date: 2026-12-07 (root-lane session)
Branch: sessions/session-42-boot-selector-found
Related: ADR-0012 (evidence item 3 — now largely complete), note 41,
runbooks/root-channel.md (two-lane rule), notes 37/38 (partition map).

## 1. The find

BlackBerry ships the boot-slot management as TWO first-class OS tools
(in /base/bin — present in our extracted tree, verified live):

- **/base/bin/bbswlt** — the BlackBerry Software Load Table tool.
- **/base/bin/boot_region** — the boot REGION (slot) manager.
  Live-discovered usage line (printed by the tool itself, as root):

      Usage: /base/bin/boot_region [-r] [-p] [-c <mod value>]

This means slot selection is a SUPPORTED, SOFTWARE-VISIBLE operation
on this device — not an undocumented hidden register. For ADR-0012
Option A (dev-slot swap) this is the exact instrument set needed:
read current slot, and (at flash time, owner-gated) direct the next
boot at the experimental slot.

## 2. Live readings (root lane, u_root ksh — new slow-typed driver)

New persisted tool: tools/root_slow.py (slow-typed interactive u_root
ksh driver; supersedes improvised session-37 protocols; honors the
known quirks: PATH unset in the root ksh — absolute /base/bin paths
required).

- boot_region -p (probe):
      Extra region number of regions: 1
      Extra region error_code: 0
      Extra region radio_max_boot_count: 0
      Radio requested: 0 / Radio actual: 0
  Interpretation (labeled as inference): this unit presents ONE active
  extra boot region with radio counters at zero — consistent with a
  single-active-slot model where the alternate region exists but is
  not currently flagged for boot. dmi0 head (2KB) read as all-zero —
  the selector state is NOT stored at dmi0 offset 0; exact backing
  store (vs. the tools' service-backed view) remains to be mapped,
  but it no longer blocks: the TOOL is the sanctioned interface.

- dmi0: first 4 sectors all zeros (root-lane dd read).
- devuser lane: bbswlt/boot_region both "Permission denied" — root
  lane required, as documented.

## 3. What this settles for ADR-0012

- Evidence item 3 (slot-switch mechanics): the MECHANISM is now known
  and named (boot_region/bbswlt). Remaining before locking ADR-0012:
  (a) boot_region -r output semantics — silent under ksh capture
  (likely writes to a device/PPS rather than stdout; observe via its
  PPS object or strace-equivalent next), (b) the os-slot container
  dossier (offline), (c) owner gate.
- IMPORTANT NUANCE RECORDED: the -c <mod value> option is the CHANGE
  verb. It is NOT to be exercised now (single-device rule); exercising
  it happens only inside the ADR-0012 go/no-go, after slot backup.

## 4. Ledger

- NEW ASSET: tools/root_slow.py (persisted; proven live tonight).
- ADR-0012 evidence table: item 3 mechanism FOUND; go/no-go prerequisites
  narrowed to the container dossier + -r semantics + owner gate.
- dmi0-offset-0 selector hypothesis: DISPROVEN (zeros); selector
  location TBD via the tools themselves.
- Raw-block discipline held: all reads were head-sectors only; no
  writes of any kind to any partition tonight.

## 5. Next steps

1. boot_region -r semantics: check /pps for its service object
   (devuser-lane PPS reads are unrestricted) — read current slot ID.
2. Offline: os-slot container dossier from R5 split images (unchanged,
   remains the gating offline deliverable for ADR-0012).
3. windermere.dts: no change (selector is firmware/OS-level, not DT).
