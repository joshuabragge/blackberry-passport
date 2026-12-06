# Session 32 (2026-12-06): Transfer-lane exploration — browser lane proven, install gates mapped

Branch: sessions/session-32-transfer-lane-discoveries, after PR #40
merged. Owner-assisted exploration sparked by the owner's
mass-storage idea; ended with two proven lanes and a queued
offline analysis plan.

## Executive summary (plain English)

We went looking for a way to move the terminal app onto the
phone without the broken connection tool. The owner's idea
(open the phone as a USB drive) hit the same old wall — the
Mac and this phone have never been able to do mass storage,
and today confirmed it isn't coming back. But the pivot paid
off: we started a simple web server on the Mac, typed its
address into the phone's browser, and the file downloaded
perfectly — a brand-new, proven way to push files to the
phone over Wi-Fi. The install still failed ("unable to open"),
which tells us the phone's installer checks app signatures
regardless of root — a useful hard fact. We also found a
hidden developer upload door on the USB connection (port
8443) that accepts file uploads but wants a specific address
we haven't mapped yet. Net result: two new doors mapped, one
dead end confirmed, and a clear next mission — read the
phone's own software blueprints (which we fully possess on
the Mac) to learn the exact upload address, the new
connection dialect, and why the installer blocks unsigned
apps. That analysis is next session's work; it needs no phone
time and carries no risk.

## What was done

1. Owner enabled mass storage + plugged in; Mac saw the USB
   device but no volume — note 06 finding re-confirmed.
2. Stood up python http.server on 8090 (Mac firewall off);
   phone Browser downloaded Term49.bar from
   http://192.168.1.72:8090/Term49.bar — SUCCESS.
3. File Manager long-press install: "unable to open" —
   signing gate survives root (recorded as a hard fact).
4. USB NIC scan: 8443 dev-services HTTPS open (169.254.0.1);
   QNX httpd (BLACKBERRY-326A) accepts POST with
   Expect: 100-continue (417 without); endpoint path unmapped.
5. Docs: note 32, this journal, milestone.

## Next steps (session 33 — offline image analysis)

1. Derive v4 4455 protocol (btool/installer disassembly).
2. Map the 8443 deploy endpoint from image strings.
3. Understand the FM signing gate.
4. Author outreach (t.me/bb10root) in parallel.
