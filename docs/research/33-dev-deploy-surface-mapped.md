# Research note 33: The 8443 dev-deploy surface — mapped from the flashed image itself

Date: 2026-12-06
Branch: sessions/session-33-image-derivation
Method: offline analysis of the split R5 image (rcfs extracted at
/tmp/r5-split/rcfs-out) — the exact filesystem the phone now runs.
Zero device writes. Raw curl transcripts in /tmp/install-*.txt.

## 1. Answering note 32's first queued question: the 8443 upload endpoint

The mystery HTTPS servers on 443 and 8443 are **inetd-spawned
bozohttpd** instances (confirmed in /etc/inetd.conf):

    https stream tcp nowait:120 root /usr/sbin/bozohttpd httpds \
        -c /base/opt/www/scgi-dev \
        -Z /var/certmgr/dtm/user_client/cacert.pem \
          /var/keymgr/dtm/user_client/privkey.pem \
        /base/opt/www/root

Key decode: bozohttpd maps URL **/cgi-bin/NAME** to the directory
given by `-c`. So the dev-deploy surface is:

    GET/POST  https://<dev-ip>:8443/cgi-bin/appInstaller.cgi
    GET/POST  https://<dev-ip>:8443/cgi-bin/login.cgi
    GET/POST  https://<dev-ip>:8443/cgi-bin/metadata.cgi

(Live-verified: GET /cgi-bin/appInstaller.cgi -> **HTTP 200**,
empty body; the earlier 404s were wrong URL shapes — plain
NAME, NAME.cgi, and prefixed scgi-dev/NAME all miss.)

## 2. Why every earlier POST failed: HTTP 417 (the Expect trap)

bozohttpd (and the CGI framework beneath it) does NOT implement
`Expect: 100-continue`. curl adds that header automatically for
large bodies; the phone answers **417 Expectation Failed before
reading the body**, and curl aborts with "Broken pipe". Sending
`-H "Expect:"` (suppress) gets a clean **200 OK** instead.

STANDING RULE for any scripted push to the device: suppress the
Expect header.

## 3. What appInstaller.cgi actually is (from its symbol table)

/opt/www/scgi-dev/appInstaller.cgi is a symlink to
/opt/www/scgi/appInstaller.cgi — a stripped ARM QNX ELF whose
imports/symbols expose the whole install flow:

- Parses **multipart form uploads** (cgiMultipartBoundary,
  barFileName, package_dname, package_id, package_name)
- Honors **dev_mode / debug_mode / debug_host / debug_native**
  flags (dev-mode installs — debug-token era behavior)
- Checks **cgiCertSubject** — the TLS client cert's signing
  subject — this is the signing gate that "unable to open"
  hits; unsigned BARs are refused here, root or no root
- Uses PPS (pps_encoder/decoder) for progress reporting
- On success: **posix_spawnp + setuid/setgid/setgroups** to run
  the packaged binary as its provisioned user

So the File Manager "unable to open" from session 32 is the same
gate in UI form: the BAR signature check is enforced by the
installer layer (cert subject), not by the root flags. Root lets
u_root/__root binaries run; it does NOT make the retail
installer accept unsigned packages.

## 4. Scoring the lanes (updates to note 32's queue)

- Term49 via FM long-press: DEAD END on this image (signing
  gate, confirmed by both the live failure and the binary).
- Term49 via 8443 appInstaller.cgi: needs a debug token or a
  client-cert subject the installer trusts — i.e., the ORIGINAL
  Momentics dev flow. Our AutoRoot patch set does not appear to
  disable the cert check in appInstaller.cgi.
- **The root lane remains primary**: 4455 daemon protocol
  derivation (next session-33 workitem) — once we have the
  root channel, we can install/start anything directly and
  skip every signing gate.
- Secondary lead: cgi-dash/dashboard and static-dash dirs hint
  at an on-device dashboard surface — unexplored.

## 5. Next workitems (session 33 continues)

1. Derive the 4455 v4 wire protocol from the image (locate the
   daemon binary in rcfs/seed, disassemble the handshake).
2. Enumerate the full scgi CGI set for other non-gated surfaces.
3. Compare appInstaller.cgi's cert check against the older
   10.3.2.159 unpack (downloads/q34-unpack) to see whether the
   gate loosened or tightened.
