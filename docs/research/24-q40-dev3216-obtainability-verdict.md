# Research note 24: Q40(a) — DEV-3216 obtainability verdict (session 22)

Date: 2026-12-05
Branch: sessions/session-22-q40-dev3216-hunt
Companion running notepad: docs/notepads/q40-dev3216-obtainability-notepad.md
Method: host-only web sweep (4 searches + 1 extraction) plus local
hash verification and tool-verb enumeration. Zero device contact.
Web sources are cited per claim; forums/community pages treated as
secondary corroboration, never primary proof.

## Verdict

**No DEV-signed 10.3.3.3216 autoloader is obtainable.** DEV 3216
exists in the wild only as AutoRoot-patched output, not as any
published/leaked standalone dev OS. Three convergent lines of
evidence:

1. **Internet Archive (primary listing):** the blackberry10-autoloaders
   collection's highest dev-branch train is 10.3.3.498 (dev-beta era);
   its 3216-era files are the retail series. No 3216 dev image hosted.
2. **Community/forum record:** no forum, mirror, or collection we can
   reach lists a 3216 developer OS; DEV OS autoloaders were never
   publicly released in that era. Community members running "dev
   10.3.3" describe AutoRoot-flashed units, not leak recipients.
3. **Our own unit's branding anatomy:** BootROM reports 3216 DEV,
   "developer", Feb 21 2018 — the SAME build date the AutoRoot v4
   page cites for its DEV-signed patched output lineage, and the
   prior owner's AutoRoot listeners (4455/1111) + sshd banner match
   the AutoRoot patch set on a patched-image unit.

Consequently Q40's "which flavour do we obtain" collapses: the only
obtainable base is HASH-VERIFIED RETAIL 3216 (our Iker-archive exe,
sha256 944c04fe...221db verified at zip, member, and standalone level;
README's own claimed value matches; see notepad for the trail). The
DEV-flavour path is not an acquisition problem but a BUILD problem:
apply our own patch set (tools/autoroot_v4 patchdata + patch.txt) to
the verified retail base — exactly the ADR-0010 R2 dry-run pipeline —
yielding a reproducible, hash-recorded "DEV-equivalent" that also
preserves the provisioning channels by design.

## Secondary results this session

- **Q40(b) CLOSED:** Iker inner-exe hash verified exactly against the
  README claim (944c04fe...221db). Standalone Nov-19 download is
  byte-identical (dupe; 2.0 GB zip deletable at owner discretion).
- **Q40(d) CLOSED (community-state standing rule):** our own
  bb10mt 0.6.0.0-beta4 patched2 build HAS the `batch` verb
  (--input/--script required); bb10-root.sx documents Linux/macOS
  root_v3.sh support. The AutoRoot v4 capability set the M11 rule
  told us to check for is present in our toolchain.
- AutoRoot v4's page indicates its `batch` processing is exactly the
  unpack->patch->pack pipeline R2 must rehearse; the toolchain we
  hold is the toolchain the community solution is built on.

## Consequences for the ladder

- R0's flavour decision input is now COMPLETE ENOUGH TO DECIDE:
  retail base + our patch set is the only viable lane; the
  "choose between obtainable flavours" framing is retired.
- R1 (backup) rises to the critical path — retail-flavour flash will
  still destroy the AutoRoot/dev-mode/devuser channels the current
  unit relies on (the patched rebuild restores root-by-design, but
  not any data; hence Q23's backup tension becomes binding).
- R2 dry run becomes the MAKE-OR-BREAK validator of the whole lane:
  if unpack->patch->repack reproduces byte-verified output with our
  patch set, the lane is real; if not, the fallback track inherits.
- The Q40 open row should be folded to ANSWERED-with-implications at
  merge time (decision text drafted in the open-questions entry).

## Caveats

- The Iker exe remains a THIRD-PARTY-PATCHED prebuilt: verified as
  faithfully as possible (publisher hash claim == actual), but the
  eventual R3 build should start from the official retail image
  (Passport_10.3.03.3216_SQW100-1-2-3-4.7z, doubly-attested hashes,
  direct mirror still unpinned) rather than from his patched output
  if we want zero third-party bytes in the flash chain. Two options
  exist; R2 can rehearse on the Iker exe immediately while the
  official 7z mirror hunt proceeds in parallel.
- fsos carve (input (c)) remains unverified; it is now LOW PRIORITY
  (its only use was as a possible DEV-flavour source, a lane the
  verdict retires).
