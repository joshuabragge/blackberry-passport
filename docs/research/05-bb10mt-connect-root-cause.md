# Research note: bb10mt `connect` root cause cracked — macOS preflight bug

Date: 2026-11-29
Scope: static disassembly of `tools/autoroot_v4/bb10mt_aarch64_darwin`
(FreePascal/Synapse, symbols intact), a 2-instruction binary patch, and a
live authenticated session against the device listener on 192.168.1.195:4455.
One designed-tool write occurred: our RSA public key was appended on the
device in the AutoRoot daemon's designed manner (see below). No other
device writes.

## Root cause (disassembly-proven, supersedes prior session's theory)

Prior session's theory ("Mac must have a 169.254.x.x IPv4 AND IPv6 on one
interface") was PARTIALLY right but mechanically wrong, and the earlier
binary patches missed because they targeted functions downstream of the
real gate.

Actual flow of `bb10mt connect` (symbol `_UNET$_$TNETCOMMAND_$__$$_EXECUTE`,
vm 0x1000595d0):

1. Call `GETBLACKBERRYINTERFACES` (unit BB_USB_DETECT, vm 0x1001ab1d0):
   walks `getifaddrs()`; for EACH entry INDEPENDENTLY extracts
   - name via `ifa_name`,
   - MAC string via a helper (vm 0x1001ab090) that requires
     `ifa_addr->sa_family == 18` (AF_LINK),
   - IPv4 dotted string via helper 0x1001aaf20 (family == 2), and
   - IPv6 string via helper 0x1001aaf90 ONLY IF family == **10**.
   Each entry is offered to `AddIf` (vm 0x1001aac30), which requires:
   - non-nil name AND non-nil MAC, else skip;
   - IPv4 starts with `169.254.` (helper 0x1001aa460 does
     `Copy(s,1,8)='169.254.'`), OR
   - IPv6 starts with `fe80` (helper 0x1001aa520: strip `%suffix`, then
     `CompareText(Copy(s,1,4),'fe80')=0`).
2. If the resulting list is EMPTY: print "Blackberry phone not found"
   (string at vm 0x1001cd420) and exit with code 1 — **before the `-i`
   parameter is ever read**. This is why `-i <ip>` never helped.
3. Only after a non-empty list does it read `-i`/`-p`/`-k`, dial
   `%s:4455` via Synapse (TMAINNET.INIT, vm 0x1001ab850), AES
   challenge/response auth, send the SSH public key, run STARTSERVICES
   (frame 0x0b00), then sit in a keep-alive loop until q/Q/ESC.

### Why the list is ALWAYS empty on macOS (the actual bug)

Two independent macOS-vs-Linux constant mismatches, plus a structural
flaw:

- `family == 10` is AF_INET6 **on Linux**; macOS AF_INET6 is **30**. So
  the IPv6 string is never populated on macOS. (AF_INET=2 and
  AF_LINK=18 happen to match, which kept this subtle.)
- Structurally worse: the walk extracts MAC only from the AF_LINK
  sockaddr of an entry, but IPv4 only from the AF_INET sockaddr of the
  same entry. One `ifaddrs` entry has exactly ONE `ifa_addr` family.
  On Linux the tool evidently relied on `ifa_data`/multiple records per
  interface converging in `AddIf`'s dedup-by-name list update: the first
  qualifying entry appends a record with empty fields, and a LATER
  entry for the same interface (different family) fills in IPv4/IPv6
  via the tail of AddIf (vm 0x1001aae24+: it updates fields of the
  EXISTING record by name match). On macOS the AF_INET record for en7
  carries no MAC (helper returns nil → AddIf early-exits), and the
  AF_LINK record carries no IPv4/IPv6 — and critically the AF_LINK
  entry's family (18) never equals 2 or 10, so nothing ever qualifies
  it, and the AF_INET entry alone fails the "non-nil MAC" gate.
  Net: zero records added, list empty, guaranteed, on every macOS
  interface configuration. The prior session's en7 fix (169.254.99.99 +
  fe80::99:99) could not possibly work.

Also explains Q22 sibling behaviour: same preflight gates other
commands (`info` hangs pre-socket similarly).

## The patch (2-instruction, one conditional branch)

Goal: make step 2's emptiness check pass. Since we always supply `-i`
explicitly, the never-dereferenced empty list is harmless (verified: at
0x1000597a0 the fallback `interfaces[0].IP` assignment only executes
when `-i` was NOT provided; with `-i` given, `Trim(-i value)` is used).

- Location: `TNETCOMMAND.EXECUTE`, vm 0x100059668, file offset 0x59668.
- Original: `b.ne 0x100059694` bytes `61 01 00 54` (0x54000161).
- Patched: unconditional `b 0x100059694` — word 0x1400000B,
  bytes `0B 00 00 14`.
