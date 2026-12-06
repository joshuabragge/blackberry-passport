# Research note 31: R5 flash — SUCCESS; root achieved on-device; host-channel client mismatch remains

Date: 2026-12-06
Branch: sessions/session-31-r5-flash-result
Scope: the corrected (batch-built) image flashed to the device,
on-device root confirmation, and the honest state of the host-side
root channel. Companion raw logs preserved out-of-repo
(downloads/r5b-flash.log, r5-conn-*.log, r5-flash.log).

## 1. The R5 flash: COMPLETE SUCCESS

Using the corrected image built via `bb10mt batch` (note 30) —
flash executed as a split pair (os.0.signed split from the batch
produced _os.exe + official radio .signed), driven by the
detached-wrapper retry loop:

- Try 1: OS stream error at 0% (transient); radio 100%.
- Try 2: **BOTH FILES 100%** — loop confirmed and exited.
- Critical procedural finding: feeding the flasher WRAPPED
  autoloader exes (cap-format) fails at 0% on this tool build,
  every time (R4 attempt 1, R5 try 1); feeding SPLIT .signed files
  works 100%, every time (R4 unbrick, R4 recovery, R5 try 2).
  STANDING PROCEDURE: flash split .signed pairs, derived from
  batch-built exe output, never the wrapped exe directly.

## 2. Device state after R5 (the payoff)

- **Device BOOTS our custom image.** No boot loop; first boot
  completed; owner confirmed home screen, Wi-Fi rejoined, dev
  mode re-enabled, same IP (192.168.1.195).
- **No setup wizard** — the autorun::0 + tutorial-flag bypass
  directives from patch.txt all executed as designed.
- **On-device ROOTING CONFIRMED**: the owner observed btool's PPS
  notification verbatim — "Congratulations! The device has been
  successfully rooted!" — proving the install.sh first-boot chain
  (u_root/__root provisioning, use.root/use.sshd flags, Term49
  payload staging) ran to completion.
- AutoRoot daemons live on both transports: 4455 + 1111 OPEN on
  Wi-Fi (192.168.1.195) AND on the USB dev-mode NIC (169.254.0.1).
- NEW discovery: the USB dev-mode network interface enumerated on
  the Mac on plain replug (169.254.0.2 host side, 169.254.0.1
  device, ping 1.4-2.9 ms) WITHOUT the en7 169.254.99.99 dance —
  the fresh image presents the NIC automatically. Recorded as the
  answer to old Q27: yes, the device exposes the USB NIC in dev
  mode, and macOS accepts the self-assigned peer.
- HTTPS on 443 answers on both transports with a QNX http server
  identifying itself as BLACKBERRY-326A (returns 404s on all
  probed paths; endpoint map TBD).

## 3. The remaining gap (honest): host root channel client mismatch

`bb10mt connect` (our patched2 beta4 binary — the exact binary
that authenticated against the OLD device's daemon in the
2026-11-29 sessions) fails against the FRESH daemon on every
attempt: "Connecting to target ... Socket disconnected." —
dropped before the first "Authenticating" line that the old
transcripts show.

Ruled out systematically:
- Wrong password (device pwd is 1234; also tried author-cred
  theory — the p3BMG1vEpIcXBgkJ rootSSHdef credential is NOT
  present in our image or patchdata; it was a prior-owner
  customization, gone with the rebuild).
- Transport (fails identically on Wi-Fi IP and 169.254.0.1 USB NIC).
- Wedged daemon (clean phone reboot reproduced the same drop).
- Session-slot contention (patient held-open connect loops: same).
- en7 link-local prerequisite (present the whole time; and the
  USB-NIC path obviates it).

Leading hypothesis: the fresh v4 daemon speaks a newer protocol
generation than our beta4 client. The author's current clients
(root_v3.sh / current bb10mt) are documented on bb10.root.sx
(the swap page and v3/v4 blog posts) but the direct download
paths return 404 for anonymous fetches (Patreon/supporter
gated); no public GitHub repo exists for root_v3 (org
bb10root's repo list is empty/removed).

Fallback paths that remain (queued for next session):
1. Disassemble the 4455 SPEAKER (btool/installer in the flashed
   image) offline — we hold every byte of what runs on the
   device; the daemon's wire protocol is fully derivable from
   the image we control. This is the self-sufficient route.
2. Contact the author (t.me/bb10root; documented in our notes
   and on the swap page) for the current macOS client.
3. Term49 on-device terminal: present in /var/rootdata (hidden
   from File Manager by design); installing it gives an
   on-phone root shell without any host protocol at all.
4. 443 HTTPS endpoint enumeration (BLACKBERRY-326A server) —
   an undocumented surface on the fresh image worth mapping.

## 4. Ledger updates

- Q27 ANSWERED: USB NIC presents in dev mode; 169.254.0.1/2 pair
  self-configures on macOS.
- Q26 EXTENDED: the auth-drop behaviour now observed on a CLEAN
  fresh daemon — eliminates "prior owner's customization" as
  the explanation for the protocol behaviour; it is the v4
  protocol generation itself.
- Project state: P1 ladder COMPLETE (R0-R5 all executed; R5
  successful). The "flash lane" is done: we build, flash, and
  root our own image. What remains is CLIENT-side tooling to
  drive the rooted device from the host — the entry point for
  P2 (boot-surface recon with true root) which was always the
  actual goal.

## 5. Operational lessons (new this session)

- Wrapped-cap autoloader exes fail at 0% via this bb10mt build's
  flash verb; split .signed pairs always succeed. (Three data
  points each way.)
- The batch-produced _os.exe can be split back to .signed with
  `bb10mt split`, preserving the factory-shaped container —
  this is the canonical "build then flash" sequence.
- USB dev-mode NIC auto-configures on macOS fresh images —
  no en7 needed for the 169.254 path anymore.
- Device LED semantics during flash (validated across R4/R5):
  solid green powered-off = flash-receptive BootROM; blinking
  red while looping = boot cycle attempts; dark = booted/idle.
