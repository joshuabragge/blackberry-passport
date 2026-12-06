# Research note 32: Post-R5 transfer-lane discoveries (session 32)

Date: 2026-12-06
Branch: sessions/session-32-transfer-lane-discoveries
Scope: exploratory session after the R5 success (note 31),
initiated by the owner's mass-storage idea. Three NEW usable
lanes found; two install paths ruled out; analysis plan queued.

## 1. New transfer lanes discovered (all live-verified)

1. **BROWSER DOWNLOAD LANE (Wi-Fi, bidirectional HTTP).** A plain
   Python http.server on the Mac (port 8090, firewall off) is
   reachable from the phone's Browser: the owner downloaded
   Term49.bar to the phone's Downloads folder from
   http://192.168.1.72:8090/Term49.bar. This is the first
   *proven* host-to-phone file push on the fresh image — second
   usable transfer channel overall (after the flash channel).
   Server: nohup bash /tmp/term49-http.sh (serves /tmp/term49-share).
2. **USB DEV-MODE SERVICE SURFACES (169.254.0.1).** With the
   cable in and dev mode on, 8443 (dev-services HTTPS) is OPEN
   (Wi-Fi-exposed 443-only, correctly NOT exposing deploy on WLAN).
   The QNX httpd identifies as BLACKBERRY-326A on 443 and 8443;
   Allow: GET, HEAD, POST; POSTs without Expect: 100-continue
   return 417 — the upload ENDPOINT exists but its path shape is
   unmapped (probes: /apps /upload /deploy etc all 404).
3. **MASS-STORAGE LANE still dead**: the Mac enumerates "BlackBerry
   Mass Storage Device" via USB when the toggle is on, but no
   FAT volume ever mounts — CONFIRMS research note 06's permanent
   finding on the fresh image too. Do not retry without a new
   hypothesis.

## 2. Install-path findings (negative results, recorded)

- **File Manager long-press install of Term49.bar: "unable to
  open"** — the signing/install gate sits deeper than the root
  flags (use.root etc). Matches the pre-root era behaviour; being
  ROOTED does NOT open this door on the fresh image.
- The 8443 dev-deploy endpoint could not be guessed by path
  fishing (correct behavior: real endpoint names come from the
  image, not guesses — queued for offline analysis).

## 3. Queued workitems (session 33 plan — offline, no device)

Derive from the flashed image bytes (unpack retained at
/tmp/r5-split/au + patchdata):
1. **v4 4455 daemon wire protocol** (fixes bb10mt connect) —
   btool/installer disassembly + strings.
2. **8443 dev-deploy endpoint path + protocol** (unlocks
   BAR installs host-side, incl. Term49 without FM).
3. **File-manager signing gate** (why "unable to open" persists
   on rooted image).
Any one of these unblocks a root-shell lane:
- 1 -> remote root shell via connect/SSH
- 2 -> install Term49 -> on-phone root shell
- 3 -> install any BAR via FM -> Term49 root shell

## 4. Ledger updates

- Old "sideload fails" results (unable to install/open) now
  REPRODUCED on the rooted custom image — it is a signing-gate
  behaviour, not a root deficiency. New question framing.
- Q27 fully retired. BLACKBERRY-326A 443/8443 surfaces mapped
  to state: 443 = general QNX httpd (404 on all probes);
  8443 = dev services (POST accepted w/ Expect, path TBD).