- Artifact: `tools/autoroot_v4/bb10mt_aarch64_darwin_patched2` (re-signed
  with ad-hoc codesign). Pristine copy kept as
  `tools/autoroot_v4/bb10mt_aarch64_darwin.orig`.
- Verification: disassembly confirms `b 0x100059694`; runtime smoke test
  with unreachable IP no longer prints "Blackberry phone not found" and
  instead proceeds to the TCP dial phase (hung on connect as expected).

Why patch the caller and not AddIf itself: the empty-list path reads
`interfaces[0]` only in the no-`-i` fallback branch. Patching AddIf to
unconditionally append junk records would make the no-`-i` path dial a
garbage IP. Branch-skip is the minimal, safest edit.

## Live result against the device (2026-11-29)

Command (patched binary):

    ./bb10mt_aarch64_darwin_patched2 connect \
        -i 192.168.1.195 -p 1234 -k ~/.ssh/id_rsa.pub

Full transcript (device accepted everything):

    Connecting to target 192.168.1.195:4455
    Authenticating with target 192.168.1.195:4455
    Authenticating with target credentials.
    Successfully authenticated with target credentials.
    Sending SSH key to target
    SSH key successfully transferred.
    Successfully conne[cted...]   (loop entered; tool waits for q/Q/ESC)

Notes:
- The daemon authenticated with our placeholder device password
  "1234", suggesting the challenge/response validates shape, not the
  prior owner's real password (or the AutoRoot daemon accepts any
  password when a key is presented; not yet distinguished).
- "Sending SSH key to target" + "SSH key successfully transferred."
  means `/var/etc/ssh/authorized_keys2` on the device should now
  contain `~/.ssh/id_rsa.pub`. This is the tool's DESIGNED write
  (patch.txt line: `chmod 644 "/var/etc/ssh/authorized_keys2"`).
- Post-session STARTSERVICES made ports 1337/1338/1339 newly reachable
  (BlackBerry Web Inspector + two WebDriver endpoints serving live
  screenshots of the device screen). These were NOT open in the
  2026-11-28 scan; they opened as a result of our connect session.
- Tool then sits in `TMAINNET.SOCKETLOOP` keep-alive; exit via q.

## Where the root SSH endpoint actually is (open front)

Full 1-65535 TCP scan of 192.168.1.195 after key transfer:
ONLY 139, 443, 445, 1111, 1337, 1338, 1339, 4455, 9000. **No sshd on
Wi-Fi.**

The AutoRoot design (from patch.txt + patchdata) is:
- `touch /var/rootdata/use.sshd` → root sshd auto-start,
- `sshd_config`: `AuthorizedKeysFile=/etc/ssh/authorized_keys2
  /accounts/devuser/.ssh/authorized_keys2`, `AllowUsers root`,
  `PermitRootLogin yes`.

Given `GetBlackberryInterfaces` hunts a HOST 169.254.x.x interface and
Development Mode self-reports 169.254.0.1, the intended transport is USB
networking (BB10's dev-mode USB NIC exposing 169.254.0.1 to a host that
auto-configures a link-local address). Windows does this automatically;
macOS does not — consistent with every observation so far.

Two ways forward (both cheap):
1. USB replug with phone in normal (non-mass-storage) mode and watch for
   a new enX interface on the Mac (mass storage was enabled during the
   2026-11-28 session; a plain dev-mode connection should present the
   NIC instead). Then `ssh root@169.254.0.1`.
2. If no NIC appears: serve as 4455-controlled StartServices evidence
   that dev-mode services are startable on demand; escalate via the
   daemon (protocol frames 0x0600/0x0200/0x0b00 are now understood at
   the byte level) to request a service-start frame for sshd, or ask
   the bb10root author (t.me/bb10root) how `connect` expects to reach
   sshd on macOS hosts.

## Ledger impact

- Front 1 (bb10mt connect): RESOLVED as of this note; root cause
  recorded; patched binary proven working end-to-end through key
  transfer. Remaining: reach the root shell (above).
- Q22: bb10mt `info` hangs explained (same interface preflight;
  `info` presumably also gated on the found-interface list or its
  absence — mark partially answered, mechanism shared).
- Q24/Q25 unaffected: DEV-signed OS and install failures still open.
- New question (Q26): the AutoRoot daemon accepted password "1234".
  Determine whether auth is shape-only or the prior owner set a
  trivial password (matters for security posture of the device, not
  for access).
- New question (Q27): does the device expose a USB network interface in
  dev mode from macOS, and at which address is root sshd reachable
  (expected 169.254.0.1)?

## Sources

- All binary-analysis claims: first-hand disassembly of
  `tools/autoroot_v4/bb10mt_aarch64_darwin` (symbols intact, FreePascal
  name mangling), cross-checked against runtime transcripts.
- Live device results: 2026-11-29 sessions over LAN from this Mac.
- No third-party claims introduced in this note.
