# Cold-boot counter test — runbook (session 58, note 58 addendum follow-up)

Purpose: determine whether the VQUERY diagnostic counters
(sub-op 0x11, result dwords at +0x10/+0x14) are BOOT counters.
If they increment monotonically per cold boot, we hold a
userspace-readable boot counter — the first candidate
instrument for the power-on-WP-clear discriminator window.

Status: OWNER-GATED (requires one deliberate device reboot).
Risk: LOW. The reboot is the device's normal state transition;
all steps are read-only devctls; the only mutation is the ACL
re-grant (devfs-transient by nature) after reboot.

## Procedure (one cold boot, three measurements)

### Pre-boot capture (M1)
1. Root channel: `tools/root_channel.sh status` — all ports green.
2. Verify ACL state (will be reset by reboot):
   devuser SSH: (expected: node reads now WORK pre-reboot only)
3. Fire suite (VQUERY only needed, full suite is free):
   `python3 tools/ssh_key_login.py 192.168.1.195 devuser ~/.ssh/id_rsa \
      --cmd "/accounts/1000/shared/downloads/wp_suite"`
   → save raw as `s58b-M1-preboot.txt` (watch VQUERY +0x10/+0x14).

### Cold boot (owner performs the physical step)
4. OWNER: power-cycle the phone (hold power ~10s) — confirm
   dev mode still ON after it returns. No flashing involved.

### Post-boot capture (M2) + ACL re-grant ritual
5. Wait for Wi-Fi/network return; `root_channel.sh status` until up.
6. Re-grant the transient ACL (exact proven sequence):
   root lane: `setfacl -m u:devuser:r-- /dev/emmc/uda0 /dev/emmc/boot0 /dev/emmc/boot1`
7. Re-fire the suite → save as `s58b-M2-postboot.txt`.

### Optional M3 (24h later, no boot)
8. Same suite next day WITHOUT a reboot → `s58b-M3-noreboot.txt`.
   Discriminates boot-counting from time/activity-counting: a
   time- or workload-counter would advance overnight; a pure boot
   counter would stay frozen.

## Interpretation matrix

| Observation | Conclusion | Consequence |
|---|---|---|
| M2 counters > M1, M3 == M2 | Boot counters CONFIRMED | Instrument banked; design Phase-3 cold-boot WP-clear test around the window |
| M2 > M1 AND M3 > M2 | Activity/time counters, not boot | Counter still a chip-liveness signal; weaker discriminator role |
| M2 == M1 | Counters not boot-linked (driver-cached?) | Drop the boot-counter hypothesis; vendor lane evidence reverts to static |
| Suite post-reboot shows DIFFERENT sub-op header (ctx[0xC0] != 0x11) | Driver capability state shifted per-boot | Major finding for the vquery steering goal (sub-ops 0x15/0x45) — pursue immediately |

## Back-out / recovery

- ACL re-grant is devfs-transient: reboot already undoes it.
- All devctls read-only; zero write codes; probe contains no setter.
- If the device fails to return post-reboot: standard note-45
  flap ritual (power-cycle, dev mode check, `root_channel.sh up`).
- Absolute worst case: stock image reflash via the R5-proven
  USB flashing lane (not expected; a plain reboot is benign).

## Ledger hooks

- Raw artifacts: s58b-M1/M2/M3, dated, to docs/p2-artifacts/raw/.
- Update note 58 addendum + README milestone + journal on landing.
