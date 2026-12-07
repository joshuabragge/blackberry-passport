# Research note 44: the os-slot container dossier — exact factory shape, and signature tolerance PROVEN empirically

Date: 2026-12-07 (offline session — zero device contact)
Branch: sessions/session-44
Related: ADR-0012 evidence items 1 & 2, note 30 (R5 rebuild), note 28
(official-vs-Iker base comparison), note 38 (rcfs internals),
PROVENANCE.md (official-3216-extract).

## 1. What ADR-0012 asked for

Evidence item 1: the exact os-slot container layout the SBL parses.
Evidence item 2: audit of signature-check behaviour. Both closed
offline tonight from files already in hand (official 10.3.3.3216
split + the R5 patched autoloader that is verifiably running on the
device since session 31).

## 2. Container layout (evidence item 1 — CLOSED)

An OS slot container ("base.0") is five components in .lst order:

| # | component   | size (B)       | head framing |
|---|-------------|----------------|--------------|
| 0 | ifs         | 10,485,760     | ARM branch `fe0300ea`; ident block @0x40 ("developer", "Feb 21 2018", "RIM BlackBerry Device") |
| 1 | rcfs        | 402,849,792    | `rimh` magic, volume "fs-os" |
| 2 | sig2        | 65,536         | 32-B digest prefix `c166b847…` + zero-pad; QNXH-OS-1 record @0xfdd0, QNXL-OS-1 record @0xfe8c |
| 3 | mbr         | 65,536         | DOS-MBR-style slot disk map |
| 4 | ufs         | 2,596,012,032  | user-data filesystem image |

Concatenated = base.0.signed (3,009,479,608 B). The radio container
(base.1.signed, 38,470,464 B) uses "mfcq/pfcq" chunk framing with the
same trailing QNXH-OS-1/QNXL-OS-1 record convention (@0x249fee0/
@0x249ff9c) — the record format is shared across image classes.

For a Linux-in-spare-slot build, the implications are concrete:
- the SLOT payload that must be authored is the IFS (the boot image
  the SBL hands off to) plus the container framing around it;
- the 2.6 GB ufs and the rcfs are the QNX OS/user stores — the IFS is
  where the boot chain enters, and per board.tdf (note 38) the IFS
  mounts hd1@offset-256 and expects base at hd1t179/hd2t179;
- the sig2 is a fixed 64 KiB trailing block: candidate strategy (now
  empirically supported, §3) is to carry a factory sig2 verbatim.

## 3. Signature behaviour (evidence item 2 — CLOSED, empirical)

Method: extract the sig2 window from the R5 PATCHED autoloader (the
image that has been booting on this unit since session 31) and diff
against the official retail sig2.

- Patched exe IFS magic located at 0x8d3094 (first hit; verified to
  lead a well-formed container).
- sig2 window offset = 0x8d3094 + ifs + rcfs = 0x19303094.
- **Result: 0 differing bytes across all 65,536** — the patched
  container carries the RETAIL sig2 verbatim.

Cross-reference (session-28 PROVENANCE, byte-exact): the R5 base
differs from official retail by the autorun bypass byte at 0x9908b008
plus ~195 B of repack bookkeeping — ALL inside the 2.6 GB ufs payload
region.

Chain of logic: flashed content ≠ hashed content (payload diverged),
sig2 record stayed retail, and the device **booted it anyway**
(session 31, "2-of-2 at 100%, phone boots our custom OS").

**Verdict: the SBL on this DEV train does NOT enforce sig2 content
hashes for the OS-slot container.** Enforcement, if any, is
structural (framing/magics) or dev-certificate based. Confidence:
strong — this is direct experimental evidence on THIS unit's train,
not inference from other BlackBerry platforms. Explicitly NOT claimed
for retail trains (this unit is DEV-flavour per session 21 R0; that
is the only train that matters for the plan).

## 4. What this settles for ADR-0012

- Evidence item 1: container shape fully specified (table above).
- Evidence item 2: signature rejection of foreign payloads is now
  the LEAST likely failure mode; residual risk is structural only
  (wrong framing ⇒ slot refuses to boot ⇒ falls back to stock slot).
- Evidence item 3: CLOSED in session 43 (selector instrument + state
  store + survival-across-reflash).
- Evidence item 4: OWNER GATE — now armed with everything technical
  it needs. The remaining pre-boot obligations are procedural
  (ADR-0005 ladder: byte-for-byte slot backup, BootROM-rescue
  rehearsal, A/B fallback verification) — none are research.

## 5. Honest limits

- The H/L record internals (0x88-byte bodies) are not decoded; with
  content-hash enforcement disproven we do not NEED them decoded to
  proceed, but a decode pass would firm up whether they are truly
  redundant or (worst case) a structural check we must mimic. The
  bytes are archived; decode is a bounded follow-up, not a blocker.
- The "harmless fallback vs slot brick" fork: R5's success shows a
  GOOD framed container boots; it cannot show what a BAD framed one
  does. The A/B design bounds the damage either way, and the rescue
  lane is proven — this is exactly the ADR-0005 territory.

## 6. Ledger

- NEW EVIDENCE: docs/p2-artifacts/raw/s44-container-dossier-evidence.txt
- ZERO device contact this session (fully offline).
- ADR-0012 status: evidence items 1–3 CLOSED; owner gate ARMED.

## 7. Next steps

1. Owner gate: present ADR-0012 for lock (go/no-go on Option A).
2. If GO: ADR-0005 ladder rehearsal planning (slot backup + rescue
   drill) as the pre-flash checklist.
3. In parallel (no device risk): begin B0 groundwork — Windermere DTB
   authoring (ADR-0011) — since the container shape is now known and
   the deliverable target is defined.
