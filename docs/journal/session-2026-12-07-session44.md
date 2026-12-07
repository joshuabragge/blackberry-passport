# Session 44 (2026-12-07): the os-slot container dossier lands — signature question answered empirically

Branch: sessions/session-44 (offline session; zero device contact)

## Executive summary (plain English)

We took the two questions that had to be answered before the
"flash Linux into the spare slot" plan could get a final decision:
WHAT exactly does an OS slot look like, and WILL the bootloader
reject a modified image?

The WHAT: an OS slot is five fixed pieces in a fixed order — the
small boot kernel image (IFS), the QNX operating-system store (rcfs),
a 64 KB signature block (sig2), the slot's disk map (mbr), and the
giant user-storage image (ufs). That layout is now written down
piece by piece, so the Linux payload we eventually author has a
known shipping shape to fit into.

The WILL: answered by an experiment that was already sitting in our
own files. The patched image we flashed in session 31 turned out to
carry the RETAIL signature block verbatim — every one of its 65,536
bytes identical to the official one — while its actual payload
differed from retail by hundreds of bytes. The phone booted it
without complaint. Conclusion: on this device's developer train,
the bootloader does NOT verify the signature block's hashes against
the slot contents. A forged-or-carried sig2 is acceptable — meaning
signature rejection, the scariest possible blocker, is now the
LEAST likely failure mode, not the most.

Plain-English caveat, recorded honestly: this proves modified
CONTENT is tolerated; it cannot prove malformed FRAMING is. If our
future Linux container is framed wrong, the expected outcome is a
refused boot with automatic fallback to the stock slot — the exact
scenario the A/B design exists for. The rescue lane is also proven,
so the worst case remains recoverable.

## Scoreboard

- Container shape: DOCUMENTED (5-component layout, exact sizes, magics)
- Signature enforcement on DEV train: DISPROVEN for content hashes
  (empirical: stale-retail sig2 + diverged payload BOOTED)
- ADR-0012 evidence items 1 & 2: CLOSED offline
- ADR-0012 status: evidence items 1-3 all closed; OWNER GATE ARMED
- Device contact: NONE (pure offline analysis)
- Branch: sessions/session-44; PR to follow per convention

## Next steps

1. Owner gate on ADR-0012 (the go/no-go on Option A) — all
   technical evidence is now in.
2. If GO: ADR-0005 pre-flash ladder (slot backup, rescue rehearsal,
   A/B fallback verification) becomes the operative checklist.
3. Parallel risk-free work: B0 DT authoring groundwork (ADR-0011).
