# Open Questions Ledger

Each entry: question, why it matters, cheapest way to resolve, status.
Statuses: OPEN / TESTING / ANSWERED / WONTFIX.

## Q1. Does bb10root work on the Passport specifically?

Verified on 10.3.3.3216 on a Classic. Our device is the same firmware family.
Why: everything downstream depends on root.
Cheapest test: run it. Status: OPEN (sprint 0).

## Q2. Can EDL mode be entered from software on BB10?

Standard Qualcomm technique is software-set reboot reason from a root shell;
untested on BB10/QNX. Alternatives: USB key combos (still software-only — no
disassembly), battery-in then plug-USB sequences.
Why: gates A2 entirely.
Cheapest test: probe from rooted shell. Status: OPEN (sprint 0).

## Q3. Will the Passport's EDL accept a third-party MSM8974 firehose programmer?

Aleph Security documents identical programmer hashes across OEMs on this SoC.
Fuse configuration on BB10 is unknown.
Why: success = total software flash access; failure still yields fuse state
intelligence from the Sahara handshake.
Cheapest test: read-only probe with bkerler/edl. Status: OPEN (sprint 0).

## Q4. Does anti-theft downgrade enforcement survive offline?

Beta-era announcements said anti-theft blocks 10.3.3 -> 10.3.2 downgrades;
the enforcement mechanism's dependence on dead BlackBerry ID/activation
servers is unknown.
Why: if it survived, the downgrade route (A3) narrows; if not, old firmware
with known vulns becomes flashable.
Cheapest test: one autoloader downgrade on the lab device. Status: OPEN
(sprint 0).

## Q5. Is any part of the prototype-derived secure-boot bypass software-usable?

The Android-on-Passport community holds prototype bootloaders/exploits;
their published route to retail devices currently involves eMMC replacement
but the exact software/hardware split is undocumented in our sources.
Why: potentially pre-pays Track B (L3).
Cheapest test: ask them (Discord linked from Helmbold video description).
Status: OPEN (sprint 0, recon).

## Q6. How far does QNX MAP_PHYS go for a bb10root-rooted process on 10.3.3?

QNX docs say physical mapping = total compromise, but BB10 may layer extra
checks pre-"abilities" era.
Why: foundational for A8 (runtime takeover) and for physical-RAM inspection
feeding A5.
Cheapest test: map a known physical address, verify contents. Status: OPEN.

## Q7. Do any pre-QNX boot stages scan external storage?

No evidence either way in our sources.
Why: a signature-checkless boot medium would be total (A4).
Cheapest test: instrument boot logs with prepared microSD. Status: OPEN
(sprint 0, evening).

## Q8. What can BB10 escreens actually DO (write surface)?

Community generators prove access; functionality depth unaudited.
Why: potential factory backdoor.
Cheapest test: systematic enumeration on lab device. Status: OPEN.

## Q9. Syscall fidelity limits of the graft bridge?

Unknown which modern-userland expectations (glibc, futexes, graphics ioctls,
/proc semantics) break first under translation.
Why: the main risk to A1.
Cheapest test: sprint 1-2 milestone reviews; fails informatively. Status:
OPEN (first testable in sprint 1).

## Q10. What exactly does the on-device OS-update verification pipeline do?

Which processes verify, what they check, in what order, whether root can
interpose.
Why: gates A13 (OEM impersonation).
Cheapest test: binary recon on the 10.3.3 corpus from A3. Status: OPEN
(reserve).
