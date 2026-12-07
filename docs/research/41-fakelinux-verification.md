# Research note 41: is note 39's verdict publicly known? and can it be mechanically verified without a device?

Date: 2026-12-07
Branch: sessions/session-41-fakelinux-verify
Status: OPEN — evidence gathering phase (offline only; zero device interaction)

## 1. Question A: does the public record already know there is no Linux kernel in BB10?

Our answer, from a web sweep conducted 2026-12-07 (queries and citations in
`docs/research/raw/41-pubrecord-websearch-log.md`):

- **The CONCEPT has been public since ~2013.** Contemporary coverage described
  the BB10 Android runtime as a port of the Android framework to QNX —
  "Android calls converted into QNX calls" rather than an emulator. CrackBerry
  blogs, ZDNet-era articles, and the SEC-Consult Z10 primer all characterize
  the runtime as Dalvik running on QNX.
- **The MECHANISM — our note 39 finding — appears undocumented.** No public
  source we located records: (a) the FABRICATED /proc/version string with the
  joke build stamp ("Thu Oct 10 10:10:10 EST 2013"); (b) the shim processes
  (binder/epolld/lowmemorykiller/ashmem/android_resmgr) implementing
  kernel interfaces as QNX resource managers; (c) the fabricated mount table
  for /dev/android/extsd; (d) the ResourceManager error-message table where
  the fake version string lives ("Cannot allocate /proc/version info!").
- The confusion is understandable and the WRONG belief is widespread: even
  serious community tooling (the AutoRoot lineage, bb10.root.sx notes)
  discusses the os partition as if only the ifs-image integrity mattered, and
  modern hobbyist threads still casually describe the Player as running
  "a BlackBerry-modified Linux kernel". The joke timestamp — a synthesized
  string sitting in an error-message table — is exactly the kind of detail
  that would have surfaced years ago had anyone looked. Nobody did.

**Verdict (pending the raw log's full citation list being committed):
the finding is plausibly NOVEL at the mechanism level.** The mechanism matters
because it is simultaneously (1) a correction to the public record, and
(2) the strongest single piece of evidence for the fallback-track lane (A1):
BlackBerry shipped a production-grade syscall-shim reference implementation
on this exact device. Claim discipline: web sweeps are evidence, not proof;
the raw search log records every query issued so any reviewer can extend it.

## 2. Question B: can we construct a deliberately fake image to flash-and-boot in order to verify "no Linux kernel" — and "verify" what, exactly?

Careful scoping first. A flash-and-boot of a synthetic image cannot PROVE
"there is no Linux kernel" (an existential claim across all images); it CAN
falsify the specific competing hypothesis "a Linux kernel exists inside the
assets we hold, and boots as part of the runtime" — which is the hypothesis
note 39 actually rejected. More usefully, the SAME constructed object doubles
as the **ADR-0012 Option A dress rehearsal**: the first deliberate,
controlled, non-retail-payload flash attempt this project will have made,
with the A/B slot architecture and BootROM rescue as the safety envelope.

### 2.1 What note 39's verdict already establishes (five independent lines, all offline — see note 39 §2)

1. Fake /proc/version string inside a ResourceManager error table (ufs
   0x2adb1e2b; second copy 0x2e51f60d in the ashmem/proc-shim table).
2. start-android-core.sh launches only QNX binaries; waitfor on QNX
   resource-manager nodes; no kernel boot, no kexec, no second OS.
3. Zero ARM zImage magic (0x016f2818) in the entire 2.6GB ufs; zero
   "Booting Linux on physical CPU" strings; no bzImage/uImage anywhere.
4. No .ko modules anywhere; no insmod/modprobe in init.rc or scripts.
5. Architectural consistency: binder/epolld/lowmemorykiller/ashmem exist as
   QNX resource-manager userspace binaries — exactly what Dalvik-on-QNX needs.

This is a five-way convergence — the verdict strength is already HIGH. The
flash experiment is therefore NOT needed to strengthen note 39. Its value is
elsewhere: it advances ADR-0012 (the boot-takeover hypothesis this project
actually needs to test) and it produces the first independently-booted
confirmation of the strongest single line of evidence (the zImage-magic
census) on the live chain.

### 2.2 The experiment ladder (ADR-0005 safeguards binding throughout)

Each rung is independently committable and each produces a verdict even on
failure. Nothing reaches the device until the owner gate.

- **R0 (offline, zero risk): container format dossier.** Exact byte layout of
  the os slot from the split retail 3216 images we hold
  (`downloads/r2-rehearsal/base.0.*`: .ifs/.rcfs/.sig2/.mbr/.ufs + .lst
  inventory + .signed container framing). Deliverable: a documented
  parser/serializer pair for the 5-entry pattern plus the hs.rec-style
  headers, mapping the R5-patched container's deltas against it. This is
  also ADR-0012 evidence-plan step 1, executed early on purpose.
- **R1 (offline, zero risk): fake-payload fabrication.** Take the R5-proven
  build pipeline; substitute the ifs/rcfs contents with inert padding
  (deterministic pseudorandom bytes seeded from the payload's own SHA-256,
  so the blob is self-describing and non-exploitable — no executable
  content at all) while preserving container structure (headers, sizes,
  block boundaries, .lst inventory). Deliverable: a candidate image plus a
  byte-diff dossier against a genuine slot image.
- **R2 (offline, zero risk): SBL verdict on forgeability.** Diff the fused
  'fake' container against genuine .signed images to isolate the secboot
  surface: the .sig2 and the HS-record/cert regions. If the .sig2/signature
  blocks are recomputed by the tool's own code from contents (as the R5
  flash implies — our patched image with flipped autorun byte and extra
  payload booted), the container is FORGEABLE BY US, and ADR-0012 Option A
  is unblocked at the container level. If instead the .sig2 is an opaque
  BB-signed RSA blob, Option A carries a signature risk that must be priced
  before any flash. Method note: reuse the note-15 committed disasm
  toolchain (scripts/disasm/) — pre-committed analysis plan, machine-verifiable
  verdict, exactly per playbook v2.
