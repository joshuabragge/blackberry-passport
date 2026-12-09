# ADR-0015: Driver-verbose unlock via IFS injection (WP log-line telemetry)

Status: PROPOSED (design only; no build yet)
Date: 2026-12-08 (session 55)
Depends: ADR-0013 correction path P-2 (note 38); note 24
(IFS-injection composition, §2.1 — flagged for its own ADR:
this is that ADR); R5/R6 flash lanes (sessions 30/31/46)

## Context

Note 38 recovered the driver's usage blob proving
`sdmmc verbose=[level]` is a real, honored option, and that
the "%s: switch ext_csd_boot_wp" emission — the WP old/new
receipt line the campaign has hunted since session 51 — is
behind that verbosity flag. The driver is started by the boot
IFS image with fixed args; there is no runtime way to raise
verbosity.

## Decision (staged, three phases — each separately gated)

### Phase 1 — offline composition (no device contact)

Build a modified boot IFS containing the identical driver
binary and cmdline, with `sdmmc verbose=N` appended. Use the
note-24 §2.1 IFS-injection composition work. Deliverable: a
flashable candidate image + PROVENANCE manifest. Gate: owner
review of the composed image, byte-diffed against stock.

### Phase 2 — flash the candidate to the SPARE slot (R8-style)

Per the session-46 findings: os1 spare slot is empty in the
selector's view, selector mechanics are known (note 43), and
the flash lane (bb10mt) is proven (sessions 30/31 — recovery
demonstrated). Flash candidate to spare, flip selector,
observe driver boot banners + slog2 private buffer during a
WP setter fire. Gate: R7-style owner approval, rollback =
flip selector back (proven, seconds).

### Phase 3 — verdict

If the WP receipt line appears with old/new EXT_CSD[173]:
(a)/(b) answered with the setter's own telemetry. If the
line never appears: verbosity path is a dead end on this
build; ADR-0015 closed with the truth.

## Safety envelope

- Spare-slot flash keeps the primary slot untouched; selector
  flip is reversible and was already exercised (R5 flashes).
- The sig2 content-hash is NOT enforced on the DEV train
  (note 44 — patched container with retail sig2 boots), so a
  modified IFS is bootable on this device.
- Rollback is the proven re-flash/selector path; no new
  recovery machinery invented.

## Risks (named)

- IFS composition bugs -> boot hang: mitigated by spare-slot
  isolation + selector rollback + known-good R5 image.
- Verbose flooding the 1-buffer slog2: acceptable; the buffer
  wraps and the device survived full-dump reads before.
- Driver behaves differently with verbose on (timing): the
  WP setter is a control-plane command, not timing-sensitive;
  accepted risk, owner-informed.

## Explicitly not in scope

- Modifying the driver binary itself (only its cmdline).
- Any boot-chain content change (sig2, sbl, tz) — none needed.
- This ADR does NOT unblock the scratch-write test; it is a
  telemetry upgrade only.
