# Raw log: web sweep — "is the no-Linux-kernel verdict publicly known?" (2026-12-07)

Session 41, note 41 Question A. Sweep conducted via the assistant's
web-search tooling; queries issued are recorded verbatim in order. Claims in
note 41 §1 must trace to a citation here or be struck (playbook citation rule).

## Queries issued (verbatim, in order)

1. "BlackBerry 10 Android runtime Dalvik QNX port no Linux kernel"
2. "BB10 Android Player "Dalvik" "QNX" how it works internally"
3. (This entry reserved for the follow-up targeted sweep: joke-timestamp
   string searches, GitHub code search, CrackBarry/XDA forums, XDA BB10
   sections, bb10.root.sx mirror reads. TO BE EXTENDED before note 41 §1
   "plausibly NOVEL" is promoted past provisional.)

## Citations retrieved (query 1–2 round)

- **ZDNet (2013-era coverage, retrieved via search):** BlackBerry executives
  described the runtime as a native port — "Android calls converted into QNX
  calls", not an emulator. Establishes: the CONCEPT (framework-on-QNX, no
  second OS) was public from the beginning.
- **HackMag article (retrieved via search):** "The Android apps support is
  provided by an adapted Dalvik virtual machine" — again the concept level.
- **SEC-Consult, "BlackBerry Z10 research primer" (whitepaper, public):**
  filesystem-level analysis of a BB10 image; characterizes the Android
  runtime as Dalvik-based atop QNX. No mention of the shim mechanisms.
- **CrackBerry (news/blog coverage):** describes apps "converted into native
  calls" — marketing/concept level only.
- **NOT FOUND (negative results, equally important):** no retrieved source
  mentions the fabricated "/proc/version" string, the "Thu Oct 10 10:10:10"
  build stamp, the binder/epolld/lowmemorykiller/ashmem shim process set as
  QNX resource managers, the fabricated mount table, or "Cannot allocate
  /proc/version info!".

## Provisional per-claim mapping

| Note 39 finding | Public record status |
|---|---|
| Android Player is framework-on-QNX, no second OS | KNOWN since ~2013 (concept level) |
| Fake /proc/version string w/ joke timestamp | No source found — NOVELTY CANDIDATE |
| Shim processes as QNX resource managers | No source found — NOVELTY CANDIDATE |
| Fabricated mount table / extsd entries | No source found — NOVELTY CANDIDATE |
| "Cannot allocate /proc/version info!" resmgr table | No source found — NOVELTY CANDIDATE |

## Caveats (recorded, not buried)

- Absence of evidence from two broad queries is weak evidence of absence.
  The targeted round (string-level searches for the exact timestamps and
  table entries; GitHub code search; forum archaeology) is REQUIRED before
  the novelty claim can be stated without the "plausibly" qualifier. This is
  why note 41 opens Q42.
- Tool-generated search result summaries are treated as leads; the underlying
  pages (where retrievable) are the citable artifacts. Pages not directly
  fetched during the sweep are cited as "retrieved via search" and marked for
  direct fetch in the follow-up round.
