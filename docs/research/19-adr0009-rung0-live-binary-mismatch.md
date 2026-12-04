# Note 19: ADR-0009 rung 0 — LIVE BINARY MISMATCH discovered; rung 2 vetoed pending re-analysis

Date: 2026-12-04
Branch: sessions/session-16-adr0009-rungs01
Status: RUNG 0 EXECUTED (read-only). ADR-0009 ACCEPTED by owner same day
(rungs 0-1 authorized; rung 2 owner-gated). RUNG 2 SELF-VETOED BY FINDING:
the verdict binary is not the live binary.

## Decisive observation

**Measurement.** Read-only SSH (durable publickey channel, session-7
ssh_key_login.py method) plus host-side port/banner probes. Captures:
19-rung0-netstat-pidin-2026-12-04.txt, 19-rung0-banner139-2026-12-04.txt,
19-rung0-negotiate-probe-2026-12-04.txt.

**Interpretation table (declared before the rung-0 commands ran, per the
ADR's exit criteria).**

| Observation | Consequence |
|---|---|
| /usr/sbin/smbd size/date matches carved 10.3.2.159 binary | Verdict transfer HOLDS; proceed to rung 1 prep |
| size/date mismatch | Verdict transfer INVALIDATED; obtain 10.3.3.2137 binary and re-run the verdict pipeline before any trigger work |
| SMB listener absent | Baseline broken; stop, diagnose device state |
| smb.conf readable | Snapshot + record; else record absence at devuser visibility |

**Result: row 2.** Live `/usr/sbin/smbd` = 3,673,888 bytes, dated
2018-02-21. Carved note-16/18 binary (10.3.2.159 autoloader, sha256
56269d8e…ac497e) = 3,694,368 bytes. The audited binary is NOT the binary
running on the device (live OS 10.3.3.2137 vs audited image 10.3.2.159).

## Findings

### F1 (decisive). Verdict transfer invalidated — re-analysis required

Note 18's VULNERABLE verdict was machine-verified against the 10.3.2.159
carve. The live device runs a different smbd build (2018-02-21 stamp,
consistent with the 10.3.3.2137-era build train). BlackBerry rebuilt smbd
between these trains; the two in-house bounds guards found in the older
build could plausibly have been strengthened, replaced, or supplemented
with the upstream monotonicity fix in the newer one. The CVE-2012-0870
avenue is neither alive nor dead on the live device — it is UNDECIDED
until the 10.3.3.2137 smbd is carved and the note-16/18 pipeline
(anchor string → sole xref → full census → guard decode) re-runs on it.

### F2. Baseline holds; service confirmed live

Ports 22/445/139 all reachable; netstat shows LISTEN on 445 for LAN
(192.168.1.195), dev-mode (169.254.0.1), and loopback. SMB baseline
matches sessions 11-14. smbd remains invisible to devuser's pidin slice
(Q33 visibility envelope, consistent).

### F3. Rung-0 sub-items resolved as BLOCKED at devuser visibility

- smb.conf snapshot: not readable/not found at any standard path within
  devuser visibility (consistent with session 10's finding).
- On-device hashing: md5sum/cksum/sha1sum absent; hash identification of
  the live binary from the device side impossible via devuser shell
  (alternative: copy binary out over the SSH session in a future window
  — read-only, permitted, but ~3.6 MB over the legacy channel was
  deferred as inefficient vs carving the known autoloader image).
- Respawn behaviour: NOT directly observable via devuser (cannot see or
  signal the smbd process). Parent-listener-survival inference stands as
  the only available proxy. UNRESOLVED — recorded as a rung-2 precondition
  that must be re-planned (e.g., observe SMB service recovery across a
  deliberate trigger cycle, gated identically).

### F4. Banner probes: connection accepted, no SMB reply

Host-side probes connected on 445/139 but sent NEGOTIATE got no reply
within timeout (captures committed). No crash, no response. Parked for
later diagnosis; possible idle-session handling difference in the live
build vs the session-11/14 probes which DID get banner/bind responses.
LOW evidentiary weight either way; noted for the next device window.

## Consequences for ADR-0009

- Rung 1 (benign depth-1 chain) is NOT cancelled, but its prerequisite
  (a verdict against the LIVE build) is missing; running it now would
  burn a device window on an undecided build. Sequencing: carve the
  10.3.3.2137 smbd FIRST (offline, zero risk), re-run the verdict
  pipeline, then re-present the rung-2 gate with the corrected picture.
- The owner approval of 2026-12-04 stands for rungs 0-1; this note
  records rung 0 complete and rung 1 DEFERRED pending the re-analysis,
  not vetoed on risk grounds.
- New question opened: Q37 (see open-questions): does the 10.3.3.2137
  smbd carry the CVE-2012-0870 monotonicity fix?

## T1 next command (single, inherited)

Obtain the 10.3.3.2137 autoloader (public BlackBerry SW release /
already-mirrored project sources if present under downloads/), carve its
rootfs payload per the note-14 q34 pipeline, extract smbd, hash-record
it in the manifest, and re-run the anchor+census+guard pipeline (r2 izz →
axt → pdf → guard windows) against it. Verdict feeds Q37 and re-opens or
closes the rung-2 gate honestly.
