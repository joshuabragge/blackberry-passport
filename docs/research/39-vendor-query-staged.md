# Research note 39: session 55 — vendor-query probe staged, one decode upgrade, fire blocked by Wi-Fi flap

Date: 2026-12-08 (session 55, live attempt + offline staging)
Branch: sessions/session-55-vendor-query
Raws (staged): docs/p2-artifacts/raw/s55-vquery-*.txt (pending
device recovery; NOTHING has been claimed as fired)
Serves: ADR-0014 (vendor query, read-only); ADR-0015 (bonus
track — verbose via IFS); note 35's (a)/(b) discriminator.

## Decisive observation

| Measurement (offline decode, this session) | Interpretation | Route-B check |
|---------------------------------------------|----------------|---------------|
| Setter 0x100d4 re-decode: the WP setter ITSELF carries a result-copy tail (0x102e8-0x102fe) that writes a REVed pair of words to the caller's out-buffer — the post-switch EXT_CSD poll value | The setter's devctl returns the NEW WP value to the caller — session 51's wp_fire probe DROPPED this (printed rc only, ignored the 48-byte out buffer contents) | Re-check session-51 fire raws: if the buffer was captured, the post-fire WP value may ALREADY be on disk |
| Sub-op byte ctx[0xC0] is DRIVER-chosen (capability bitmask built at init, 0xc140: `str r0,[r5,0xc0]` from EXT_CSD-derived shifts) | The caller cannot select sub-op 0x11/0x15/0x45; the driver picks per its own state. The probe fires the devctl and observes which ran | Consistent: 0x42001a75's nbytes field (0x1a75 = 512+13 semantics per layer-1 encoding) is fixed; buffer is 512 B |
| Driver argv: `sdmmc verbose=N` confirmed honored (usage blob) | Bonus track ADR-0015: IFS cmdline injection unlocks the WP receipt log line | Phase plan: compose offline → flash to SPARE slot (R8-style, proven lane) → selector flip (proven) → read line |
| Ports: ping OK, 4455 OPEN, 22/8000 CLOSED (both flaps today) | Standard note-45 Wi-Fi/service-stack flap; the SSH lane dropped BEFORE any push; wp_vquery never reached the device | Zero device writes, zero claims — probe staged in tools/device-probes |

## The un-run probe (ADR-0014, owner-approved lane)

wp_vquery (qcc-built, 9 KB, staged in tools/device-probes/)
fires, via uda0, all read-flavored candidates:

1. 0x42001a75 (512 B RW) — the vendor query proper
2. 0x40011a46 (1 B, ctx+0xa8), 0x40001a45 (1 B, ctx+0xb5),
   0x40101a44 (16 B) — driver-context snapshots

plus slog2-private-buffer before/after snapshots. Honest
disclosure baked into the ADR: static analysis cannot prove
the vendor lane is 100% non-mutating; mitigation is that
these are the driver's OWN enumeration/health frames, run at
every boot on this exact chip since manufacture.

## Immediate pre-existing evidence to re-check (free) — CHECKED, NEGATIVE, WITH CONTROL

Today's decode suggested the setter's result-copy tail (0x102e8-
0x102fe) returns the post-switch poll value in the caller's
48-byte buffer, and session 51's raws captured that buffer.
Re-inspection performed with the proper control: comparing the
rc=5 REJECTED fire raw (s51-fire-result.txt — the media gate
short-circuits before any switch/poll path runs) against the
rc=0 ACCEPTED fire raw (s51-fire3_out.txt).

Result: **both buffers are byte-identical** (01 at 0x04, 01 at
0x10, zeros elsewhere). The rejected fire never reached the
result-copy tail, therefore those 01s are echoed REQUEST fields
(flags=1 at 0x04; a request field, likely count=1, at 0x10) —
NOT a polled WP value. The out-buffer gives us nothing.

This is a valid negative: it confirms the devctl's user-buffer
carries only the request echo on this path, and removes a
false-positive interpretation from the table. The genuine WP
read remains (1) the 512-byte vendor query (ADR-0014, staged),
(2) the verbose-unlock receipt line (ADR-0015, staged).

## Other paths prepared this session

- ADR-0015 (bonus track): verbose-unlock via IFS injection,
  three phases, each owner-gated, spare-slot flash + selector
  rollback — no new machinery, all proven lanes.
- Parked, unchanged: P-3 (filesystem-layer write) — the fs
  stack sits above the WP question, low yield now; IFS lane
  supersedes it for telemetry purposes.

## Ledger

- ZERO device reads/writes/contacts completed this session
  (push failed; lane down). No measurement claims made.
- Staged: wp_vquery.c source + binary plan, ADR-0014
  (PROPOSED-with-approval), ADR-0015 (PROPOSED), this note.
- Next on lane recovery: (1) re-inspect session-51 raws for
  the dropped buffer value; (2) fire ADR-0014 bundle; (3) bank
  verdict; (4) if inconclusive, advance ADR-0015 phase 1.
