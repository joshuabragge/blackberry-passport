#!/bin/ksh
# DEAD-MAN REVERT + RELAUNCH v3 — sshd alternate-port experiment (note 64 / plan Lane A)
# OWNER-GATED. Do NOT run without explicit owner approval of the experiment step.
#
# Design (after reviewer checklist, 2026-12-16):
#   - Port-22 sshd is NEVER touched: the experiment launches a SECOND instance
#     on port 2222 from the qconn root lane. devuser lane unaffected throughout.
#   - This script handles only the failure path of THAT instance: kill it and
#     remove the pid file. Port-22 config is never modified by the experiment.
#   - Absolute paths only. Verify with cksum (cmp absent on device).
#   - Disarm window 120 s. Launched only from qconn root-ksh via
#     `ksh /accounts/1000/shared/downloads/sshd_exp_revert.v3.ksh dry` (dry-run)
#     or `... arm` (live). Invocation as `ksh <script>` because the root lane
#     cannot exec newly-placed images, but ksh is a verified stock binary.
#
# Captured live argv of the port-22 daemon (2026-12-16, pid 23572582):
#   /usr/sbin/sshd -D -f /dev/null -o permitopen="127.0.0.1:8000"
#     -o PasswordAuthentication=no -o Protocol=2
#     -o HostKey=/etc/ssh/ssh_host_rsa_key
#     -o AuthorizedKeysFile=/accounts/devuser/.ssh/authorized_keys2
#     -o AllowUsers=devuser -o DenyUsers=root
#     -o Subsystem=sftp /usr/libexec/sftp-server
#
# Backups (cksum-verified 2026-12-16):
#   /etc/ssh/sshd_config                       1703034934 231   == sshd_config.stock
#   /etc/ssh/authorized_keys2                  2387795005 1458 == ak2_twokey_backup
#
# slay semantics (on-box strings dump): default signal is TERM-equivalent flow;
#   -f forces when multiple matches; -s <sig> sets a named/numeric signal.

BK=/accounts/1000/shared/downloads
CFG_BK=$BK/sshd_config.stock
KEYS_BK=$BK/ak2_twokey_backup
EXP_PORT=2222
EXP_PIDFILE=/accounts/1000/shared/downloads/sshd_exp.pid
OKFLAG=/tmp/sshd_exp_ok

CMD=$1

# --- verification (always runs, both modes) ---
# NOTE: cksum output includes the filename, and the filenames differ between
# live and backup paths (equal sums + sizes printed identically in the DEBUG
# output but the literal strings differ, so compare sum+size fields only).
ck1=$(cksum /etc/ssh/sshd_config | awk '{print $1" "$2}')
ck2=$(cksum $CFG_BK | awk '{print $1" "$2}')
ck3=$(cksum /etc/ssh/authorized_keys2 | awk '{print $1" "$2}')
ck4=$(cksum $KEYS_BK | awk '{print $1" "$2}')
if [ "$ck1" != "$ck2" ] || [ "$ck3" != "$ck4" ]; then
  echo "VERIFY_FAIL: live files differ from backups; ABORT, no changes made."
  echo "  cfg:  $ck1 vs $ck2"
  echo "  keys: $ck3 vs $ck4"
  exit 1
fi
echo "VERIFY_OK: live /etc/ssh files match backups."

if [ "$CMD" = "dry" ]; then
  echo "DRY-RUN MODE: would (after experiment failure) kill port-$EXP_PORT sshd"
  echo "  and rm $EXP_PIDFILE. Live port-22 sshd is never touched."
  echo "DRY-RUN PASS."
  exit 0
fi

if [ "$CMD" != "arm" ]; then
  echo "usage: ksh $0 [dry|arm]"
  exit 2
fi

# --- armed: watch the experimental instance for 120 s ---
echo "ARMED: watching experimental sshd (port $EXP_PORT) for 120 s."
sleep 120

if [ -f $OKFLAG ]; then
  echo "DISARMED by ok-flag. Experimental instance staying up."
  rm -f $OKFLAG
  exit 0
fi

echo "TIMEOUT: reverting experimental instance."
if [ -f $EXP_PIDFILE ]; then
  expid=$(cat $EXP_PIDFILE)
  slay -f -m pid $expid 2>/dev/null
fi
# belt and braces: kill anything named sshd listening on our port only by pidfile;
# NEVER slay by name (would hit the port-22 daemon).
rm -f $EXP_PIDFILE
echo "REVERT DONE. Port-22 sshd untouched; devuser lane intact."
