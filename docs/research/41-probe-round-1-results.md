# Research note 41: probe round 1 — channel bug found and fixed, three probe answers landed

Date: 2026-12-07 (post-power-cycle session)
Branch: sessions/session-41-probes-round-1
Related: ADR-0011 (DT skeleton TODOs), ADR-0012 (evidence item 3),
runbooks/root-channel.md, note 35 §3, session-40 journal.

## 0. The honest detour (recorded per project discipline)

Last night's probe attempt stalled with garbled results and I correctly
paused rather than run blind. Tonight's retry found the actual causes:

1. **Wrapper bug (mine):** `tools/root_channel.sh exec` wrapped
   `tools/root_exec.py`, which spawns the INTERACTIVE root ksh via
   qconn (u_root x /bin/ksh) — it delivers no command and returns only
   the ksh prompt. This explains every "OK <pid>" + bare `#` + no-output
   result last night. NOT a channel fault; the channel was healthy.
2. **The proven one-shot executor is `tools/qconn_shell.py`** (direct
   `start/flags run <bin> x <args>` + stdout capture, one command per
   connection). Fixed the wrapper to route `exec` through it
   (ksh -c via /bin/ksh x -c "..." quoting needs care; direct BIN form
   is preferred: root_channel.sh exec is now a thin documented wrapper).

## 1. Probe results (all read-only)

### P-A — slot/partition geometry LIVE-VERIFIED (ADR-0012 item 3 half-done)

`ls -la /dev/emmc` on the live device confirms the complete partition
set exactly as mapped in note 37, with the LIVE t-numbers:

    boot0 (blk 11,0)   boot1 (11,1)   os0 (8,0)  os0t179 (1,9)
    os1 (8,1)          os1t179 (1,10) radio0 (9,0)  radio0t178/0t179
    cal_work0 (6,0)    nvram0 (5,0)   dmi0 (7,0)   rpmb0 (12,0)
    uda0 (4,0)         user0 (10,0)

- os0 AND os1 both present => A/B slots physically real, matching
  ADR-0012 Option A's assumptions.
- Slot content read via /dev/emmc/<name> raw nodes is root+ACL'd:
  devuser gets "Permission denied" (dd blocked) — consistent with the
  standing rule (raw probes ACL-blocked; no surprise, no destabilization
  observed this time — the read was REFUSED, not half-executed).
- The boot SELECTOR location is therefore still pending: needs the root
  ksh (slow-typed) to read dmi0/cal_work0 heads, or offline inference
  from the R5 image. Remaining action for the u_root lane.

### P-B — DT TODO fill-ins (offline, from extracted /base — COMPLETED)

- **Console**: startup.sh writes SWINFO to /dev/console; no UART device
  appears in userspace scripts — the console is QNX-side /dev/console
  only. UART pin/instance selection must come from the IFS startup
  decode or SBL strings; TODO(console) REMAINS OPEN in windermere.dts.
- **Wi-Fi chip: QUALCOMM WCNSS** (wcn36xx family) — wifi.sh stages
  WCNSS_cfg.dat / WCNSS_qcom_cfg.ini / WCNSS_qcom_wlan_nv.bin /
  WCNSS_sar.cfg. Mainline driver: wcn36xx (ath subsystem) — DT node
  candidate known; NV/calibration files exist in image (firmware
  capture TODO at B3).
- **Graphics/SoC vars confirmed for 8974**: ADRENO=A330, ASIC_PATH=
  asic_8974, RMNET rmnet_v3.conf, DISPLAY_ROOT set — pins Adreno 330
  in the DT (matches msm8974).
- **Radio chain**: radio0 firmware files referenced via RADIOFS etc/;
  mpss remoteproc path (B3+, unchanged).
- **RAM map**: still open (IFS startup decode), unchanged from ADR-0011.

### P-C — live-vs-copy consistency: os.version = 10.3.3.3216 read from
the LIVE device matches the R5 image family we analyzed offline.
Flash-image copies are the right basis for the os-slot dossier. ✔

## 2. Standing-rule refinement (ledger)

- NEW RULE: `root_channel.sh exec` = qconn_shell one-shot (devuser
  lane); ROOT-PRIVILEGED reads need the u_root interactive ksh
  (slow-typed, per session-37 conventions) or must be designed to use
  world-readable sources. devuser denial is a CLEAN refusal — safe.
- root_exec.py retained for interactive-ksh flows only; documented.

## 3. Next steps

1. u_root slow-typed session: read dmi0/cal_work0 first sectors
   (boot selector — ADR-0012 item 3 completes), plus /dev/swinfo and
   /base/scripts/hwinit2_qc8974.sh via root (devuser is denied).
2. Offline: os-slot container dossier (R5 split images) — no device.
3. DT updates: Wi-Fi node (wcn36xx + captured WCNSS files), Adreno 330
   pin, console stays TODO-pending-IFS-decode.
