# Note 21: Rung 1 blocked — smbd/nmbd wedged on the live device (pre-existing); byte-level confirmation blocked at devuser visibility

Date: 2026-12-04
Branch: sessions/session-18-rung1-benign-chain
Status: RUNG 1 NOT EXECUTED (blocked by service state, not by policy).
Two honest negative results recorded; no payload work performed.

## Decisive observation

**Measurement.** ADR-0009 rung 1 (benign depth-1 AndX chain) was armed
and attempted. It cannot run: the Samba stack on the live device does not
service ANY inbound connection. All probes read-only,
ordinary-traffic-equivalent; captures in raw/21-*.

Client-side probes (Mac, 192.168.1.72 → device 192.168.1.195):
- SMB1 NEGOTIATE on 445 (5 dialects): TCP completes; no reply (12s)
- Multi-dialect NEGOTIATE incl. "SMB 2.002" on 445: no reply
- RFC-1001 NetBIOS session request on 139 (*SMBSERVER and device name):
  no reply
- Link-local 169.254.0.1:445: no reply
- UDP 137 NBSTAT (nmbd): no reply — BOTH daemons silent
- Hold-open probe: connection to 445 held 25 s with NEGOTIATE outstanding;
  never serviced

Device-side (durable devuser publickey SSH):
- Wi-Fi Sharing toggle CONFIRMED ON by owner (2026-12-04)
- netstat: LISTEN entries persist for 445/139 on LAN, link-local, loopback
- SSH (22) fully functional; network stack healthy

**Interpretation.** TCP three-way handshakes complete on all SMB ports —
the kernel owns the listening sockets and accepts connections into the
backlog — but no application ever reads them. Both smbd (TCP) and nmbd
(UDP) are dead or suspended while their listen sockets survive. This is
the signature of wedged/stopped daemons, not of a filtering or config
issue. The wedge PRE-DATES session 16 (first observed at rung 0, note 19
F4) — nothing in sessions 16–18 caused it; sessions 11/12/14 got banner
and bind responses from the same service.

## Findings

### F1 (decisive). Rung 1 execution impossible until service recovery

The benign chain requires a functioning SMB endpoint. Until smbd answers
a plain NEGOTIATE, rung 1 — and therefore the rung-2 ladder — is blocked.
This is a service-availability blocker, not a research blocker.

### F2. Restart-supervisor implication for the respawn question

The launcher (note 14, smblaunch.sh) runs smbd under
`CMN_ON -d restart -t 3600 -l 10` — a restart supervisor expected to
restore a dead smbd within a 3600 s window, retry-limited. The current
wedge has persisted FAR longer than that window (present at rung 0 on
2026-12-04 and still present hours later), and nmbd is silent too. Two
readings, both informative for rung-2 planning:
- The daemons may be STOPPED (not crashed): the supervisor restarts on
  death, not on "stopped by request" — a Settings-side state change or
  bts launch-policy change could leave them down with sockets lingering.
- Or the supervisor itself (CMN_ON) is dead/unresponsive.
Either way: the rung-2 respawn-precondition question ("does a crashed
smbd child come back?") now has a live counter-example on the device —
record as evidence input for the rung-2 gate re-present.

### F3. Byte-level hash confirmation: blocked at devuser visibility

Attempted: copy /usr/sbin/smbd out over SSH for sha256 comparison with
the carve (5f4ec65a…4a10e0e). Result: PERMISSION DENIED (root:nto, mode
750; devuser outside the group). The size-match (3,673,888) plus
stock-retail provenance of the analyzed image remains the standing
evidence; the byte-level check stays open as a cheap follow-up IF a
higher-visibility window ever exists. Recorded honestly rather than
hand-waved.

## Recovery options (gentlest first; owner hands-on-device required)

1. Toggle Wi-Fi Sharing OFF → ON (Settings → Storage and Access): runs the
   launcher's stop/start path (Terminate nmbd/smbd; re-launch under
   supervisor). Expected to clear a wedged pair. Zero data risk.
2. Device reboot: full service restart. Zero data risk; needs the
   onboarding-safe state preserved (device remains on 10.3.3.2137).
3. If neither restores SMB replies, the wedge is deeper (launch policy /
   bts state) — diagnose read-only over SSH before anything else.

## T1 next command (single, inherited, blocked on device action)

Retry the plain NEGOTIATE probe (raw/21-rung1-probes capture method).
If smbd answers: execute rung 1 immediately in the same window (benign
depth-1 chain, strictly increasing offsets), capture raw, then PR.
If still silent: record, and diagnose the launch state read-only
(PPS discovery object /pps/system/dtm/discovery samba_started flag,
readable per its world-readable PPS default) before proposing any
further action.
