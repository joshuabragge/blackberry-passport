# Session 37b (2026-12-06/07 night): kernel hunt continuation — census complete, rcfs leads

Branch: sessions/session-37b-kernel-hunt.

## Executive summary (plain English)

We finished combing the phone's app-storage partition for the
hidden Linux kernel that BlackBerry built: every single package
was catalogued and validated, and none of them contain the kernel.
The kernel turns out to be delivered through a proprietary
BlackBerry container format inside the operating-system partition
—we found its fingerprints. A second key realization: BlackBerry's
system doesn't use a device tree (the standard hardware-description
file Linux needs), because QNX configures hardware itself. For our
port that means we'll write the device tree ourselves using the
well-documented mainline Linux descriptions of this chip — which
is normal practice for ports and well-trodden ground.

## What happened
1. BAR census of the user partition via chain-validated central
   directories: ~30 packages, none kernel-bearing.
2. Live check of sys.android.shell package: payload not exposed
   at devuser level (consistent).
3. rcfs scan: android_runtime_status monitor code + p4build
   container fingerprints located at two offsets — next target
   for extraction.
4. Key port-shaping finding: NO device tree exists in the image;
   the port must author its own Windermere DTB from msm8974
   mainline references.

## Scoreboard
- User partition: FULLY CATALOGUED (kernel absent — closed lead)
- Kernel location: narrowed to p4build containers in the OS rcfs
- DTB: must be authored, not extracted (port plan adjusted)
