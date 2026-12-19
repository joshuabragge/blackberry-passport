#!/bin/ksh
# whitelist_swap.sh — reproducible rename-swap of a payload into the
# pathtrust-whitelisted sysmond path (note 65 / whitelist primitive test).
#
# WHY RENAME: QNX image-locks a RUNNING executable's file — direct cp onto it
# fails with "Resource busy", and SIGSTOP does NOT release the lock. Renaming
# the original aside is a directory-level op and is permitted; the held
# process keeps its original inode mapping. Then the payload is copied to the
# exact whitelisted path (pathtrust marks are PATH-keyed — proven addendum 7).
#
# SAFETY: backup is taken and cksum-verified BEFORE the stash; restore is the
# exact inverse; every state transition is echoed with a checksum. aborts on
# any cksum mismatch. No reboot happens inside this script — the caller does
# that deliberately.
#
# Usage (from the qconn root lane, one subcommand per invocation):
#   ksh -c 'cat whitelist_swap.sh | ksh -s precheck'   # verify stock state
#   ksh -c 'cat whitelist_swap.sh | ksh -s swap'       # stash stock, place payload
#   ksh -c 'cat whitelist_swap.sh | ksh -s restore'     # inverse of swap
#
SYSPATH=/apps/sys.sysmon.gYABgB0kStA2fqDfeIFBK.Bhe34/native/sysmond
STASH=${SYSPATH}.stash
BACKUP=/accounts/1000/shared/downloads/sysmond.stock.bak
PAYLOAD_SRC=/accounts/1000/shared/downloads/marker_payload
STOCK_CKSUM="3352101418 310712"

CMD=$1

cksum_of()
{
  cksum "$1" | awk '{print $1" "$2}'
}

case "$CMD" in
precheck)
  echo "STOCK_LIVE  $(cksum_of $SYSPATH)"
  echo "BACKUP      $(cksum_of $BACKUP)"
  echo "PAYLOAD     $(cksum_of $PAYLOAD_SRC)"
  [ "$(cksum_of $SYSPATH)" = "$STOCK_CKSUM" ] && echo "SYSMOND_STOCK_OK" || echo "SYSMOND_NOT_STOCK — do NOT stash (restore first)"
  [ -f $STASH ] && echo "WARNING: stash exists" || echo "NO_STASH"
  ;;
swap)
  # state machine: either full stock (no stash) or payload-live (stash present)
  if [ -f $STASH ]; then
    # PAYLOAD-LIVE state: live file is a payload of SOME version.
    # Safety: it must NOT be stock (otherwise state is inconsistent).
    if [ "$(cksum_of $SYSPATH)" = "$STOCK_CKSUM" ]; then
      echo "ABORT: stash exists but live file is stock - inconsistent state, manual inspection needed"
      exit 1
    fi
    echo "OLD_PAYLOAD $(cksum_of $SYSPATH)"
    rm -f $SYSPATH || { echo "ABORT: rm of old payload failed"; exit 1; }
    cp $PAYLOAD_SRC $SYSPATH || { echo "ABORT: payload cp failed"; exit 1; }
    echo "PAYLOAD_UPDATED $(cksum_of $SYSPATH)"
    exit 0
  fi
  [ "$(cksum_of $SYSPATH)" = "$STOCK_CKSUM" ] || { echo "ABORT: sysmond not stock"; exit 1; }
  [ -f $BACKUP ] || { echo "ABORT: backup missing"; exit 1; }
  [ "$(cksum_of $BACKUP)" = "$STOCK_CKSUM" ] || { echo "ABORT: backup cksum mismatch"; exit 1; }
  mv $SYSPATH $STASH || { echo "ABORT: stash mv failed"; exit 1; }
  echo "STASHED     $(cksum_of $STASH)"
  cp $PAYLOAD_SRC $SYSPATH || { echo "ABORT: payload cp failed — RESTORING"; mv $STASH $SYSPATH; exit 1; }
  echo "PAYLOAD_AT  $(cksum_of $SYSPATH)"
  ;;
restore)
  [ -f $STASH ] || { echo "ABORT: no stash to restore from"; exit 1; }
  rm -f $SYSPATH || { echo "ABORT: rm of payload failed"; exit 1; }
  mv $STASH $SYSPATH || { echo "ABORT: restore mv failed"; exit 1; }
  echo "RESTORED    $(cksum_of $SYSPATH)"
  [ "$(cksum_of $SYSPATH)" = "$STOCK_CKSUM" ] && echo "SYSMOND_STOCK_VERIFIED" || echo "MISMATCH AFTER RESTORE"
  ;;
*)
  echo "usage: ksh -s [precheck|swap|restore]"
  exit 2
  ;;
esac
