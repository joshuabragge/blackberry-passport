# Design Draft: TLS/CA baseline for Passport daemons (DRAFT PR — issue #61)

Status: DRAFT — pre-review sketch. Not an ADR. Facts below are sourced on 2026-12-08; on-device verification pending BerryCore v0.90.1 install.

## Problem

Any device-side daemon we ship (Signal frontend, Telegram, ports from the CI lane) must open HTTPS connections to modern endpoints. Two failure modes:

1. Ancient OpenSSL cannot negotiate with modern servers (protocol/cipher mismatch, missing TLS 1.3).
2. A stale CA bundle rejects certificates signed by CAs that did not exist or have rotated since the 2013 QNX userland snapshot.

## Verified facts (2026-12-08 survey)

- BerryCore v0.90.1 core ships **wget 1.25.0 built with static OpenSSL 1.1.1w** — per `ports/wget/README.md`, "same SSL generation as curl 8.12.1 and git 2.47.2". So BerryCore's own binaries already speak modern TLS.
- `elinks 0.17.0` port advertises SSL/TLS; `apache-php 2.4.58` port exists. A modern-web stack is emerging upstream.
- Berry Browser (installed on our Passport) bundles Chromium's own networking + CA store — browsing HTTPS is already solved; this design concerns daemons only.
- veerman/blackberry-afterlife does modern TLS at the **firmware** level for its supported devices (AutoRoot v3 image patching). Cross-check scope: runtime qpkg vs firmware patch may overlap.
- Passport runtime: device `/base/bin` has no openssl CLI; system CA store path unverified on-device.

## Design sketch

Principle: align with BerryCore's SSL generation rather than building our own. Prefer runtime (qpkg, reversible) over firmware patching, per project backup-first constraints.

### Layer 1 — Measure (no writes)
1. After BerryCore install: `wget --version`, live fetch of a modern HTTPS endpoint (e.g. `wget -O- https://example.com`).
2. Locate the trust store in use: env vars BerryCore sets (`SSL_CERT_FILE`, `SSL_CERT_DIR` in `env.sh`), inspect whether wget/curl use the system store or bundle their own.
3. `openssl version` if shipped; otherwise infer from wget build flags / binary strings.

### Layer 2 — Close the gap (only if Layer 1 finds one)
Option A (preferred): **ca-bundle qpkg** — a maintained port packaging Mozilla CA store to the path BerryCore's env.sh wires in, refreshable via CI lane (issue #63).
Option B: firmware-level patch via AutoRoot v3 QNX6FS scripting (blackberry-afterlife pattern) — heavier, conflicts with reversibility preference; only if runtime path fails.
Option C: statically link OpenSSL 1.1.1w into each daemon we ship (the BerryCore pattern) — per-app, no global store dependency; acceptable for our own apps, not a community fix.

### Layer 3 — CI refresh
The berrymuch/CI lane (issue #63) keeps ca-bundle and openssl ports rebuilt on toolchain/container changes; staleness becomes a CI signal, not a manual audit.

## Decisions to record (ADR material once measured)

- Which trust store BerryCore binaries actually use (system vs bundled).
- Whether the stock QNX userland (system curl/openssl, if any) is reachable at all from user daemons or only from /base.
- Verify date handling: TLS verification depends on correct device time — NTP status on-device is part of the baseline (wrong clock => cert "not yet valid" failures masquerade as CA problems).

## Exit criteria

- [ ] On-device wget HTTPS fetch succeeds against a current-CA endpoint
- [ ] Trust-store location + ownership documented
- [ ] Either "no gap" verdict recorded, or ca-bundle qpkg spec written for the CI lane
- [ ] Findings folded into Signal gateway design PR (device-side frontend inherits the verified path)

## Sources

- BerryCore repo (cloned 2026-12-08, downloads/community-tools/BerryCore): ports/wget/README.md, ports/PACKAGES, releases v0.90.1
- veerman/blackberry-afterlife README (modern TLS firmware work)
- Issue #61 (tracking)
