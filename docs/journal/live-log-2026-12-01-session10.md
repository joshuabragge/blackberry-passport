# Live Log: Session 10 — 2026-12-01 (Samba banner via 4455 revive; USB-MSC recon)

Purpose: crash-recovery log. Resume from the last CHECKPOINT line if the
agent dies mid-cycle. Owner directive: USB mass storage toggled ON by owner
("do the needful"), Wi-Fi + dev mode + wifi sharing ON; capture the Samba
version banner (Q30 item b, gates Chain 5 SambaCry applicability in note 10)
and whatever the MSC-enabled state reveals. Report findings via a new PR.

Context owner stated: another agent is merging PRs into main concurrently;
local git index shows unresolved merge state (live-log-2026-11-30-session9.md,
open-questions.md "needs merge") — do NOT touch main or pull until that
agent is done. All device work below is channel-only; no repo writes except
this file on the current session branch.

Session start state:
- ping 192.168.1.195 OK (ttl 255, rtts 116-529ms, high jitter); ARP:
  a4:e4:b8:19:51:22 on en10
- Ports: 4455 OPEN (qconnDoor/AutoRoot daemon); 22, 139, 445, 8000
  closed/refused; 9000 (UPnP), 1111, 5555, 443 OPEN
- sshd (22) connection-refused => dev-mode sshd DOWN since some prior event
- Mac en7 still carries the 169.254.99.99 link-local address (note 05 fix)
- USB: a 31GB FAT32 "NO NAME" disk appeared briefly (candidate Passport
  media/MSC exposure), but disk8 vanished from diskutil before it could be
  mounted read-only (possible note 06 USB regression OR it was another
  device on the USB bus; NOT confirmed as the Passport — treat cautiously)

Plan (cheapest-first, all designed-tool writes only):
1. Run patched bb10mt connect -i 192.168.1.195 -p 1234 -k ~/.ssh/id_rsa.pub
   to re-authenticate and restart dev services (designed tool function).
2. Verify: ports 22/8000/1337-1339 reopen on 192.168.1.195.
3. Via SSH: uname -a (third reading for Q19 record), pidin for Qnet
   presence (unified-queue item), listener inventory, ls /dev/qnet.
4. Samba banner: with wifi sharing ON (owner confirmed), retry ports
   445/139; if open, run impacket negotiate (SMB2/SMB1 dialect + server
   string) via tools/bb_backup.py or a minimal negotiate request.
   TARGET: exact Samba version string -> decides Chain 5 (SambaCry
   3.5.0 .. <4.6.4) and note 08's 4.4 row.
5. Re-check USB disk enumeration afterwards; if MSC disk reappears, mount
   read-only first (owner instruction), inventory only.
6. Write up findings; new PR (branch off main once the merging agent
   finishes; if main still dirty at session end, branch off last known
   good remote main and note the merge-conflict caveat in the PR).

Single-device rule: unchanged. No fuzzing, no crash probes, no writes
beyond the designed key-transfer path. Samba probe is read-only negotiate.
