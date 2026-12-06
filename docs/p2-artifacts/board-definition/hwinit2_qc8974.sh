#!/bin/sh

exec 3>&1 4>&2

if [ -z "${__DEFINED_COMMON_SH__}" ]; then
	. ${BASEFS}/scripts/common.sh
fi

if [ "${IS_INSECUREDEVICE}" == "true" ]; then
	VAR_RIM_DIAG_MUX_SECURE_ARGS="${VAR_RIM_DIAG_MUX_SECURE_ARGS} -e 1"
else
	case ${BOARD_CONFIG} in
		(factory_mfi*)
			VAR_RIM_DIAG_MUX_SECURE_ARGS="${VAR_RIM_DIAG_MUX_SECURE_ARGS} -e 1"
		;;
		(*)
			VAR_RIM_DIAG_MUX_SECURE_ARGS="${VAR_RIM_DIAG_MUX_SECURE_ARGS} -e 0"
		;;
	esac
fi

WAITFOR "qcnv" /efs
CMN_ON -d -u 0:0,556 -e ACDB_CFG_PATH="${VAR_ACDB_CFG_PATH}" -e DIAG_CON_BASE_DIR=/var/mis/dci ${BASEFS}/bin/mis --serverip=127.0.0.1 --config=${RADIOFS}/etc/
CMN_ON -d -e ACDB_CFG_PATH="${VAR_ACDB_CFG_PATH}" ${BASEFS}/bin/audio_service;

WAITFOR "/dev/mis" /dev/mis 20;
WAITFOR "/dev/audio_service" /dev/audio_service 20;

CMN_ON -d ${BASEFS}/bin/rim_diag_mux ${VAR_RIM_DIAG_MUX_SECURE_ARGS} -U 62:62 -s

if [ -n "${VAR_QCOMLOAD_BINARY}" ]; then
	${VAR_QCOMLOAD_BINARY} -s hwinit2 -f ${VAR_QCOMLOAD_CONFIG}
fi

CMN_ON -d ${BASEFS}/bin/mode_reset

####ACLs
WAITFOR_ACL "-m g:audio_service:rw" /dev/qmux;
WAITFOR_ACL "-m g:audio_service:rw" /dev/ipc_router;
WAITFOR_ACL "-m g:audio_service:rw" /dev/mmpm;
WAITFOR_ACL "-m g:audio_service:rw" /dev/spmi;
WAITFOR_ACL "-m g:audio_service:rw" /dev/ldo;


ADD_GROUP_ACL videoCore rw /dev/mmpm
ADD_GROUP_ACL mercury_core rw /dev/mmpm
ADD_GROUP_ACL camera rw /dev/mmpm

#audio_service
ADD_GROUP_ACL audio_service rw /dev/qcore\
	/dev/mis\
	/dev/gpio\
	/dev/npa\
	/dev/qrs/npa/server/root\
	/dev/qrs/npa/server/powerman/protocol\
	/dev/ocmem\
	/dev/thermalmgr\
	/dev/mmpm\
	/dev/pmem\
	/dev/ulog/server/root\
	/dev/spmi\

#qrs_rdv
ADD_GROUP_ACL qrs_rdv rw /dev/qrs/npa/server/mis/notification\
	/dev/qrs/npa/server/powerman/notification\
	/dev/ulog/server/mis/notification\
	/dev/ulog/server/powerman/notification\
	/dev/ulog/server/mis/protocol\
	/dev/ulog/server/powerman/protocol\
	/dev/qrs/npa/server/powerman/protocol

#ssr_policy_mgr/
WAITFOR_ACL "-m g:ssr_policy_mgr:rw" /dev/mis;

#MIS
ADD_USER_ACL mis rw /efs/modem_fs1\
	/efs/modem_fs2\
	/efs/modem_fsg\
	/dev/mis\
	/dev/ipc_router\
	/pps/services/radioctrl/modem0/ssr/ssr_status\
	/pps/services/radioctrl/modem0/ssr

# Need to have access to QUIP PPS object after MIS drops root access. This is needed
# to check if QUIP is running and modem ramdumps are allowed for secure modem ramdump
# implementation on 8974 devices.
ADD_USER_ACL mis rx /pps/system/quip
ADD_USER_ACL mis r /pps/system/quip/ctrl

# Since mis drops root access after the modem has booted, giving mis read priviledges
# of cal_backup so that we are able to restore the NVT/RF Backup/Golden_Copy without
# reseting the device
case ${BOARD_CONFIG} in
        (factory_mfi*)
                ADD_USER_ACL mis rw /dev/emmc/uda0
                ;;
        (*)
                ADD_USER_ACL mis r /dev/emmc/uda0
                ;;
esac

#IO_SERVICE
WAITFOR_ACL "-m g:io_service:rw" /dev/npa;

#mode_reset
WAITFOR_ACL "-m g:mode_reset:rw" /dev/mis;
WAITFOR_ACL "-m g:mode_reset:rw" /dev/diag;

ecid=$(PPS_VALUE "/pps/system/nvram/deviceinfo" 'ECID')

# Only if args are populated
if [ -n "${VAR_RIM_DIAG_RM_ARGS}" ]; then
	## Only let this option be enabled if it's a verizon (538)/sprint (544) device
	if (( ${ecid} != 538 && ${ecid} != 544 )); then
		Info "Not Verizon nor Sprint Device, disabling VAR_RIM_DIAG_RM_ARGS option"
		VAR_RIM_DIAG_RM_ARGS=""
	fi
fi
CMN_ON -d ${BASEFS}/bin/rim_diag_rm -U 206:206,1000 ${VAR_RIM_DIAG_RM_ARGS}
#
# The following change (adding io-pkt as a user with rights to rw /dev/mis) is temporary.
# It is being added as a way of debugging a problem where cellular datapath gets stuck and
# for debugging purposes we need a ssr. The following change will temporarily
# allow dev-np-ms driver to trigger an ssr.
# JIRA to implement this temporary change is: JI:581485.
# JIRA tracking the removal of this code (gating 10.3) is: JI:629411.
# Please contact oka@blackberry (810-13323) for details.
#
WAITFOR_ACL "-m g:mode_reset:rw,g:ssr_policy_mgr:rw,u:mis:rw,u:rrm:rw,u:io-pkt:rw,u:media:rw" /dev/mis
WAITFOR_ACL "-m g:mis:rw,g:modemcond:rw" /dev/qmux
if [ -n "${VAR_QCOMLOAD_BINARY}" ]; then
        ${VAR_QCOMLOAD_BINARY} -s restrict -f ${VAR_QCOMLOAD_CONFIG}
fi
