# Session 33 (2026-12-06): offline image derivation begins — 8443 mystery solved from bytes on disk

Branch: sessions/session-33-image-derivation (adopted the empty
pre-created worktree; no conflicts with parallel sessions 31/32).

## Executive summary (plain English)

We stopped guessing at the phone's mystery web services and read
the phone's own software instead — the exact copy we flashed sits
on the Mac. That answered the biggest open question: the
mystery port is the development-mode app installer, its web
address is now known (/cgi-bin/appInstaller.cgi), and we learned
why every upload attempt kept failing (a quirk in the phone's
tiny web server that chokes on a standard "expect" handshake).
We also found WHY long-press installing refuses our terminal
app: the installer checks app signatures independently of root —
root does not turn that check off. Conclusion: the File Manager
and web-install routes are dead ends on this image, and the root
channel (the 4455 protocol) is now conclusively the only path
that matters. Deriving that protocol from the image is the next
workitem, and we now hold every byte needed to do it.

## What happened

1. PR #40 (R5 flash success) and #41 (transfer-lane discoveries,
   parallel session) merged; this session adopted the empty
   session-33 worktree and began note 32's queued offline
   analysis.
2. Located the full split R5 image at /tmp/r5-split (ifs, rcfs,
   sig2, mbr, ufs) and extracted the rcfs (the read-only OS
   filesystem the phone runs).
3. Found the dev-mode web servers' configuration (inetd.conf):
   bozohttpd instances with the CGI directory mapped — decoded
   the URL shape /cgi-bin/NAME.
4. Live-verified: GET /cgi-bin/appInstaller.cgi on 8443 returns
   HTTP 200 (earlier probes all failed on wrong URL shapes).
5. Diagnosed the universal 417 failures: server rejects the
   Expect: 100-continue header before reading any body;
   suppressing it yields a clean 200. Recorded as a standing
   rule for all scripted pushes.
6. Read appInstaller.cgi's symbol table: multipart BAR upload
   parser, dev_mode/debug_mode flags, cgiCertSubject signing
   gate, posix_spawnp with setuid execution. Root flags do not
   open the signing gate — explains and closes the File Manager
   long-press lane from session 32.

## Scoreboard

- 8443 mystery: SOLVED (dev-mode appInstaller; correct URL known)
- 417 upload failures: SOLVED (Expect header suppression)
- File Manager unsigned-install lane: CLOSED (signing gate,
  confirmed both live and from the binary)
- Root channel (4455): now the single decisive lane — protocol
  derivation from image bytes is next

## Next steps

1. Locate the 4455 daemon binary in the image; derive its v4
   handshake (frames/keys/auth) offline; script a client.
2. Full scgi CGI enumeration for ungated surfaces (dashboards?).
3. Cross-check installer cert logic vs the 10.3.2.159 base for
   the loosen/tighten question.