- **R3 (live, READ-ONLY): slot-selector ground truth.** Via the root channel:
  read the selector store (note 37's candidate: dmi/cal_work0 region) to
  establish which slot boots and confirm the A/B mechanics before any write.
  Read-only device window; standard session runbook.
- **R4 (OWNER GATE — not delegable, per ADR-0010 R3 precedent):** present
  the R0–R3 dossier. GO/NO-GO on flashing the fabricated image into the
  inactive os slot.
- **R5 (live, per-R3/R5 precedents): flash + observe.** Flash the inert
  fake to the inactive slot, observe the chain's behavior, then immediately
  restore the known-good slot (BootROM rescue rehearsal is a pre-flight
  requirement, per ADR-0012's consequences clause). Observable outcomes:
  - **Refusal / fallback to known-good slot** → the chain DOES parse and
    reject at slot level → positive intelligence about the verification
    model, and note 39's "no second kernel boots" conclusion gains live
    corroboration for the runtime-lane claim.
  - **Boot-loop of the experimental slot** → structure was accepted but
    execution stalled (the session-30 boot-loop precedent) → narrows where
    enforcement lives (downstream of structure parse).
  - **Unexpected partial life** (some loader activity) → richest outcome:
    rung structure for the chain's tolerance map, feeding directly into
    ADR-0012's Option A unlock.
  Each outcome is a verdict; none is a wasted flash.

### 2.3 What this experiment deliberately does NOT test

- It does not attempt a Linux boot (no kernel is constructed here — the
  zImage-magic scan of our fabricated image would be trivially clean, which
  is the point: an EXECUTABLE-FREE image isolates the chain-format question).
- It does not test retail-vs-DEV signature enforcement differences beyond
  what the R2 dossier surfaces.
- It does not violate the single-device constraint: every rung is
  reversible, and the flash rung follows the R5-established recovery
  procedure (retail re-flash; BootROM rescue margin 10/10 verified at every
  prior session).

## 3. Position in the ledger

- Answers: nothing pre-existing (novel synthesis).
- Opens: Q41 (fake-image forgeability + chain behavior), Q42 (public-record
  novelty claim — settle by extending the raw search log with targeted
  queries on BlackBerry forums, XDA, GitHub code search for the joke
  timestamp string and the resmgr table strings).
- Feeds: ADR-0012 evidence plan steps 1–3 (container dossier, sig-surface
  audit, selector mechanics) — the experiment ladder IS the ADR-0012
  evidence plan with a fabricated payload substituted for a Linux payload,
  so nothing is wasted if the gate says NO-GO.
- Cost: R0–R2 are pure offline tool-work (hours); R3 one read-only device
  window; R5 one flash window, fully recoverable.

## Amendment (2026-12-07, executed phase): see note 41b for rung outcomes

The ladder was amended during execution per owner direction (in-place slot
mutation considered as first live resort) and then SIMPLIFIED by a discovered
physical constraint: the flash lane and the running QNX session are mutually
exclusive, so all boot-slot writes ride the flash lane regardless. The
executed sequence and verdicts are recorded in 41b-fakelinux-r2-verdict.md.

## 4. Raw evidence pointer

`docs/research/raw/41-pubrecord-websearch-log.md` (this branch) — queries,
result citations, and per-claim notes from the 2026-12-07 sweep.
