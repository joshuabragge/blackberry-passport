#!/bin/sh
################################################################################
# BB10 System Startup
################################################################################
# VERSION: 1.0
# This image is subject to the terms and conditions outlined in the BlackBerry SDK License Agreement.
################################################################################


#*******************************************************************************
#  Startup Profiles, Runlevels, and Services
#*******************************************************************************

STARTUP_PROFILES="default:0:True:False kernel:4:False:False backup:1:True:True"
STARTUP_PROFILE_0_RUNLEVELS="0 1 2 final"
STARTUP_PROFILE_0_RUNLEVEL_0="bootinfo sdreader filesystem pathtrust logging rimbootupdate pps inprodflagcheck screen powerbrain mtouch bootprogress buttons bbauthengine perimeter authman rtc nfca modem activator hwinit wcncore battery dumper hid sdkexpire drmclock coreservices accounts barops perimeterappupdate acoustic pty dtminit secconfmgr net certmgr pim vpn wpa devicepublisher usbmgr rimusb bslauncher factorydebug hwinit2 mediadetection mplog resarb"
STARTUP_PROFILE_0_RUNLEVEL_1="hwinfopps carriermgr vibctl audio keypad keyboardimf input impostor analyticd audiovoice audiomirrorlink audioman radio chat vvm sysvideo mmrenderer mmrendererinternal splashshutdown launcher pimpost simtoolkit bslauncherterminate invokeproxy geolocation sensorservices camera"
STARTUP_PROFILE_0_RUNLEVEL_2="homescreen crypto bbio bbidd mdnsd ippp httpproxy bluetooth fm nowplaying soundplayerd nfc bp2p notifications localization pnsagent atparser imagefs mmsynclite cfsd iopktdroproot sensorbot android tethering tools ebm ema discoveryd dms standbymon timesync appconfig radioterminate context racd menu drp clearclipboards ramdump quip dashboard callmone911 nfcterminate wfdmgr"
STARTUP_PROFILE_0_RUNLEVEL_final="sanitymonitor final blupdater deprecatedhw"
STARTUP_PROFILE_0_MIGRATE_activator="pathtrust"
STARTUP_PROFILE_0_MIGRATE_certmgr="modem certmgr radio"
STARTUP_PROFILE_0_MIGRATE_domainsunlocked="filesystem modem accounts perimeterappupdate pim vpn wpa radio chat mmsynclite final"
STARTUP_PROFILE_0_MIGRATE_filesystem="filesystem pps modem activator dtminit certmgr wpa usbmgr bslauncher carriermgr radio sensorservices atparser ema racd"
STARTUP_PROFILE_0_MIGRATE_hmi="modem radio"
STARTUP_PROFILE_0_MIGRATE_pps="pps modem coreservices usbmgr bslauncher input radio mmrenderer launcher soundplayerd notifications pnsagent cfsd ema appconfig racd"
STARTUP_PROFILE_4_RUNLEVELS="0"
STARTUP_PROFILE_4_RUNLEVEL_0="filesystem pps inprodflagcheck battery dumper pty net usbmgr rimusb"
STARTUP_PROFILE_4_MIGRATE_domainsunlocked="filesystem"
STARTUP_PROFILE_4_MIGRATE_filesystem="filesystem pps usbmgr"
STARTUP_PROFILE_4_MIGRATE_pps="pps usbmgr"
STARTUP_PROFILE_1_RUNLEVELS="0"
STARTUP_PROFILE_1_RUNLEVEL_0="bootinfo sdreader filesystem pathtrust logging pps inprodflagcheck bbauthengine perimeter authman rtc modem activator battery dumper hid drmclock coreservices accounts perimeterappupdate acoustic audio pty dtminit net certmgr wpa devicepublisher usbmgr rimusb resarb hwinfopps crypto bbio bbidd radio pim pimpost setupbackupmode imagefs ema timesync mmsynclite final"
STARTUP_PROFILE_1_MIGRATE_activator="pathtrust"
STARTUP_PROFILE_1_MIGRATE_certmgr="modem certmgr radio"
STARTUP_PROFILE_1_MIGRATE_domainsunlocked="filesystem modem accounts perimeterappupdate wpa radio pim mmsynclite final"
STARTUP_PROFILE_1_MIGRATE_filesystem="filesystem pps modem activator dtminit certmgr wpa usbmgr radio ema"
STARTUP_PROFILE_1_MIGRATE_hmi="modem radio"
STARTUP_PROFILE_1_MIGRATE_pps="pps modem coreservices usbmgr radio ema"

#*******************************************************************************
#  Global Startup Variables
#*******************************************************************************

STARTUP_VARIABLES ()
{
	BASE_SEED="${BASEFS}/seed/rootfs"
	BMETRICS_SRV="/sys/csm/bootmetrics.sys/cmd"
	BOOTMODE="normal"
	DEFAULT_ACCOUNT="/accounts/1000"
	ENABLE_BMETRICS=$(
		if [ -e "${BMETRICS_SRV}" ]; then
			echo "true"
		else
			echo ""
		fi
	)
	FACTORY_MODE="0"
	INPRODUCTION_FLAG="0"
	IS_INSECUREDEVICE=$(
		IS_INSECURE_DEVICE
	)
	MEDIA_DIR="${DEFAULT_ACCOUNT}/shared"
	OS_RW_VERSION=""
	OS_VERSION=$(
		if [ -e "${BASEFS}/etc/os.version" ]; then
			cat ${BASEFS}/etc/os.version
		else
			echo "1.0.0.0"
		fi
	)
	PPSDIR="/pps"
	PPSPDIR="/var/pps"
	RADIO_RW_VERSION=""
	RADIO_VERSION=$(
		if [ -e "${RADIOFS}/etc/radio.version" ]; then
			cat ${RADIOFS}/etc/radio.version
		else
			echo "1.0.0.0"
		fi
	)
	RESTART_PROCESS_OPTIONS="-t 3600 -l 10"
	RUNLEVEL_FILE="/dev/shmem/runlevel"
	VAR_DEVICE_HEIGHT=$(
		case "${PLATFORM_LOWERCASE}" in
			(r069|r070|r086|kingna|kingrow|aristo|astro|anisio|athos|aramis|astrox|jat*|manitoba*|rio*)
				echo "1280"
			;;
			(r044|r084|r085|r085devalphac|newport|newark|khan*|classic*|r092|r093|r094)
				echo "720"
			;;
			(ontario*)
				echo "1920"
			;;
			(parana|tigris|euphrates|mjolnir|devalphax)
				echo "1280"
			;;
			(windermere*)
				echo "1440"
			;;
			(mtp*)
				echo "1024"
			;;
			(*)
				echo "1280"
			;;
		esac
	)
	VAR_DEVICE_WIDTH=$(
		case "${PLATFORM_LOWERCASE}" in
			(r069|r070|r086|kingna|kingrow)
				echo "768"
			;;
			(r044|r084|r085|r085devalphac|newport|newark|khan*|classic*|manitoba*|r092|r093|r094|aristo|astro|anisio|athos|aramis|astrox|jat*|rio*)
				echo "720"
			;;
			(ontario*)
				echo "1080"
			;;
			(parana|tigris|euphrates|mjolnir|devalphax)
				echo "720"
			;;
			(windermere*)
				echo "1440"
			;;
			(mtp*)
				echo "600"
			;;
			(*)
				echo "768"
			;;
		esac
	)
	VAR_DO_CHECK_SANITY=$(
		case "${PLATFORM_PROCESSOR}" in
			(*MSM8974*)
				echo ""
			;;
			(*)
				echo "yes"
			;;
		esac
	)
	VAR_FINAL_SANITY_LEVEL="998"
	VAR_PLAT_APP_LIBC_STRINGS="-e LIBC_STRINGS=krait_neon"
	VAR_QCOMLOAD_BINARY="/proc/boot/qcomload -v"
	VAR_QCOMLOAD_CONFIG="${BASEFS}/etc/system/config/qcomload.txt"
	VAR_QCOMLOAD_MTP=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "1"
			;;
			(*)
				echo ""
			;;
		esac
	)
	VAR_SANITY_CFG_BOOT="-c /proc/boot/sanity_ifs_boot.cfg -c ${BASEFS}/etc/sanity/sanity_os_boot.cfg"
	VAR_SANITY_CFG_FILTER=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8960*|*MSM8930*|*MSM8230*)
					echo "-b msm8960"
				;;
				(*MSM8974*)
					echo "-b msm8974"
				;;
				(*)
		                        echo ""
				;;
			esac
	)

	#*******************************************************************************
	#  Service Global Startup Variables
	#*******************************************************************************
	SERVICE_ANALYTICD_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_ATPARSER_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_BATTERY_DISABLED=$(
		case "${PLATFORM_LOWERCASE}" in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_BBIDD_DISABLED=$(
			case "${PLATFORM_LOWERCASE}" in
				(mtp*)
					echo "yes"
				;;
				(jat)
					if ((${PLATFORM_REV} < 4)); then
						echo "yes"
					else
						echo ""
					fi
				;;
				(*)
					echo ""
				;;
			esac
	)
	SERVICE_BBIO_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_BLUETOOTH_DISABLED=$(
		case "${PLATFORM_LOWERCASE}" in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_BOOTPROGRESS_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_BP2P_DISABLED=$(
			case "${PLATFORM_LOWERCASE}" in
				(mtp*)
					echo "yes"
				;;
				(*)
					echo ""
				;;
			esac
	)
	SERVICE_BSLAUNCHERTERMINATE_DISABLED=$(
		case "${PLATFORM_LOWERCASE}" in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_BSLAUNCHER_DISABLED=$(
		case "${PLATFORM_LOWERCASE}" in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_CALLMONE911_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(r069|r070|r086|kingna|kingrow|r044|r084|r085*|newport|newark|khan*|classic*|manitoba*|rio*)
				echo ""
			;;
			(*)
				echo "yes"
			;;
		esac
	)
	SERVICE_CAMERA_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(jat)
				if ((${PLATFORM_REV} < 5)); then
					echo "yes"
				fi
			;;
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_CERTMGR_DISABLED=$(
		case "${PLATFORM_LOWERCASE}" in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_CFSD_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_CHAT_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_CLEARCLIPBOARDS_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_CONTEXT_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_CRYPTO_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_DASHBOARD_DISABLED=""
	SERVICE_DEPRECATEDHW_DISABLED="yes"
	SERVICE_DISCOVERYD_DISABLED=$(
			case "${PLATFORM_LOWERCASE}" in
				(mtp*)
					echo "yes"
				;;
				(*)
					echo ""
				;;
			esac
	)
	SERVICE_DMS_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_DRP_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_DTMINIT_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_EBM_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_EMA_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_FM_DISABLED=$(
			case "${PLATFORM_LOWERCASE}" in
				(jat*)
					echo ""
				;;
				(*)
					echo "yes"
				;;
			esac
	)
	SERVICE_GEOLOCATION_DISABLED=$(
			case "${PLATFORM_LOWERCASE}" in
				(mtp*)
					echo "yes"
				;;
				(*)
					echo ""
				;;
			esac
	)
	SERVICE_HTTPPROXY_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_HWINFOPPS_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_INPUT_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_INVOKEPROXY_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_IPPP_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_KEYPAD_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(r044 | r084 | r085 | r085devalphac | r092 | r093 | r094 | newport | newark | khan* | classic* | windermere*)
				echo ""
			;;
			(*)
				echo "yes"
			;;
		esac
	)
	SERVICE_LAUNCHER_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_MDNSD_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_MENU_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_MMRENDERERINTERNAL_DISABLED=""
	SERVICE_MMRENDERER_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_MMSYNCLITE_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_MPLOG_DISABLED=$(
		case "${PLATFORM_LOWERCASE}" in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_MTOUCH_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
		        (mtp*)
		                echo "yes"
		        ;;
		        (*)
		                echo ""
		        ;;
		esac
	)
	SERVICE_NFCA_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(jat*|mtp*|manitoba*|rio*)
				echo "yes"
			;;
		esac
	)
	SERVICE_NFC_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(jat*|mtp*|manitoba*|rio*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_NOTIFICATIONS_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_NOWPLAYING_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_PIMPOST_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_PIM_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_PNSAGENT_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_POWERBRAIN_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_RACD_DISABLED=$(
		case "${PLATFORM_LOWERCASE}" in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_RADIOTERMINATE_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_RIMBOOTUPDATE_DISABLED="yes"
	SERVICE_SANITYMONITOR_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_SCREEN_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_SDKEXPIRE_DISABLED="yes"
	SERVICE_SENSORSERVICES_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_SIMTOOLKIT_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_SOUNDPLAYERD_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_STANDBYMON_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_TETHERING_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_TIMESYNC_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_VIBCTL_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_VPN_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_VVM_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	SERVICE_WCNCORE_DISABLED=$(
		case "${PLATFORM_LOWERCASE}" in
			(jat*)
				echo ""
			;;
			(*)
				echo "yes"
			;;
		esac
	)
	SERVICE_WPA_DISABLED=$(
		case ${PLATFORM_LOWERCASE} in
			(mtp*)
				echo "yes"
			;;
			(*)
				echo ""
			;;
		esac
	)
	VAR_DOMAIN_MIGRATION_ERRMSG=""
	VAR_UPD_CARRIER=""
	VAR_WLAN_APPCPU=$(
		case "${PLATFORM_CPU}" in
			(MSM8960)
				echo "-msm8960"
			;;
			(*)
				echo ""
			;;
			esac
	)
	VAR_WLAN_CHIP=$(
		case "${PLATFORM_LOWERCASE}" in
			(r069|r070|kingna)
				echo "ti1273"
			;;
			(r086|kingrow)
				echo "ti1283"
			;;
			(r085|r084|r044|newport|newark|r085devalphac|r092|r093|r094|aristo|anisio|athos|astro|astrox|aramis|khan*|classic*|manitoba*|rio*)
				echo "bcm4334"
			;;
			(windermere*|ontario*|musket*|parana|tigris|euphrates)
				echo "bcm4339"
			;;
			(jat*|kopi*|laredo|americano*|cappuccino)
				echo "RIVA"
			;;
			(*)
				echo ""
			;;
		esac
	)
	VAR_WLAN_DEVFAMILY=$(
		case "${PLATFORM_LOWERCASE}" in
			(jat*|americanoatt|kopi*|laredo)
				echo "nonlteb7"
			;;
			(cappuccino|americanolatam)
				echo "lteb7"
			;;
			(americanovzw)
				echo "verizon"
			;;
			(*)
				echo ""
			;;
		esac
	)
	VAR_WLAN_DEVICE_NAME=$(
		case "${PLATFORM_LOWERCASE}" in
			(r069)
				echo "laguna"
			;;
			(r070)
				echo "lisbon"
			;;
			(r086)
				echo "liverpool"
			;;
			(kingna)
				echo "R127"
			;;
			(kingrow)
				echo "R117"
			;;
			(r044)
				echo "nevada"
			;;
			(r085)
				echo "naples"
			;;
			(r084)
				echo "nashville"
			;;
			(r085devalphac)
				echo "devalphac"
			;;
			(r092)
				echo "rainierNA"
			;;
			(r093)
				echo "rainierROW"
			;;
			(r094)
				echo "rainierHSPA"
			;;
			(kopiemea)
				echo "kopiEMEA"
			;;
			(kopina)
				echo "kopiNA"
			;;
			(americanoatt)
				echo "americanoATT"
			;;
			(americanolatam)
				echo "americanoLATAM"
			;;
			(americanovzw)
				echo "americanoVZW"
			;;
			(newport|newark|aristo|anisio|athos|astro|astrox|aramis|khan*|classic*|jat*|manitoba*|windermere*|ontario*|musket*|parana|tigris|euphrates|cappuccino|laredo|rio*)
				echo "${PLATFORM_LOWERCASE}"
			;;
			(*)
				echo ""
			;;
		esac
	)
	VAR_WLAN_DRV_NAME=$(
		case "${PLATFORM_LOWERCASE}" in
			(r069|r070|r086|king*)
				echo "mcp33"
			;;
			(r085|r084|r044|newport|newark|r085devalphac|r092|r093|r094|aristo|anisio|athos|astro|astrox|aramis|khan*|classic*|manitoba*|windermere*|ontario*|musket*|parana|tigris|euphrates|rio*)
				echo "bcm_dhd"
			;;
			(jat*|kopi*|laredo|americano*|cappuccino)
				echo "qcwlan"
			;;
			(*)
				echo "nowifi"
			;;
		esac
	)
	VAR_WLAN_MHSIF=$(
		case "${PLATFORM_LOWERCASE}" in
			(r069|r070|r086|king*)
				echo "tiw_sap0"
			;;
			(r085|r084|r044|newport|newark|r085devalphac|r092|r093|r094|aristo|anisio|athos|astro|astrox|aramis|khan*|classic*|manitoba*|windermere*|ontario*|musket*|parana|tigris|euphrates|rio*)
				echo "bcm1"
			;;
			(jat*|kopi*|laredo|americano*|cappuccino)
				echo "qca2"
			;;
			(*)
				echo ""
			;;
		esac
	)
	VAR_WLAN_P2PGRPIF=$(
		case "${PLATFORM_LOWERCASE}" in
			(r069|r070|r086|king*)
				echo "tiw_p2pgrp0"
			;;
			(r085|r084|r044|newport|newark|r085devalphac|r092|r093|r094|aristo|anisio|athos|astro|astrox|aramis|khan*|classic*|manitoba*|windermere*|ontario*|musket*|parana|tigris|euphrates|rio*)
				echo "bcm1"
			;;
			(jat*|kopi*|laredo|americano*|cappuccino)
				echo "qca2"
			;;
			(*)
				echo ""
			;;
		esac
	)
	VAR_WLAN_STAIF=$(
		case "${PLATFORM_LOWERCASE}" in
			(r069|r070|r086|king*)
				echo "tiw_sta0"
			;;
			(r085|r084|r044|newport|newark|r085devalphac|r092|r093|r094|aristo|anisio|athos|astro|astrox|aramis|khan*|classic*|manitoba*|windermere*|ontario*|musket*|parana|tigris|euphrates|rio*)
				echo "bcm0"
			;;
			(jat*|kopi*|laredo|americano*|cappuccino)
				echo "qca0"
			;;
			(*)
				echo ""
			;;
		esac
	)

}

#*******************************************************************************
#  Startup Service Functions
#*******************************************************************************

#===============================================================================
#  SERVICE: accounts
#  DESCRIPTION: 
#===============================================================================
SERVICE_accounts_HANDLER_start ()
{
	ADD_GROUP_ACL devuser rx /accounts/1000/appdata

	local CC_VAL=$(PPS_VALUE /pps/system/settings 'lang_countryCode')
	if [ -z "${CC_VAL}" ]; then
		echo "autorun::1" >> "/pps/system/navigator/config"
		rm -rf /accounts/1000/appdata/sys.firstlaunch*
	fi

	Info "Checking artificial disk free limit"
	if [ $(chemod /accounts |grep -c '^.*a */accounts') == "0" ] ; then
		Info "Applying the artifical disk free limit"
		chemod -s:a -R /accounts
		chemod -s:a -R /apps
	else
		Info "Artificial disk free limit already set"
	fi
	if [ $(chemod /accounts/1000/sys |grep -c '^.*a */accounts/1000/sys') != "0" ] ; then
		chemod -c:a -R /accounts/1000/sys
	fi
}
SERVICE_accounts_HANDLER_stop ()
{
	return 0
}
SERVICE_accounts_HANDLER_shutdown ()
{
	return 0
}
SERVICE_accounts_HANDLER_migrate_domainsunlocked ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	Info "Doing accounts migration"
	case "${OS_RW_VERSION}" in
		(10.0.9.*) # FROM 10.0.9.* -> X.X.X
			set -A gid $(ls -nd /accounts/1000/appdata/sys.airservices)
			if (( ${gid[3]} != 133 )); then
				chgrp -R 133 /accounts/1000/appdata/sys.airservices/
			fi
		;;
		(*) #FROM X.X.X -> X.X.X
			if [ ! -d /accounts/1000/shared/vvm ]; then
				mkdir /accounts/1000/vvm
				mkdir /accounts/1000/vvm/contacts
				mkdir /accounts/1000/vvm/events
				mkdir /accounts/1000/vvm/messages
				mkdir /accounts/1000/_startup_data/vvm
				mkdir /accounts/1000/_startup_data/vvm/contacts
				mkdir /accounts/1000/_startup_data/vvm/events
				mkdir /accounts/1000/_startup_data/vvm/messages
				chown -h vvm:visual_voicemail /accounts/1000/vvm
				chown -h vvm:visual_voicemail /accounts/1000/vvm/contacts
				chown -h vvm:visual_voicemail /accounts/1000/vvm/events
				chown -h vvm:visual_voicemail /accounts/1000/vvm/messages
				chown -h vvm:visual_voicemail /accounts/1000/_startup_data/vvm
				chown -h vvm:visual_voicemail /accounts/1000/_startup_data/vvm/contacts
				chown -h vvm:visual_voicemail /accounts/1000/_startup_data/vvm/events
				chown -h vvm:visual_voicemail /accounts/1000/_startup_data/vvm/messages
				chmod 770 /accounts/1000/vvm
				chmod 770 /accounts/1000/vvm/contacts
				chmod 770 /accounts/1000/vvm/events
				chmod 770 /accounts/1000/vvm/messages
				chmod 770 /accounts/1000/_startup_data/vvm
				chmod 770 /accounts/1000/_startup_data/vvm/contacts
				chmod 770 /accounts/1000/_startup_data/vvm/events
				chmod 770 /accounts/1000/_startup_data/vvm/messages
			fi
		;;
	esac
}
SERVICE_accounts_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_accounts_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: acoustic
#  DESCRIPTION: 
#===============================================================================
SERVICE_acoustic_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/sbin/io-acoustic -c "${VAR_ACOUSTIC_CONFIG}" -U "${VAR_ACOUSTIC_CREDENTIALS}"
}
SERVICE_acoustic_HANDLER_stop ()
{
	Terminate io-acoustic
}
SERVICE_acoustic_HANDLER_shutdown ()
{
	return 0
}
SERVICE_acoustic_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_acoustic_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_ACOUSTIC_CONFIG=$(
			case "${PLATFORM_LOWERCASE}" in
				(r069|r070|r086|kingna|kingrow)
					echo "${BASEFS}/etc/acoustic/acoustic_lseries.conf"
				;;
				(r044|r084|r085|r085devalphac|newport|newark)
					echo "${BASEFS}/etc/acoustic/acoustic_nseries.conf"
				;;
				(khan*)
					echo "${BASEFS}/etc/acoustic/acoustic_khan.conf"
				;;
				(classic*)
					echo "${BASEFS}/etc/acoustic/acoustic_classic.conf"
				;;
				(manitoba*)
					echo "${BASEFS}/etc/acoustic/acoustic_manitoba.conf"
				;;
				(rio*)
					echo "${BASEFS}/etc/acoustic/acoustic_rio.conf"
				;;
				(r092|r093|r094)
					echo "${BASEFS}/etc/acoustic/acoustic_rseries.conf"
				;;
				(anisio)
					echo "${BASEFS}/etc/acoustic/acoustic_anisio.conf"
				;;
				(athos)
					echo "${BASEFS}/etc/acoustic/acoustic_athos.conf"
				;;
				(aristo|astro|aramis|astrox)
					echo "${BASEFS}/etc/acoustic/acoustic_aseries.conf"
				;;
				(jat*)
					echo "${BASEFS}/etc/acoustic/acoustic_jat.conf"
				;;
				(ontario*)
					echo "${BASEFS}/etc/acoustic/acoustic_oseries.conf"
				;;
				(windermere4row)
					echo "${BASEFS}/etc/acoustic/acoustic_windermere4row.conf"
				;;
				(windermere*)
					echo "${BASEFS}/etc/acoustic/acoustic_windermere.conf"
				;;
				(*)
					echo "${BASEFS}/etc/acoustic/acoustic_default.conf"
				;;
			esac
		)
		VAR_ACOUSTIC_CREDENTIALS="419:419,80"
	else
		unset VAR_ACOUSTIC_CONFIG
		unset VAR_ACOUSTIC_CREDENTIALS
	fi
}
#===============================================================================
#  SERVICE: activator
#  DESCRIPTION: 
#===============================================================================
SERVICE_activator_HANDLER_start ()
{
	typeset f active cleanup
	[ -d /var/tmp/upd ] || mkdir -p /var/tmp/upd
	chgrp upd /var/tmp/upd
	chmod u=rwx,g=rwxs,o= /var/tmp/upd

	[ -e /etc/id/[0-9][0-9][0-9][0-9]* ] || (touch /etc/id/9999 && chown 88:88 /etc/id/9999)

	if [[ "${BOOTMODE}" == "upgrade" ]]; then
		QBMETRICS_SNAPSHOT SERVICE_activator_upgrade_start
		sud_upgrade
		QBMETRICS_SNAPSHOT SERVICE_activator_upgrade_end
	fi

	sud_start "${VAR_PLAT_APP_LIBC_STRINGS}"

	sud_activate_sysbar zoneinfo
	if [ -z "${SERVICE_CARRIERMGR_DISABLED}" ]; then
		sud_activate_sysbar carrier
	fi
	sud_activate_sysbar $(PPS_VALUE /pps/system/settings 'lang_countryCode')
	sud_activate_sysbar imf.root
	sud_activate_sysbar wallpaper
	sud_activate_sysbar asr

	boot_region; active=$?
	cleanup=$(grep -l 'result::success' /pps/system/installer/upd/deferred/${active}/* 2>/dev/null)
	[ -z "${cleanup}" ] || rm ${cleanup}
}
SERVICE_activator_HANDLER_stop ()
{
	return 0
}
SERVICE_activator_HANDLER_shutdown ()
{
	return 0
}
SERVICE_activator_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	if [ -e /etc/id/gid ] && [ ! -e /etc/id/[0-9][0-9][0-9][0-9]* ]; then
		touch /etc/id/`ls -ln /etc/id/gid | awk '{ print $4 }'`
	fi
}
SERVICE_activator_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_activator_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_MIGRATION_POINT_AFTER="activator"
	else
		unset VAR_MIGRATION_POINT_AFTER
	fi
}
#===============================================================================
#  SERVICE: analyticd
#  DESCRIPTION: 
#===============================================================================
SERVICE_analyticd_HANDLER_start ()
{
	[[ "${BOOTMODE}" == "upgrade" && -e "${VAR_MIGRATE_SCRIPT}" ]] && ${VAR_MIGRATE_SCRIPT} analytics
	CMN_ON -p 8 -u 202:200,1002,1008,1202,1208,413 -d ${BASEFS}/usr/bin/analyticd 1> /dev/null 2>&1
}
SERVICE_analyticd_HANDLER_stop ()
{
	Terminate analyticd
}
SERVICE_analyticd_HANDLER_shutdown ()
{
	return 0
}
SERVICE_analyticd_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_analyticd_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_MIGRATE_SCRIPT="${BASEFS}/scripts/pim_upgrade.sh"
	else
		unset VAR_MIGRATE_SCRIPT
	fi
}
#===============================================================================
#  SERVICE: android
#  DESCRIPTION: 
#===============================================================================
SERVICE_android_HANDLER_start ()
{
	local android_autostart=$(PPS_VALUE /pps/system/installer/status android)
	if [[ "${PERFTUNE_ENABLE_ANDROID_START}" == "yes" ]] || [[ "${android_autostart}" == "true" && "${VAR_ANDROID_BOOTTIME_START}" != "no" ]]; then
		Info "Starting Android runtime."
		WAITFOR "/pps/services/launcher/control" /pps/services/launcher/control
		local android_player=$(ls -d /apps/sys.android* | sed -n '/shell/!s/\/apps\///p')
		print "msg::start_system\ndat::${android_player}\n" >> "/pps/services/launcher/control"
	fi
}
SERVICE_android_HANDLER_stop ()
{
	CMN_ON -d ${BASEFS}/bin/ksh -c "
		. ${BASEFS}/scripts/common.sh
		if [ -e \"/dev/android/\" ]; then
			print \"shrink:-20\" > /dev/android/lowmemorykiller;
			sleep 1;
			Terminate init;
		fi;
	"
}
SERVICE_android_HANDLER_shutdown ()
{
	return 0
}
SERVICE_android_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_android_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_ANDROID_BOOTTIME_START="yes"
	else
		unset VAR_ANDROID_BOOTTIME_START
	fi
}
#===============================================================================
#  SERVICE: appconfig
#  DESCRIPTION: 
#===============================================================================
SERVICE_appconfig_HANDLER_start ()
{
	return 0
}
SERVICE_appconfig_HANDLER_stop ()
{
	return 0
}
SERVICE_appconfig_HANDLER_shutdown ()
{
	return 0
}
SERVICE_appconfig_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	attributes="disable_videochat:FORCE"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/system/appconfig/sys.bbm /pps/system/appconfig/sys.bbm "${attributes}"
}
SERVICE_appconfig_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_appconfig_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: atparser
#  DESCRIPTION: 
#===============================================================================
SERVICE_atparser_HANDLER_start ()
{
	ADD_USER_ACL atparser rx /accounts/1000/sysdata \
		/accounts/1000/sysdata/pim \
		/accounts/1000/sysdata/pim/db \
		/accounts/1000/_startup_data/sysdata/pim \
		/accounts/1000/_startup_data/sysdata/pim/db \
		/accounts/1000/shared \
		/accounts/1000/appdata \
		/accounts/1000/_startup_data \
		/accounts/1000/_startup_data/sysdata \
		/accounts/1000/_startup_data/sysdata/text_messaging \
		/var/rimlocp \
		/var/rimlocp/db
	if [ -e /accounts/1000-enterprise/sysdata/pim/db ]; then
		ADD_USER_ACL atparser rx \
			/accounts/1000-enterprise/sysdata \
			/accounts/1000-enterprise/sysdata/pim \
			/accounts/1000-enterprise/sysdata/pim/db
	fi
	Starting "AT Parser"
	CMN_ON -d ${RADIOFS}/bin/atparser ${VAR_ATPARSER_ARGS} > /dev/null 2>&1
}
SERVICE_atparser_HANDLER_stop ()
{
	Terminate atparser
}
SERVICE_atparser_HANDLER_shutdown ()
{
	return 0
}
SERVICE_atparser_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	[ -e "/var/dca/sources/atparser" ] && mv /var/dca/sources/atparser /var/dca/sources/test
}
SERVICE_atparser_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_atparser_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_ATPARSER_ARGS="-U 456:31,119,379 -p 1"
	else
		unset VAR_ATPARSER_ARGS
	fi
}
#===============================================================================
#  SERVICE: audio
#  DESCRIPTION: 
#===============================================================================
SERVICE_audio_HANDLER_start ()
{
	if [ -z "${VAR_AUDIO_DLL_ARGUMENT}" ]; then
		Error "No audio argument specified"
		return 1
	fi
	ADD_GROUP_ACL media rw ${VAR_AUDIO_COMMON_ACL} ${VAR_AUDIO_PRODUCT_ACL}
	${BASEFS}/sbin/io-audio -U media,120,300,302,419,1000,1200,113 ${VAR_AUDIO_BUFFER_ARGUMENT} -d ${VAR_AUDIO_DLL_ARGUMENT} ${VAR_AUDIO_FACTORY_MODE} ${VAR_AUDIO_OTHER_ARGUMENT}
}
SERVICE_audio_HANDLER_stop ()
{
	Terminate io-audio
}
SERVICE_audio_HANDLER_shutdown ()
{
	return 0
}
SERVICE_audio_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_audio_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_AUDIO_BUFFER_ARGUMENT="-o enable_buffering"
		VAR_AUDIO_COMMON_ACL="/dev/io-acoustic/*"
		VAR_AUDIO_DLL_ARGUMENT=$(
		case "${PLATFORM_PROCESSOR}" in
			(*MSM8960*|*MSM8930*|*MSM8230*)
				echo "msm"
			;;
			(*MSM8974*)
				echo "msm-8974"
			;;
			(*)
				echo "msm"
			;;
		esac
		)
		VAR_AUDIO_FACTORY_MODE=""
		VAR_AUDIO_OTHER_ARGUMENT="aif=0,secure_capture"
		VAR_AUDIO_PRODUCT_ACL="/dev/gpio /dev/pmic /dev/i2c9 /dev/npa"
	else
		unset VAR_AUDIO_BUFFER_ARGUMENT
		unset VAR_AUDIO_COMMON_ACL
		unset VAR_AUDIO_DLL_ARGUMENT
		unset VAR_AUDIO_FACTORY_MODE
		unset VAR_AUDIO_OTHER_ARGUMENT
		unset VAR_AUDIO_PRODUCT_ACL
	fi
}
#===============================================================================
#  SERVICE: audioman
#  DESCRIPTION: 
#===============================================================================
SERVICE_audioman_HANDLER_start ()
{
	[ -n "${VAR_AUDIOMAN_WAIT_C0D0}" ] && WAITFOR "mixerC0D0" /dev/snd/mixerC0D0 15
	[ -n "${VAR_AUDIOMAN_WAIT_C1D0}" ] && WAITFOR "mixerC1D0" /dev/snd/mixerC1D0 15
	[ -n "${VAR_AUDIOMAN_WAIT_C2D0}" ] && WAITFOR "mixerC2D0" /dev/snd/mixerC2D0 15
	CMN_ON -d audioman -U media,120,300,302,1000,1200 ${VAR_AUDIOMAN_ARGUMENTS}
}
SERVICE_audioman_HANDLER_stop ()
{
	Terminate audioman
}
SERVICE_audioman_HANDLER_shutdown ()
{
	return 0
}
SERVICE_audioman_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_audioman_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_AUDIOMAN_ARGUMENTS="-r 1 -m 1"
		VAR_AUDIOMAN_WAIT_C0D0="yes"
		VAR_AUDIOMAN_WAIT_C1D0="yes"
		VAR_AUDIOMAN_WAIT_C2D0="yes"
	else
		unset VAR_AUDIOMAN_ARGUMENTS
		unset VAR_AUDIOMAN_WAIT_C0D0
		unset VAR_AUDIOMAN_WAIT_C1D0
		unset VAR_AUDIOMAN_WAIT_C2D0
	fi
}
#===============================================================================
#  SERVICE: audiomirrorlink
#  DESCRIPTION: 
#===============================================================================
SERVICE_audiomirrorlink_HANDLER_start ()
{
	WAITFOR "pcmPreferredp" /dev/snd/pcmPreferredp 15
	WAITFOR "pcmPreferredc" /dev/snd/pcmPreferredc 15
	${BASEFS}/sbin/io-audio -U media,120,300,302,419,1000,1200,113 -d resmgr-mirrorlink
}
SERVICE_audiomirrorlink_HANDLER_stop ()
{
	Terminate io-audio
}
SERVICE_audiomirrorlink_HANDLER_shutdown ()
{
	return 0
}
SERVICE_audiomirrorlink_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_audiomirrorlink_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: audiovoice
#  DESCRIPTION: 
#===============================================================================
SERVICE_audiovoice_HANDLER_start ()
{
	WAITFOR "pcmPreferredp" /dev/snd/pcmPreferredp 15
	WAITFOR "pcmPreferredc" /dev/snd/pcmPreferredc 15
	${BASEFS}/sbin/io-audio -U media,120,300,302,419,1000,1200,113 -d acoustic
}
SERVICE_audiovoice_HANDLER_stop ()
{
	Terminate io-audio
}
SERVICE_audiovoice_HANDLER_shutdown ()
{
	return 0
}
SERVICE_audiovoice_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_audiovoice_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: authman
#  DESCRIPTION: 
#===============================================================================
SERVICE_authman_HANDLER_start ()
{
	local security_mode_arg=""
	if [ "${IS_INSECUREDEVICE}" == "true" ] || [ "${VAR_FORCE_AUTHMAN_INSECURE_MODE}" == "yes" ]; then
		security_mode_arg="-i"
	fi
	${BASEFS}/sbin/authman -U 505 ${security_mode_arg}
	WAITFOR "authman" "/dev/authman" 10
}
SERVICE_authman_HANDLER_stop ()
{
	Terminate authman
}
SERVICE_authman_HANDLER_shutdown ()
{
	return 0
}
SERVICE_authman_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_authman_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_FORCE_AUTHMAN_INSECURE_MODE=""
	else
		unset VAR_FORCE_AUTHMAN_INSECURE_MODE
	fi
}
#===============================================================================
#  SERVICE: barops
#  DESCRIPTION: 
#===============================================================================
SERVICE_barops_HANDLER_start ()
{
        CMN_ON -d -e VAR_UNINSTALL_COMPASS_APP="${VAR_UNINSTALL_COMPASS_APP}" -e VAR_UNINSTALL_SLACKER_APP="${VAR_UNINSTALL_SLACKER_APP}" -e OS_VERSION="${OS_VERSION}" -e OS_RW_VERSION="${OS_RW_VERSION}" -e INPRODUCTION_FLAG="${INPRODUCTION_FLAG}" ${BASEFS}/scripts/barops.sh
}
SERVICE_barops_HANDLER_stop ()
{
	return 0
}
SERVICE_barops_HANDLER_shutdown ()
{
	return 0
}
SERVICE_barops_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_barops_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_UNINSTALL_COMPASS_APP=$(
			case "${PLATFORM_LOWERCASE}" in
				(jat*|manitoba*|rio*)
					echo "yes"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_UNINSTALL_SLACKER_APP=""
	else
		unset VAR_UNINSTALL_COMPASS_APP
		unset VAR_UNINSTALL_SLACKER_APP
	fi
}
#===============================================================================
#  SERVICE: battery
#  DESCRIPTION: 
#===============================================================================
SERVICE_battery_HANDLER_start ()
{
	if [[ -n "${VAR_BATTERY_MONITOR_ARGS}" ]]; then
		VAR_BATTERY_ARGS=${VAR_BATTERY_MONITOR_ARGS}
	fi

	${VAR_BATTERY_LAUNCH_CMND} ${VAR_BATTERY_BINARY} ${VAR_BATTERY_ARGS}
}
SERVICE_battery_HANDLER_stop ()
{
	return 0
}
SERVICE_battery_HANDLER_shutdown ()
{
	return 0
}
SERVICE_battery_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_battery_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_BATTERY_ARGS=""
		VAR_BATTERY_BINARY=$(
		case "${PLATFORM_PROCESSOR}" in
			(*MSM8960*|*MSM8930*|*MSM8230*)
				case "${PLATFORM_LOWERCASE}" in
					(r092 | r093 | r094 | aristo | astro | anisio | athos | aramis | astrox | jat* | classic* | manitoba* | rio*)
						echo "${BASEFS}/bin/battery_monitor"
					;;
					(*)
						echo "${BASEFS}/sbin/battmgr"
					;;
				esac
			;;
			(*MSM8974*)
				echo "${BASEFS}/bin/battery_monitor"
			;;
			(*)
				echo "${BASEFS}/sbin/battmgr"
			;;
		esac
		)
		VAR_BATTERY_LAUNCH_CMND="qon -d -p 12"
		VAR_BATTERY_MONITOR_ARGS=$(
		case "${PLATFORM_PROCESSOR}" in
			(*MSM8960*|*MSM8930*|*MSM8230*)
				case "${PLATFORM_LOWERCASE}" in
					(r092 | r093 | r094 | aristo | astro | anisio | athos | aramis | astrox | jat* | classic* | manitoba* | rio*)
						echo "-c 40 60"
					;;
					(*)
						echo ""
					;;
				esac
			;;
			(*MSM8974*)
				echo "-c 40 60"
			;;
			(*)
				echo ""
			;;
		esac
		)
	else
		unset VAR_BATTERY_ARGS
		unset VAR_BATTERY_BINARY
		unset VAR_BATTERY_LAUNCH_CMND
		unset VAR_BATTERY_MONITOR_ARGS
	fi
}
#===============================================================================
#  SERVICE: bbauthengine
#  DESCRIPTION: 
#===============================================================================
SERVICE_bbauthengine_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/sbin/bbauthengine -U 216:216,1005,1205
}
SERVICE_bbauthengine_HANDLER_stop ()
{
	Terminate bbauthengine
}
SERVICE_bbauthengine_HANDLER_shutdown ()
{
	return 0
}
SERVICE_bbauthengine_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_bbauthengine_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: bbidd
#  DESCRIPTION: 
#===============================================================================
SERVICE_bbidd_HANDLER_start ()
{
	if [ -d "/dev/rpmb" ]; then
		[ -f "/dev/rpmb/BBID_BDEK" ] || touch "/dev/rpmb/BBID_BDEK"
		chown bbid:bbid /dev/rpmb/BBID_BDEK
		chmod 600 /dev/rpmb/BBID_BDEK
	fi
	${BASEFS}/bin/bbidd
}
SERVICE_bbidd_HANDLER_stop ()
{
		Terminate bbidd
}
SERVICE_bbidd_HANDLER_shutdown ()
{
	return 0
}
SERVICE_bbidd_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_bbidd_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: bbio
#  DESCRIPTION: 
#===============================================================================
SERVICE_bbio_HANDLER_start ()
{
	ADD_GROUP_ACL bbio r /dev/rpmb/BSIS_AUTHKEY
	WAITFOR "/pps/services/cryptoservice/control" /pps/services/cryptoservice/control 10
	ADD_GROUP_ACL bbio rw /pps/services/cryptoservice/control
	CMN_ON -d ${BASEFS}/sbin/io-bb -U 320:320,321,48,750,751,765
}
SERVICE_bbio_HANDLER_stop ()
{
	Terminate io-bb
}
SERVICE_bbio_HANDLER_shutdown ()
{
	return 0
}
SERVICE_bbio_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_bbio_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: bluetooth
#  DESCRIPTION: 
#===============================================================================
SERVICE_bluetooth_HANDLER_start ()
{
	CMN_ON -d ${VAR_BLUETOOTH_DEVC_BINARY} ${VAR_BLUETOOTH_DEVC_UGID} ${VAR_BLUETOOTH_DEVC_SUPP_ARGS} ${VAR_BLUETOOTH_DEVC_COMMON_ARGS}
	WAITFOR "${VAR_BLUETOOTH_DEVC_LOCATION}" ${VAR_BLUETOOTH_DEVC_LOCATION}
	if [ -e "${VAR_BLUETOOTH_DEVC_LOCATION}" ]; then
		chown 512:300 ${VAR_BLUETOOTH_DEVC_LOCATION}
		chmod 0660 ${VAR_BLUETOOTH_DEVC_LOCATION}
	fi
	if [ -e "/dev/sergps1" ]; then
		chown 512:300 /dev/sergps1
		chmod 0660 /dev/sergps1
	fi
	if [ -e "/dev/serfm1" ]; then
		chown 512:300 /dev/serfm1
		chmod 0660 /dev/serfm1
	fi

	WAITFOR_ACL "-m u:io-bluetooth:rw" /dev/tap 10
	ADD_USER_ACL io-bluetooth rx /accounts/1000/pimdata /accounts/1000/pimdata/contacts /accounts/1000/_startup_data/pimdata /accounts/1000/_startup_data/pimdata/contacts /accounts/1000/_startup_data/pimdata/contacts/sys.pim.contacts

	CMN_ON -d ${BASEFS}/sbin/io-bluetooth -U 512:300,301,1001,1201 -c ${VAR_BLUETOOTH_CONFIG}
	WAITFOR "/dev/io-bluetooth/btmgr" /dev/io-bluetooth/btmgr 10

	if [ "${VAR_BLUETOOTH_PPSBTMEDIA_ENABLED}" == "yes" ]; then
		ADD_USER_ACL blueman x /accounts/1000/_startup_data/sysdata
		ADD_USER_ACL blueman rwx /accounts/1000/_startup_data/sysdata/text_messaging
		ADD_USER_ACL blueman rx /accounts/1000/pimdata /accounts/1000/pimdata/messages /accounts/1000/pimdata/contacts /accounts/1000/_startup_data/pimdata /accounts/1000/_startup_data/pimdata/messages /accounts/1000/_startup_data/pimdata/contacts /accounts/1000/_startup_data/pimdata/contacts/sys.pim.contacts /accounts/1000/_startup_data/pimdata/contacts/sys.pim.contacts-settings

		CMN_ON -d ${BASEFS}/usr/sbin/blueman -U 514:300,301,0,1000,1001,1201,1005,1205,360,427
		CMN_ON -d ${BASEFS}/usr/sbin/bluegatt -U 513:301,300,200 -S ANS,LNS,LLS,IAS,TPS,CTS,NDCS,BAS,DIS
	fi
}
SERVICE_bluetooth_HANDLER_stop ()
{
	Terminate bluegatt
	Terminate blueman
	Terminate io-bluetooth 10
	Terminate ${VAR_BLUETOOTH_DEVC_BINARY}
}
SERVICE_bluetooth_HANDLER_shutdown ()
{
	Terminate bluegatt
	Terminate blueman
	Terminate io-bluetooth 10
	Terminate ${VAR_BLUETOOTH_DEVC_BINARY}
}
SERVICE_bluetooth_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_bluetooth_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_BLUETOOTH_CONFIG=$(
			case "${PLATFORM_LOWERCASE}" in
				(r086|r070|r069|king*)
					echo "${BASEFS}/etc/system/config/bluetooth-phone-qc.conf"
				;;
				(jat*)
					echo "${BASEFS}/etc/system/config/bluetooth-phone-qc-wcn.conf"
				;;
				(*)
					echo "${BASEFS}/etc/system/config/bluetooth-phone-qc-bcm.conf"
				;;
			esac
		)
		VAR_BLUETOOTH_DEVC_BINARY=$(
			case "${PLATFORM_LOWERCASE}" in
				(jat*)
					echo "${BASEFS}/bin/BtTransportDevice"
				;;
				(*)
					echo "${BASEFS}/sbin/devc-uartdm_hci-winbt"
				;;
			esac
		)
		VAR_BLUETOOTH_DEVC_COMMON_ARGS=$(
			local VAR_BLUETOOTH_DEVC_COMMON_ARGS="-u 2 -b115200 0x16540000,188"
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8960*|*MSM8930*|*MSM8230*)
					case "${PLATFORM_LOWERCASE}" in
						(r044|r085|khan*)
							if ((${PLATFORM_REV} < 5)); then
								VAR_BLUETOOTH_DEVC_COMMON_ARGS=""
							fi
						;;
						(r084)
							if ((${PLATFORM_REV} < 1)); then
								VAR_BLUETOOTH_DEVC_COMMON_ARGS=""
							fi
						;;
						(astro)
							if ((${PLATFORM_REV} < 3)); then
								VAR_BLUETOOTH_DEVC_COMMON_ARGS=""
							fi
						;;
						(jat*)
							VAR_BLUETOOTH_DEVC_COMMON_ARGS=""
						;;
						(*)
						;;
					esac
				;;
				(*MSM8974*)
					VAR_BLUETOOTH_DEVC_COMMON_ARGS="-u 2 -l bcm -b115200 0xf995d000,145"
				;;
				(*)
				;;
			esac
			echo ${VAR_BLUETOOTH_DEVC_COMMON_ARGS}
		)
		VAR_BLUETOOTH_DEVC_LOCATION=$(
			case "${PLATFORM_LOWERCASE}" in
				(jat*)
					echo "/dev/serbt1"
				;;
				(*)
					echo "/dev/ser2"
				;;
			esac
		)
		VAR_BLUETOOTH_DEVC_SUPP_ARGS=$(
			local BLUETOOTH_LIB_PATH="${BASEFS}/lib/firmware/bluetooth"
			case "${PLATFORM_LOWERCASE}" in
				(r086)
					echo "-n ${BLUETOOTH_LIB_PATH}/TI_WL1287_R086_Liverpool.bts"
				;;
				(r070)
					echo "-n ${BLUETOOTH_LIB_PATH}/TI_WL1273_R070_Lisbon.bts"
				;;
				(r069)
					echo "-n ${BLUETOOTH_LIB_PATH}/TI_WL1273_R069_Laguna.bts"
				;;
				(kingrow)
					echo "-n ${BLUETOOTH_LIB_PATH}/TI_WL1287_R117_KingROW.bts"
				;;
				(kingna)
					echo "-n ${BLUETOOTH_LIB_PATH}/TI_WL1273_R127_KingNA.bts"
				;;
				(newark|newport|classic*|r044|r084|r085*|khan*|manitoba*)
					echo "-l bcm -n ${BLUETOOTH_LIB_PATH}/BCM_BCM4334_R044_Nevada.hcd"
				;;
				(r092|r093|r094|aristo|anisio|athos|aramis|astro*|rio*)
					echo "-l bcm -n ${BLUETOOTH_LIB_PATH}/BCM_BCM4334_R092_Rainier.hcd"
				;;
				(parana|mjolnir)
					echo "-n ${BLUETOOTH_LIB_PATH}/BCM_BCM4335_Parana.hcd"
				;;
				(tigris | euphrates | devalphax)
					echo "-n ${BLUETOOTH_LIB_PATH}/BCM_BCM4339_Tigris.hcd"
				;;
				(ontario*)
					echo "-n ${BLUETOOTH_LIB_PATH}/BCM_BCM4339_Ontario.hcd"
				;;
				(windermere*)
					echo "-n ${BLUETOOTH_LIB_PATH}/BCM_BCM4339_Windermere.hcd"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_BLUETOOTH_DEVC_UGID="-U 510:300"
		VAR_BLUETOOTH_PPSBTMEDIA_ENABLED="yes"
	else
		unset VAR_BLUETOOTH_CONFIG
		unset VAR_BLUETOOTH_DEVC_BINARY
		unset VAR_BLUETOOTH_DEVC_COMMON_ARGS
		unset VAR_BLUETOOTH_DEVC_LOCATION
		unset VAR_BLUETOOTH_DEVC_SUPP_ARGS
		unset VAR_BLUETOOTH_DEVC_UGID
		unset VAR_BLUETOOTH_PPSBTMEDIA_ENABLED
	fi
}
#===============================================================================
#  SERVICE: blupdater
#  DESCRIPTION: 
#===============================================================================
SERVICE_blupdater_HANDLER_start ()
{
	${BASEFS}/sbin/blupdater update ${BASEFS}/etc/system/config/default.blu
}
SERVICE_blupdater_HANDLER_stop ()
{
	return 0
}
SERVICE_blupdater_HANDLER_shutdown ()
{
	return 0
}
SERVICE_blupdater_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_blupdater_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: bootinfo
#  DESCRIPTION: 
#===============================================================================
SERVICE_bootinfo_HANDLER_start ()
{
	while IFS=: read KEY VALUE
	do
		case ${KEY} in
		Build*ID*)
			svnrev=${VALUE}
		;;
		Build*Branch*)
			svnbranch=${VALUE}
		;;
		esac
	done < "${BASEFS}/svnrev"

	Print
	Print "==============================================="
	Print "PLATFORM:${PLATFORM}"
	Print "PLATFORM_LOWERCASE:${PLATFORM_LOWERCASE}"
	Print "PLATFORM_FAMILY:${PLATFORM_FAMILY}"
	Print "PLATFORM_FAMILY_LC:${PLATFORM_FAMILY_LC}"
	Print "PLATFORM_REV:${PLATFORM_REV}"
	Print "VARIANT:${BOARD_CONFIG}"
	Print "OSVERSION:${OS_VERSION}"
	Print "SVNREV:${svnrev}"
	Print "BRANCH:${svnbranch}"
	Print "==============================================="
	Print
	Print "INFORMATIONAL: "
	Print "This image is subject to the terms and conditions outlined in the BlackBerry"
	Print "SDK License Agreement."
	Print

	echo "SWINFO: ${PLATFORM_LOWERCASE}.${BOARD_CONFIG}-${OS_VERSION}-${svnrev}" > /dev/console
}
SERVICE_bootinfo_HANDLER_stop ()
{
	return 0
}
SERVICE_bootinfo_HANDLER_shutdown ()
{
	return 0
}
SERVICE_bootinfo_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_bootinfo_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: bootprogress
#  DESCRIPTION: 
#===============================================================================
SERVICE_bootprogress_HANDLER_start ()
{
	if [ -z "${VAR_BOOT_PROGRESS_BINARY}" ]; then
		Error "No boot progress binary specified"
		return
	fi

	if [ -z "${VAR_BOOT_PROGRESS_CONFIG}" ]; then
		Error "No boot progress configuration file specified"
		return
	fi

	if [ -n "${SERVICE_BOOTPROGRESS_CUSTOM_SPLASH_IMAGE}" ]; then
		ln -sPf "${SERVICE_BOOTPROGRESS_CUSTOM_SPLASH_IMAGE}" /usr/share/splash/BB_splash.png
	fi

	CMN_ON -d ${VAR_PLAT_APP_LIBC_STRINGS} ${VAR_BOOT_PROGRESS_ON_ARGS} ${VAR_BOOT_PROGRESS_BINARY} -configFile=${VAR_BOOT_PROGRESS_CONFIG} -U 234:234,101

	if [ "${INPRODUCTION_FLAG}" == "1" ]; then
		WAITFOR "led control" /pps/services/led/control 10
		echo "blue::on" >> /pps/services/led/control

		local MAX_WAIT_LOOPS=10
		while [ ${MAX_WAIT_LOOPS} -ge 0 ]; do
			local BLUE_STATUS=$(PPS_VALUE /pps/services/led/status 'blue')
			if [ "${BLUE_STATUS}" == "on" ]; then
				Info "Blue LED is turned on by inproduction flag"
				break
			else
				Info "Blue LED (status:${BLUE_STATUS}) is not on. Turn on again"
				echo "blue::on" >> /pps/services/led/control
				sleep 1
			fi
			MAX_WAIT_LOOPS=$((MAX_WAIT_LOOPS-1))
		done
	fi

	WAITFOR "bootsplash" /dev/bootsplash 2
	echo '{"command":"squircle","data":"1"}' >> /dev/bootsplash

	if [[ "${BOOTMODE}" == "upgrade" ]]; then
		echo '{"command":"alternatetext","data":"5"}' >> /dev/bootsplash
	fi
}
SERVICE_bootprogress_HANDLER_stop ()
{
	Terminate ${VAR_BOOT_PROGRESS_BINARY}
}
SERVICE_bootprogress_HANDLER_shutdown ()
{
	return 0
}
SERVICE_bootprogress_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_bootprogress_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		SERVICE_BOOTPROGRESS_CUSTOM_SPLASH_IMAGE=$(
			case "${PLATFORM_LOWERCASE}" in
				(classic*)
					echo "${BASEFS}/usr/share/splash/BB_splash_classic.png"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_BOOT_PROGRESS_BINARY="${BASEFS}/usr/bin/bb10_boot"
		VAR_BOOT_PROGRESS_CONFIG="${BASEFS}/etc/system/config/bb10_boot.conf"
		VAR_BOOT_PROGRESS_ON_ARGS="-p 25"
	else
		unset SERVICE_BOOTPROGRESS_CUSTOM_SPLASH_IMAGE
		unset VAR_BOOT_PROGRESS_BINARY
		unset VAR_BOOT_PROGRESS_CONFIG
		unset VAR_BOOT_PROGRESS_ON_ARGS
	fi
}
#===============================================================================
#  SERVICE: bp2p
#  DESCRIPTION: 
#===============================================================================
SERVICE_bp2p_HANDLER_start ()
{
	if [ -z "${SERVICE_BBIDD_DISABLED}" ]; then
		WAITFOR "/pps/services/bbid/control" /pps/services/bbid/control 10
		WAITFOR "/pps/services/bbid/status"  /pps/services/bbid/status 10
	fi
	CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/bin/TrustManager -U370:365,427,1005
	CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/bin/TunnelManager -U371:365,300,427
	CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/bin/dnsp2p -U372:365,427,1005
}
SERVICE_bp2p_HANDLER_stop ()
{
	Terminate dnsp2p
	Terminate TunnelManager
	Terminate TrustManager
}
SERVICE_bp2p_HANDLER_shutdown ()
{
	return 0
}
SERVICE_bp2p_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_bp2p_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: bslauncher
#  DESCRIPTION: 
#===============================================================================
SERVICE_bslauncher_HANDLER_start ()
{
	local logdir="/var/log/bslauncher"
	local cfgfile="/etc/bslauncher.cfg"
	CMN_LINK -Pfs /pps/services /enterprise/pps/services
	WAITFOR "authman" "/dev/authman" 10
	CMN_ON -d -p 12 ${BASEFS}/usr/sbin/bslauncher -d /services -c ${cfgfile} -l ${logdir}/log.txt
}
SERVICE_bslauncher_HANDLER_stop ()
{
	Terminate bslauncher
}
SERVICE_bslauncher_HANDLER_shutdown ()
{
	return 0
}
SERVICE_bslauncher_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	[ -d "/pps/services/phone/private/lines" ] && chown phone-service:phone-service /pps/services/phone/private/lines/*
	[ -d "/pps/services/phone/public/lines" ] && chown phone-service:phone-service /pps/services/phone/public/lines/*

	cmp_version "10.2.0.924" "${OS_RW_VERSION}"
	local os_rw_v="$?"
	cmp_version "${OS_VERSION}" "${OS_RW_VERSION}"
	local os_v="$?"
	if (( os_rw_v == 1 && os_v == 1 )); then
		Info "Migrating /pps/services/phone/app/settings from seed"
		cp -vpf ${BASE_SEED}/var/pps/services/phone/app/settings /pps/services/phone/app/settings
	fi

 	if [ -e "/pps/services/phone/app/smart_calling" ]; then
		Info "Renaming /pps/services/phone/app/smart_calling to /pps/services/phone/app/settings"
		cp -vpf /pps/services/phone/app/smart_calling /pps/services/phone/app/settings
		rm /pps/services/phone/app/smart_calling
	fi

	[ -e "/pps/system/printd/data" ] && rm -f /pps/system/printd/data
	[ -e "/pps/system/printd/status" ] && rm -f /pps/system/printd/status

	[ -d "/pps/services/search/config" ] && rm -fr /pps/services/search/config

	attributes="EnableAboveLock"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/asr/settings /pps/services/asr/settings "${attributes}"

	attributes="cardDriverRegistrations readerDriverRegistrations"
	PPS_MERGE_OBJECT /pps/services/smartcard/settings /pps/services/smartcard/config "${attributes}"

	for attr in ${attributes}; do
		echo "-${attr}" >> /pps/services/smartcard/settings
	done
}
SERVICE_bslauncher_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	[ -d "/var/georeg" ] && chown -hR root:georeg /var/georeg

	${BASEFS}/services/sys.service.search/service.sh "migrate" "filesystem"
}
SERVICE_bslauncher_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_bslauncher_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: bslauncherterminate
#  DESCRIPTION: 
#===============================================================================
SERVICE_bslauncherterminate_HANDLER_start ()
{
	return 0
}
SERVICE_bslauncherterminate_HANDLER_stop ()
{
	Terminate bslauncher
}
SERVICE_bslauncherterminate_HANDLER_shutdown ()
{
	return 0
}
SERVICE_bslauncherterminate_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_bslauncherterminate_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: buttons
#  DESCRIPTION: 
#===============================================================================
SERVICE_buttons_HANDLER_start ()
{
	ADD_USER_ACL buttons rw /pps/services/multimedia/mediacontroller/control

	CMN_ON -d ${BASEFS}/bin/buttons -U buttons,buttons,113 ${VAR_BUTTONS_ARGUMENTS}
}
SERVICE_buttons_HANDLER_stop ()
{
	Terminate buttons
}
SERVICE_buttons_HANDLER_shutdown ()
{
	return 0
}
SERVICE_buttons_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_buttons_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_BUTTONS_ARGUMENTS=$(
		case ${PLATFORM_LOWERCASE} in
		        (rio*)
		                echo "-p -v -h 0"
		        ;;
		        (*)
		                echo "-p -v"
		        ;;
		esac
		)
	else
		unset VAR_BUTTONS_ARGUMENTS
	fi
}
#===============================================================================
#  SERVICE: callmone911
#  DESCRIPTION: 
#===============================================================================
SERVICE_callmone911_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/usr/bin/callmon-e911 -U 338:338
}
SERVICE_callmone911_HANDLER_stop ()
{
	Terminate callmon-e911
}
SERVICE_callmone911_HANDLER_shutdown ()
{
	return 0
}
SERVICE_callmone911_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_callmone911_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: camera
#  DESCRIPTION: 
#===============================================================================
SERVICE_camera_HANDLER_start ()
{
	echo '{"command":"textrenderer", "data":"3"}' >> /dev/bootsplash

	local CAMERA_DIR="${MEDIA_DIR}/camera"
	[ -d ${CAMERA_DIR} ] || mkdir -p ${CAMERA_DIR}
	CMN_ON -d ${VAR_CAMERA_BINARY} -U 521:521,361,816,25 -r ${CAMERA_DIR} -m'BlackBerry' -s ${LOGDIR}/system.info -t ${VAR_CAMERA_TIMEOUT} ${VAR_CAMERA_VERBOSITY}
	CMN_ON -d ${BASEFS}/bin/screencapture -U 521:0,521 -vvvv
}
SERVICE_camera_HANDLER_stop ()
{
	Terminate screencapture
	Terminate ${VAR_CAMERA_BINARY}
}
SERVICE_camera_HANDLER_shutdown ()
{
	return 0
}
SERVICE_camera_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_camera_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_CAMERA_BINARY="${BASEFS}/bin/camera2-qcom"
		VAR_CAMERA_TIMEOUT="360"
		VAR_CAMERA_VERBOSITY="-vvvvvv"
	else
		unset VAR_CAMERA_BINARY
		unset VAR_CAMERA_TIMEOUT
		unset VAR_CAMERA_VERBOSITY
	fi
}
#===============================================================================
#  SERVICE: carriermgr
#  DESCRIPTION: 
#===============================================================================
SERVICE_carriermgr_HANDLER_start ()
{
	if [ -x "${BASEFS}/bin/nvutil" ]; then
		${BASEFS}/bin/nvutil -c read -f /tmp/mep.bin NV_OSSTORE_MepData_NUM >/dev/null
		if [ -e "/tmp/mep.bin" ]; then
			if grep -q "^\[General\]" /tmp/mep.bin; then
				Info "Incorrectly loaded MEP data in NVRAM record, deleting NVRAM record"
				${BASEFS}/bin/nvutil -c delete NV_OSSTORE_MepData_NUM >/dev/null
			fi
			rm -f /tmp/mep.bin
		fi
	fi

	sud_wait_for_job_completion carrier

	if [ -e /var/carrier_mgr_upd_carrier ]; then
		second_boot=$(grep second_boot /var/carrier_mgr_upd_carrier)
		if [[ "${second_boot}" == "second_boot" ]]; then
			VAR_UPD_CARRIER='-u'
			rm /var/carrier_mgr_upd_carrier
		else
			echo second_boot > /var/carrier_mgr_upd_carrier
		fi
	fi

	ADD_GROUP_ACL carrier_mgr rx /.seed/
	[ -n "${VAR_UPD_CARRIER}" ] && Info "Carrier Manager is refreshing the Carrier BAR installation due to OS update"
	CMN_ON -d carrier_mgr -f${BASEFS}/etc/carrier/carrier_mgr.cfg ${VAR_UPD_CARRIER}
}
SERVICE_carriermgr_HANDLER_stop ()
{
	Terminate cm_dll_loader
	Terminate carrier_mgr
}
SERVICE_carriermgr_HANDLER_shutdown ()
{
	return 0
}
SERVICE_carriermgr_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	cmp_version "${OS_VERSION}" "${OS_RW_VERSION}";
	[[ $? == 1 ]] &&  ${BASEFS}/scripts/migrate_carrier_bars.sh
	bootup_attribute=$(grep PerimeterBootUp /pps/system/nvram/osregion)
	if [[ "${bootup_attribute}" != "" ]]; then
		bootup_value=$(echo ${bootup_attribute} | grep booted)
		if [[ "${bootup_value}" != "" ]]; then
			VAR_UPD_CARRIER='-u'
		else
			touch /var/carrier_mgr_upd_carrier
		fi
	else
		VAR_UPD_CARRIER='-u'
	fi
}
SERVICE_carriermgr_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_carriermgr_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: certmgr
#  DESCRIPTION: 
#===============================================================================

SERVICE_certmgr_HANDLER_start ()
{
	CMN_ON -d -e VAR_EAGENT_BINARY="${VAR_EAGENT_BINARY}" -e VAR_WLAN_STAIF="${VAR_WLAN_STAIF}" ${BASEFS}/scripts/certmgr.sh
}
SERVICE_certmgr_HANDLER_stop ()
{
	Terminate certmgr_pps
	Terminate certmgr_server
}
SERVICE_certmgr_HANDLER_shutdown ()
{
	return 0
}
SERVICE_certmgr_HANDLER_migrate_certmgr ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	case "${OS_RW_VERSION}" in
		10.[01].*)
			echo "msg::restore\nid::42\ndat::finish" >> /pps/services/certmgr/control
		;;
	esac
}
SERVICE_certmgr_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	case "${OS_VERSION}" in
		10.2.0*) #FROM X.X.X -> 10.2.0.XXXX
			[ -e "/var/etc/www" ] && rm -rf "/var/etc/www"
			[ -e "/var/etc/netsecure/www" ] && rm -rf "/var/etc/netsecure/www"
			[ -e "/etc/www/cacert.pem" ] && rm -rf "/etc/www/cacert.pem"
			[ -e "/etc/www/privkey.pem" ] && rm -rf "/etc/www/privkey.pem"
		;;
	esac
	cmp_version "10.3.1.0" "${OS_RW_VERSION}"
	if [[ $? == 1 ]] ; then
		[ -e "/var/certmgr/dtm/user_client" ] && rm -rf "/var/certmgr/dtm/user_client"
		[ -e "/var/keymgr/dtm/user_client" ] && rm -rf "/var/keymgr/dtm/user_client"
	fi
}
SERVICE_certmgr_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_certmgr_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_EAGENT_BINARY="${BASEFS}/usr/sbin/eagent-msm8x60"
		VAR_MIGRATION_POINT_AFTER="certmgr"
	else
		unset VAR_EAGENT_BINARY
		unset VAR_MIGRATION_POINT_AFTER
	fi
}
#===============================================================================
#  SERVICE: cfsd
#  DESCRIPTION: 
#===============================================================================
SERVICE_cfsd_HANDLER_start ()
{
	ADD_GROUP_ACL cfs rwx /accounts/1000/shared /accounts/1000-enterprise/shared
	CMN_ON -d -u135:135,1001,1201 ${BASEFS}/usr/sbin/cfsd
}
SERVICE_cfsd_HANDLER_stop ()
{
	Terminate cfsd
}
SERVICE_cfsd_HANDLER_shutdown ()
{
	return 0
}
SERVICE_cfsd_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	if [ -e "/pps/services/sharepoint" ]; then
		rm -rf "/pps/services/sharepoint"
	fi
	if [ -e "/pps/system/cfs/sharepoint" ]; then
		rm -rf "/pps/system/cfs/sharepoint"
	fi
}
SERVICE_cfsd_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_cfsd_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: chat
#  DESCRIPTION: 
#===============================================================================
SERVICE_chat_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/scripts/chat.sh "start"
}
SERVICE_chat_HANDLER_stop ()
{
	CMN_ON -d ${BASEFS}/scripts/chat.sh "stop"
}
SERVICE_chat_HANDLER_shutdown ()
{
	return 0
}
SERVICE_chat_HANDLER_migrate_domainsunlocked ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	${BASEFS}/scripts/pim_upgrade.sh sms
}
SERVICE_chat_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_chat_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: clearclipboards
#  DESCRIPTION: 
#===============================================================================
SERVICE_clearclipboards_HANDLER_start ()
{
	[ -e /accounts/1000/clipboard ] && rm -rf /accounts/1000/clipboard/*
	[ -e /accounts/1000-corp/clipboard ] && rm -rf /accounts/1000-corp/clipboard/*
	[ -e /accounts/1000-enterprise/clipboard ] && rm -rf /accounts/1000-enterprise/clipboard/*
	[ -e /accounts/devuser/clipboard ] && rm -rf /accounts/devuser/clipboard/*
	if [ -e /var/clipboard ]; then
		rm -rf /var/clipboard/*
		ADD_GROUP_ACL 1000 rwx /var/clipboard
		ADD_GROUP_ACL 1100 rwx /var/clipboard
		ADD_GROUP_ACL 1200 rwx /var/clipboard
	fi
}
SERVICE_clearclipboards_HANDLER_stop ()
{
	return 0
}
SERVICE_clearclipboards_HANDLER_shutdown ()
{
	return 0
}
SERVICE_clearclipboards_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_clearclipboards_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: context
#  DESCRIPTION: 
#===============================================================================
SERVICE_context_HANDLER_start ()
{
	ADD_GROUP_ACL context rx /var/log
	WAITFOR "/pps/system/startup_scripts/niap_startup" /pps/system/startup_scripts/niap_startup
	CMN_ON -d -u 369:369,427,1002,1006,1007,1008,1202,1206,1207,1208,203 ${BASEFS}/usr/bin/context
}
SERVICE_context_HANDLER_stop ()
{
	Terminate context
}
SERVICE_context_HANDLER_shutdown ()
{
	return 0
}
SERVICE_context_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_context_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: coreservices
#  DESCRIPTION: 
#===============================================================================
publish_model_info ()
{
	local MODELNAME="modelname::Unknown\n"
	local MODELFULLNAME="modelfullname::Unknown\n"
	local MODELNUM="modelnumber::Unknown\n"
	local MODELFAMILY="modelfamily::Unknown\n"

	local hwid=$(PPS_VALUE /pps/system/nvram/deviceinfo 'HardwareID')

	local oldifs=${IFS};
	IFS="
";

	while read line; do
		if [ "${hwid}" == "${line%%:*}" ]; then
			line=${line#*:}
			OIFS2=$IFS; IFS=":"; set -A ARRAY ${line}; IFS=$OIFS2;
			MODELNUM="modelnumber::${ARRAY[0]}\n"
			MODELNAME="modelname::${ARRAY[1]}\n"
			MODELFULLNAME="modelfullname::${ARRAY[2]}\n"
			MODELFAMILY="modelfamily::${ARRAY[3]}\n"
			break
		fi
	done < ${BASEFS}/etc/system/mapinfo/devicemap
	IFS=${oldifs}

	print "${MODELNAME}" >> /pps/system/restricted/deviceproperties
	print "${MODELNUM}" >> /pps/system/restricted/deviceproperties
	print "${MODELNAME}" >> /pps/services/deviceproperties
	print "${MODELFULLNAME}" >> /pps/services/deviceproperties
	print "${MODELNUM}" >> /pps/services/deviceproperties
	print "${MODELFAMILY}" >> /pps/services/deviceproperties
	print "du::${VAR_DEVPROP_DU}" >> /pps/services/deviceproperties
}
SERVICE_coreservices_HANDLER_start ()
{
	${BASEFS}/usr/sbin/coreServices2 -U30:0,22,31,88,100,335,361,368,1000,1001,1002,1200,750,751 -S31:32 -M32:32 ${VAR_CORE_SERVICES_MODULE_ARGS}

	local dpobj="/pps/services/deviceproperties"
	local dpfile="${VAR_SYSTEM_DEVICE_PROPERTIES_FILE}"

	WAITFOR "deviceproperties" "${dpobj}"
	if [ -e "${dpfile}" ]; then
		cat "${dpfile}" >> "${dpobj}"
	else
		Warning "Missing platform deviceproperties file: ${dpfile}"
	fi

	print "wlan_standard::${VAR_WLAN_STANDARD}\n" >> "${dpobj}"
	print "defaultTheme::${VAR_DEFAULT_DEVICE_THEME}" >> "${dpobj}"
	publish_model_info

	local font_obj="/pps/services/font/settings"
	local font_state=$(PPS_VALUEOF font_state ${font_obj})
	if [ -n "${VAR_DEFAULT_FONT_SIZE}" ] && [ "${font_state}" == "default" ]; then
		echo "font_size:n:${VAR_DEFAULT_FONT_SIZE}" >> "${font_obj}"
		echo "font_state::cafe_alltouch" >> "${font_obj}"
	fi
case "${PLATFORM_LOWERCASE}" in
	(astro)
		ecid=$(PPS_VALUE "/pps/system/nvram/deviceinfo" 'ECID')
                case "${ecid}" in
                        (77 | 402 | 461 | 462 | 10025 | 10516 | 441 | 277 | 85 | 444 | 168 | 406 | 440 | 167 | 442 | 186)
				echo "sar_head::0.96" >> /pps/services/deviceproperties
				echo "sar_body::0.79" >> /pps/services/deviceproperties
			;;
		esac
	;;
	(windermereemea)
		ecid=$(PPS_VALUE "/pps/system/nvram/deviceinfo" 'ECID')
		case "${ecid}" in
			(77 | 402 | 461 | 462 | 10025 | 10516 | 441 | 277 | 85 | 444 | 168 | 406 | 440 | 167 | 442 | 186)
				echo "sar_head::0.50" >> /pps/services/deviceproperties
				echo "sar_body::1.18" >> /pps/services/deviceproperties
			;;
		esac
	;;
	(khane)
		ecid=$(PPS_VALUE "/pps/system/nvram/deviceinfo" 'ECID')
		case "${ecid}" in
			(10530)
				echo "sar_head::1.11" >> /pps/services/deviceproperties
				echo "sar_body::0.82" >> /pps/services/deviceproperties
			;;
		esac
	;;
	(classicrow)
		ecid=$(PPS_VALUE "/pps/system/nvram/deviceinfo" 'ECID')
		case "${ecid}" in
			(77 | 402 | 461 | 462 | 10025 | 10516 | 441 | 277 | 85 | 444 | 168 | 406 | 440 | 167 | 442 | 186)
				echo "sar_head::0.963" >> /pps/services/deviceproperties
				echo "sar_body::1.181" >> /pps/services/deviceproperties
			;;
		esac
	;;
	(riog)
		ecid=$(PPS_VALUE "/pps/system/nvram/deviceinfo" 'ECID')
		case "${ecid}" in
			(77 | 402 | 461 | 462 | 10025 | 10516 | 441 | 277 | 85 | 444 | 168 | 406 | 440 | 167 | 442 | 186)
				echo "sar_head::1.39" >> /pps/services/deviceproperties
				echo "sar_body::0.698" >> /pps/services/deviceproperties
			;;
		esac
	;;
	(windermere4row)
		ecid=$(PPS_VALUE "/pps/system/nvram/deviceinfo" 'ECID')
		case "${ecid}" in
			(77 | 402 | 461 | 462 | 10025 | 10516 | 441 | 277 | 85 | 444 | 168 | 406 | 440 | 167 | 442 | 186)
				echo "sar_head::0.559" >> /pps/services/deviceproperties
				echo "sar_body::0.914" >> /pps/services/deviceproperties
			;;
		esac
	;;
esac
}
SERVICE_coreservices_HANDLER_stop ()
{
	Terminate coreServices2
}
SERVICE_coreservices_HANDLER_shutdown ()
{
	return 0
}
SERVICE_coreservices_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	local obj="/pps/services/confstr/_CS_LOCALE"
	local CS_LOCALE=$(PPS_GETATTR "_CS_LOCALE" ${obj})

	if [ -z "${CS_LOCALE}" ] || [ "${CS_LOCALE}" == "_CS_LOCALE::" ]; then
		echo "_CS_LOCALE::en_US" >> ${obj}
	fi

	local tz_obj="/pps/services/confstr/_CS_TIMEZONE"
	local CS_TIMEZONE=$(PPS_GETATTR "_CS_TIMEZONE" ${tz_obj})

	if [ "${CS_TIMEZONE}" == "_CS_TIMEZONE::Europe/Dublin" ]; then
		echo "_CS_TIMEZONE::Europe/London" >> ${tz_obj}
	fi

	obj="/pps/services/font/settings"
	local font_state=$(PPS_GETATTR "font_state" ${obj})

	if [ -z "${font_state}" ]; then
		echo "font_state::default" >> ${obj}
	fi
}
SERVICE_coreservices_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_coreservices_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_CORE_SERVICES_MODULE_ARGS=""
		VAR_DEFAULT_DEVICE_THEME=$(
		case "${PLATFORM_LOWERCASE}" in
			(r044|r084|r085|r085devalphac|newport|newark|khan*|aristo|astro|anisio|athos|aramis|astrox)
				echo "black"
			;;
			(*)
				echo "white"
			;;
		esac
		)
		VAR_DEFAULT_FONT_SIZE=""
		VAR_DEVPROP_DU=$(
		case "${PLATFORM_LOWERCASE}" in
			(r044|r084|r085|r085devalphac|newport|newark|khan*|r092|r093|r094)
				echo "9"
			;;
			(windermere*|ontario*)
				echo "12"
			;;
			(aquarius|aquila|aristo|astro*|anisio|athos|aramis|classic*|jat*|manitoba*|rio*)
				echo "8"
			;;
			(*)
				echo "10"
			;;
		esac
		)
		VAR_SYSTEM_DEVICE_PROPERTIES_FILE=$(
		case "${PLATFORM_LOWERCASE}" in
			(classicatt|classicna|classicvzw|classicvzwnc)
				echo "${BASEFS}/etc/system/deviceproperties/classic.public"
			;;
			(ontariofdd|windermereemea)
				echo "${BASEFS}/etc/system/deviceproperties/${PLATFORM_LOWERCASE}.public"
			;;
			(ontario*|mjolnir|devalphax)
				echo "${BASEFS}/etc/system/deviceproperties/tigris.public"
			;;
			(windermere*)
				echo "${BASEFS}/etc/system/deviceproperties/windermere.public"
			;;
			(manitobana)
				echo "${BASEFS}/etc/system/deviceproperties/manitoba.public"
			;;
			(rio*)
				echo "${BASEFS}/etc/system/deviceproperties/rio.public"
			;;
			(jat*)
				echo "${BASEFS}/etc/system/deviceproperties/jat.public"
			;;
			(*)
				echo "${BASEFS}/etc/system/deviceproperties/${PLATFORM_LOWERCASE}.public"
			;;
		esac
		)
		VAR_WLAN_STANDARD="wifi"
	else
		unset VAR_CORE_SERVICES_MODULE_ARGS
		unset VAR_DEFAULT_DEVICE_THEME
		unset VAR_DEFAULT_FONT_SIZE
		unset VAR_DEVPROP_DU
		unset VAR_SYSTEM_DEVICE_PROPERTIES_FILE
		unset VAR_WLAN_STANDARD
	fi
}
#===============================================================================
#  SERVICE: crypto
#  DESCRIPTION: 
#===============================================================================
SERVICE_crypto_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/bin/crypto-service -U108:108
}
SERVICE_crypto_HANDLER_stop ()
{
	Terminate crypto-service
}
SERVICE_crypto_HANDLER_shutdown ()
{
	return 0
}
SERVICE_crypto_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_crypto_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: dashboard
#  DESCRIPTION: 
#===============================================================================
SERVICE_dashboard_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/usr/sbin/dashinfod
}
SERVICE_dashboard_HANDLER_stop ()
{
	Terminate dashinfod
	CMN_ON -d ${VAR_DASHBOARD_ON_ARGS} ${BASEFS}/scripts/dash-down.sh lo0
	CMN_ON -d ${VAR_DASHBOARD_ON_ARGS} ${BASEFS}/scripts/dash-down.sh rndis0

	local OLD_IFS=${IFS}
	IFS="
"
	for line in $(pidin -p ifwatchd -F %a:%A); do
		local args=${line##*:ifwatchd }
		if [ "${args}" == "${VAR_IFWATCHD_ARGS}" ]
		then
			typeset -i pid=${line%:*}
			slay ${pid}
		fi
	done
	IFS=${OLD_IFS}
}
SERVICE_dashboard_HANDLER_shutdown ()
{
	return 0
}
SERVICE_dashboard_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_dashboard_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_DASHBOARD_ON_ARGS="-u 29:25,0"
		VAR_IFWATCHD_ARGS="-u ${BASEFS}/scripts/dash-up.sh -D ${BASEFS}/scripts/dash-down.sh rndis0 ecm0 ncm0"
	else
		unset VAR_DASHBOARD_ON_ARGS
		unset VAR_IFWATCHD_ARGS
	fi
}
#===============================================================================
#  SERVICE: deprecatedhw
#  DESCRIPTION: 
#===============================================================================
deprecatedhw_display ()
{
	local title="go/deprecated"
	local dlgtext="Support for your device will be removed from software on "
	dlgtext="${dlgtext} ${1}"
	DISPLAY_SYSTEM_DIALOG "${title}" "${dlgtext}"
}
SERVICE_deprecatedhw_HANDLER_start ()
{
	local datafile="${BASEFS}/etc/system/mapinfo/deprecatedhw"
	local device
	local rev_cpu
	local unused # bootlocked is only used in IFS
	local deprecated
	local datem
	local dated
	local datey
	while read device rev_cpu unused deprecated datem dated datey; do

		if [ "${device}" != "${PLATFORM_LOWERCASE}" ]; then
			continue
		fi

		case ${rev_cpu%%:*} in
			rev)
				if [[ "${rev_cpu##*:}" == "255" && "${deprecated}" == "1" ]]; then
					deprecatedhw_display "${datem} ${dated} ${datey}"
				fi
				if [[ "${rev_cpu##*:}" == "${PLATFORM_REV}" && "${deprecated}" == "1" ]]; then
					deprecatedhw_display "${datem} ${dated} ${datey}"
				fi
			;;
			cpu)
				if [[ "${rev_cpu##*:}" == "${PLATFORM_CPU}" && "${deprecated}" == "1" ]]; then
					deprecatedhw_display "${datem} ${dated} ${datey}"
				fi
			;;
		esac

	done < ${datafile}
}
SERVICE_deprecatedhw_HANDLER_stop ()
{
	return 0
}
SERVICE_deprecatedhw_HANDLER_shutdown ()
{
	return 0
}
SERVICE_deprecatedhw_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_deprecatedhw_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: devicepublisher
#  DESCRIPTION: 
#===============================================================================
SERVICE_devicepublisher_HANDLER_start ()
{
	CMN_ON -u 114:114,1005,1205 ${BASEFS}/bin/device-publisherd ${VAR_DEVICEPUBLISHER_CONFIG_ARG} ${VAR_DEVICEPUBLISHER_DEVICE_CONFIG_ARG}
}
SERVICE_devicepublisher_HANDLER_stop ()
{
	Terminate device-publisherd
}
SERVICE_devicepublisher_HANDLER_shutdown ()
{
	return 0
}
SERVICE_devicepublisher_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_devicepublisher_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_DEVICEPUBLISHER_CONFIG_ARG="-c ${BASEFS}/etc/system/device-publisher/common.conf"
		VAR_DEVICEPUBLISHER_DEVICE_CONFIG_ARG=$(
			case "$PLATFORM_LOWERCASE" in
				(r069 | r070 | r086 | kingrow | kingna | r044 | r084 | r085 | r085devalphac | newport | newark | khan* | manitoba* | rio* | r092 | r093 | r094 | jat*)
					echo "-c ${BASEFS}/etc/system/device-publisher/no-host-mode.conf"
				;;
				(*)
					echo ""
				;;
			esac
		)
	else
		unset VAR_DEVICEPUBLISHER_CONFIG_ARG
		unset VAR_DEVICEPUBLISHER_DEVICE_CONFIG_ARG
	fi
}
#===============================================================================
#  SERVICE: discoveryd
#  DESCRIPTION: 
#===============================================================================
SERVICE_discoveryd_HANDLER_start ()
{
	${BASEFS}/usr/bin/discoveryd -U 342:342,91
}
SERVICE_discoveryd_HANDLER_stop ()
{
	Terminate discoveryd
}
SERVICE_discoveryd_HANDLER_shutdown ()
{
	return 0
}
SERVICE_discoveryd_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_discoveryd_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: dms
#  DESCRIPTION: 
#===============================================================================
SERVICE_dms_HANDLER_start ()
{
	${BASEFS}/usr/dlna/twonkystarter -U 81:81,1001,80 > /dev/null 2>&1
}
SERVICE_dms_HANDLER_stop ()
{
	Terminate twonkystarter
	Terminate twonkyserver
}
SERVICE_dms_HANDLER_shutdown ()
{
	return 0
}
SERVICE_dms_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_dms_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: drmclock
#  DESCRIPTION: 
#===============================================================================
SERVICE_drmclock_HANDLER_start ()
{
	${BASEFS}/usr/bin/drmclock -U 349
}
SERVICE_drmclock_HANDLER_stop ()
{
	Terminate drmclock
}
SERVICE_drmclock_HANDLER_shutdown ()
{
	return 0
}
SERVICE_drmclock_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_drmclock_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: drp
#  DESCRIPTION: 
#===============================================================================
SERVICE_drp_HANDLER_start ()
{
	ADD_GROUP_ACL bbio r /dev/rpmb/BSIS_AUTHKEY
	CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/sbin/bbio-drp -U 320:320,321,48,1000,1200,750,751,765
}
SERVICE_drp_HANDLER_stop ()
{
	Terminate bbio-drp
}
SERVICE_drp_HANDLER_shutdown ()
{
	return 0
}
SERVICE_drp_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_drp_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: dtminit
#  DESCRIPTION: 
#===============================================================================
SERVICE_dtminit_HANDLER_start ()
{
	ADD_GROUP_ACL cgi_discovery rw /dev/nvram
	local INSTALLER=/pps/system/installer
	local INSTALLERCOREOS=${INSTALLER}/coreos
	ADD_GROUP_ACL cgi_discovery x ${INSTALLERCOREOS}
	ADD_GROUP_ACL cgi_discovery r ${INSTALLERCOREOS}/0 ${INSTALLERCOREOS}/1
	local INSTALLERRADIO=${INSTALLER}/radio
	ADD_GROUP_ACL cgi_dynamicproperties r ${INSTALLERRADIO}/0
	[ -e "${INSTALLERRADIO}/1" ] && ADD_GROUP_ACL cgi_dynamicproperties r ${INSTALLERRADIO}/1
	ADD_GROUP_ACL cgi_dynamicproperties r /pps/services/networking/status
	ADD_GROUP_ACL cgi_dynamicproperties x /accounts/1000/_startup_data/sys/samba
	ADD_USER_ACL cgi_metadata x /accounts/1000/db

	local CGISESSIONS=/dev/shmem/cgi
	[ -e "${CGISESSIONS}" ] && rm -rf ${CGISESSIONS}
	local CGIVARLOCK=/var/tmp/cgi
	[ -e "${CGIVARLOCK}" ] && rm -rf ${CGIVARLOCK}
	mkdir ${CGIVARLOCK}
	chown -h cgi_login:cgi_login ${CGIVARLOCK}
	chmod 0770 ${CGIVARLOCK}
	local DTMTMP=/var/tmp/update
	[ -e "${DTMTMP}" ] && rm -f ${DTMTMP}
	mkdir ${DTMTMP}
	chown -h cgi_update:cgi_update ${DTMTMP}
	chmod 0770 ${DTMTMP}
	ADD_GROUP_ACL upd rx ${DTMTMP}
	local DTMSTATUSPPS=/pps/system/dtm/status
	print "state::idle\n" >> ${DTMSTATUSPPS}
	local DTMDISCOVERYPPS=/pps/system/dtm/discovery
	[ -n "${BOARD_CONFIG}" ] && print "BOARD_CONFIG::${BOARD_CONFIG}\n" >> $DTMDISCOVERYPPS
	local CGIAUTHCERT=${VAR_CGIAUTHDIR}/cgiauth_cert.crt
	local CGIAUTHKEY=${VAR_CGIAUTHDIR}/cgiauth_cert.key
	local DEVICEGUID=$(PPS_VALUE /pps/system/nvram/deviceinfo 'GUID')
	if [ -z "${DEVICEGUID}" ]; then Print "dtminit GUID not found"; return; fi
	[ ! -e "${CGIAUTHCERT}" ] && ${BASEFS}/sbin/cgiauthtool -c ${CGIAUTHCERT} -k ${CGIAUTHKEY} -s 42 -i ${DEVICEGUID}
}
SERVICE_dtminit_HANDLER_stop ()
{
	return 0
}
SERVICE_dtminit_HANDLER_shutdown ()
{
	return 0
}
SERVICE_dtminit_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	local OBSCGIAUTH_CRT=${VAR_CGIAUTHDIR}/ca_cgiauth.crt
	local OBSCGIAUTH_KEY=${VAR_CGIAUTHDIR}/ca_cgiauth.key
	[ -e "${OBSCGIAUTH_CRT}" ] && rm -f ${OBSCGIAUTH_CRT}
	[ -e "${OBSCGIAUTH_KEY}" ] && rm -f ${OBSCGIAUTH_KEY}
	[ -d "${VAR_CGIAUTHDIR}" ] && chown -h cgi_login:cgi_login ${VAR_CGIAUTHDIR} && chgrp -h cgi_login ${VAR_CGIAUTHDIR}/* && chmod 2770 ${VAR_CGIAUTHDIR}
	local SAMBA_OLDDIR="/accounts/1000/sys/samba"
	[ -d "${SAMBA_OLDDIR}" ] && rm -rf ${SAMBA_OLDDIR}
}
SERVICE_dtminit_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_dtminit_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_CGIAUTHDIR="/var/cgiauth"
	else
		unset VAR_CGIAUTHDIR
	fi
}
#===============================================================================
#  SERVICE: dumper
#  DESCRIPTION: 
#===============================================================================
SERVICE_dumper_HANDLER_start ()
{
	CMN_ON -d -e VAR_DUMPER_ARGUMENTS="${VAR_DUMPER_ARGUMENTS}" ${BASEFS}/bin/ksh -c "
		slay -fQ dumper
		qon -d -p9 mv -f /tmp/*.core /var/log > /dev/null 2>&1
		dumper $VAR_DUMPER_ARGUMENTS
	"
}
SERVICE_dumper_HANDLER_stop ()
{
	Terminate dumper
}
SERVICE_dumper_HANDLER_shutdown ()
{
	return 0
}
SERVICE_dumper_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_dumper_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_DUMPER_ARGUMENTS="-U 27:412 -S -F -d ${LOGDIR} -m"
	else
		unset VAR_DUMPER_ARGUMENTS
	fi
}
#===============================================================================
#  SERVICE: ebm
#  DESCRIPTION: 
#===============================================================================
SERVICE_ebm_HANDLER_start ()
{
	WAITFOR "network status" /pps/services/networking/status_public 10
	local LAUNCH_EBM=1
	local BBM_NAME=sys.bbm
	sud_is_installed_v2 ${BBM_NAME}
	if [[ $? == 0 ]]; then
		local PKG_ID=$(sud_get_generic_pkgid ${BBM_NAME} | sed s/\-/\./)
		local PKG_PATH=/apps/sys.bbm.${PKG_ID}/native/EBMService
		if [[ -f $PKG_PATH ]]; then
			LAUNCH_EBM=0
		fi
	fi
	if [[ ${LAUNCH_EBM} == 1 ]]; then
		CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/bin/EBMService
	fi
}
SERVICE_ebm_HANDLER_stop ()
{
	Terminate EBMService
}
SERVICE_ebm_HANDLER_shutdown ()
{
	return 0
}
SERVICE_ebm_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_ebm_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: ema
#  DESCRIPTION: 
#===============================================================================
SERVICE_ema_HANDLER_start ()
{
	WAITFOR "pimsession" /pps/services/pim/session 30 ERROR

	ADD_USER_ACL ema rx /pps/services/cryptoservice
	ADD_USER_ACL ema rw /pps/services/cryptoservice/control

	ADD_USER_ACL upd x /accounts/1000/sys /accounts/1000/sys/ema /accounts/1000/sys/ema/apps

	WAITFOR "/dev/authman" /dev/authman
	authctl defapp 203 203 sys.service.ema sys sys 0 manage_credmgr_service_enterprise

	CMN_ON ${VAR_PLAT_APP_LIBC_STRINGS} -d -p 9 -u 203:203,200,320,385,1000,1002,1004,1200,1202,1204,1005,1007,1008,1205,750,751,753,1207,1208 ${BASEFS}/usr/bin/emalauncher > /dev/null 2>&1
}
SERVICE_ema_HANDLER_stop ()
{
	Terminate emalauncher
}
SERVICE_ema_HANDLER_shutdown ()
{
	Terminate emalauncher
}
SERVICE_ema_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	[ -z ${VAR_WORK_PIM_DISABLED} ] && echo "-disable_work_pim" >> /pps/system/appconfig/sys.settings
}
SERVICE_ema_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	local bar="/.seed/bars/sys.enterpriseappworld.bar"
	[ -e "${bar}" ] && rm "${bar}"
}
SERVICE_ema_HANDLER_migrate_prestart ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	if [ -f /var/ema/ema_stateDB.sqlite ] || [ -f /enterprise/perimeter/sys/ema/db/_startup_data/ema_stateDB_NonSensitive.sqlite ];
	then
		Starting EMA upgrade
		local PYEXEC="python3.2 -W ignore:XX_SERVICE_ema";
		PYTHONPATH=${BASEFS}/usr/lib/ema/:${BASEFS}/usr/lib/ema/ema.zip PYTHON_IMPORT_DEFAULT_ORDER=1 CMN_ON -u 203:203,0,200,320,1000,1002,1004,1007,1008,1200,1202,1204,1005,1205,1207,1208,750,751 ${PYEXEC} ${BASEFS}/usr/lib/ema/ema.pyc -dbupgrade
	fi
}
SERVICE_ema_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_WORK_PIM_DISABLED=""
	else
		unset VAR_WORK_PIM_DISABLED
	fi
}
#===============================================================================
#  SERVICE: factorydebug
#  DESCRIPTION: 
#===============================================================================
SERVICE_factorydebug_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/bin/smux -vvv -U 208:208,25,0,37
}
SERVICE_factorydebug_HANDLER_stop ()
{
	Terminate smux
}
SERVICE_factorydebug_HANDLER_shutdown ()
{
	return 0
}
SERVICE_factorydebug_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_factorydebug_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: filesystem
#  DESCRIPTION: 
#===============================================================================
filesystem_common ()
{
	CMN_LINK -Pfs ${BASEFS}/bin /bin
	CMN_LINK -Pfs ${BASEFS}/sbin /sbin
	CMN_LINK -Pfs ${BASEFS}/lib /lib
	CMN_LINK -Pfs ${BASEFS}/usr /usr
	CMN_LINK -Pfs ${BASEFS}/opt /opt
	CMN_LINK -Pfs ${BASEFS}/etc /etc
	CMN_LINK -Pfs ${BASEFS}/services /services

	[ -n "${VAR_WIPECGI}" ] && CMN_LINK -Pfs ${VAR_WIPECGI} ${BASEFS}/opt/www/scgi/wipe.cgi

	if [ -e "/dev/emmc/os0" ] && [ -e "/dev/emmc/os1" ]; then
		local os0_cksum=$(dd if=/dev/emmc/os0 bs=65536 count=1 2>/dev/null | cksum)
		local os1_cksum=$(dd if=/dev/emmc/os1 bs=65536 count=1 2>/dev/null | cksum)
		if [ "${os0_cksum}" != "${os1_cksum}" ]; then
			Info "OS MBRs are not equal, dupping"
			dd if=/dev/emmc/os0 of=/dev/emmc/os1 bs=65536 count=1 2>/dev/null
			mount -e /dev/emmc/os1
			[ ! -e "/dev/emmc/os1t179" ] && Warning "Unable to duplicate OS MBR"
		fi
	fi

	${BASEFS}/scripts/rootfs.sh 1>&3 2>&4 || Fatal "Unable to mount user filesystem, aborting boot"

	filesystem_set_bootmode

	if [ "${BOOTMODE}" == "upgrade" ]; then
		${BASEFS}/scripts/migration_logging.sh premigration
		sync
		chattr -snapshot /
	fi

	CMN_LINK -Pfs /var/etc/id /etc/id
	CMN_LINK -Pfs /var/etc/dhcpd_urndis.leases /etc/dhcpd_urndis.leases
	CMN_LINK -Pfs /var/etc/dhcpd_usbdnet.leases /etc/dhcpd_usbdnet.leases
	CMN_LINK -Pfs /var/etc/iked.conf /etc/iked.conf
	CMN_LINK -Pfs /var/etc/system/config/debug_host.conf /etc/system/config/debug_host.conf
	CMN_LINK -Pfs /var/etc/ssh /etc/ssh

	ADD_GROUP_ACL air_services rwx /var/upd

	CMN_LINK -Pfs ${BASEFS}/scripts /scripts
	CMN_LINK -Pfs ${BASEFS}/usr/hmi/sys.navigator /apps/sys.navigator
	CMN_LINK -Pfs ${BASEFS}/usr/hmi/sys.systemtray /apps/sys.systemtray
	CMN_LINK -Pfs ${BASEFS}/usr/hmi/sys.airservices /apps/sys.airservices
	CMN_LINK -Pfs ${BASEFS}/usr/hmi/sys.dialogservice /apps/sys.dialogservice
	[ -e "${BASEFS}/usr/hmi/sys.keyboard" ] && CMN_LINK -Pfs ${BASEFS}/usr/hmi/sys.keyboard /apps/sys.keyboard
	CMN_LINK -Pfs ${VAR_SYSTRAY_CONF} "${BASEFS}/usr/hmi/sys.systemtray/air/Systray.conf"

	CMN_LINK -Pfs ${BASEFS}/air /air

	if [ -n "$VAR_AIR_SDK_LIBRARY" ]; then
		CMN_LINK -Pfs ${VAR_AIR_SDK_LIB_PATH}/${VAR_AIR_SDK_LIB_ARCH}/${VAR_AIR_SDK_LIBRARY} ${VAR_AIR_SDK_LIB_PATH}/${VAR_AIR_SDK_LIB_ARCH}/library.swf
	fi

	[ -d ${RADIOFS}/etc/escreens/radio ] && CMN_LINK -Pfs ${RADIOFS}/etc/escreens/radio /etc/escreens/radio

	rm -rf /var/tmp
	mkdir /var/tmp
	chmod a+wrXt /var/tmp ## can't combine with mkdir above, "t" is not recognized by mkdir

	if [ "${BOARD_CONFIG}" != "developer" ];then
		rm -rf /root/. > /dev/null 2>&1
	fi

	rm -rf /var/qconndoor/. > /dev/null 2>&1

	[ -e /var/.profile ] && rm -f /var/.profile


	CMN_LINK -Pfs ${DEFAULT_ACCOUNT}/db /db

	CMN_LINK -Pfs ${DEFAULT_ACCOUNT}/sys/oma-fl ${BASEFS}/usr/share/sounds/notification-tones/oma-fl

	CMN_LINK -Pfs ${DEFAULT_ACCOUNT}/sys/vpn ${BASEFS}/etc/vpn

	CMN_LINK -Pfs ${DEFAULT_ACCOUNT}/sys/anyconnect ${BASEFS}/etc/anyconnect

	rm -f /var/log/postmortem.txt /var/log/kgsl_log.txt /var/log/binarysnapshot.bin >/dev/null 2>&1

	local BMETRICS_LOG_DIR="/var/log/bmetrics/${BOOTMODE}"
	if [ "${BOOTMODE}" == "upgrade" ]; then
		BMETRICS_LOG_DIR="/etc/bootref"
	fi
	if [ -e ${BMETRICS_LOG_DIR}/ota.dat ]; then
		QBMETRICS reference_boot ${BMETRICS_LOG_DIR}/ota.dat;
	elif [ -e ${BMETRICS_LOG_DIR}/0.dat ]; then
		QBMETRICS reference_boot ${BMETRICS_LOG_DIR}/0.dat
	else
		QBMETRICS reference_boot ${BMETRICS_LOG_DIR}/firstBoot.dat
	fi

	local deploy_script="/developer/deploy/deploy.sh"
	if [ "${IS_INSECUREDEVICE}" == "true" ] && [ -f "${deploy_script}" ]; then
		${deploy_script}
	fi
}

filesystem_fsecd ()
{

	ADD_USER_ACL fsecd rw /dev/nvram
	ADD_USER_ACL fsecd rwx /dev/rpmb

	fsencrypt -vc enable -p/

	QBMETRICS_START fsecd

	local RESULT=$(fsencrypt -c query-all -p/)
	if [ "${RESULT}" == "" ]; then
		fsecd -c -U 137:137
	else
		fsecd -U 137:137
	fi

	WAITFOR "fsecd" /dev/fsecd
	QBMETRICS_STOP fsecd
}

filesystem_fix_encryption_domain ()
{
	local IPATH="${1}"
	local PDOMAIN=$(fsencrypt -c get -p "${IPATH}")
	local DO_MIGRATE=""

	Info "Fixing Encryption Domain of '${IPATH}'"

	find "${IPATH}" -xdev 2>/dev/null | while read f; do

		FDOMAIN=$(fsencrypt -c get -p "${f}")

		if [ "${FDOMAIN}" == "0" ]; then
			Info "Migrating '${f}' to domain '${PDOMAIN}'"
			if [ -d "${f}" ]; then
				fsencrypt -c set -d ${PDOMAIN} -p "${f}"
			elif [ -f "${f}" ]; then
				fsencrypt -c migrate-tag -d ${PDOMAIN} -p "${f}"
				DO_MIGRATE="yes"
			fi
		fi

	done;

	if [ "${DO_MIGRATE}" == "yes" ]; then
		fsencrypt -c migrate-start -p "${IPATH}"
	fi
}

filesystem_set_bootmode ()
{
	local OS_VERSION_FILE="/.rootfs.os.version"
	local RADIO_VERSION_FILE="/.rootfs.radio.version"

	if [ -e "${OS_VERSION_FILE}" ] ;then
		OS_RW_VERSION=$(< ${OS_VERSION_FILE})
	fi
	[ -z "${OS_RW_VERSION}" ] && OS_RW_VERSION="1.0.0.0"
	if [ -e "${RADIO_VERSION_FILE}" ] ;then
		RADIO_RW_VERSION=$(< ${RADIO_VERSION_FILE})
	fi
	[ -z "${RADIO_RW_VERSION}" ] && RADIO_RW_VERSION="1.0.0.0"

	[ "${OS_VERSION}" != "${OS_RW_VERSION}"  ] && BOOTMODE="upgrade"
}
filesystem_encrypt ()
{
	filesystem_fsecd

	local D1_TYPE=3
	local D1=$(fsencrypt -c query-type -d 1 -p /)
	if [ "${D1}" != "UNUSED" ]; then
		set -A D1 ${D1}
		D1_TYPE=${D1[2]}
	fi
	local D1_STATE=$(fsencrypt -c query -d 1 -p /)
	if [ "${D1_STATE}" != "UNUSED" ]; then
		Info "Domain 1 exists and is type '${D1_TYPE}'"
	else
		Info "Creating domain 1 with type '${D1_TYPE}'"
	fi
	fsencrypt -c setup -k:1:${D1_TYPE}:0:fsec-sys.so:/
	if [ "$?" != "0" ]; then
		Error "Failed to setup encryption domain 1"
	fi

	fsencrypt -c set -d 1 -p /var/etc/netsecure

	OBJLIST="wpa_pps.conf wpa_pps_protected.conf vpn_pps.conf wpa_pps_mhs.conf hostapd_08.conf wpa_pps_p2p.conf wifi_cert bbio_pps_enterprise.conf vpn_pps_system.conf"
	for object in ${OBJLIST} ; do
		if [ -e "/var/etc/${object}" ]; then
			if [ ! -e "/var/etc/netsecure/${object}" ] ; then
				cp -prf "/var/etc/${object}" /var/etc/netsecure
			fi
			rm -rf "/var/etc/${object}"
		fi
		CMN_LINK -Pfs /var/etc/netsecure/${object} /etc/${object}
	done
	ADD_USER_ACL bbiocore x /var/etc/netsecure

	filesystem_fix_encryption_domain /var/etc/netsecure

	fsencrypt -c set -d 1 -p /var/bluetooth/secure
	filesystem_fix_encryption_domain /var/bluetooth/secure

	fsencrypt -c set -d 1 -p /var/keymgr
	fsencrypt -c set -d 1 -p /var/cryptoservice
}
filesystem_dar_svc_launch()
{
	if [ ! -f "${VAR_PPS_DAR}" ]; then
		Info "PPS Object '${VAR_PPS_DAR}' not found, skipping DAR service launch"
		return
	fi

	dar_clear_enterprise_pid_file

	local DAR_ENABLED=$(dar_is_it_policy_enabled ${VAR_PPS_DAR})

	if [ "${DAR_ENABLED}" != "1" ]; then
		Info "DAR is not active in device policy, skipping DAR service launch"
	fi

	local D13_LOCKED="$(dar_is_domain_locked 13)"
	local PMGR_RET="0"
	if [ "${D13_LOCKED}" == "1" ]; then
		Info "Unlocking Domain 13"
		/base/sbin/perimeter_mgr -u 13
		PMGR_RET="$?"
	fi

	if [ "${PMGR_RET}" != "0" ]; then
		Info "Perimeter Manager returned error '${PMGR_RET}' on domain 13 unlock"
		return
	fi

	if [ ! -d ${VAR_DAR_DIR} ]; then
		mkdir -m 750 -p "${VAR_DAR_DIR}"
		chown -h -R 562:562 "${VAR_DAR_DIR}"
	fi

	fsencrypt -c set -d 1 -p "${VAR_DAR_DIR}"

	local DAR_PKG=""
	local DAR_SANDBOX_PATH=""
	local DAR_EXT_SGIDS=",0,1200,1206"
	[ -f "${VAR_DAR_CACHE_FILE}" ] && DAR_PKG=$(< ${VAR_DAR_CACHE_FILE})

	if [ -n "${DAR_PKG}" ]; then
		if [ ! -d "${DAR_PKG}" ]; then
			Warning "Invalid cached DAR package, resetting value to search for valid package"
			DAR_PKG=""
		else
			Info "Using cached DAR service package '${DAR_PKG}'"
		fi
	fi

	if [ -z "${DAR_PKG}" ]; then
		DAR_PKG=$(dar_search_pkg)
	fi

	if [ -z "${DAR_PKG}" ]; then
		Error "DAR policy is active but could not find DAR service package on device"
		return
	else
		Info "Found DAR service package at '${DAR_PKG}'"
	fi

	echo "${DAR_PKG}" > "${VAR_DAR_CACHE_FILE}"

	if [[ "${DAR_PKG}" = *"apps-enterprise"* ]]; then
		DAR_SANDBOX_PATH="/accounts/1000-enterprise"
	else
		DAR_SANDBOX_PATH="/accounts/1000"
		DAR_EXT_SGIDS="${DAR_EXT_SGIDS},1000"
	fi

	local DAR_SVC="${DAR_PKG}/native/darsvcd"

	if [ ! -f "${DAR_SVC}" ]; then
		Error "Could not find DAR service executable '${DAR_SVC}'"
		return
	fi

	local DAR_SVC_DLL_PATH="${DAR_PKG}/native/lib"
	local DAR_SVC_LD_PATH="${LD_LIBRARY_PATH}:${DAR_SVC_DLL_PATH}"

	local DAR_PKG_DNAME=${DAR_PKG##*/}

	local DAR_PKG_UID=$(GET_OWNER ${DAR_PKG})
	local DAR_PKG_GID=$(GET_GROUP ${DAR_PKG})

	[ -n "${DAR_PKG_GID}" ] && DAR_EXT_SGIDS="${DAR_EXT_SGIDS},${DAR_PKG_GID}"

	if ! dar_make_sandbox ${DAR_PKG_DNAME} ${DAR_SANDBOX_PATH} ${VAR_DAR_SANDBOX_LINK} ${DAR_PKG_UID} ${DAR_PKG_GID} ; then
		Error "Could not create sandbox for DAR service"
		return
	fi


	local DAR_SC_GID=$(GET_GROUP /apps/sys.smartcard.*)
	[ -n "${DAR_SC_GID}" ] && DAR_EXT_SGIDS="${DAR_EXT_SGIDS},${DAR_SC_GID}"

	if ! /proc/boot/pathtrust -t "${DAR_SVC}" >/dev/null ; then
		Info "Configuring DAR daemon service"
		/proc/boot/pathtrust "!${DAR_SVC}"
	fi
	for dar_ld_f in ${DAR_SVC_DLL_PATH}/*.so*; do
		if ! /proc/boot/pathtrust -t "${dar_ld_f}" >/dev/null ; then
			Info "Configuring DAR daemon service module '${dar_ld_f}'"
			/proc/boot/pathtrust "!${dar_ld_f}"
		fi
	done

	Info "Launching DAR daemon service at '${DAR_SVC}'"
	CMN_ON -A nonroot,allow,mem_lock -d -e LD_LIBRARY_PATH="${DAR_SVC_LD_PATH}" -u 562:562${DAR_EXT_SGIDS} "${DAR_SVC}" -s ${VAR_DAR_SANDBOX_LINK}
	Info "DAR service daemon launched"
	VAR_FINAL_SANITY_LEVEL=999
}
SERVICE_filesystem_HANDLER_start ()
{
	filesystem_common
	filesystem_encrypt
	filesystem_dar_svc_launch
	[ "${VAR_SANITIZE_ROOTFS}" == "yes" ] && ${BASEFS}/scripts/startup-support/sanitize_rootfs.sh 1>&3 2>&4

	${BASEFS}/sbin/ramdrive ${VAR_RAMDRIVE_ARGS}

	${BASEFS}/bin/pager ${VAR_PAGER_ARGS}
}
SERVICE_filesystem_HANDLER_stop ()
{
	return 0
}
SERVICE_filesystem_HANDLER_shutdown ()
{
	return 0
}
SERVICE_filesystem_HANDLER_migrate_domainsunlocked ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	migrate_auto_copy "${BASEFS}/seed/rootfs" "accounts"
	migrate_permissions "${BASEFS}/seed/config/rootfs.perms" "accounts"
	migrate_application_gid

	local def_wp=$(${BASEFS}/usr/bin/sqlite3 /accounts/1000/db/mmlibrary.db "SELECT COUNT(*) from photo_search WHERE filename='BB_Pattern_Dark.jpgp';")
	if (( ! ${def_wp} )); then
		Info "Removing mmlibrary.db to force rebuild"
		[ -e /accounts/1000/db/mmlibrary.db ] && rm -rf /accounts/1000/db/mmlibrary.db
	fi
}
SERVICE_filesystem_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	echo "OS FS MIGRATE -- OS VERSION: ${OS_VERSION} USERFS VERSION: ${OS_RW_VERSION}"

	[ -e /var/fontconfig ] && rm -rf /var/fontconfig

	[ -e /var/log/airfork ] && rm -rf /var/log/airfork

	[ -e /var/log/thermal_flight_recorder.hist ] && rm -rf /var/log/thermal_flight_recorder.hist
	[ -e /var/log/thermal_flight_recorder.now ] && rm -rf /var/log/thermal_flight_recorder.now

	[ -e /etc/secconfmgr/openssl_security_level.cnf ] && rm -rf /etc/secconfmgr/openssl_security_level.cnf
	[ -e /var/etc/secconfmgr/security_level.cnf ] && rm -rf /var/etc/secconfmgr/security_level.cnf
	[ -e /accounts/1000-enterprise/_startup_data/secconfmgr/enterprise_security_level.cnf ] && rm -rf /accounts/1000-enterprise/_startup_data/secconfmgr/enterprise_security_level.cnf
	[ -e /accounts/1000-enterprise/_startup_data/secconfmgr/enterprise_openssl_security_level.cnf ] && rm -rf /accounts/1000-enterprise/_startup_data/secconfmgr/enterprise_openssl_security_level.cnf

	migrate_auto_copy "${BASEFS}/seed/rootfs" "system"
	migrate_permissions "${BASEFS}/seed/config/rootfs.perms" "system"

	[ -e /var/bluetooth/bluetooth.ddb ] && mv -f /var/bluetooth/bluetooth.ddb /var/bluetooth/secure/bluetooth.ddb

	filesystem_encrypt

	Info "/base/scripts/migrate_encryption_domain.py 1 3 /var"
	/base/scripts/migrate_encryption_domain.py 1 3 /var
}
SERVICE_filesystem_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_filesystem_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_AIR_SDK_LIBRARY=$(
			case "${PLATFORM_LOWERCASE}" in
				(r044 | r084 | r085 | r085devalphac | newport | newark | khan*)
					echo "library330oled.swf"
				;;
				(r092 | r093 | r094 )
					echo "library330.swf"
				;;
				(aristo | astro | anisio | athos | aramis | astrox | manitoba* | jat* | classic* | rio*)
					echo "library295.swf"
				;;
				(ontario*|windermere*)
					echo "library442.swf"
				;;
				(*)
					echo "library356.swf"
				;;
			esac
		)
		VAR_AIR_SDK_LIB_ARCH="QNX-ARM"
		VAR_AIR_SDK_LIB_PATH="/air/extensions/qnx.fuse.ui.skins.QNXSkins.ane/META-INF/ANE"
		VAR_DAR_CACHE_FILE="/var/dar/pkgcache"
		VAR_DAR_DIR="/var/dar"
		VAR_DAR_SANDBOX_LINK="/etc/darsvcd"
		VAR_MIGRATION_POINT_AFTER="filesystem"
		VAR_PAGER_ARGS=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*|*MSM8930*|*MSM8230*|*MSM8960*|*OMAP4470*)
					echo "enable -h182M -l150M -c10M -p6"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_PPS_DAR="/var/pps/system@0.0.775/perimeter@0.0.751/settings@0.0.751/1000-enterprise@0.0.755/policy@0.0.644"
		VAR_RAMDRIVE_ARGS=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*|*MSM8930*|*MSM8230*|*MSM8960*|*OMAP4470*)
					echo "-s384 -c3"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_SANITIZE_ROOTFS="yes"
		VAR_SYSTRAY_CONF="/base/usr/hmi/sys.systemtray/air/Systray_native_keyboard.conf"
		VAR_WIPECGI="/opt/www/scgi/wipe.cgi-msm8x60"
	else
		unset VAR_AIR_SDK_LIBRARY
		unset VAR_AIR_SDK_LIB_ARCH
		unset VAR_AIR_SDK_LIB_PATH
		unset VAR_DAR_CACHE_FILE
		unset VAR_DAR_DIR
		unset VAR_DAR_SANDBOX_LINK
		unset VAR_MIGRATION_POINT_AFTER
		unset VAR_PAGER_ARGS
		unset VAR_PPS_DAR
		unset VAR_RAMDRIVE_ARGS
		unset VAR_SANITIZE_ROOTFS
		unset VAR_SYSTRAY_CONF
		unset VAR_WIPECGI
	fi
}
#===============================================================================
#  SERVICE: final
#  DESCRIPTION: 
#===============================================================================
final_migration()
{
	[[ -z "${OS_VERSION}" || ( "${OS_VERSION}" == "${OS_RW_VERSION}" ) ]] && [[ -z "${RADIO_VERSION}" || ("${RADIO_VERSION}" == "${RADIO_RW_VERSION}") ]] && return 0

	Info "Migration complete, updating RW version files"
	echo "${OS_VERSION}" > "${VAR_OS_VERSION_FILE}"
	chown 0:0 "${VAR_OS_VERSION_FILE}"
	chmod 600 "${VAR_OS_VERSION_FILE}"
	echo "${RADIO_VERSION}" > "${VAR_RADIO_VERSION_FILE}"
	chown 0:0 "${VAR_RADIO_VERSION_FILE}"
	chmod 600 "${VAR_RADIO_VERSION_FILE}"

	[ -e "/.rootfs.os.pps.version" ] && rm /.rootfs.os.pps.version
	[ -e "/.rootfs.radio.pps.version" ] && rm /.rootfs.radio.pps.version
}
final_logging()
{
	if [ -e "/usr/bin/zip" ]; then
		CMN_ON -d -u 0:25 sh -c "/bin/sloginfo > /tmp/slog.txt 2>&1; /bin/slog2info > /tmp/slog2.txt 2>&1; /usr/bin/zip -1 -m /var/log/boot/slog.zip /tmp/slog.txt /tmp/slog2.txt >> /dev/null 2>&1"
	else
		CMN_ON -d -u 0:25 sh -c "/bin/sloginfo > /var/log/boot/slog.txt 2>&1; /bin/slog2info > /var/log/boot/slog2.txt 2>&1"
	fi
}
final_sanity ()
{
	typeset act req

	local act=$(PPS_VALUE /pps/system/nvram/osregion 'ActualBootRegion')
	local req=$(PPS_VALUE /pps/system/nvram/osregion 'RequestedBootRegion')

	if [ -n "${VAR_DO_CHECK_SANITY}" ] || [ "${BOOTMODE}" == "upgrade" ] || [ "${act}" != "${req}" ]; then
		check_sanity ${VAR_FINAL_SANITY_LEVEL}
	fi

	${BASEFS}/scripts/ota_info_pps.sh final

	print "msg::upgrade\nid::startup.sh\ndat::stage=complete" >>/pps/system/perimeter/control

	if [ "${BOOTMODE}" == "upgrade" ]; then
		chattr +snapshot /
		qcnv -f 1
		sync
	fi

	if [[ "${act}" == "${req}" ]]; then
		print "[n]BootUp::booted" >>/pps/system/nvram/osregion
	else
		print "[n]BootUp::rollback" >>/pps/system/nvram/osregion
	fi

	sud_sanity_check
}
final_sfi ()
{
	[ -d /var/tmp/dtm ] || mkdir -m 0770 -p /var/tmp/dtm
	[ -e /var/db/dhclient.leases ] || touch /var/db/dhclient.leases
	chmod 0660 /var/db/dhclient.leases
	chown 42:0 /var/db/dhclient.leases
	[ -e /var/db/dhclient6.leases ] || touch /var/db/dhclient6.leases
	chmod 0660 /var/db/dhclient6.leases
	chown 42:0 /var/db/dhclient6.leases

	${BASEFS}/scripts/samba/smbconf.sh 1>&3 2>&4

	AUTORUN=$(PPS_VALUE /pps/system/navigator/config 'autorun')
	if [ "${AUTORUN}" = "1" ]; then
		CMN_ON -d ${BASEFS}/scripts/samba/smbcert.sh 1>&3 2>&4
	fi
	INPROGRESS=$(PPS_VALUE /pps/services/firstlaunch/status_public 'inprogress')
	if [ -z "${INPROGRESS}" ]; then
		echo "inprogress::${AUTORUN}" >> /pps/services/firstlaunch/status_public
	fi

	Info "Removing all migration logs older than 30 days"
	CMN_ON -d -p 8 find /var/log/migrate -type d -mindepth 1 -mtime +30 -exec rm -rf {} \;

	Info "Removing all core files > 20 days"
	CMN_ON -d -p 8 find /var/log -name \*.core  -mtime +20 -remove!
	CMN_ON -d -p 8 find /accounts/1000/appdata -name \*.core  -mtime +20 -remove!
	if [ -d "/accounts/1000-enterprise/appdata" ]; then
		CMN_ON -d -p 8 find /accounts/1000-enterprise/appdata -name \*.core  -mtime +20 -remove!
	fi

	cmp_version "${OS_VERSION}" "127.0.0.0"
	if (( ${?} == 1 )); then
		local apksrc="${BASEFS}/usr/apk"
		for app in $(ls ${apksrc}); do
			sud_is_permanent ${app}.andr
			local ret=$?
			if (( ${ret} == 0 )); then
				Info "Removing Permanent Flag for ${app}"
				sud_set_permanent_flag ${app}.andr false
			fi
		done
	fi
}

publish_user_agent_string ()
{
	local deviceType="Touch"
	local bundleStr=$(PPS_VALUE /pps/services/deviceproperties 'scmbundle')
	local kbdProp=$(PPS_VALUE /pps/services/hw_info/inventory 'Keyboard')

	[[ ${bundleStr} == 127* ]] && bundleStr="10.0.0.1337"
	[[ ${kbdProp} == default ]] && deviceType="Kbd"

	local UAStr="Mozilla/5.0 (BB10; ${deviceType}) AppleWebKit/537.35+ (KHTML, like Gecko) Version/${bundleStr} Mobile Safari/537.35+"

	print "userAgent::${UAStr}" >> /pps/services/browser_user_agent
}
SERVICE_final_HANDLER_start ()
{
	final_migration

	perftune_system_config

	final_sanity

	if [ "${BOOTMODE}" == "upgrade" ]; then
		sud_purge
	fi

	${BASEFS}/scripts/migration_logging.sh final

	final_sfi
	publish_user_agent_string

	CMN_ON -d ${BASEFS}/scripts/boot_epilogue.sh

	if [ "${VAR_RESET_SAMBA}" == "yes" ]; then
		CMN_ON -d ${BASEFS}/scripts/samba/smbifwatch.sh 1>&3 2>&4
	fi

	Terminate displayctl

	if [ -n "${VAR_TERMINATE_CHARGE_MONITOR}" ]; then
		Terminate charge_monitor
	fi
	if [ -n "${VAR_TERMINATE_DISPCTRL_SERVER}" ]; then
		Terminate dispctrl-msm8960-server
	fi

	WAITFOR "/pps/services/networking/interfaces/bptp0" /pps/services/networking/interfaces/bptp0

	CMN_LINK -Pfs /accounts/1000/shared /var/bp2p/nginx/webdav/media
	CMN_LINK -Pfs /accounts/1000/removable/sdcard /var/bp2p/nginx/webdav/media-sdcard
	CMN_LINK -Pfs /accounts/1000/_startup_data/pimdata/contacts /var/bp2p/nginx/webdav/.contacts
	ADD_USER_ACL nginx rx /accounts/1000/_startup_data/pimdata/contacts

	CMN_ON -d -u 60:0 -A spawn_setuid,allow,inherit,nonroot:0,517 -A spawn_setgid,allow,inherit,nonroot:0,428,1001 -A setgid,allow,inherit,nonroot:0,428,1001 ifwatchd -u /scripts/dtm-up.sh bptp0


	if [ "${INPRODUCTION_FLAG}" == "1" ]; then
		echo "blue::off" >> /pps/services/led/control
	fi

	final_logging

	[ -n "${VAR_CS5_DATABAR}" ] && sud_activate_sysbar "${VAR_CS5_DATABAR}"

	sud_activate_sysbar "nuance_ve.common"

	Info "cleaning Installer job queue"
	sud_cleanup_job_queue

	if [ -n "${VAR_QCOMLOAD_BINARY}" ]; then
		if [ -n "${VAR_QCOMLOAD_MTP}" ]; then
			${VAR_QCOMLOAD_BINARY} -s final_mtp -f ${VAR_QCOMLOAD_CONFIG}
		else
			${VAR_QCOMLOAD_BINARY} -s final -f ${VAR_QCOMLOAD_CONFIG}
		fi
	fi

	if [ -e /dev/shmem/boot_${ENABLE_KERNEL_TRACE}.kev ]; then
		cp -f /dev/shmem/boot_${ENABLE_KERNEL_TRACE}.kev /var/log/boot
		Print "kernel trace file ${ENABLE_KERNEL_TRACE}.kev copied to /var/log/boot"
	fi

	if [ -n "${VAR_EXPECTED_FREE_PHYS_MEM}" ]; then
		${BASEFS}/bin/pager ${VAR_EXPECTED_FREE_PHYS_MEM}
	fi
}
SERVICE_final_HANDLER_stop ()
{
	return 0
}
SERVICE_final_HANDLER_shutdown ()
{
	local profile_name
	local run_once
	if [ -n "${BOOT_PROFILE}" ]; then
		profile_name=$(NTH_TOKEN "${BOOT_PROFILE}" ":" 0)
		if [[ "${profile_name}" != "default" ]]; then
			run_once=$(NTH_TOKEN "${BOOT_PROFILE}" ":" 3)
			if [ "${run_once}" == "True" ]; then
				/proc/boot/nvram_bits clear boot_profile
			fi
		fi
	fi
}
SERVICE_final_HANDLER_migrate_domainsunlocked ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	local SMBSYS="/accounts/1000/_startup_data/sys/samba"
	local SMBCONF="${SMBSYS}/smb.conf"
	rm -rf /var/log/log.smbd /var/log/log.nmbd /var/run/smbd-smb.conf.pid /var/run/nmbd-smb.conf.pid /var/run/samba
	chown -h -R samba:samba ${SMBSYS}
	chown -h coreServices:samba ${SMBCONF}
}
SERVICE_final_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_final_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_CS5_DATABAR=""
		VAR_DISABLE_FINAL_CAMERA_WAITFOR=""
		VAR_EXPECTED_FREE_PHYS_MEM=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					echo "run -s 2200M"
				;;
				(*MSM8960*)
					echo "run -s 1300M"
				;;
				(*MSM8930*|*MSM8230*)
					echo "run -s 900M"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_OS_VERSION_FILE="/.rootfs.os.version"
		VAR_RADIO_VERSION_FILE="/.rootfs.radio.version"
		VAR_RESET_SAMBA="yes"
		VAR_TERMINATE_CHARGE_MONITOR="yes"
		VAR_TERMINATE_DISPCTRL_SERVER="yes"
	else
		unset VAR_CS5_DATABAR
		unset VAR_DISABLE_FINAL_CAMERA_WAITFOR
		unset VAR_EXPECTED_FREE_PHYS_MEM
		unset VAR_OS_VERSION_FILE
		unset VAR_RADIO_VERSION_FILE
		unset VAR_RESET_SAMBA
		unset VAR_TERMINATE_CHARGE_MONITOR
		unset VAR_TERMINATE_DISPCTRL_SERVER
	fi
}
#===============================================================================
#  SERVICE: fm
#  DESCRIPTION: 
#===============================================================================
SERVICE_fm_HANDLER_start ()
{
		if [ -z "${VAR_FMTRANSPORT_BINARY}" ]; then
			Warning "No fmtransport defined...can't start"
			return
		fi

		CMN_ON -d ${VAR_FMTRANSPORT_BINARY} -U 93:93
}
SERVICE_fm_HANDLER_stop ()
{
		Terminate fmtransport
}
SERVICE_fm_HANDLER_shutdown ()
{
		Terminate fmtransport
}
SERVICE_fm_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_fm_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_FMTRANSPORT_BINARY="${BASEFS}/bin/fmtransport"
	else
		unset VAR_FMTRANSPORT_BINARY
	fi
}
#===============================================================================
#  SERVICE: geolocation
#  DESCRIPTION: 
#===============================================================================
geolocation_device_common ()
{
	CMN_ON -d ${BASEFS}/scripts/geolocation.sh
}
SERVICE_geolocation_HANDLER_start ()
{
	geolocation_device_common
	Info "Location startup completed"
}
SERVICE_geolocation_HANDLER_stop ()
{
	Terminate rimlocp
	Terminate data_miner
	Terminate data_miner_service
	Terminate location_service
	Terminate location_manager
}
SERVICE_geolocation_HANDLER_shutdown ()
{
	Terminate rimlocp
	Terminate data_miner
	Terminate data_miner_service
	Terminate location_service
	Terminate location_manager
}
SERVICE_geolocation_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_geolocation_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: hid
#  DESCRIPTION: 
#===============================================================================
SERVICE_hid_HANDLER_start ()
{
	Starting "io-hid"
	io-hid -U io-hid,120,300,114 -dbt -dbtle
	WAITFOR "io-hid" /dev/io-hid
}
SERVICE_hid_HANDLER_stop ()
{
	Terminate io-hid
}
SERVICE_hid_HANDLER_shutdown ()
{
	return 0
}
SERVICE_hid_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_hid_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: homescreen
#  DESCRIPTION: 
#===============================================================================
SERVICE_homescreen_HANDLER_start ()
{
	cat /pps/system/splash > /dev/null 2>&1 ; [ ${?} ] || Warning "Navigator has removed splash due to timeout"
	WAITFOR "navigator control" "/pps/system/navigator/control"

	local fadeout_wait=60
	local fade=$(PPS_VALUE /pps/system/navigator/config 'fadeout_timer')
	if [ "${fade}" == "90000" ] || [ "${fade}" == "310000" ]; then
		while [ ${fadeout_wait} -gt 0 ]; do
			fadeout_wait=$((fadeout_wait-=1))
			local carriermgr=$(PPS_VALUE /pps/services/carriermanager/config_status '[n]authman_loading')
			if [ ${carriermgr} -gt 1 ]; then
				break
			else
				sleep 1;
			fi
		done
		echo "msg::fadeout" >> /pps/system/navigator/control
	fi
}
SERVICE_homescreen_HANDLER_stop ()
{
	return 0
}
SERVICE_homescreen_HANDLER_shutdown ()
{
	return 0
}
SERVICE_homescreen_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_homescreen_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: httpproxy
#  DESCRIPTION: 
#===============================================================================
SERVICE_httpproxy_HANDLER_start ()
{
	SOCK_SO_SETFIB=1 ifconfig ${VAR_EMERALD_PROXY_IF} create
	SOCK_SO_SETFIB=1 ifconfig ${VAR_EMERALD_PROXY_IF} ${VAR_EMERALD_PROXY_ADDR}
	SOCK_SO_SETFIB=3 ifconfig ${VAR_EMERALD_PROXY_IF} create
	SOCK_SO_SETFIB=3 ifconfig ${VAR_EMERALD_PROXY_IF} ${VAR_EMERALD_PROXY_ADDR}
	if [ "${?}" == "1" ]; then
		Error "Unable to create Emerald network interface"
	fi
	SOCK_SO_SETFIB=1 on -d -A nonroot,inherit,allow,able=network/bind/privport -A nonroot,allow,lock,inherit,able=bbio/enterprise_admin restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/sbin/bbio-httpproxy -U 320:320,321,48,751,753
	on -d -A nonroot,inherit,allow,able=network/bind/privport restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/sbin/bbio-httpproxy -U 320:320,321,48,750,753 -D -h
}
SERVICE_httpproxy_HANDLER_stop ()
{
	Terminate bbio-httpproxy
	SOCK_SO_SETFIB=1 ifconfig ${VAR_EMERALD_PROXY_IF} destroy
	SOCK_SO_SETFIB=3 ifconfig ${VAR_EMERALD_PROXY_IF} destroy
}
SERVICE_httpproxy_HANDLER_shutdown ()
{
	return 0
}
SERVICE_httpproxy_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_httpproxy_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_EMERALD_PROXY_ADDR="127.0.0.3"
		VAR_EMERALD_PROXY_IF="lo2"
	else
		unset VAR_EMERALD_PROXY_ADDR
		unset VAR_EMERALD_PROXY_IF
	fi
}
#===============================================================================
#  SERVICE: hwinfopps
#  DESCRIPTION: 
#===============================================================================
SERVICE_hwinfopps_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/bin/ksh -c "
		local POLICY_PPS='/pps/system/perimeter/personal/control'
                . /scripts/common.sh
		\${BASEFS}/bin/hw_info_pps
                WAITFOR \"hw_info_inventory\" /pps/services/hw_info/inventory
                local cameraPresent=\$(PPS_VALUE /pps/services/hw_info/inventory \"CAMERA\")
                if [ \"\${cameraPresent}\" == \"none\" ]; then
			if [ ! -f '/pps/system/perimeter/settings/1000-personal/no_camera_variant' ]; then
				local reply
				local policyKey
				WAITFOR \"personal_policy_control\" \${POLICY_PPS}
				exec 5<>\${POLICY_PPS}
				echo \"msg::create_policy_group\nid::nocam\ndat::policy_group_name=no_camera_variant,coexist_with_enterprise=1\" >&5
				while :; do
					reply=\$(cat <&5)
					if [ -n \"\${reply}\" ]; then
						break
					fi
					sleep 1
				done
				exec 5<&-
				policyKey=\$(echo \$reply | sed -e 's/^.*pkey\":\"//g' -e 's/\".*$//g')

				echo \"msg::update\nid::nocam\ndat::updatetype=policy,policy_key=\${policyKey},policy_group_name=no_camera_variant,block_application_use_camera=1,block_app_flashlight=1\" > \${POLICY_PPS}
			fi
		fi
	"
}
SERVICE_hwinfopps_HANDLER_stop ()
{
	Terminate hw_info_pps
}
SERVICE_hwinfopps_HANDLER_shutdown ()
{
	return 0
}
SERVICE_hwinfopps_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_hwinfopps_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: hwinit
#  DESCRIPTION: 
#===============================================================================
SERVICE_hwinit_HANDLER_start ()
{
	if [[ "${VAR_HWINIT_PLATFORM}" == "8960" ]]; then
		CMN_LINK -Psf /var/log/msm8960 /var/log/modem
	fi
	CMN_ON -d ${BASEFS}/bin/ksh -c "
		. ${BASEFS}/scripts/common.sh
		qcnv -i
		if [ "${BOOTMODE}" == "upgrade" ]; then
			sync
			qcnv -f 0
		fi
	"
	if [[ "${VAR_HWINIT_PLATFORM}" == "8974" ]]; then
		${VAR_QCOMLOAD_BINARY} -s hwinit -f ${VAR_QCOMLOAD_CONFIG}
	fi
	CMN_ON -d ${BASEFS}/bin/ssr_policy_mgr -U 409:409 -d ${VAR_SS_POLICY_MGR_MODEM_RAMDUMP_ARGS}
	CMN_ON -d -e VAR_TOOL_POLICY_MGR_TPM_CFG_PATH="${VAR_TOOL_POLICY_MGR_TPM_CFG_PATH}" -e VAR_TOOL_POLICY_MGR_TPM_USER_GROUP_ARGS="${VAR_TOOL_POLICY_MGR_TPM_USER_GROUP_ARGS}" ${BASEFS}/bin/ksh -c "
		. ${BASEFS}/scripts/common.sh
		ADD_GROUP_ACL tpm rx /var/log
		ADD_GROUP_ACL tpm rwx /var/log/msm8960/ramdumps
		ADD_GROUP_ACL tpm rw /dev/slog
		LD_PRELOAD=${BASEFS}/lib/dll/tpm_shim.so CMN_ON -d ${BASEFS}/bin/tool_policy_manager -U ${VAR_TOOL_POLICY_MGR_TPM_USER_GROUP_ARGS} ${VAR_TOOL_POLICY_MGR_TPM_CFG_PATH}
		WAITFOR_ACL \"-m u:smmu_server:w,u:screen:rw,u:ssr_policy_mgr:rw,u:videoCore:w\" /dev/tpm
	" 1>&3 2>&4
	if [[ "${VAR_HWINIT_PLATFORM}" == "8960" ]]; then
		${BASEFS}/usr/sbin/fast_slow_clk ${VAR_FAST_SLOW_CLK_ARGS}

		if [ -n "${VAR_QCOMLOAD_MTP}" ]; then
			${VAR_QCOMLOAD_BINARY} -s mtp -f ${VAR_QCOMLOAD_CONFIG}
		fi

		${VAR_QCOMLOAD_BINARY} -s smemtlmmstate -f ${VAR_QCOMLOAD_CONFIG}
	fi
	if [[ "${VAR_HWINIT_PLATFORM}" == "8974" ]]; then
		CMN_ON -d ${BASEFS}/bin/hdmimon
	fi
}
SERVICE_hwinit_HANDLER_stop ()
{
	return 0
}
SERVICE_hwinit_HANDLER_shutdown ()
{
	return 0
}
SERVICE_hwinit_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_hwinit_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_FAST_SLOW_CLK_ARGS=$(
		case ${PLATFORM_PROCESSOR} in
			(*MSM8974*)
				echo ""
			;;
			(*)
				echo "1"
			;;
		esac
		)
		VAR_HWINIT_PLATFORM=$(
		case ${PLATFORM_PROCESSOR} in
			(*MSM8974*)
				echo "8974"
			;;
			(*)
				echo "8960"
			;;
		esac
		)
		VAR_SS_POLICY_MGR_MODEM_RAMDUMP_ARGS=$(
		case ${PLATFORM_PROCESSOR} in
			(*MSM8930*|*MSM8230*)
				echo "-m 1 -p254"
			;;
			(*MSM8974*)
				echo "-m 1 -p3"
			;;
			(*)
				echo "-m 1 -p2"
			;;
		esac
		)
		VAR_TOOL_POLICY_MGR_TPM_CFG_PATH="--default"
		VAR_TOOL_POLICY_MGR_TPM_USER_GROUP_ARGS=$(
		case ${PLATFORM_PROCESSOR} in
			(*MSM8974*)
				echo "429:429,0,25,31,453,556"
			;;
			(*)
				echo "429:429,0,25,31,453"
			;;
		esac
		)
	else
		unset VAR_FAST_SLOW_CLK_ARGS
		unset VAR_HWINIT_PLATFORM
		unset VAR_SS_POLICY_MGR_MODEM_RAMDUMP_ARGS
		unset VAR_TOOL_POLICY_MGR_TPM_CFG_PATH
		unset VAR_TOOL_POLICY_MGR_TPM_USER_GROUP_ARGS
	fi
}
#===============================================================================
#  SERVICE: hwinit2
#  DESCRIPTION: 
#===============================================================================
SERVICE_hwinit2_HANDLER_start ()
{
	CMN_ON -d -e VAR_RIM_DIAG_MUX_SECURE_ARGS="${VAR_RIM_DIAG_MUX_SECURE_ARGS}" -e VAR_RIM_DIAG_RM_ARGS="${VAR_RIM_DIAG_RM_ARGS}" -e VAR_QCOMLOAD_BINARY="${VAR_QCOMLOAD_BINARY}" -e VAR_QCOMLOAD_CONFIG="${VAR_QCOMLOAD_CONFIG}" -e VAR_MP_FILE_POSTFIX="${VAR_MP_FILE_POSTFIX}" -e VAR_HWINIT2_STAGE="${VAR_HWINIT2_STAGE}" -e VAR_ENABLE_DIAG_MUX="${VAR_ENABLE_DIAG_MUX}" -e IS_INSECUREDEVICE="${IS_INSECUREDEVICE}" -e VAR_LPASS_FILE_POSTFIX="${VAR_LPASS_FILE_POSTFIX}" -e VAR_ACDB_CFG_PATH="${VAR_ACDB_CFG_PATH}" ${VAR_HWINIT2_SCRIPT}
}
SERVICE_hwinit2_HANDLER_stop ()
{
	return 0
}
SERVICE_hwinit2_HANDLER_shutdown ()
{
	return 0
}
SERVICE_hwinit2_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_hwinit2_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_ACDB_CFG_PATH=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					case "${PLATFORM_LOWERCASE}" in
						(mtp8974)
							echo "${BASEFS}/etc/acdb/mtp8974/acdb_cfg"
						;;
						(ontario*)
							echo "${BASEFS}/etc/acdb/ontario/acdb_cfg"
						;;
						(windermere4row*|windermere2row*)
							echo "${BASEFS}/etc/acdb/windermere4row/acdb_cfg"
						;;
						(windermerena*)
							echo "${BASEFS}/etc/acdb/windermere_r132/acdb_cfg"
						;;
						(*)
							echo "${BASEFS}/etc/acdb/windermerena/acdb_cfg"
						;;
					esac
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_ENABLE_DIAG_MUX="yes"
		VAR_HWINIT2_SCRIPT=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8960*|*MSM8930*|*MSM8230*)
					echo "${BASEFS}/scripts/hwinit2_qc8960.sh"
				;;
				(*MSM8974*)
					echo "${BASEFS}/scripts/hwinit2_qc8974.sh"
				;;
				(*)
					echo "${BASEFS}/scripts/hwinit2_qc8960.sh"
				;;
			esac
		)
		VAR_HWINIT2_STAGE=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8960AB*|*MSM8930*|*MSM8230*)
					echo "hwinit2_8960AB"
				;;
				(*MSM8974*)
					echo ""
				;;
				(*)
					echo "hwinit2"
				;;
			esac
		)
		VAR_LPASS_FILE_POSTFIX=$(
			case "${PLATFORM_LOWERCASE}" in
				(khan*|classic*|manitoba*|rio*)
					echo "rda"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_MP_FILE_POSTFIX=$(
			case "${PLATFORM_LOWERCASE}" in
				(aristo | classic* | manitoba*| rio*)
					echo "wtr6"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_RIM_DIAG_MUX_SECURE_ARGS=""
		VAR_RIM_DIAG_RM_ARGS="-l ${BASEFS}/lib/dll/rim_dm_keypress_handler.so -l ${BASEFS}/lib/dll/rim_dm_apn_handler.so"
	else
		unset VAR_ACDB_CFG_PATH
		unset VAR_ENABLE_DIAG_MUX
		unset VAR_HWINIT2_SCRIPT
		unset VAR_HWINIT2_STAGE
		unset VAR_LPASS_FILE_POSTFIX
		unset VAR_MP_FILE_POSTFIX
		unset VAR_RIM_DIAG_MUX_SECURE_ARGS
		unset VAR_RIM_DIAG_RM_ARGS
	fi
}
#===============================================================================
#  SERVICE: imagefs
#  DESCRIPTION: 
#===============================================================================
SERVICE_imagefs_HANDLER_start ()
{
	local corp_liable="$(PPS_VALUE /pps/system/perimeter/settings/1000-personal/policy policy_corporate_liable)"
	if [ ${corp_liable} ]; then
	    local adarp_enabled="$(PPS_VALUE /pps/system/perimeter/settings/1000-personal/policy policy_enable_work_data_lock)"
	    if [ ${adarp_enabled} ]; then
	        local perimeter_status="$(PPS_VALUE /pps/system/perimeter/status corpliable_enterprise)"
	        OIFS2=$IFS; IFS=","; set -A ARRAY ${perimeter_status}; IFS=$OIFS2;
	        if [ ${ARRAY[1]} == "PENDING_DATA_LOCK" ] || \
	           [ ${ARRAY[1]} == "DATA_LOCKED" ] || \
	           [ ${ARRAY[1]} == "LOCKED" ]; then
	            Info "Corp-liable ADARP Locked....skip imagefs start"
	            return
	        fi
	    fi
	fi
	${BASEFS}/bin/imagefs -d -m /fs/sfs/mmsynclite -p ${DEFAULT_ACCOUNT}/db/strg/ -F 0640 -D 0750 -U 80:80,1001,101 -u 80:1001
}
SERVICE_imagefs_HANDLER_stop ()
{
	Terminate imagefs
}
SERVICE_imagefs_HANDLER_shutdown ()
{
	return 0
}
SERVICE_imagefs_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_imagefs_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: impostor
#  DESCRIPTION: 
#===============================================================================
SERVICE_impostor_HANDLER_start ()
{
	${BASEFS}/sbin/impostor
}
SERVICE_impostor_HANDLER_stop ()
{
	Terminate impostor
}
SERVICE_impostor_HANDLER_shutdown ()
{
	return 0
}
SERVICE_impostor_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_impostor_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: inprodflagcheck
#  DESCRIPTION: 
#===============================================================================
SERVICE_inprodflagcheck_HANDLER_start ()
{
	local nav_config="/pps/system/navigator/config"

	[ -d "${PPSDIR}/system/nvram" ] || mkdir -p "${PPSDIR}/system/nvram"

	if ! slay -f -s"${VAR_NVRAM_SIGNAL}" nvram_resource_manager; then

		WAITFOR "NVRAM deviceinfo not present" "${PPSDIR}/system/nvram/deviceinfo"
		WAITFOR "NVRAM osregion not present" "${PPSDIR}/system/nvram/osregion"

		IN_PROD=$(PPS_VALUE /pps/system/nvram/deviceinfo 'InProduction')
		if [ "${IN_PROD}" = "true" ]; then

			echo "autorun::0" >> "${nav_config}"

			Info "Enabling InProduction"
			INPRODUCTION_FLAG="1"

			if [ -n "${VAR_DISABLE_RW_SNAPSHOT}" ]; then
				Info "Disabling snapshot mode on R/W Filesystem"
				chattr -snapshot /
			fi
		fi
	fi

	print "[n]BootUp::booting" >>/pps/system/nvram/osregion
}
SERVICE_inprodflagcheck_HANDLER_stop ()
{
	return 0
}
SERVICE_inprodflagcheck_HANDLER_shutdown ()
{
	return 0
}
SERVICE_inprodflagcheck_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_inprodflagcheck_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_DISABLE_RW_SNAPSHOT="yes"
		VAR_NVRAM_SIGNAL="SIGUSR1"
	else
		unset VAR_DISABLE_RW_SNAPSHOT
		unset VAR_NVRAM_SIGNAL
	fi
}
#===============================================================================
#  SERVICE: input
#  DESCRIPTION: 
#===============================================================================
SERVICE_input_HANDLER_start ()
{
	if [ -z "${MALLOC_ARENA_CACHE_MAXSZ}" ]; then
		MALLOC_ARENA_SIZE=131072 MALLOC_ARENA_CACHE_MAXSZ=2000000 CMN_ON ${VAR_PLAT_APP_LIBC_STRINGS} ${BASEFS}/bin/input_service -U 215:215,1005,1205
	else
		CMN_ON ${VAR_PLAT_APP_LIBC_STRINGS} ${BASEFS}/bin/input_service -U 215:215,1005,1205
	fi
	CMN_ON ${VAR_PLAT_APP_LIBC_STRINGS} ${BASEFS}/bin/imfwk -U 115:115
	ADD_GROUP_ACL input_service rx /accounts/1000/_startup_data/sys
	ADD_GROUP_ACL input_service x /pps/services/phone/private
	ADD_GROUP_ACL input_service x /pps/services/phone/private/lines
}
SERVICE_input_HANDLER_stop ()
{
	Terminate input_service
	Terminate imfwk
}
SERVICE_input_HANDLER_shutdown ()
{
	return 0
}
SERVICE_input_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	[ -d "/pps/services/input/macros" ] && chown input_service:inputmethods /pps/services/input/macros/*
	[ -d "/accounts/1000/_startup_data/sys/input" ] && chown input_service:input_service /accounts/1000/_startup_data/sys/input/*
}
SERVICE_input_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_input_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: invokeproxy
#  DESCRIPTION: 
#===============================================================================
SERVICE_invokeproxy_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/bin/InvokeProxy -U374:365,1005,1000
}
SERVICE_invokeproxy_HANDLER_stop ()
{
	Terminate InvokeProxy
}
SERVICE_invokeproxy_HANDLER_shutdown ()
{
	return 0
}
SERVICE_invokeproxy_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_invokeproxy_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: iopktdroproot
#  DESCRIPTION: 
#===============================================================================
SERVICE_iopktdroproot_HANDLER_start ()
{
	Info "Starting net_drop_root script to determine readiness of participating networking drivers to be able to drop-root and eventually triggering trap-door to let io-pkt drop root"
	CMN_ON -e VAR_IOPKT_BINARY=${VAR_IOPKT_BINARY} ${BASEFS}/scripts/net_drop_root.sh 1>&3 2>&4
}
SERVICE_iopktdroproot_HANDLER_stop ()
{
	return 0
}
SERVICE_iopktdroproot_HANDLER_shutdown ()
{
	return 0
}
SERVICE_iopktdroproot_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_iopktdroproot_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_IOPKT_BINARY="${BASEFS}/sbin/io-pkt-v6-hc"
	else
		unset VAR_IOPKT_BINARY
	fi
}
#===============================================================================
#  SERVICE: ippp
#  DESCRIPTION: 
#===============================================================================
SERVICE_ippp_HANDLER_start ()
{
	CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/sbin/bbio-ippp -U 320:320,321
}
SERVICE_ippp_HANDLER_stop ()
{
	Terminate bbio-ippp
}
SERVICE_ippp_HANDLER_shutdown ()
{
	return 0
}
SERVICE_ippp_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_ippp_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: keyboardimf
#  DESCRIPTION: 
#===============================================================================
SERVICE_keyboardimf_HANDLER_start ()
{
	${BASEFS}/bin/keyboard-imf -U334:0,411,1002
}
SERVICE_keyboardimf_HANDLER_stop ()
{
	Terminate keyboard-imf
}
SERVICE_keyboardimf_HANDLER_shutdown ()
{
	return 0
}
SERVICE_keyboardimf_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_keyboardimf_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: keypad
#  DESCRIPTION: 
#===============================================================================
SERVICE_keypad_HANDLER_start ()
{
	CMN_ON -d ${VAR_KEYPAD_BINARY} ${VAR_KEYPAD_ARGS} > /dev/null 2>&1
}
SERVICE_keypad_HANDLER_stop ()
{
	Terminate ${VAR_KEYPAD_BINARY}
}
SERVICE_keypad_HANDLER_shutdown ()
{
	return 0
}
SERVICE_keypad_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_keypad_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_KEYPAD_ARGS=$(
		case ${PLATFORM_LOWERCASE} in
			(r044 | r084 | r085 | r085devalphac | r092 | r093 | r094 | newport | newark | khan* | windermere*)
				echo "-U 33:418"
			;;
			(classic*)
				echo "-U 33:418 -c ${BASEFS}/etc/system/config/keypad_bb35_classic.conf"
			;;
			(*)
				echo ""
			;;
		esac
		)
		VAR_KEYPAD_BINARY=$(
		case ${PLATFORM_LOWERCASE} in
			(r044 | r084 | r085 | r085devalphac | r092 | r093 | r094 | newport | newark | khan* | classic*)
				echo "${BASEFS}/bin/keypad-pm892x"
			;;
			(windermere*)
				echo "${BASEFS}/bin/keypad-pm8941"
			;;
			(*)
				echo ""
			;;
		esac
		)
	else
		unset VAR_KEYPAD_ARGS
		unset VAR_KEYPAD_BINARY
	fi
}
#===============================================================================
#  SERVICE: launcher
#  DESCRIPTION: 
#===============================================================================
set_default_wallpaper ()
{
	local wp_path="${BASEFS}/usr/share/wallpaper/${VAR_DEVICE_HEIGHT}x${VAR_DEVICE_WIDTH}"

	if [[ ! -e "${wp_path}" ]]; then
		CMN_LINK -Pfs "${BASEFS}/usr/share/wallpaper/1440x1440" "${wp_path}"
	fi

	print "default_wallpaper::${wp_path}/BB_Pattern_Dark.png" >> ${NAV_PPS_CONFIG}
	print "default_work_wallpaper::${wp_path}/BB_Pattern_Work.png" >> ${NAV_PPS_CONFIG}

	CMN_LINK -Pfs "${wp_path}/BB_Pattern_Dark.png" "/accounts/1000/shared/protected_media/wallpaper/BB_Pattern_Dark.jpgp"

	
}
SERVICE_launcher_HANDLER_start ()
{
	local security_mode_arg=""

	if [ "${IS_INSECUREDEVICE}" == "true" ] || [ "${VAR_FORCE_LAUNCHER_INSECURE_MODE}" == "yes" ]; then
		security_mode_arg="-i"
	fi

	pidin in >> ${LOGDIR}/system.info
	print "" >> ${LOGDIR}/system.info
	local var=$(pidin info); var=${var##*BootTime:}; print ${var%%Processes:*} > /var/boottime.txt

	df -P /dev/hd3 ${BASEFS} /dev/hd5 /dev/hd4 /dev/hd2t179 /dev/hd2 /dev/hd1 /dev/hd0 >> ${LOGDIR}/system.info
	local NAV_PPS_CONFIG="/pps/system/navigator/config"

	if [[ -n "${VAR_DEFAULT_PANEL_ORDER}" && -n "${VAR_DEFAULT_PANEL_FILE}" ]]; then
		CMN_LINK -fsP ${VAR_DEFAULT_PANEL_ORDER} ${VAR_DEFAULT_PANEL_FILE}
	fi
	if [[ -n "${VAR_DEFAULT_WORK_PANEL_ORDER}" && -n "${VAR_DEFAULT_WORK_PANEL_FILE}" ]]; then
		CMN_LINK -fsP ${VAR_DEFAULT_WORK_PANEL_ORDER} ${VAR_DEFAULT_WORK_PANEL_FILE}
	fi
	if [[ -n "${VAR_DEFAULT_KIDS_PANEL_ORDER}" && -n "${VAR_DEFAULT_KIDS_PANEL_FILE}" ]]; then
		CMN_LINK -fsP ${VAR_DEFAULT_KIDS_PANEL_ORDER} ${VAR_DEFAULT_KIDS_PANEL_FILE}
	fi

	if [ -n "${VAR_DEVICE_WIDTH}" ]; then
		print "device_width::${VAR_DEVICE_WIDTH}" >> ${NAV_PPS_CONFIG}
	fi
	if [ -n "${VAR_DEVICE_HEIGHT}" ]; then
		print "device_height::${VAR_DEVICE_HEIGHT}" >> ${NAV_PPS_CONFIG}
	fi
	if [ -n "${VAR_SCREEN_ORIENTATION}" ]; then
		print "screenOrientation::${VAR_SCREEN_ORIENTATION}" >> "/pps/services/accelerometer/status"
	fi
	if [ "${VAR_ROTATION_DISABLED}" == "yes" ]; then
		print "rotation_enabled::false" >> ${NAV_PPS_CONFIG}
	else
		print "rotation_enabled::true" >> ${NAV_PPS_CONFIG}
	fi
	local LOCK_ROTATION=`grep lock_rotation ${NAV_PPS_CONFIG} | wc -l`
	if [ ${LOCK_ROTATION} -eq 0 ]; then
		if [ "${VAR_LOCK_ROTATION}" == "yes" ]; then
			print "lock_rotation::1" >> ${NAV_PPS_CONFIG}
		else
			print "lock_rotation::0" >> ${NAV_PPS_CONFIG}
		fi
	fi

	set_default_wallpaper

	if [ -n "${VAR_NAVIGATOR_CONF}" ]; then
		CMN_LINK -sPf "${VAR_NAVIGATOR_CONF}" "${BASEFS}/etc/system/config/nav.conf"
	fi
	if [ -e "${VAR_NAVIGATOR_DEVICE_CONFIG}" ];then
		CMN_LINK -sPf "${VAR_NAVIGATOR_DEVICE_CONFIG}" "${BASEFS}/etc/system/config/homescreen_device_conf.conf"
	fi

	[ "${VAR_DISABLE_OOBE}" == "true" ] && print "autorun::0" >> "${NAV_PPS_CONFIG}"

	local autorun=$(PPS_VALUE "${NAV_PPS_CONFIG}" 'autorun')
	if [ "${autorun}" = "1" ]; then
		local nav_data="/accounts/1000/appdata/sys.navigator/data"
		if [ -e "${nav_data}" ]; then
			rm -rf "${nav_data}"/*
		fi
	fi

	local ecid=$(PPS_VALUE "/pps/system/nvram/deviceinfo" 'ECID')
	local scid=$(PPS_VALUE /pps/services/carriermanager/status_public 'scid')
	if [ "${BOOTMODE}" == "upgrade" ]; then
		if [ "${ecid}" == "538" ] || [ "${scid}" == "538" ]; then
			print "fadeout_timer::310000" >> ${NAV_PPS_CONFIG}
		else
			print "fadeout_timer::300000" >> ${NAV_PPS_CONFIG}
		fi
	else
		if [ "${ecid}" == "538" ] || [ "${scid}" == "538" ]; then
			print "fadeout_timer::90000" >> ${NAV_PPS_CONFIG}
		else
			print "fadeout_timer::0" >> ${NAV_PPS_CONFIG}
		fi
	fi
	CMN_ON -d ${VAR_PLAT_APP_LIBC_STRINGS} -p 12 ${BASEFS}/sbin/launcher -U 89:0,1000,1004,1006,1007,1008,1100,1104,1106,1107,1108,1200,1204,1206,1207,1208,750,751 -m 970 -t 10 -p / -v -b ${security_mode_arg} sys.navigator

	echo "launcher:c:ready" >> /pps/services/pim/main_start
}
SERVICE_launcher_HANDLER_stop ()
{
	local NAVCTRL=/pps/system/navigator/control

	exec 9<> ${NAVCTRL}
	print "msg::terminateAll" >&9
	local COUNT=0
	while ((${COUNT} < 5 )); do
		cat <&9 | grep -q Terminated
		if [ ${?} == 0 ];then
			Info "All Apps Terminated"
			break
		fi
		sleep 1
		COUNT=$((COUNT+=1))
	done
	exec 9>&-

	Terminate navigator

	if [[ -n "${VAR_DEFAULT_PANEL_ORDER}" && -n "${VAR_DEFAULT_PANEL_FILE}" ]]; then
		rm -f "${VAR_DEFAULT_PANEL_FILE}"
	fi
	Terminate launcher
}
SERVICE_launcher_HANDLER_shutdown ()
{
	local NAVCTRL=/pps/system/navigator/control

	exec 9<> ${NAVCTRL}
	print "msg::terminateAll" >&9
	local COUNT=0
	while ((${COUNT} < 5 )); do
		cat <&9 | grep -q Terminated
		if [ ${?} == 0 ];then
			Info "All Apps Terminated"
			break
		fi
		sleep 1
		COUNT=$((COUNT+=1))
	done
	exec 9>&-

	Terminate navigator

	if [[ -n "${VAR_DEFAULT_PANEL_ORDER}" && -n "${VAR_DEFAULT_PANEL_FILE}" ]]; then
		rm -f "${VAR_DEFAULT_PANEL_FILE}"
	fi
	Terminate launcher
}
SERVICE_launcher_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	local NAV_CONFIG="/pps/system/navigator/config"

	cp -vcfp "${BASE_SEED}/var/pps/system/launcher_priority" "/pps/system/launcher_priority"

	for i in urls exts; do
		cp -vcp "${BASE_SEED}/var/pps/system/navigator/${i}" "/pps/system/navigator/${i}"
	done

	cp -vcp ${BASE_SEED}/var/pps/system/filebrowser/exts /pps/system/filebrowser/exts

	[ -e "/pps/system/navigator/corp_urls" ] && rm "/pps/system/navigator/corp_urls"
	[ -e "/pps/system/navigator/corp_exts" ] && rm "/pps/system/navigator/corp_exts"
	[ -e "/pps/services/navigator/status" ] && rm -rf "/pps/services/navigator/status"

	print "demo_on_script::/bin/sh /scripts/demo-mode.sh on" >> ${NAV_CONFIG}
	print "demo_off_script::/bin/sh /scripts/demo-mode.sh off" >> ${NAV_CONFIG}
	print "cleanup_script::/bin/sh /scripts/demo-mode.sh purge" >> ${NAV_CONFIG}

	print "demo_mode:n:0" >> ${NAV_CONFIG}
	print "screensaver:n:0" >> ${NAV_CONFIG}
	print "demo_mode_password::" >> ${NAV_CONFIG}

	print "internal_build::0" >> ${NAV_CONFIG}

	local obj="/pps/system/navigator/applications/web_shortcuts"
	echo "-uri.gmail.052" >> ${obj}
	echo "-uri.hotmail.053" >> ${obj}
	echo "-uri.yahoomail.054" >> ${obj}
	echo "-uri.aol.055" >> ${obj}
	echo "-uri.twitter.061" >> ${obj}

	local obj="/pps/system/settings"
	local hourFormat=$(PPS_GETATTR "hourFormat" ${obj})
	[ -z "${hourFormat}" ] && print hourFormat:n:12 >> ${obj}

	local attributes="dyn_order_files:FORCE dyn_order_triggers:FORCE screensaver screensaver_app screensaver_delay"
	PPS_MERGE_OBJECT "${BASE_SEED}/var${NAV_CONFIG}" "${NAV_CONFIG}" "${attributes}"

	local displayPerimeter=$(PPS_GETATTR "display_perimeter_switcher_dialog" ${NAV_CONFIG})
	[ -z "${displayPerimeter}" ] && print display_perimeter_switcher_dialog::1 >> ${NAV_CONFIG}

	if [[ -e /pps/system/perimeter/settings/1000-enterprise/ ]] || [[ $(PPS_VALUE /pps/system/perimeter/settings/1000-personal/settings 'perimeter_corporate_liable' ) = "1" ]]; then
		cmp_version "${OS_RW_VERSION}" "10.2.1.989"
		local os_rw_v="$?"
		if (( os_rw_v == 2 )); then
			echo "tutorials_done_binary_code:n:15" >> ${NAV_CONFIG}
		else
			echo "tutorials_done_binary_code:n:63" >> ${NAV_CONFIG}
		fi
	else
		echo "tutorials_done_binary_code:n:15" >> ${NAV_CONFIG}
	fi

	cp -vcfp "${BASE_SEED}/var/pps/system/navigator/invoke_defaults" "/pps/system/navigator/invoke_defaults"

	attributes="readonly_defaults:FORCE"
	PPS_MERGE_OBJECT "${BASE_SEED}/var/pps/system/navigator/invoke_user_defaults" "/pps/system/navigator/invoke_user_defaults" "${attributes}"
}
SERVICE_launcher_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_launcher_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_DEFAULT_KIDS_PANEL_FILE="/var/etc/default_kids"
		VAR_DEFAULT_KIDS_PANEL_ORDER=$(
			case "$PLATFORM_LOWERCASE" in
				(r044 | r084 | r085 | r085devalphac | newport | newark | khan* | classic* | r092 | r093 | r094)
					echo "/var/etc/default_order_kids1by1"
				;;
				(aristo | astro | anisio | athos | aramis | astrox | jat* | manitoba* | rio*)
					echo "/var/etc/default_order_kids_4x5"
				;;
				(*)
					echo "/var/etc/default_order_kids"
				;;
			esac
		)
		VAR_DEFAULT_PANEL_FILE="/var/etc/default_personal"
		VAR_DEFAULT_PANEL_ORDER=$(
			case "$PLATFORM_LOWERCASE" in
				(r044 | r084 | r085 | r085devalphac | newport | newark | khan* | classic* | r092 | r093 | r094)
					echo "/var/etc/default_order_personal1by1"
				;;
				(aristo | astro | anisio | athos | aramis | astrox | jat* | manitoba* | rio*)
					echo "/var/etc/default_order_personal_4x5"
				;;
				(*)
					echo "/var/etc/default_order_personal"
				;;
			esac
		)
		VAR_DEFAULT_WORK_PANEL_FILE="/var/etc/default_work"
		VAR_DEFAULT_WORK_PANEL_ORDER=$(
			case "$PLATFORM_LOWERCASE" in
				(r044 | r084 | r085 | r085devalphac | newport | newark | khan* | classic* | r092 | r093 | r094)
					echo "/var/etc/default_order_work1by1"
				;;
				(*)
					echo "/var/etc/default_order_work"
				;;
			esac
		)
		VAR_DISABLE_OOBE=$(
			case "$PLATFORM_LOWERCASE" in
				(ontario*|parana|tigris|euphrates|mjolnir|devalphax)
					echo "true"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_FORCE_LAUNCHER_INSECURE_MODE=""
		VAR_LOCK_ROTATION=$(
			case "${PLATFORM_LOWERCASE}" in
				(windermere*)
					echo "yes"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_NAVIGATOR_CONF=$(
			case "${PLATFORM_LOWERCASE}" in
				(r044 | r084 | r085 | r085devalphac | r092 | r093 | r094 | newport | newark | khan* | classic* | windermere*)
					echo "${BASEFS}/etc/system/config/nav_keypad.conf"
				;;
				(*)
					echo "${BASEFS}/etc/system/config/nav_phone.conf"
				;;
			esac
		)
		VAR_NAVIGATOR_DEVICE_CONFIG=$(
			case "${PLATFORM_LOWERCASE}" in
				(r070 | r069 | r086 | tigris)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_fulltouch_phone.conf"
				;;
				(r085 | r084 | r044 | newport | newark | r085devalphac | r092 | r093 | r094)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_keyboardtouch_phone.conf"
				;;
				(classic*)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_keyboardtouch_classic_phone.conf"
				;;
				(aristo | anisio | athos | astro | astrox | aramis | parana | euphrates | mjolnir | devalphax | manitoba* | rio*)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_thinfulltouch_phone.conf"
				;;
				(jat*)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_thinfulltouch_legpu_phone.conf"
				;;
				(kingrow | kingna)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_king_phone.conf"
				;;
				(khan*)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_khan_phone.conf"
				;;
				(tigris)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_fulltouch_phone.conf"
				;;
				(parana | euphrates | mjolnir | devalphax)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_thinfulltouch_phone.conf"
				;;
				(windermere*)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_keyboardtouch_phone_hi_res.conf"
				;;
				(ontario*)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_fulltouch_phone_hi_res.conf"
				;;
				(*)
					echo "${BASEFS}/usr/hmi/sys.navigator/config/device_fulltouch_phone.conf"
				;;
			esac
		)
		VAR_ROTATION_DISABLED=$(
			case "${PLATFORM_LOWERCASE}" in
				(r044 | r084 | r085 | r085devalphac | newport | newark | khan* | classic* | r092 | r093 | r094 )
					echo "yes"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_SCREEN_ORIENTATION="0"
	else
		unset VAR_DEFAULT_KIDS_PANEL_FILE
		unset VAR_DEFAULT_KIDS_PANEL_ORDER
		unset VAR_DEFAULT_PANEL_FILE
		unset VAR_DEFAULT_PANEL_ORDER
		unset VAR_DEFAULT_WORK_PANEL_FILE
		unset VAR_DEFAULT_WORK_PANEL_ORDER
		unset VAR_DISABLE_OOBE
		unset VAR_FORCE_LAUNCHER_INSECURE_MODE
		unset VAR_LOCK_ROTATION
		unset VAR_NAVIGATOR_CONF
		unset VAR_NAVIGATOR_DEVICE_CONFIG
		unset VAR_ROTATION_DISABLED
		unset VAR_SCREEN_ORIENTATION
	fi
}
#===============================================================================
#  SERVICE: localization
#  DESCRIPTION: 
#===============================================================================
SERVICE_localization_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/usr/bin/localization-service -U 364:364
}
SERVICE_localization_HANDLER_stop ()
{
	Terminate localization-service
}
SERVICE_localization_HANDLER_shutdown ()
{
	return 0
}
SERVICE_localization_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_localization_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: logging
#  DESCRIPTION: 
#===============================================================================
SERVICE_logging_HANDLER_start ()
{
	uname -a > "${LOGDIR}/system.info"
	echo "" >> "${LOGDIR}/system.info"
	[ -e "${BASEFS}/svnrev" ] && cat ${BASEFS}/svnrev >> "${LOGDIR}/system.info"
	[ -e "/dev/shmem/reset_info.txt" ] && cat /dev/shmem/reset_info.txt >> "${LOGDIR}/system.info"
	[ -x "${BASEFS}/usr/bin/sbversion" ] && ${BASEFS}/usr/bin/sbversion >> "${LOGDIR}/system.info"

	[ -x "${BASEFS}/bin/RLogging" ] && CMN_LINK -Pfs "/var/quincy/logs" "${BASEFS}/opt/www/root/log"
}
SERVICE_logging_HANDLER_stop ()
{
	return 0
}
SERVICE_logging_HANDLER_shutdown ()
{
	return 0
}
SERVICE_logging_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_logging_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: mdnsd
#  DESCRIPTION: 
#===============================================================================
SERVICE_mdnsd_HANDLER_start ()
{
	if [ -e ${BASEFS}/usr/sbin/mdnsd ]; then
		CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/usr/sbin/mdnsd -f -U 376:376,1000,750
		CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/usr/sbin/mdnsd -f -e -U 381:381,1200,751
	fi
}
SERVICE_mdnsd_HANDLER_stop ()
{
	Terminate mdnsd
}
SERVICE_mdnsd_HANDLER_shutdown ()
{
	return 0
}
SERVICE_mdnsd_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_mdnsd_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: mediadetection
#  DESCRIPTION: 
#===============================================================================
SERVICE_mediadetection_HANDLER_start ()
{
	ADD_GROUP_ACL filesystem rx /pps/system/nvram
	ADD_GROUP_ACL filesystem r /pps/system/nvram/deviceinfo
	CMN_ON -d ${BASEFS}/bin/fsmon -U 117:117,132,1001,88,427 -p /pps/system/filesystem -n fsmon-notify.so
}
SERVICE_mediadetection_HANDLER_stop ()
{
	Terminate fsmon
}
SERVICE_mediadetection_HANDLER_shutdown ()
{
	return 0
}
SERVICE_mediadetection_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_mediadetection_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: menu
#  DESCRIPTION: 
#===============================================================================
SERVICE_menu_HANDLER_start ()
{
	WAITFOR "/pps/system/navigator/control" /pps/system/navigator/control 2
	CMN_ON -d -u 417:417,200,1000,1001,1200,1201 ${BASEFS}/bin/menu-service
}
SERVICE_menu_HANDLER_stop ()
{
	Terminate menu-service
}
SERVICE_menu_HANDLER_shutdown ()
{
	return 0
}
SERVICE_menu_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_menu_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_MIGRATION_POINT_AFTER="hmi"
	else
		unset VAR_MIGRATION_POINT_AFTER
	fi
}
#===============================================================================
#  SERVICE: mmrenderer
#  DESCRIPTION: 
#===============================================================================
SERVICE_mmrenderer_HANDLER_start ()
{
	WAITFOR "/pps/services/deviceproperties" /pps/services/deviceproperties
	CMN_ON -d ${BASEFS}/usr/bin/drminit -u7 -s -W

	local attr_value="false"
	local enabled=$(${BASEFS}/sbin/mmnvram get AC3_codec_enabled)
	(( ${?} == 0 )) && [ "${enabled}" == "1" ] && attr_value="true"
	echo "enable_ac3:b:${attr_value}" >> /pps/services/multimedia/renderer/settings

	rm -Rf /pps/services/multimedia/renderer/context /pps/services/multimedia/renderer/component

	CMN_ON -d ${VAR_PLAT_APP_LIBC_STRINGS} ${BASEFS}/bin/mm-renderer -c -U 369:99 -N nobody

	echo "msg::mmrender_ready" >> /pps/system/splash
}
SERVICE_mmrenderer_HANDLER_stop ()
{
	Terminate mm-renderer
}
SERVICE_mmrenderer_HANDLER_shutdown ()
{
	return 0
}
SERVICE_mmrenderer_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	local hwid=$(PPS_VALUE /pps/system/nvram/deviceinfo 'HardwareID')
	if [[ "${OS_RW_VERSION}" == 10.0.* ]] && [[ "${OS_VERSION}" == 10.1.* ]] && [[ "${hwid}" == "0x8400240a" || "${hwid}" == "0x8500240a" || "${hwid}" == "0x8700240a" || "${hwid}" == "0x04002607" || "${hwid}" == "0x07002607" ]]; then
		${BASEFS}/sbin/mmnvram "set" AC3_codec_enabled 1
	fi
}
SERVICE_mmrenderer_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_mmrenderer_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: mmrendererinternal
#  DESCRIPTION: 
#===============================================================================
SERVICE_mmrendererinternal_HANDLER_start ()
{
	rm -Rf /pps/services/multimedia/renderer-internal/context /pps/services/multimedia/renderer-internal/component
	CMN_ON -d ${VAR_PLAT_APP_LIBC_STRINGS} ${BASEFS}/bin/mm-renderer -c -U 361:361 -N nobody -o -r /pps/services/multimedia/renderer-internal
}
SERVICE_mmrendererinternal_HANDLER_stop ()
{
	Terminate mm-renderer
}
SERVICE_mmrendererinternal_HANDLER_shutdown ()
{
	return 0
}
SERVICE_mmrendererinternal_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_mmrendererinternal_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: mmsynclite
#  DESCRIPTION: 
#===============================================================================
SERVICE_mmsynclite_HANDLER_start ()
{
	local corp_liable="$(PPS_VALUE /pps/system/perimeter/settings/1000-personal/policy policy_corporate_liable)"
	if [ ${corp_liable} ]; then
	    local adarp_enabled="$(PPS_VALUE /pps/system/perimeter/settings/1000-personal/policy policy_enable_work_data_lock)"
	    if [ ${adarp_enabled} ]; then
	        local perimeter_status="$(PPS_VALUE /pps/system/perimeter/status corpliable_enterprise)"
	        OIFS2=$IFS; IFS=","; set -A ARRAY ${perimeter_status}; IFS=$OIFS2;
	        if [ ${ARRAY[1]} == "PENDING_DATA_LOCK" ] || \
	           [ ${ARRAY[1]} == "DATA_LOCKED" ] || \
	           [ ${ARRAY[1]} == "LOCKED" ]; then
	            Info "Corp-liable ADARP Locked....skip mmsynclite start"
	            return
	        fi
	    fi
	fi
	ADD_GROUP_ACL media r /dev/fsevents
	CMN_ON -d ${VAR_PLAT_APP_LIBC_STRINGS} -p 9 ${BASEFS}/bin/restart ${RESTART_PROCESS_OPTIONS} ${VAR_MMSYNCLITE_BINARY} -U 80:80,1001,101,335,366,1002 ${VAR_MMSYNCLITE_THUMBNAIL_OVERRIDE} ${BASEFS}/etc/system/config/mmsynclite/mmsynclite.cfg
}
SERVICE_mmsynclite_HANDLER_stop ()
{
	Terminate ${VAR_MMSYNCLITE_BINARY}
}
SERVICE_mmsynclite_HANDLER_shutdown ()
{
	return 0
}
SERVICE_mmsynclite_HANDLER_migrate_domainsunlocked ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	set -A gid $(ls -ld /accounts/1000/sharewith/mmsynclite)
	if [ "${gid[3]}" != "media" ]; then
		chgrp -Rh media /accounts/1000/sharewith/mmsynclite/
	fi
}
SERVICE_mmsynclite_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_mmsynclite_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_MMSYNCLITE_BINARY="${BASEFS}/bin/mmsynclite"
		VAR_MMSYNCLITE_THUMBNAIL_OVERRIDE=$(
		case "${PLATFORM_LOWERCASE}" in
			(windermere*|ontario*)
				echo "-f audio:jpeg:768x768,audio:jpeg:352x352,photo:jpeg:352x352,video:jpeg:640x640,video:jpeg:480x480"
			;;
			(*)
				echo ""
			;;
		esac
		)
	else
		unset VAR_MMSYNCLITE_BINARY
		unset VAR_MMSYNCLITE_THUMBNAIL_OVERRIDE
	fi
}
#===============================================================================
#  SERVICE: modem
#  DESCRIPTION: 
#===============================================================================
SERVICE_modem_HANDLER_start ()
{
	CMN_ON -d ${RADIOFS}/scripts/startup.sh start modem 1>&3 2>&4
}
SERVICE_modem_HANDLER_stop ()
{
	return 0
}
SERVICE_modem_HANDLER_shutdown ()
{
	return 0
}
SERVICE_modem_HANDLER_migrate_pps ()
{
	[ "${RADIO_VERSION}" == "${RADIO_RW_VERSION}" ] && return 0
	${RADIOFS}/scripts/startup.sh migrate pps modem 1>&3 2>&4
}
SERVICE_modem_HANDLER_migrate_domainsunlocked ()
{
	[ "${RADIO_VERSION}" == "${RADIO_RW_VERSION}" ] && return 0
	${RADIOFS}/scripts/startup.sh migrate domainsunlocked modem 1>&3 2>&4
}
SERVICE_modem_HANDLER_migrate_hmi ()
{
	[ "${RADIO_VERSION}" == "${RADIO_RW_VERSION}" ] && return 0
	${RADIOFS}/scripts/startup.sh migrate hmi modem 1>&3 2>&4
}
SERVICE_modem_HANDLER_migrate_certmgr ()
{
	[ "${RADIO_VERSION}" == "${RADIO_RW_VERSION}" ] && return 0
	${RADIOFS}/scripts/startup.sh migrate certmgr modem 1>&3 2>&4
}
SERVICE_modem_HANDLER_migrate_filesystem ()
{
	[ "${RADIO_VERSION}" == "${RADIO_RW_VERSION}" ] && return 0
	${RADIOFS}/scripts/startup.sh migrate filesystem modem 1>&3 2>&4
}
SERVICE_modem_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_modem_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: mplog
#  DESCRIPTION: 
#===============================================================================
SERVICE_mplog_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/bin/qct_mplogsvc -U 392:31,556

	ADD_USER_ACL qxdmlogger rwx /accounts/1000/shared
	CMN_ON -d ${BASEFS}/bin/qxdmlogger-msm8960 -U 391:0,25,31,1001
}
SERVICE_mplog_HANDLER_stop ()
{
	Terminate qct_mplogsvc
	Terminate qxdmlogger-msm8960
}
SERVICE_mplog_HANDLER_shutdown ()
{
	return 0
}
SERVICE_mplog_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_mplog_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: mtouch
#  DESCRIPTION: 
#===============================================================================
SERVICE_mtouch_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/bin/mtouch -U 237:237 -c /etc/system/config/mtouch/${VAR_MTOUCH_CONFIG} > /dev/null 2>&1
}
SERVICE_mtouch_HANDLER_stop ()
{
	Terminate mtouch
}
SERVICE_mtouch_HANDLER_shutdown ()
{
	return 0
}
SERVICE_mtouch_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_mtouch_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_MTOUCH_CONFIG=$(
			case "${PLATFORM_LOWERCASE}" in
				(r069|r070|r086|kingna|kingrow)
					echo "lisbon.conf"
				;;
				(r044|r084|r085|r085devalphac|newport|newark|khan*)
					echo "nevada.conf"
				;;
				(classic*)
					echo "classic.conf"
				;;
				(manitoba*)
					echo "manitoba.conf"
				;;
				(rio*)
					echo "rio.conf"
				;;
				(r092|r093|r094)
					echo "rainier.conf"
				;;
				(aristo|astro|anisio|athos|aramis|astrox)
					echo "aristo.conf"
				;;
				(jat*)
					echo "jat.conf"
				;;
				(windermere*)
					echo "windermere.conf"
				;;
				(ontario*)
					echo "ontario.conf"
				;;
				(parana|euphrates|mjolnir)
					echo "parana.conf"
				;;
				(tigris|devalphax)
					echo "tigris.conf"
				;;
				(*)
					echo ""
				;;
			esac
		)
	else
		unset VAR_MTOUCH_CONFIG
	fi
}
#===============================================================================
#  SERVICE: net
#  DESCRIPTION: 
#===============================================================================
SERVICE_net_HANDLER_start ()
{
	local DHCLIENT_CONF_TEMPLATE="${BASEFS}/etc/dhclient.conf"
	local DHCLIENT_CONF="/var/etc/dhclient.conf"
	local PBNAME=$(getconf hostname)
	local DEVICEPIN=""

	if [ "${PBNAME}" == "localhost" ]; then
		WAITFOR "nvram deviceinfo" /pps/system/nvram/deviceinfo 5 WARNING
		DEVICEPIN=$(PPS_VALUE /pps/system/nvram/deviceinfo 'PIN')
		PBNAME="BLACKBERRY-$(echo -ne ${DEVICEPIN} | tail -c -4)"
		setconf hostname "${PBNAME}"
	fi

	cp -p ${DHCLIENT_CONF_TEMPLATE} ${DHCLIENT_CONF}

	local VER=`cat /etc/os.version`
	grep -q 'send vendor-class-identifier' ${DHCLIENT_CONF}
	if [ $? == 1 ]; then
		echo "send vendor-class-identifier \"BlackBerry OS ${VER}\";" >> ${DHCLIENT_CONF}
	else
		sed -i "s#send vendor-class-identifier .*;#send vendor-class-identifier \"BlackBerry OS ${VER}\";#" ${DHCLIENT_CONF}
	fi

	eval ${VAR_IOPKT_WLAN_VARS} VAR_IOPKT_BINARY=${VAR_IOPKT_BINARY} VAR_IOPKT_ARGS=${VAR_IOPKT_ARGS} ${BASEFS}/scripts/net.sh 1>&3 2>&4
}
SERVICE_net_HANDLER_stop ()
{
	return 0
}
SERVICE_net_HANDLER_shutdown ()
{
	return 0
}
SERVICE_net_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_net_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_IOPKT_ARGS="-U\ 82:82,120"
		VAR_IOPKT_BINARY="${BASEFS}/sbin/io-pkt-v6-hc"
		VAR_IOPKT_WLAN_VARS=$(
		echo "VAR_WLAN_DRV_NAME=${VAR_WLAN_DRV_NAME} VAR_WLAN_DEVFAMILY=${VAR_WLAN_DEVFAMILY} \
		VAR_WLAN_CHIP=${VAR_WLAN_CHIP} VAR_WLAN_DEVICE_NAME=${VAR_WLAN_DEVICE_NAME} \
		VAR_WLAN_STAIF=${VAR_WLAN_STAIF} VAR_WLAN_P2PGRPIF=${VAR_WLAN_P2PGRPIF} \
		VAR_WLAN_MHSIF=${VAR_WLAN_MHSIF} VAR_WLAN_APPCPU=${VAR_WLAN_APPCPU}"
		)
	else
		unset VAR_IOPKT_ARGS
		unset VAR_IOPKT_BINARY
		unset VAR_IOPKT_WLAN_VARS
	fi
}
#===============================================================================
#  SERVICE: nfc
#  DESCRIPTION: 
#===============================================================================
SERVICE_nfc_HANDLER_start ()
{
	if [[ "${VAR_NFC_BINARY##*/}" != "nfctest-service" ]]; then
		${VAR_NFC_CTRLINIT_BINARY} -d
		if [[ ${?} == 1 ]]; then
			VAR_NFC_BINARY=${VAR_NFCV3_BINARY}
		fi
	fi
	CMN_ON -d /proc/boot/ksh -c "
		. \"${BASEFS}/scripts/common.sh\"
		WAITFOR \"/dev/radio/cellular/uicc\" /dev/radio/cellular/uicc 60
		ADD_USER_ACL nfc rw /dev/radio/cellular/uicc /dev/nvram
		${VAR_NFC_BINARY} -U 360:360,1005,1205,1001
	"
}
SERVICE_nfc_HANDLER_stop ()
{
	Terminate ${VAR_NFC_BINARY}
	Terminate ${VAR_NFCV3_BINARY}
}
SERVICE_nfc_HANDLER_shutdown ()
{
	return 0
}
SERVICE_nfc_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_nfc_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_NFCV3_BINARY="${BASEFS}/usr/bin/nfcservice-nfca3"
		VAR_NFC_BINARY="${BASEFS}/usr/bin/nfcservice"
		VAR_NFC_CTRLINIT_BINARY="${BASEFS}/usr/bin/nfc_ctrlinit"
	else
		unset VAR_NFCV3_BINARY
		unset VAR_NFC_BINARY
		unset VAR_NFC_CTRLINIT_BINARY
	fi
}
#===============================================================================
#  SERVICE: nfca
#  DESCRIPTION: 
#===============================================================================
SERVICE_nfca_HANDLER_start ()
{
	if [ -n "${VAR_NFC_CTRLINIT_BINARY}" ] && [ -z "${SERVICE_NFC_DISABLED}" ]; then
		${VAR_NFC_CTRLINIT_BINARY}  # Reset NFC controller to allow SIM power pass through
	fi
}
SERVICE_nfca_HANDLER_stop ()
{
	return 0
}
SERVICE_nfca_HANDLER_shutdown ()
{
	return 0
}
SERVICE_nfca_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_nfca_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_NFC_CTRLINIT_BINARY="${BASEFS}/usr/bin/nfc_ctrlinit"
	else
		unset VAR_NFC_CTRLINIT_BINARY
	fi
}
#===============================================================================
#  SERVICE: nfcterminate
#  DESCRIPTION: 
#===============================================================================
SERVICE_nfcterminate_HANDLER_start ()
{
	return 0
}
SERVICE_nfcterminate_HANDLER_stop ()
{
	return 0
}
SERVICE_nfcterminate_HANDLER_shutdown ()
{
        Terminate nfcservice-nfca3 30 0.1
        Terminate nfcservice 30 0.1
}
SERVICE_nfcterminate_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_nfcterminate_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: notifications
#  DESCRIPTION: 
#===============================================================================
SERVICE_notifications_HANDLER_start ()
{
	[ "${OS_RW_VERSION}" != "" ] && [ "${OS_VERSION}" != "" ] && [ "${OS_VERSION}" != "${OS_RW_VERSION}" ] && MIGRATION_ARG="-m ${OS_VERSION}:${OS_RW_VERSION}";
	CMN_ON -u 361:361,335,1002,366,200,1000,1001,1205 -A setuid,allow,noinherit,nonroot:361,823 -e MMRENDERER=/pps/services/multimedia/renderer-internal/control ${BASEFS}/usr/bin/notification_service ${MIGRATION_ARG}
}
SERVICE_notifications_HANDLER_stop ()
{
	Terminate notification_service
}
SERVICE_notifications_HANDLER_shutdown ()
{
	return 0
}
SERVICE_notifications_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	attributes="bedsideprofile preview preview_mirror_mode lockscreen fav_mode_list"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/global /pps/services/notify/settings/global "${attributes}"

	attributes="skip preview"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.messages /pps/services/notify/settings/cat.messages "${attributes}"

	attributes="display:FORCE preview"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.reminders /pps/services/notify/settings/cat.reminders "${attributes}"

	attributes="preview"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.bbm /pps/services/notify/settings/cat.bbm "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.bbprotect /pps/services/notify/settings/cat.bbprotect "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.cfs /pps/services/notify/settings/cat.cfs "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.facebook /pps/services/notify/settings/cat.facebook "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.linkedin /pps/services/notify/settings/cat.linkedin "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.networking /pps/services/notify/settings/cat.networking "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.nfc /pps/services/notify/settings/cat.nfc "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.offcategory /pps/services/notify/settings/cat.offcategory "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.powerauth /pps/services/notify/settings/cat.powerauth "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.stk /pps/services/notify/settings/cat.stk "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.airservices /pps/services/notify/settings/cat.sys.airservices "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.appworld /pps/services/notify/settings/cat.sys.appworld "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.cfs.enterprise /pps/services/notify/settings/cat.sys.cfs.enterprise "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.coreServices2 /pps/services/notify/settings/cat.sys.coreServices2 "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.pin /pps/services/notify/settings/cat.sys.pin "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.printoutstogo /pps/services/notify/settings/cat.sys.printoutstogo "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.service /pps/services/notify/settings/cat.sys.service "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.vvm /pps/services/notify/settings/cat.sys.vvm "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.system /pps/services/notify/settings/cat.system "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.tethering /pps/services/notify/settings/cat.tethering "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.text /pps/services/notify/settings/cat.text "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.timesync /pps/services/notify/settings/cat.timesync "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.twitter /pps/services/notify/settings/cat.twitter "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.voicemail /pps/services/notify/settings/cat.voicemail "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.wlan_manager /pps/services/notify/settings/cat.wlan_manager "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/mode.normal /pps/services/notify/settings/mode.normal "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/mode.phoneonly /pps/services/notify/settings/mode.phoneonly "${attributes}"

	attributes="preview:FORCE vib_pattern:FORCE vib_len:FORCE"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.phone /pps/services/notify/settings/cat.phone "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.videochat /pps/services/notify/settings/cat.videochat "${attributes}"

	attributes="vib_pattern"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/evt.emergency.system /pps/services/notify/settings/evt.emergency.system "${attributes}"

	attributes="priority:FORCE"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/evt.emergency.sys.chat /pps/services/notify/settings/evt.emergency.sys.chat "${attributes}"

	attributes="sound_mutable:FORCE vibrate_mutable:FORCE sound:FORCE vibrate:FORCE preview"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/mode.silent /pps/services/notify/settings/mode.silent "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/mode.vibrate /pps/services/notify/settings/mode.vibrate "${attributes}"

	attributes="sound_mutable:FORCE vibrate_mutable:FORCE led_mutable:FORCE preview_mutable:FORCE sound:FORCE vibrate:FORCE led:FORCE preview:FORCE"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/mode.alertsoff /pps/services/notify/settings/mode.alertsoff "${attributes}"

	attributes="visible:FORCE"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.pin /pps/services/notify/settings/cat.sys.pin "${attributes}"

	attributes="volume priority"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/cat.level1 /pps/services/notify/settings/cat.level1 "${attributes}"

	attributes="display_name description"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/mode.silent /pps/services/notify/settings/mode.silent "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/mode.vibrate /pps/services/notify/settings/mode.vibrate "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/mode.alertsoff /pps/services/notify/settings/mode.alertsoff "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/mode.normal /pps/services/notify/settings/mode.normal "${attributes}"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/services/notify/settings/mode.phoneonly /pps/services/notify/settings/mode.phoneonly "${attributes}"

	[ -e /pps/services/notify/settings/evt._all_.200 ] && rm -f /pps/services/notify/settings/evt._all_.200
	[ -e /pps/services/notify/settings/evt._all_.25 ] && rm -f /pps/services/notify/settings/evt._all_.25
	[ -e /pps/services/notify/settings/evt._all_.23 ] && rm -f /pps/services/notify/settings/evt._all_.23
	[ -e /pps/services/notify/settings/evt._all_.8 ] && rm -f /pps/services/notify/settings/evt._all_.8

	[ -e /pps/services/notify/settings/evt.alert.sys.bbm ] && rm -f /pps/services/notify/settings/evt.alert.sys.bbm
	[ -e /pps/services/notify/settings/evt.broadcast.sys.bbm ] && rm -f /pps/services/notify/settings/evt.broadcast.sys.bbm
	[ -e /pps/services/notify/settings/evt.chatinvite.sys.bbm ] && rm -f /pps/services/notify/settings/evt.chatinvite.sys.bbm
	[ -e /pps/services/notify/settings/evt.message.sys.bbm ] && rm -f /pps/services/notify/settings/evt.message.sys.bbm

	[ -e /pps/services/notify/settings/cat.sys.games ] && rm -f /pps/services/notify/settings/cat.sys.games

	if [ -e /pps/services/notify/settings/cat.messages ]; then
		cp -vpf /pps/services/notify/settings/cat.messages /pps/services/notify/settings/ota.cat.messages
	fi

	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/act.25 /pps/services/notify/settings/act.25
	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/act.23 /pps/services/notify/settings/act.23
	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/act.13 /pps/services/notify/settings/act.13
	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/act.8 /pps/services/notify/settings/act.8

	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/cat.messages /pps/services/notify/settings/cat.messages

	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/cat.bbm /pps/services/notify/settings/cat.bbm

	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.airservices /pps/services/notify/settings/cat.sys.airservices

	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.service /pps/services/notify/settings/cat.sys.service
	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/evt.toast.sys.service /pps/services/notify/settings/evt.toast.sys.service
	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/evt.uib.sys.service /pps/services/notify/settings/evt.uib.sys.service
	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/evt.system.facebook /pps/services/notify/settings/evt.system.facebook
	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/evt.system.linkedin /pps/services/notify/settings/evt.system.linkedin
	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/evt.system.twitter /pps/services/notify/settings/evt.system.twitter
	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/cat.sys.pim.contacts /pps/services/notify/settings/cat.sys.pim.contacts
	cp -vpf ${BASE_SEED}/var/pps/services/notify/settings/evt._all_.sys.pim.contacts /pps/services/notify/settings/evt._all_.sys.pim.contacts
}
SERVICE_notifications_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_notifications_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: nowplaying
#  DESCRIPTION: 
#===============================================================================
SERVICE_nowplaying_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/usr/sbin/nowplaying -U 393:393,361,521,1001,1101,1201,1005,1205
}
SERVICE_nowplaying_HANDLER_stop ()
{
	Terminate nowplaying
}
SERVICE_nowplaying_HANDLER_shutdown ()
{
	return 0
}
SERVICE_nowplaying_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_nowplaying_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: pathtrust
#  DESCRIPTION: 
#===============================================================================
SERVICE_pathtrust_HANDLER_start ()
{
	if [ "${BOOTMODE}" != "upgrade" ]; then
		/proc/boot/pathtrust.sh ROOTFS
		/proc/boot/pathtrust.sh LOCKDOWN
	fi
}
SERVICE_pathtrust_HANDLER_stop ()
{
	return 0
}
SERVICE_pathtrust_HANDLER_shutdown ()
{
	return 0
}
SERVICE_pathtrust_HANDLER_migrate_activator ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	if [ "${BOOTMODE}" == "upgrade" ]; then
		/proc/boot/pathtrust.sh ROOTFS
		/proc/boot/pathtrust.sh LOCKDOWN
	fi
}
SERVICE_pathtrust_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_pathtrust_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: perimeter
#  DESCRIPTION: 
#===============================================================================
launch_domain_migration_scripts ()
{

	Info "--------------------------------"
	Info "Starting DOMAIN migration scripts"
	Info "--------------------------------"
	. ${BASEFS}/scripts/domain_migration.sh
	RET_VAL=$?
	case ${RET_VAL} in
		(0)
			Info "Completed DOMAIN migration scripts for migration-point ${1} with return status set to ${VAR_DOMAIN_MIGRATION_ERRMSG}"
		;;
		(1)
			Error "Failed to complete DOMAIN migrations with error-msg=${VAR_DOMAIN_MIGRATION_ERRMSG}"
			return 1
		;;
		(99)
			Error "!! No space left on device !! Failed to complete DOMAIN migrations with error-msg=${VAR_DOMAIN_MIGRATION_ERRMSG}"
			check_sanity -1 "${VAR_DOMAIN_MIGRATION_ERRMSG}"
		;;
		(*)
			Warning "DOMAIN migration returned status : ${VAR_DOMAIN_MIGRATION_ERRMSG}"
			return
		;;
	esac

	Info "----------------------------------"
	Info "DOMAIN migration process completed"
	Info "----------------------------------"

	return
}
SERVICE_perimeter_HANDLER_start ()
{
	${BASEFS}/sbin/perimeter_mgr
}
SERVICE_perimeter_HANDLER_stop ()
{
	Terminate perimeter_mgr
}
SERVICE_perimeter_HANDLER_shutdown ()
{
	return 0
}
SERVICE_perimeter_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_perimeter_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_MIGRATION_POINT_AFTER="domainsunlocked"
		VAR_PRE_MIGRATION_HOOK="launch_domain_migration_scripts"
	else
		unset VAR_MIGRATION_POINT_AFTER
		unset VAR_PRE_MIGRATION_HOOK
	fi
}
#===============================================================================
#  SERVICE: perimeterappupdate
#  DESCRIPTION: 
#===============================================================================
SERVICE_perimeterappupdate_HANDLER_start ()
{
	local enterprise_bars_dir="${BASEFS}/seed/bars/enterprise"
	[[ "${BOOTMODE}" != "upgrade" ]] && return 0

	local enterprise_cfg="$(PPS_VALUE /pps/system/perimeter/status enterprise)"
	if [[ -z "${enterprise_cfg}" ]]; then
		local enterprise_cfg="$(PPS_VALUE /pps/system/perimeter/status corpliable_enterprise)"
	fi
	[[ -z "${enterprise_cfg}" ]] && return 0

	if [[ "${enterprise_cfg}" = *LOCKED_HARD* ]]; then
		Warning "Perimeter is LOCKED_HARD, cannot update/install apps"
		return 0
	fi
	local perimeter_guid="$(PPS_VALUE /pps/system/perimeter/settings/1000-enterprise/settings perimeter_guid)"
	if [ -z  "${perimeter_guid}" ]; then
		Warning "No perimeter guid set, cannot update/install apps"
		return 0
	fi

	local corp_liable="$(PPS_VALUE /pps/system/perimeter/settings/1000-personal/policy policy_corporate_liable)"

	local installer_version="$(sud_get_installer_version)"

	local registered_apps="$(sud_get_registerd_applications)"

	for bar in ${enterprise_bars_dir}/*.bar; do
		Info "Checking '${bar}' for install/update"
		local bar_info="$(sud_get_bar_info ${bar})"
		if (( "${?}" != 0 )); then
			Warning "Could not get info for '${bar}'"
			continue
		fi

		bar_package_id="$(sud_get_bar_info_value "${bar_info}" PACKAGE_ID)"
		[[ "${?}" != "0" || -z "${bar_package_id}" ]] && continue
		bar_package_version="$(sud_get_bar_info_value "${bar_info}" PACKAGE_VERSION)"

		local package_registrations="$(sud_get_package_registrations "${registered_apps}" ${bar_package_id})"

		if [ -n "${package_registrations}" ]; then
			local old_ifs=${IFS}; IFS=${NEWLINE}
			for registered_pkg in "${package_registrations}"; do
				local app_info="$(sud_get_package_info "${registered_pkg}")"

				local app_package_version="$(sud_get_package_info_value "${app_info}" PACKAGE_VERSION ${installer_version})"
				local app_package_perimeter="$(sud_get_package_info_value "${app_info}" PACKAGE_PERIMETER ${installer_version})"
				local app_package_permanent="$(sud_get_package_info_value "${app_info}" PACKAGE_PERMANENT ${installer_version})"

				cmp_version "${bar_package_version}" "${app_package_version}"
				if (( ${?} == 1 )); then
					Info "'${bar}' version '${bar_package_version}' is greater than installed version '${app_package_version}', updating package in perimeter '${app_package_perimeter}'"

					case ${app_package_perimeter} in
						(enterprise)
							[ "${app_package_permanent}" == "1" ] && local permflag="-P"
							sud_install_package_2 -T 50 -p -D -E ${permflag} "-e${perimeter_guid}" "${bar}"
						;;
						(personal)
							sud_install_package_2 -T 50 -p -D "-e${perimeter_guid}" "${bar}"
						;;
						(*)
							Info "Unknown permimeter, skipping update"
						;;
					esac
				fi
			done
			IFS=${old_ifs}
		else
			Info "'${bar}' is not installed, skipping, install functionality disabled."
			continue

			if [ "${corp_liable}" == "1" ]; then
				sud_install_package_2 -p -T50 -D "-e${perimeter_guid}" "${bar}"
			else
				[ "${app_package_permanent}" == "1" ] && local permflag="-P"
				sud_install_package_2 -p -T50 -D -E ${permflag} "-e${perimeter_guid}" "${bar}"
			fi
		fi
	done
	${BASEFS}/scripts/cfs-enterprise.sh unlock
}
SERVICE_perimeterappupdate_HANDLER_stop ()
{
	return 0
}
SERVICE_perimeterappupdate_HANDLER_shutdown ()
{
	return 0
}
SERVICE_perimeterappupdate_HANDLER_migrate_domainsunlocked ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	for package in "sys.videoplayer.gYABgEydozZr9q.ClZkrItC9LMM" "sys.airtunes.gYABgCWWhIycHhiFjXeIyW1Qvpo" "sys.rim.bb.app.passwordkeeper.gYABgJtrjGfiMgci60x_u4ACNDs"; do
		[ -n "$(sed -n "/${package}::dual/p" /etc/perimeter/perimeter_applications)" ] || sed -i -e "/${package}/d" /accounts/1000/appdata/sys.navigator/data/core.work

		if [ -e "/accounts/1000/appdata/${package}" ]; then
			chgrp -h search "/accounts/1000/sharewith/search/${package}"
			chgrp -h media "/accounts/1000/sharewith/mmsynclite/${package}"
			chgrp -h bluetooth "/accounts/1000/sharewith/bluetooth/${package}"
			chgrp -h pim "/accounts/1000/sharewith/pim/${package}"
			chgrp -h dlna "/accounts/1000/sharewith/media/${package}"
			chgrp -h wfdirect "/accounts/1000/sharewith/wifidirect/${package}"
			chgrp -h 1000_config "/accounts/1000/config/${package}"
		fi
	done

	chgrp -h 1000_shared "/accounts/1000/db"
	chgrp -h 1000_shared "/accounts/1000/shared"
}
SERVICE_perimeterappupdate_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_perimeterappupdate_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: pim
#  DESCRIPTION: 
#===============================================================================
SERVICE_pim_HANDLER_start ()
{
	WAITFOR "bootsplash" /dev/bootsplash 2
	echo '{"command":"textrenderer", "data":"2"}' >> /dev/bootsplash

	WAITFOR "/dev/authman" /dev/authman
	sud_wait_for_job_completion zoneinfo
	${BASEFS}/sbin/authctl defapp 202 200 sys.service.pim sys sys 0 access_social_connect_services access_managed_credentials_enterprise access_bbid_pii access_tagging_service
	${BASEFS}/scripts/pim.sh start "${ENABLE_BMETRICS}" "${VAR_PLAT_APP_LIBC_STRINGS}" "${RESTART_PROCESS_OPTIONS}" 1>&3 2>&4
}
SERVICE_pim_HANDLER_stop ()
{
	${BASEFS}/scripts/pim.sh stop 1>&3 2>&4
}
SERVICE_pim_HANDLER_shutdown ()
{
	return 0
}
SERVICE_pim_HANDLER_migrate_domainsunlocked ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	${BASEFS}/scripts/pim_upgrade.sh pimcore
}
SERVICE_pim_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_pim_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: pimpost
#  DESCRIPTION: 
#===============================================================================
SERVICE_pimpost_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/scripts/pim.sh postlauncher 1>&3 2>&4
}
SERVICE_pimpost_HANDLER_stop ()
{
	return 0
}
SERVICE_pimpost_HANDLER_shutdown ()
{
	return 0
}
SERVICE_pimpost_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_pimpost_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: pnsagent
#  DESCRIPTION: 
#===============================================================================
SERVICE_pnsagent_HANDLER_start ()
{
	ADD_GROUP_ACL pnsagent rw \
	    /accounts/1000/sysdata/pnsagent \
	    /accounts/1000/_operational_data/sysdata/pnsagent \
	    /accounts/1000/_queue_data/sysdata/pnsagent \
	    /accounts/1000/_startup_data/sysdata/pnsagent
	CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/usr/bin/pnsagent -U 44:44,320,1002,1006,1007,1008
	if [ -d "/accounts/1000-enterprise" ]; then
	    ADD_GROUP_ACL pnsagent rw \
		/accounts/1000-enterprise/sysdata/pnsagent \
		/accounts/1000-enterprise/_operational_data/sysdata/pnsagent \
		/accounts/1000-enterprise/_queue_data/sysdata/pnsagent \
		/accounts/1000-enterprise/_startup_data/sysdata/pnsagent
	fi
	CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/usr/bin/pnsagent -E -U 44:44,320,1202,1206,1207,1208
}
SERVICE_pnsagent_HANDLER_stop ()
{
	Terminate pnsagent
}
SERVICE_pnsagent_HANDLER_shutdown ()
{
	return 0
}
SERVICE_pnsagent_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	${BASEFS}/usr/bin/python3.2 ${BASEFS}/scripts/startup-support/pnsagent_migrate.py "${OS_RW_VERSION}" "${OS_VERSION}"
	[ ${?} == 1 ] && Warning "pnsagent migration failure"
}
SERVICE_pnsagent_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_pnsagent_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: powerbrain
#  DESCRIPTION: 
#===============================================================================
SERVICE_powerbrain_HANDLER_start ()
{
	if [ ! -e "/dev/backlight" ]; then
		Info "Starting backlight"
		CMN_ON -d ${BASEFS}/sbin/backlight -U 332:332,113
		WAITFOR "/dev/backlight" /dev/backlight 4
	fi
	if [ -f "${VAR_GLO_CONF}" ]; then
		CMN_LINK -Psf "${VAR_GLO_CONF}" "${BASEFS}/etc/system/config/glo/active.conf"
	fi
	CMN_ON -d ${BASEFS}/bin/power_brain -U 333:333,119
}
SERVICE_powerbrain_HANDLER_stop ()
{
	[ -e "/dev/backlight" ] && Terminate backlight
	Terminate power_brain
}
SERVICE_powerbrain_HANDLER_shutdown ()
{
	return 0
}
SERVICE_powerbrain_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_powerbrain_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_GLO_CONF=$(
		case ${PLATFORM_LOWERCASE} in
			(r069 | r070 | r086 | kingna | kingrow)
				echo "${BASEFS}/etc/system/config/glo/l-series.conf"
			;;
			(r044 | r084 | r085 | r085devalphac | newport | newark | khan*)
				echo "${BASEFS}/etc/system/config/glo/n-series.conf"
			;;
			(r092 | r093 | r094)
				echo "${BASEFS}/etc/system/config/glo/r-series.conf"
			;;
			(aristo | astro | anisio | athos | aramis | astrox)
				echo "${BASEFS}/etc/system/config/glo/a-series.conf"
			;;
			(jat*)
				echo "${BASEFS}/etc/system/config/glo/jat.conf"
			;;
			(classic*)
				echo "${BASEFS}/etc/system/config/glo/classic.conf"
			;;
			(manitoba*)
				echo "${BASEFS}/etc/system/config/glo/manitoba.conf"
			;;
			(rio*)
				echo "${BASEFS}/etc/system/config/glo/rio.conf"
			;;
			(ontario*)
				echo "${BASEFS}/etc/system/config/glo/ontario.conf"
			;;
			(windermere2* | windermere4*)
				echo "${BASEFS}/etc/system/config/glo/oslo.conf"
			;;
			(windermere*)
				echo "${BASEFS}/etc/system/config/glo/windermere.conf"
			;;
			(*)
				echo ""
			;;
		esac
		)
	else
		unset VAR_GLO_CONF
	fi
}
#===============================================================================
#  SERVICE: pps
#  DESCRIPTION: 
#===============================================================================
SERVICE_pps_HANDLER_start ()
{
	if ! slay -f -sNULL pps; then
		return 0
	fi
	WAITFOR "${PPSPDIR}" ${PPSPDIR}
	[ -d ${PPSPDIR} ] || mkdir -p ${PPSPDIR}

	rm -rf ${PPSDIR}

	ADD_USER_ACL pps --x /var/run/
	ADD_USER_ACL pps rwx /var/run/pps/
	local pps_configs="-A ${BASEFS}/etc/pps.conf"
	[ -e "${RADIOFS}/etc/pps.conf" ] && pps_configs="${pps_configs} -A ${RADIOFS}/etc/pps.conf"
	${BASEFS}/usr/sbin/pps -U 339:86 ${VAR_PPS_DEBUG_LEVEL} -C -l 2 -t 300000 -T 60000 -p ${PPSPDIR} -D /var/run/pps ${pps_configs}
	WAITFOR "pps" ${PPSDIR} 90

	echo '[n]dev_mode_enabled:b:false' >> ${PPSDIR}/system/development/devmode

	CMN_LINK -Pfs /pps/system/air/nativeWindows ${BASEFS}/air/nativeWindows
	CMN_LINK -Pfs /pps/system/air/nativeExtensions ${BASEFS}/air/nativeExtensions
	if [ -n "${VAR_DO_CHECK_SANITY}" ]; then
		check_sanity 100
	fi

	/proc/boot/pathtrust.sh PPS_LOCKDOWN
}
SERVICE_pps_HANDLER_stop ()
{
	Terminate pps
}
SERVICE_pps_HANDLER_shutdown ()
{
	touch /pps/.flush 2> /dev/null
	sync
}
SERVICE_pps_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	Print "Adding new PPS seeded objects"
	cp -vcpRX ${BASE_SEED}/var/pps/* /pps

	if [ "${BOOTMODE}" == "upgrade" ] && [ -e "${VAR_PPS_OTAINFO}" ]; then
		local session_cnt=$(PPS_VALUE ${VAR_PPS_OTAINFO} 'SessionCount')
		if [[ -z ${session_cnt} ]]; then
			Print "Initialize otainfo pps object"
			${BASEFS}/scripts/ota_info_pps.sh startup
		fi
	fi
}
SERVICE_pps_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	rm -f ${PPSPDIR}/services@*/input@*/numseq@* ${PPSPDIR}/services@*/input@*/numseq >/dev/null 2>&1
}
SERVICE_pps_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_pps_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_MIGRATION_POINT_AFTER="pps"
		VAR_PPS_DEBUG_LEVEL=""
		VAR_PPS_OTAINFO="/pps/system/ota/otainfo"
	else
		unset VAR_MIGRATION_POINT_AFTER
		unset VAR_PPS_DEBUG_LEVEL
		unset VAR_PPS_OTAINFO
	fi
}
#===============================================================================
#  SERVICE: pty
#  DESCRIPTION: 
#===============================================================================
SERVICE_pty_HANDLER_start ()
{
	devc-pty -U devc-pty
	WAITFOR "devc-pty" /dev/ttyp0
}
SERVICE_pty_HANDLER_stop ()
{
	Terminate devc-pty
}
SERVICE_pty_HANDLER_shutdown ()
{
	return 0
}
SERVICE_pty_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_pty_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: quip
#  DESCRIPTION: 
#===============================================================================
SERVICE_quip_HANDLER_start ()
{
        if [ -e ${LOGDIR}/slogger2_buffer_reset_persisted.tmp ]; then
            ${BASEFS}/bin/slog2info -d ${LOGDIR}/slogger2_buffer_reset_persisted.tmp/ > ${LOGDIR}/slogger2_saved_reset_persisted.tmp
            ${BASEFS}/bin/rm -rf ${LOGDIR}/slogger2_buffer_reset_persisted.tmp/
        fi

	[ -L "${VAR_QUIP}" ] && rm -f "${VAR_QUIP}"
	RESTART_OPTIONS=${RESTART_PROCESS_OPTIONS} CMN_ON -d "${VAR_QUIP}" -U 29:25 start
}
SERVICE_quip_HANDLER_stop ()
{
	"${VAR_QUIP}" stop
}
SERVICE_quip_HANDLER_shutdown ()
{
	return 0
}
SERVICE_quip_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_quip_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_QUIP="${BASEFS}/scripts/quip.sh"
	else
		unset VAR_QUIP
	fi
}
#===============================================================================
#  SERVICE: racd
#  DESCRIPTION: 
#===============================================================================
SERVICE_racd_HANDLER_start ()
{
	[ "${VAR_PROTECT_DISABLED}" == "1" ] && return 0 # don't start protect service if policy_block_blackberry_protect is set to 1

	ADD_GROUP_ACL racd rx /var/javadevicemigration
	ADD_GROUP_ACL racd rwx /var/javadevicemigration/databases
	CMN_ON -d -u 399:399,427,1005,368 ${BASEFS}/bin/racd
}
SERVICE_racd_HANDLER_stop ()
{
	[ "${VAR_PROTECT_DISABLED}" != "1" ] && Terminate racd
}
SERVICE_racd_HANDLER_shutdown ()
{
	return 0
}
SERVICE_racd_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	[ -e /pps/services/notify/settings/evt.alertdialog.sys.service.bbprotect ] && rm -f /pps/services/notify/settings/evt.alertdialog.sys.service.bbprotect
}
SERVICE_racd_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	cp -vcpf ${BASE_SEED}/var/remote-admin/* /var/remote-admin
}
SERVICE_racd_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_racd_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_PROTECT_DISABLED=$(
			echo $(PPS_VALUE "/pps/system/perimeter/settings/1000-personal/policy" "policy_block_blackberry_protect")
		)
	else
		unset VAR_PROTECT_DISABLED
	fi
}
#===============================================================================
#  SERVICE: radio
#  DESCRIPTION: 
#===============================================================================
SERVICE_radio_HANDLER_start ()
{
	CMN_ON -d ${RADIOFS}/scripts/startup.sh start "radio" 1>&3 2>&4
}
SERVICE_radio_HANDLER_stop ()
{
	return 0
}
SERVICE_radio_HANDLER_shutdown ()
{
	return 0
}
SERVICE_radio_HANDLER_migrate_pps ()
{
	[ "${RADIO_VERSION}" == "${RADIO_RW_VERSION}" ] && return 0
	Info "Adding new PPS seeded objects"
	cp -vcpRX /radio/seed/rootfs/var/pps/* /pps
	${RADIOFS}/scripts/startup.sh migrate pps "radio" 1>&3 2>&4
}
SERVICE_radio_HANDLER_migrate_domainsunlocked ()
{
	[ "${RADIO_VERSION}" == "${RADIO_RW_VERSION}" ] && return 0
	${RADIOFS}/scripts/startup.sh migrate domainsunlocked "radio" 1>&3 2>&4
}
SERVICE_radio_HANDLER_migrate_hmi ()
{
	[ "${RADIO_VERSION}" == "${RADIO_RW_VERSION}" ] && return 0
	${RADIOFS}/scripts/startup.sh migrate hmi "radio" 1>&3 2>&4
}
SERVICE_radio_HANDLER_migrate_certmgr ()
{
	[ "${RADIO_VERSION}" == "${RADIO_RW_VERSION}" ] && return 0
	${RADIOFS}/scripts/startup.sh migrate certmgr "radio" 1>&3 2>&4
}
SERVICE_radio_HANDLER_migrate_filesystem ()
{
	[ "${RADIO_VERSION}" == "${RADIO_RW_VERSION}" ] && return 0
	Info "RADIO FS MIGRATE -- RADIO VERSION: ${RADIO_VERSION} USERFS VERSION: ${RADIO_RW_VERSION}"
	migrate_auto_copy "${RADIOFS}/seed/rootfs" "system"
	migrate_permissions "${RADIOFS}/seed/config/rootfs.perms" "system"
	${RADIOFS}/scripts/startup.sh migrate filesystem "radio" 1>&3 2>&4
}
SERVICE_radio_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_radio_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: radioterminate
#  DESCRIPTION: 
#===============================================================================
SERVICE_radioterminate_HANDLER_start ()
{
	return 0
}
SERVICE_radioterminate_HANDLER_stop ()
{
	${RADIOFS}/scripts/startup.sh stop 1>&3 2>&4
}
SERVICE_radioterminate_HANDLER_shutdown ()
{
	${RADIOFS}/scripts/startup.sh stop 1>&3 2>&4
}
SERVICE_radioterminate_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_radioterminate_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: ramdump
#  DESCRIPTION: 
#===============================================================================
SERVICE_ramdump_HANDLER_start ()
{
	local QUIP_IS_ENABLED=$(PPS_VALUE /pps/system/quip_public/status 'quip_is_enabled')
	if [ -n "${VAR_RAMDUMP_BINARY}" ] && [ "${QUIP_IS_ENABLED}" == "true" ]; then
		${VAR_RAMDUMP_BINARY} -f
		echo "" >> ${LOGDIR}/system.info
		${VAR_RAMDUMP_BINARY} -r >> ${LOGDIR}/system.info
		if [ -e "${RADIOFS}/mp.p4build" ]; then
			echo "" >> ${LOGDIR}/system.info
			cat ${RADIOFS}/mp.p4build >> ${LOGDIR}/system.info
	    fi
	fi
}
SERVICE_ramdump_HANDLER_stop ()
{
	if [ -n "${VAR_RAMDUMP_BINARY}" ]; then
		${VAR_RAMDUMP_BINARY} -c
		echo "" >> ${LOGDIR}/system.info
		${VAR_RAMDUMP_BINARY} -r >> ${LOGDIR}/system.info
	fi
}
SERVICE_ramdump_HANDLER_shutdown ()
{
	return 0
}
SERVICE_ramdump_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_ramdump_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_RAMDUMP_BINARY="/proc/boot/ramdump"
	else
		unset VAR_RAMDUMP_BINARY
	fi
}
#===============================================================================
#  SERVICE: resarb
#  DESCRIPTION: 
#===============================================================================
SERVICE_resarb_HANDLER_start ()
{
	CMN_ON -d ${BASEFS}/bin/resarb -U 386:386 -vvvvvv
}
SERVICE_resarb_HANDLER_stop ()
{
	Terminate resarb
}
SERVICE_resarb_HANDLER_shutdown ()
{
	return 0
}
SERVICE_resarb_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_resarb_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: rimbootupdate
#  DESCRIPTION: 
#===============================================================================
SERVICE_rimbootupdate_HANDLER_start ()
{
	local upgrade_status=1
	local rimboot_bootrom_arg=""
	local rimboot_path=/developer/rimboot_update

	if [ -z "${VAR_RIMBOOTUPDATE_BINARY}" ]; then
		Error "No rimbootupdate command is defined"
		if [ -n "${VAR_RIMBOOTUPDATE_DISPLAY}" ]; then
            DISP_IMAGE_SHUTDOWN ${rimboot_path}/bootrom_error.bmp 120
		fi
		return 
	fi

	if [ -n "${VAR_RIMBOOTUPDATE_BOOTROM}" ]; then
		rimboot_bootrom_arg="-f ${rimboot_path}/${VAR_RIMBOOTUPDATE_BOOTROM}"
	fi
	if [ -n "${VAR_RIMBOOTUPDATE_BOOTROM_SECURE}" ]; then
		rimboot_bootrom_arg="${rimboot_bootrom_arg} -f ${rimboot_path}/${VAR_RIMBOOTUPDATE_BOOTROM_SECURE}"
	fi

	if [ -z "${rimboot_bootrom_arg}" ] ; then
		Print "No bootrom binaries available -- Skipping upgrade"
		if [ -n "${VAR_RIMBOOTUPDATE_DISPLAY}" ]; then
            DISP_IMAGE_SHUTDOWN ${rimboot_path}/bootrom_error.bmp 120
		fi
		return
	fi

	if [ -n "${VAR_RIMBOOTUPDATE_DISPLAY}" ]; then
		rimboot_bootrom_arg="-n ${rimboot_bootrom_arg}"
	fi

	Print "Determining if BOOTROM should be updated with ${rimboot_bootrom_arg} ..."
	${VAR_RIMBOOTUPDATE_BINARY} -t ${rimboot_bootrom_arg} ${VAR_RIMBOOTUPDATE_PRESERVE_HWV}
	upgrade_status=$?
	if [ 2 == ${upgrade_status} ] ; then
		Print "No upgrade required"
		if [ -n "${VAR_RIMBOOTUPDATE_DISPLAY}" ]; then
			DISP_IMAGE ${rimboot_path}/bootrom_noupgrade.bmp
			CMN_ON -d  ${BASEFS}/bin/ksh -c "
				sleep 120
				shutdown -S s
			"
		fi
		return
	elif [ 1 == ${upgrade_status} ] ; then
		Print "Error. Test for upgrade Failed"
		if [ -n "${VAR_RIMBOOTUPDATE_DISPLAY}" ]; then
			DISP_IMAGE_SHUTDOWN ${rimboot_path}/bootrom_error.bmp 120
		fi
		return
	fi

	Print "Upgrading BOOTROM..."
	${VAR_RIMBOOTUPDATE_BINARY} ${rimboot_bootrom_arg} ${VAR_RIMBOOTUPDATE_PRESERVE_HWV}
	upgrade_status=$?
	if [ 0 == ${upgrade_status} ]; then
		Print "RIMBOOT update SUCCESSFUL"
		if [ -n "${VAR_RIMBOOTUPDATE_DISPLAY}" ]; then
			DISP_IMAGE_SHUTDOWN ${rimboot_path}/bootrom_upgraded-noeraseifs.bmp 120
		fi
	else
		Print "RIMBOOT update attempted and failed! ${upgrade_status}"
		if [ -n "${VAR_RIMBOOTUPDATE_DISPLAY}" ]; then
			DISP_IMAGE_SHUTDOWN ${rimboot_path}/bootrom_error.bmp 120
		fi
	fi
}
SERVICE_rimbootupdate_HANDLER_stop ()
{
	return 0
}
SERVICE_rimbootupdate_HANDLER_shutdown ()
{
	return 0
}
SERVICE_rimbootupdate_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_rimbootupdate_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_RIMBOOTUPDATE_BINARY="${BASEFS}/bin/rimboot_update-qct"
		VAR_RIMBOOTUPDATE_BOOTROM=$(
			case "${PLATFORM}" in
				(JAT)
					case "${PLATFORM_REV}" in
						(01 | 02)
							echo ""
						;;
						(*)
							echo "BR-jat-Insecure.sfi"
						;;
					esac
				;;
				(R*)
					echo "BR-${PLATFORM}-Insecure.sfi"
				;;
				(*)
					echo "BR-${PLATFORM_LOWERCASE}-Insecure.sfi"
				;;
			esac
		)
		VAR_RIMBOOTUPDATE_BOOTROM_SECURE=$(
			case "${PLATFORM}" in
				(JAT)
					case "${PLATFORM_REV}" in
						(01 | 02)
							echo ""
						;;
						(*)
							echo "BR-jat.signed.sfi"
						;;
					esac
				;;
				(R*)
					echo "BR-${PLATFORM}.signed.sfi"
				;;
				(*)
					echo "BR-${PLATFORM_LOWERCASE}.signed.sfi"
				;;
			esac
		)
		VAR_RIMBOOTUPDATE_DISPLAY=""
		VAR_RIMBOOTUPDATE_PRESERVE_HWV=""
	else
		unset VAR_RIMBOOTUPDATE_BINARY
		unset VAR_RIMBOOTUPDATE_BOOTROM
		unset VAR_RIMBOOTUPDATE_BOOTROM_SECURE
		unset VAR_RIMBOOTUPDATE_DISPLAY
		unset VAR_RIMBOOTUPDATE_PRESERVE_HWV
	fi
}
#===============================================================================
#  SERVICE: rimusb
#  DESCRIPTION: 
#===============================================================================
SERVICE_rimusb_HANDLER_start ()
{
	ADD_USER_ACL rimusb rw /dev/nvram
	rimusb -U rimusb
}
SERVICE_rimusb_HANDLER_stop ()
{
	Terminate rimusb
}
SERVICE_rimusb_HANDLER_shutdown ()
{
	return 0
}
SERVICE_rimusb_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_rimusb_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: rtc
#  DESCRIPTION: 
#===============================================================================
SERVICE_rtc_HANDLER_start ()
{
	${BASEFS}/sbin/rtc-rim

	if [ -e "${BASEFS}/etc/load.timestamp" ]; then

		local LOAD_TS=$(< ${BASEFS}/etc/load.timestamp)
		local LOAD_YEAR=$(echo ${LOAD_TS} | cut -c 1-8)

		local DATE_TS=$(date +%Y%m%d%H%M)
		local DATE_YEAR=$(echo ${DATE_TS} | cut -c 1-8)

		if (( ${DATE_YEAR} < ${LOAD_YEAR} )); then

			date "${LOAD_TS}" > /dev/null && rtc-rim -s

		elif (( ${DATE_YEAR} == ${LOAD_YEAR} )); then

			local LOAD_TIME=$(echo ${LOAD_TS} | cut -c 9-12)
			local DATE_TIME=$(echo ${DATE_TS} | cut -c 9-12)

			if (( ${DATE_TIME} < ${LOAD_TIME} )); then

				date "${LOAD_TS}" > /dev/null && rtc-rim -s
			fi
		fi
	fi
}
SERVICE_rtc_HANDLER_stop ()
{
	Terminate rtc-rim
}
SERVICE_rtc_HANDLER_shutdown ()
{
	return 0
}
SERVICE_rtc_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_rtc_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: sanitymonitor
#  DESCRIPTION: 
#===============================================================================
SERVICE_sanitymonitor_HANDLER_start ()
{
	local configs="${VAR_SANITY_CFG_RUNTIME}"
	[ -e "${VAR_RADIO_SANITY_CFG_RUNTIME}" ] && configs="${configs} -c ${VAR_RADIO_SANITY_CFG_RUNTIME}"

	if [ "${IS_INSECUREDEVICE}" == "true" ]; then
		configs="-f ${configs}"
	fi

	/proc/boot/bbsanity -d -U 396:396 ${VAR_SANITY_CFG_FILTER} ${configs} -p ${VAR_FINAL_SANITY_LEVEL}
}
SERVICE_sanitymonitor_HANDLER_stop ()
{
	Terminate bbsanity
}
SERVICE_sanitymonitor_HANDLER_shutdown ()
{
	Terminate bbsanity
}
SERVICE_sanitymonitor_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_sanitymonitor_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_RADIO_SANITY_CFG_RUNTIME="${RADIOFS}/etc/sanity/sanity_radio_runtime.cfg"
		VAR_SANITY_CFG_RUNTIME="-c /proc/boot/sanity_ifs_runtime.cfg -c ${BASEFS}/etc/sanity/sanity_os_runtime.cfg"
	else
		unset VAR_RADIO_SANITY_CFG_RUNTIME
		unset VAR_SANITY_CFG_RUNTIME
	fi
}
#===============================================================================
#  SERVICE: screen
#  DESCRIPTION: 
#===============================================================================
SERVICE_screen_HANDLER_start ()
{
	case "${GRAPHICS_ROOT}" in
		(*msm8960*)
		;;
		(*)
			for each in $(ls ${GRAPHICS_ROOT}/a3xx)
			do
				CMN_LINK -sfP ${GRAPHICS_ROOT}/a3xx/$each ${GRAPHICS_ROOT}/$each
			done

			for each in $(ls ${GRAPHICS_ROOT}/${ASIC_PATH})
			do
				CMN_LINK -sfP ${GRAPHICS_ROOT}/${ASIC_PATH}/$each ${GRAPHICS_ROOT}/$each
			done
		;;
	esac

	CMN_LINK -sfP ${VAR_GSLKERNEL}-${ADRENO}.so ${VAR_GSLKERNEL}.so

	if [ -n "${VAR_GRAPHICS_CONFIG}" ]; then
		CMN_LINK -fsP ${VAR_GRAPHICS_CONFIG} ${VAR_LNK_GRAPHICS_CONF}
	fi

	if [ -n "${VAR_DISPLAY_CONFIG}" ]; then
		CMN_LINK -fsP ${VAR_DISPLAY_CONFIG} ${VAR_LNK_DISPLAY_CONF}
	fi

	if [ -n "${VAR_RUN_MYDP_MGR}" ]; then
		${VAR_RUN_MYDP_MGR} ${VAR_MYDP_MGR_OPT}
	fi

	if [ -n "${VAR_PMIC_NODE_ACL}" ]; then
		ADD_USER_ACL screen rw ${VAR_PMIC_NODE_ACL}
	fi

	CMN_ON ${VAR_PLAT_APP_LIBC_STRINGS} ${BASEFS}/sbin/screen -U 311:311,25,113,435,312
	WAITFOR "screen" /dev/screen
	WAITFOR_ACL "-m g:tpm:rw" /dev/displaylog
}
SERVICE_screen_HANDLER_stop ()
{
	Terminate screen
	if [ -n "${VAR_RUN_MYDP_MGR}" ]; then
		Terminate mydp_mgr
	fi
}
SERVICE_screen_HANDLER_shutdown ()
{
	Terminate keyboard
	CMN_ON -d ${BASEFS}/bin/splash_display -f /proc/boot/splash.png
}
SERVICE_screen_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_screen_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_DISPLAY_CONFIG=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					case "${PLATFORM_LOWERCASE}" in
						(mtp8974)
			 				echo "${DISPLAY_ROOT}/qcdisplaycfg_mtp.xml"
						;;
						(*)
							echo "${DISPLAY_ROOT}/qcdisplaycfg_windermere.xml"
						;;
					esac
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_GRAPHICS_CONFIG=$(
			case "${PLATFORM_LOWERCASE}" in
				(mtp8930)
					echo "${GRAPHICS_ROOT}/graphics_mtp8930.conf"
				;;
				(mtp8960*)
					echo "${GRAPHICS_ROOT}/graphics_mtp.conf"
				;;
				(r069|r070|r086|kingna|kingrow)
					echo "${GRAPHICS_ROOT}/graphics_lisbon.conf"
				;;
				(r044|r084|r085|r085devalphac|newport|newark|khan*|classic*)
					echo "${GRAPHICS_ROOT}/graphics_nevada.conf"
				;;
				(r092|r093|r094)
					echo "${GRAPHICS_ROOT}/graphics_rainier.conf"
				;;
				(aristo|astro|anisio|athos|aramis|astrox)
					echo "${GRAPHICS_ROOT}/graphics_aristo.conf"
				;;
				(jat*)
					echo "${GRAPHICS_ROOT}/graphics_jat.conf"
				;;
				(mtp8974)
					echo "${GRAPHICS_ROOT}/graphics_mtp8974.conf"
				;;
				(ontario*|tigris|windermere*|devalphax)
					echo "${GRAPHICS_ROOT}/graphics_tigris.conf"
				;;
				(parana|euphrates|mjolnir)
					echo "${GRAPHICS_ROOT}/graphics_parana.conf"
				;;
				(manitoba*)
					echo "${GRAPHICS_ROOT}/graphics_manitoba.conf"
				;;
				(rio*)
					echo "${GRAPHICS_ROOT}/graphics_rio.conf"
				;;
				(*)
					echo ""
				;;
			esac
		)
		VAR_GSLKERNEL="${GRAPHICS_ROOT}/GSLKernel"
		VAR_LNK_DISPLAY_CONF="${DISPLAY_ROOT}/qcdisplaycfg.xml"
		VAR_LNK_GRAPHICS_CONF="${GRAPHICS_ROOT}/graphics.conf"
		VAR_MYDP_MGR_OPT=""
		VAR_PMIC_NODE_ACL=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					echo "/dev/spmi"
				;;
				(*)
					echo "/dev/pmic"
				;;
			esac
		)
		VAR_RUN_MYDP_MGR=$(
			case "${PLATFORM_LOWERCASE}" in
				(classic*)
					if ((${PLATFORM_REV} < 5)); then
						echo "mydp_mgr -U 312:312 -n /dev/i2c7"
					else
						echo "mydp_mgr -U 312:312 -n /dev/i2c10"
					fi
				;;
				(ontario*|windermere*)
					echo "mydp_mgr -U 312:312 -n /dev/i2c6"
				;;
				(*)
					echo ""
				;;
			esac
		)
	else
		unset VAR_DISPLAY_CONFIG
		unset VAR_GRAPHICS_CONFIG
		unset VAR_GSLKERNEL
		unset VAR_LNK_DISPLAY_CONF
		unset VAR_LNK_GRAPHICS_CONF
		unset VAR_MYDP_MGR_OPT
		unset VAR_PMIC_NODE_ACL
		unset VAR_RUN_MYDP_MGR
	fi
}
#===============================================================================
#  SERVICE: sdkexpire
#  DESCRIPTION: 
#===============================================================================
SERVICE_sdkexpire_HANDLER_start ()
{
	if [ -z "${SERVICE_SDKEXPIRE_DISABLED}" ]; then
		local expired="false"
		set -A DATE_TS $(date +"%Y%m%d %H%M")
		local EXPIRE_YEAR="20130531"
		local EXPIRE_TIME="0000"

		[ ${DATE_TS[0]} -ge ${EXPIRE_YEAR} ]  && [ ${DATE_TS[1]} -ge ${EXPIRE_TIME} ]  && expired="true"

		if [ ${expired} == "true" ]; then
			Warning "SDK Timelimit Exceeded, halting boot"
			SERVICE_bootprogress stop
			CMN_ON -d ${BASEFS}/usr/sbin/splash_image /usr/share/splash/sdk_expired.png
			sleep 120
			shutdown -fb
		fi
	fi
}
SERVICE_sdkexpire_HANDLER_stop ()
{
	return 0
}
SERVICE_sdkexpire_HANDLER_shutdown ()
{
	return 0
}
SERVICE_sdkexpire_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_sdkexpire_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: sdreader
#  DESCRIPTION: 
#===============================================================================
SERVICE_sdreader_HANDLER_start ()
{
	if [ -n "${VAR_DEVB_SD_ARGUMENT}" ]; then
		CMN_ON -d ${VAR_DEVB_BINARY} ${VAR_DEVB_SD_ARGUMENT}
	fi
}
SERVICE_sdreader_HANDLER_stop ()
{
	return 0
}
SERVICE_sdreader_HANDLER_shutdown ()
{
	return 0
}
SERVICE_sdreader_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_sdreader_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_DEVB_BINARY="/proc/boot/devb-sdmmc-rim-msmsdcc"
		VAR_DEVB_SD_ARGUMENT=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					echo "blk cache=10M,commit=none,noatime,hookdll=vfs-hooks-rim.so,ra=128k:128k,devdir=/dev/emmc cam cache,pnp,user=132:132 qnx6 crypto=enable sdio idx=1 disk name=sd block mntperms=0660,mntuid=0,mntgid=132"
				;;
				(*)
					case "${PLATFORM_LOWERCASE}" in
						(r069 | r070 | kingna)
							echo "blk cache=10M,commit=none,noatime,hookdll=vfs-hooks-rim.so,ra=128k:128k,devdir=/dev/emmc cam cache,pnp,user=132:132 qnx6 crypto=enable sdio idx=2,timing=~ddr disk name=sd block mntperms=0660,mntuid=0,mntgid=132"
						;;
						(*)
							echo "blk cache=10M,commit=none,noatime,hookdll=vfs-hooks-rim.so,ra=128k:128k,devdir=/dev/emmc cam cache,pnp,user=132:132 qnx6 crypto=enable sdio idx=2 disk name=sd block mntperms=0660,mntuid=0,mntgid=132"
						;;
					esac
				;;
			esac
		)
	else
		unset VAR_DEVB_BINARY
		unset VAR_DEVB_SD_ARGUMENT
	fi
}
#===============================================================================
#  SERVICE: secconfmgr
#  DESCRIPTION: 
#===============================================================================
SERVICE_secconfmgr_HANDLER_start ()
{
	WAITFOR "/dev/authman" /dev/authman
	authctl defapp 188 188 sys.service.secconfmgr sys sys 0 access_dialog_system_control access_perimeter_mgr access_power_service use_notify_system

	CMN_ON -d -u 188:188,1000,1002,1007,1008,1202,1207,1208,1200 -A all,allow,pathspace ${BASEFS}/usr/sbin/secconfmgr_server > /dev/null 2>&1
}
SERVICE_secconfmgr_HANDLER_stop ()
{
	Terminate secconfmgr_server
}
SERVICE_secconfmgr_HANDLER_shutdown ()
{
	return 0
}
SERVICE_secconfmgr_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_secconfmgr_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: sensorbot
#  DESCRIPTION: 
#===============================================================================
SERVICE_sensorbot_HANDLER_start ()
{
	CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/bin/sensorbot -U 345:345
}
SERVICE_sensorbot_HANDLER_stop ()
{
	Terminate sensorbot
}
SERVICE_sensorbot_HANDLER_shutdown ()
{
	return 0
}
SERVICE_sensorbot_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_sensorbot_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: sensorservices
#  DESCRIPTION: 
#===============================================================================
SERVICE_sensorservices_HANDLER_start ()
{
	if [ -z "${VAR_SENSORSERVICES_ARGS}" ]; then
		Error "No sensor arguments specified"
		return 1
	fi

	ADD_USER_ACL sensor-services rw $(ls -a /dev/i2c*) ${VAR_SENSORSERVICES_CMN_ACLS} ${VAR_SENSORSERVICES_DYN_ACLS}

	CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/bin/sensor-services -U 345:345,113,344 ${VAR_SENSORSERVICES_ARGS}
}
SERVICE_sensorservices_HANDLER_stop ()
{
	Terminate sensor-services
}
SERVICE_sensorservices_HANDLER_shutdown ()
{
	return 0
}
SERVICE_sensorservices_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	case "${OS_RW_VERSION}" in
		(10.1.0.*) # FROM 10.1.0.* -> X.X.X
			[ -d /var/sensor ] && chown -h -R sensor-services:sensor-services /var/sensor
		;;
	esac
}
SERVICE_sensorservices_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_sensorservices_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_SENSORSERVICES_ARGS=$(
		case ${PLATFORM_LOWERCASE} in
			(r069|r070|r086|king*)
				echo "-s @lseries"
			;;
			(r044|r084|r085|r085devalphac|newport|newark|khan*)
				echo "-s @nseries"
			;;
			(r092|r093|r094)
				echo "-s @rseries"
			;;
			(aristo|astro|anisio|athos|aramis|astrox)
				echo "-s @aseries"
			;;
			(jat*)
				echo "-s @jat"
			;;
			(ontario*)
				echo "-s @ontario"
			;;
			(wichita*)
				echo "-s @wichita"
			;;
			(windermere*)
				echo "-s @windermere"
			;;
			(parana|tigris|euphrates|mjolnir|devalphax)
				echo "-s @aseries"
			;;
			(classic*)
				echo "-s @classic"
			;;
			(manitoba*)
				echo "-s @manitoba"
			;;
			(rio*)
				echo "-s @rio"
			;;
			(*)
				echo ""
			;;
		esac
		)
		VAR_SENSORSERVICES_CMN_ACLS="/dev/nvram"
		VAR_SENSORSERVICES_DYN_ACLS=$(
		case "${PLATFORM_PROCESSOR}" in
			(*MSM8974*)
				echo "/dev/gpio /dev/spmi /dev/ldo"
			;;
			(*)
				echo "/dev/gpio /dev/pmic"
			;;
		esac
		)
	else
		unset VAR_SENSORSERVICES_ARGS
		unset VAR_SENSORSERVICES_CMN_ACLS
		unset VAR_SENSORSERVICES_DYN_ACLS
	fi
}
#===============================================================================
#  SERVICE: setupbackupmode
#  DESCRIPTION: 
#===============================================================================
SERVICE_setupbackupmode_HANDLER_start ()
{
	Terminate backlight
	WAITFOR "URM control object" /pps/services/unifiedradiomgr/control
	print "msg::set_airplane_mode\nid::1234\ndat:json:{\"mode\":\"ON\"}" > /pps/services/unifiedradiomgr/control

	CMN_ON -d ${BASEFS}/bin/ksh -c '
		. ${BASEFS}/scripts/common.sh

		local usb_con=$(PPS_VALUE /pps/services/usb/info.state "connection");
		Info "USB Connection - ${usb_con}"
		if [[ -z "${usb_con}" || "${usb_con}" != "host" ]]; then
			Info "Sleeping for 10 minutes before checking USB connection"
			sleep 600;
			usb_con=$(PPS_VALUE /pps/services/usb/info.state "connection");
			Info "USB Connection - ${usb_con}"
			if [[ -z "${usb_con}" || "${usb_con}" != "host" ]]; then
				/proc/boot/shutdown -fb -r "bad battery - not connected to PC";
			fi;
		fi;
	'
}
SERVICE_setupbackupmode_HANDLER_stop ()
{
	return 0
}
SERVICE_setupbackupmode_HANDLER_shutdown ()
{
	return 0
}
SERVICE_setupbackupmode_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_setupbackupmode_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: simtoolkit
#  DESCRIPTION: 
#===============================================================================
SERVICE_simtoolkit_HANDLER_start ()
{
	ADD_USER_ACL simtoolkit rx /apps
	CMN_ON -d ${BASEFS}/bin/simtoolkit_ui_service -U366:31
}
SERVICE_simtoolkit_HANDLER_stop ()
{
	Terminate simtoolkit_ui_service
}
SERVICE_simtoolkit_HANDLER_shutdown ()
{
	return 0
}
SERVICE_simtoolkit_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_simtoolkit_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: soundplayerd
#  DESCRIPTION: 
#===============================================================================
SERVICE_soundplayerd_HANDLER_start ()
{
	CMN_ON -u0:335 -d ${BASEFS}/usr/sbin/soundplayerd -c ${BASEFS}/etc/soundplayerd.xml -U335:335
}
SERVICE_soundplayerd_HANDLER_stop ()
{
	Terminate soundplayerd
}
SERVICE_soundplayerd_HANDLER_shutdown ()
{
	return 0
}
SERVICE_soundplayerd_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	echo "Updating Sound Configuration"
	[ -d "/pps/services/multimedia/sound/config" ] && rm -rf "/pps/services/multimedia/sound/config"
	[ -d "/pps/services/multimedia/sound/library" ] && rm -rf "/pps/services/multimedia/sound/library"
	[ -d "/pps/services/multimedia/sound/sounds" ] && rm -rf "/pps/services/multimedia/sound/sounds"

	[ -d "/pps/services/multimedia/sound" ] && chown -R 0:335 /pps/services/multimedia/sound/

	attributes="controlMediaVolume"
	PPS_MERGE_OBJECT ${BASE_SEED}/var/pps/system/multimedia/settings /pps/system/multimedia/settings "${attributes}"
}
SERVICE_soundplayerd_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_soundplayerd_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: splashshutdown
#  DESCRIPTION: 
#===============================================================================
SERVICE_splashshutdown_HANDLER_start ()
{
	return 0
}
SERVICE_splashshutdown_HANDLER_stop ()
{
	return 0
}
SERVICE_splashshutdown_HANDLER_shutdown ()
{
	SERVICE_screen_HANDLER_shutdown
}
SERVICE_splashshutdown_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_splashshutdown_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: standbymon
#  DESCRIPTION: 
#===============================================================================
SERVICE_standbymon_HANDLER_start ()
{
	${BASEFS}/bin/standbymon -U 131:131,119,1001
}
SERVICE_standbymon_HANDLER_stop ()
{
	Terminate standbymon
}
SERVICE_standbymon_HANDLER_shutdown ()
{
	return 0
}
SERVICE_standbymon_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_standbymon_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: sysvideo
#  DESCRIPTION: 
#===============================================================================
SERVICE_sysvideo_HANDLER_start ()
{
	ADD_GROUP_ACL videoCore rw "${VAR_VIDEOCORE_ACLS}"

	CMN_ON -d ${VAR_VIDEOCORE_ON_ARGS} restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/bin/videoCore ${VAR_VIDEOCORE_ARGS}

	if [ -n "${VAR_VPECORE_ACLS}" ]; then
		ADD_GROUP_ACL vpeCore rw "${VAR_VPECORE_ACLS}"
		CMN_ON -d restart ${RESTART_PROCESS_OPTIONS} ${BASEFS}/bin/vpeCore -U 407:407,25
	fi

	if [ -n "${VAR_START_MERCURY_CORE}" ]; then
		ADD_GROUP_ACL mercury_core rw "${VAR_MERCURYCORE_ACLS}"
		CMN_ON -d ${VAR_MERCURY_CORE_BINARY} -U 440:440
	fi
}
SERVICE_sysvideo_HANDLER_stop ()
{
	return 0
}
SERVICE_sysvideo_HANDLER_shutdown ()
{
	return 0
}
SERVICE_sysvideo_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_sysvideo_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_MERCURYCORE_ACLS=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					echo "/dev/smmu/JPEG/*"
				;;
				(*)
					echo "/dev/smmu/SMMU_JPEGD/Reads /dev/smmu/SMMU_JPEGD/Writes /dev/smmu/SMMU_JPEG/Reads /dev/smmu/SMMU_JPEG/Writes"
				;;
			esac
		)
		VAR_MERCURY_CORE_BINARY=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					echo "${BASEFS}/bin/jpeghw_dec_core_asic_BF"
				;;
				(*)
					echo "${BASEFS}/bin/mercury_core_asic_AF"
				;;
			esac
		)
		VAR_START_MERCURY_CORE=$(
			case "${PLATFORM_LOWERCASE}" in
				(jat*)
					echo ""
				;;
				(*)
					echo "yes"
				;;
			esac
		)
		VAR_VIDEOCORE_ACLS=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					echo "/dev/diag /dev/smmu/VENUS/Non_Secure_CPU_VSP_DM_VPE_PPE_VPPC /dev/npa /dev/ocmem"
				;;
				(*)
					echo "/dev/diag /dev/smmu/SMMU_SS1080P_0/Coded_Pic_Buf_Bitstream /dev/smmu/SMMU_SS1080P_0/Firmware_DPB_Ref_Luma dev/smmu/SMMU_SS1080P_1/DPB_Ref_Chroma"
				;;
			esac
		)
		VAR_VIDEOCORE_ARGS=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					echo "-U 406:406,25,556"
				;;
				(*)
					echo "-U 406:406,25"
				;;
			esac
		)
		VAR_VIDEOCORE_ON_ARGS=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					echo ""
				;;
				(*)
					echo "-e VIDC_FIRMWARE=/base/lib/firmware/video -e VIDC_DebugPath=/var/log"
				;;
			esac
		)
		VAR_VPECORE_ACLS=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					echo ""
				;;
				(*)
					echo "/dev/diag /dev/smmu/SMMU_VPE/VPE_Dst /dev/smmu/SMMU_VPE/VPE_Src"
				;;
			esac
		)
	else
		unset VAR_MERCURYCORE_ACLS
		unset VAR_MERCURY_CORE_BINARY
		unset VAR_START_MERCURY_CORE
		unset VAR_VIDEOCORE_ACLS
		unset VAR_VIDEOCORE_ARGS
		unset VAR_VIDEOCORE_ON_ARGS
		unset VAR_VPECORE_ACLS
	fi
}
#===============================================================================
#  SERVICE: tethering
#  DESCRIPTION: 
#===============================================================================
SERVICE_tethering_HANDLER_start ()
{
	CMN_ON -d -u 42:0,31,120,300,361,365,422 ${BASEFS}/usr/sbin/tetherman -p /dev/pf2
	WAITFOR "Tetherman control" /pps/services/tethering/control 2
	WAITFOR "Tetherman status" /pps/services/tethering/status 2
}
SERVICE_tethering_HANDLER_stop ()
{
	Terminate tetherman
}
SERVICE_tethering_HANDLER_shutdown ()
{
	return 0
}
SERVICE_tethering_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_tethering_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: timesync
#  DESCRIPTION: 
#===============================================================================
SERVICE_timesync_HANDLER_start ()
{
	${BASEFS}/usr/sbin/tsmgrd -U 46:46 -c ${VAR_TIMESYNC_CONF}
}
SERVICE_timesync_HANDLER_stop ()
{
	Terminate tsmgrd
}
SERVICE_timesync_HANDLER_shutdown ()
{
	return 0
}
SERVICE_timesync_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_timesync_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_TIMESYNC_CONF="${BASEFS}/etc/tsmgr/tsmgrd_cellular.conf"
	else
		unset VAR_TIMESYNC_CONF
	fi
}
#===============================================================================
#  SERVICE: tools
#  DESCRIPTION: 
#===============================================================================
SERVICE_tools_HANDLER_start ()
{
	test -f /etc/ssh/ssh_host_rsa_key || CMN_ON -d ssh-keygen -N "" -t rsa -f /etc/ssh/ssh_host_rsa_key
	CMN_ON -d qconnDoor -U 38:38

	if [ "${VAR_QCONN_SSH_ENABLED}" == "yes" ]; then
		qconn
		qwaitfor /etc/ssh/ssh_host_rsa_key 30 && /usr/sbin/sshd
	fi
}
SERVICE_tools_HANDLER_stop ()
{
	return 0
}
SERVICE_tools_HANDLER_shutdown ()
{
	return 0
}
SERVICE_tools_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_tools_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_QCONN_SSH_ENABLED="no"
	else
		unset VAR_QCONN_SSH_ENABLED
	fi
}
#===============================================================================
#  SERVICE: usbmgr
#  DESCRIPTION: 
#===============================================================================
SERVICE_usbmgr_HANDLER_start ()
{
	local pbcd_appid=$(sud_get_pkgid pbcd)
	if [ -n "${pbcd_appid}" ]; then
		ADD_GROUP_ACL usb rx /apps/sys.data.pbcd.${pbcd_appid} /apps/sys.data.pbcd.${pbcd_appid}/assets /apps/sys.data.pbcd.${pbcd_appid}/assets/data
		ADD_GROUP_ACL usb r /apps/sys.data.pbcd.${pbcd_appid}/assets/data/PBCD.img
	fi

	local usbmgr_dhcpd_leases="/var/usb/usbd/system/dhcpd_usbdnet.leases"
	local usbmgr_dhcpd_conf="/var/usb/usbd/system/config/dhcpd_usbdnet.conf"
	ADD_USER_ACL net rw ${usbmgr_dhcpd_leases} ${usbmgr_dhcpd_conf}

	if [ -n "${VAR_USBMGR_ACL_PATHS}" ]; then
		ADD_USER_ACL usbmgr rw ${VAR_USBMGR_ACL_PATHS}
	fi

	slay -f -s"SIGUSR1" usbmgr
}
SERVICE_usbmgr_HANDLER_stop ()
{
	Terminate usbmgr
}
SERVICE_usbmgr_HANDLER_shutdown ()
{
	return 0
}
SERVICE_usbmgr_HANDLER_migrate_pps ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	rm -f /pps/services/usb/info.device_state /pps/services/usb/info.platform /pps/services/usb/info.usbmgr /pps/services/usb/usbmgr.settings
}
SERVICE_usbmgr_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	local usbmgr_conf="/var/usb/usbd/system/config/usbmgr.conf"
	if [ -f "${usbmgr_conf}" ]; then
		local devmode=$(grep devmode ${usbmgr_conf})
		if [ -n "${devmode}" ]; then
			sed -i "s#${devmode}#devmode = ncm_ncm_mux#" ${usbmgr_conf}
		fi
	fi
	if [ -e "/var/usb/usbd/services" ]; then
		rm -rf "/var/usb/usbd/services"
	fi
}
SERVICE_usbmgr_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_usbmgr_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_USBMGR_ACL_PATHS=$(
			case "${PLATFORM_PROCESSOR}" in
				(*MSM8974*)
					echo "/dev/nvram /dev/npa /dev/ldo"
				;;
				(*)
					echo "/dev/nvram /dev/npa /dev/ldo /dev/pmic /dev/ser5"
				;;
			esac
		)
	else
		unset VAR_USBMGR_ACL_PATHS
	fi
}
#===============================================================================
#  SERVICE: vibctl
#  DESCRIPTION: 
#===============================================================================
SERVICE_vibctl_HANDLER_start ()
{
	if [ -z "${VAR_VIBCTL_ARGUMENTS}" ] || [ -z "${VAR_VIBCTL_USER_ARGS}" ]; then
		Error "No vibctl argument specified"
		return 1
	fi
	CMN_ON -d ${BASEFS}/sbin/vibctl ${VAR_VIBCTL_USER_ARGS} -l ${VAR_VIBCTL_ARGUMENTS}
	WAITFOR "vibctl" "/pps/services/vibrator"
}
SERVICE_vibctl_HANDLER_stop ()
{
	Terminate vibctl
}
SERVICE_vibctl_HANDLER_shutdown ()
{
	return 0
}
SERVICE_vibctl_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_vibctl_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_VIBCTL_ARGUMENTS=$(
		case "${PLATFORM_PROCESSOR}" in
			(*MSM8974*)
				case "${PLATFORM_LOWERCASE}" in
					(mjolnir)
						echo "${BASEFS}/lib/dll/vib-drv2604.so"
					;;
					(*)
						echo "${BASEFS}/lib/dll/vib-8974.so"
					;;
				esac
			;;
			(*)
				echo "${BASEFS}/lib/dll/vib-8960.so"
			;;
		esac
		)
		VAR_VIBCTL_USER_ARGS="-U 201:201"
	else
		unset VAR_VIBCTL_ARGUMENTS
		unset VAR_VIBCTL_USER_ARGS
	fi
}
#===============================================================================
#  SERVICE: vpn
#  DESCRIPTION: 
#===============================================================================
SERVICE_vpn_HANDLER_start ()
{
	WAITFOR "/dev/authman" /dev/authman
	authctl defapp 49 49 sys.service.vpn sys sys 0 access_smart_card access_smart_card_authenticator public_access_security_level access_ema

	CMN_ON -d -u 49:0,49,25,385,1000,1200,1002,1202,1006,1206,1007,1207,1008,1208 -A all,allow,pathspace ${BASEFS}/usr/sbin/vpn_pps -p > /dev/null 2>&1
}
SERVICE_vpn_HANDLER_stop ()
{
	Terminate vpn_pps
	Terminate iked
}
SERVICE_vpn_HANDLER_shutdown ()
{
	return 0
}
SERVICE_vpn_HANDLER_migrate_domainsunlocked ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	local enterprise_cfg="$(PPS_VALUE /pps/system/perimeter/status enterprise)"
	[ -L "/etc/vpn_pps_enterprise.conf" ] && rm -fr "/etc/vpn_pps_enterprise.conf"
	if [ -z "${enterprise_cfg}" ]; then
		[ -e "/var/etc/netsecure/vpn_pps_enterprise.conf" ] && rm -fr "/var/etc/netsecure/vpn_pps_enterprise.conf"
	else
		ADD_USER_ACL vpn rx "/accounts/1000-enterprise/sys"
		[ -e "/var/etc/netsecure/vpn_pps_enterprise.conf" ] && mv "/var/etc/netsecure/vpn_pps_enterprise.conf" "/accounts/1000-enterprise/sys/vpn/"
		[ -e "/accounts/1000-enterprise/sys/vpn/vpn_pps_enterprise.conf" ] && mv "/accounts/1000-enterprise/sys/vpn/vpn_pps_enterprise.conf" "/accounts/1000-enterprise/_startup_data/sys/vpn/vpn_pps_enterprise_startup.conf"
	fi
}
SERVICE_vpn_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_vpn_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: vvm
#  DESCRIPTION: 
#===============================================================================
SERVICE_vvm_HANDLER_start ()
{
	if [ ! -d /accounts/1000/_startup_data/vvm ]; then
		mkdir /accounts/1000/_startup_data/vvm
		mkdir /accounts/1000/_startup_data/vvm/contacts
		mkdir /accounts/1000/_startup_data/vvm/events
		mkdir /accounts/1000/_startup_data/vvm/messages
		chown -Rh vvm:visual_voicemail /accounts/1000/_startup_data/vvm
		chmod -R 770 /accounts/1000/_startup_data/vvm
	fi

	local vvmBrandingPath="${BASEFS}/etc/carrier/branding/vvm"
	CMN_ON -d -u 377:377,1001,1005,1008,1205 ${BASEFS}/usr/bin/vvm_service -c ${vvmBrandingPath}/set.xml -C ${vvmBrandingPath}/provisioning.xml -D ${vvmBrandingPath}/carriervvm.so
}
SERVICE_vvm_HANDLER_stop ()
{
	Terminate vvm_service
}
SERVICE_vvm_HANDLER_shutdown ()
{
	return 0
}
SERVICE_vvm_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_vvm_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		return 0
	else
		return 0
	fi
}
#===============================================================================
#  SERVICE: wcncore
#  DESCRIPTION: 
#===============================================================================
SERVICE_wcncore_HANDLER_start ()
{
	local VAR_WCNCORE_CLK_ARGS="-x 0"
	case "${PLATFORM_LOWERCASE}" in
		jat*)
			/proc/boot/persist-tool -H 0x42
			local RIVA_CLK=$?
			if ((${RIVA_CLK} == 255)); then
				RIVA_CLK="1"
			fi
			VAR_WCNCORE_CLK_ARGS="-x ${RIVA_CLK}"
			CMN_LINK -sfP ${BASEFS}/lib/firmware/qcom/8930_${VAR_WLAN_CHIP}.elf ${VAR_WCNCORE_RIVA_FIRMWARE}
		;;
		*)
			CMN_LINK -sfP ${BASEFS}/lib/firmware/qcom/8930_${VAR_WLAN_CHIP}_cafe.elf ${VAR_WCNCORE_RIVA_FIRMWARE}
		;;
	esac
	CMN_ON -d ${BASEFS}/usr/sbin/wcncore ${VAR_WCNCORE_ARGS} -r ${VAR_WCNCORE_RIVA_FIRMWARE} ${VAR_WCNCORE_CLK_ARGS}
	WAITFOR_ACL "-m g:nto:rw" /dev/ssrestart/ssr_wcncore_0 5
	WAITFOR "dev/wcnss" /dev/wcnss 15
}
SERVICE_wcncore_HANDLER_stop ()
{
	return 0
}
SERVICE_wcncore_HANDLER_shutdown ()
{
	return 0
}
SERVICE_wcncore_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_wcncore_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_WCNCORE_ARGS="-U82:0"
		VAR_WCNCORE_RIVA_FIRMWARE=$(
		case "${PLATFORM_LOWERCASE}" in
			(jat*)
				echo "/var/wlan/8930_RIVA.elf"
			;;
		esac
		)
	else
		unset VAR_WCNCORE_ARGS
		unset VAR_WCNCORE_RIVA_FIRMWARE
	fi
}
#===============================================================================
#  SERVICE: wfdmgr
#  DESCRIPTION: 
#===============================================================================
SERVICE_wfdmgr_HANDLER_start ()
{
	if [ -z "${VAR_WFDMGR_BINARY}" ]; then
		Warning "No WiFi Direct Generic service defined...can't start"
		return 1
	fi
	CMN_ON -d ${VAR_WFDMGR_BINARY} ${VAR_WFDMGR_ARGS}
}
SERVICE_wfdmgr_HANDLER_stop ()
{
	Terminate ${VAR_WFDMGR_BINARY}
}
SERVICE_wfdmgr_HANDLER_shutdown ()
{
	return 0
}
SERVICE_wfdmgr_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_wfdmgr_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_WFDMGR_ARGS="-U 230:230,221,360,1005,1205"
		VAR_WFDMGR_BINARY="${BASEFS}/usr/sbin/wifi_p2p_mgr"
	else
		unset VAR_WFDMGR_ARGS
		unset VAR_WFDMGR_BINARY
	fi
}
#===============================================================================
#  SERVICE: wpa
#  DESCRIPTION: 
#===============================================================================
GET_WLAN_MNGR_OPTS()
{
	case "${VAR_WLAN_DRV_NAME}" in
		(bcm_dhd|bcm_4334)
			echo "-d -D libwlandrv_${VAR_WLAN_DRV_NAME}.so.1 -i ${VAR_WLAN_STAIF} -j ${VAR_WLAN_MHSIF} -h /usr/sbin/hostapd" \
				 "-R broadcom -f ${VAR_WLAN_P2PDEVIF} -k ${VAR_WLAN_P2PGRPIF} -z p2pdev -v broadcom"
		;;
		(mcp33)
			echo "-d -D libwlandrv_ti_mcp33.so.1 -i ${VAR_WLAN_STAIF} -j ${VAR_WLAN_MHSIF} -h /usr/sbin/hostapd_ti_08" \
				 "-R wilink -f ${VAR_WLAN_P2PDEVIF} -k ${VAR_WLAN_P2PGRPIF} -w /usr/sbin/P2P_supplicant_ti_08 -v wilink"
		;;
		(qcwlan)
			echo "-d -D libwlandrv_qcwlan.so.1 -i ${VAR_WLAN_STAIF} -j ${VAR_WLAN_MHSIF} -h /usr/sbin/hostapd" \
				 "-R qualcomm -f ${VAR_WLAN_P2PDEVIF} -k ${VAR_WLAN_P2PGRPIF} -z qca1 -v qualcomm"
		;;
		(*)
			echo ""
		;;
	esac
}
GET_WLAN_SUPP_PERM()
{
	case "${VAR_WLAN_DRV_NAME}" in
		(mcp33)
			setfacl -m group:wpa:rwx /dev/bpf
			echo "43:43,424,1000,1200"
		;;
		(*)
			echo "43:0,43,424,1000,1200"
		;;
	esac
}
SERVICE_wpa_HANDLER_start ()
{
	VAR_WLAN_MNGR_OPTS=$(GET_WLAN_MNGR_OPTS)
	VAR_WLAN_SUPP_PERM=$(GET_WLAN_SUPP_PERM)
	ifconfig ${VAR_WLAN_STAIF} addfib 15
	ifconfig ${VAR_WLAN_P2PDEVIF} addfib 15
	ifconfig ${VAR_WLAN_P2PGRPIF} addfib 15
	ifconfig ${VAR_WLAN_MHSIF} addfib 15

	if [ -e "/var/etc/hostapd.deny" ]; then
		CMN_LINK -Pfs /var/etc/hostapd.deny /etc/hostapd.deny
	fi
	if [ -e "/var/wlan/mhs_defaults_${VAR_WLAN_DEVICE_NAME}.conf" ]; then
		CMN_LINK -Pfs /var/wlan/mhs_defaults_${VAR_WLAN_DEVICE_NAME}.conf /var/wlan/mhs_defaults.conf
	fi

	Print "Starting supplicant"
	CMN_ON -d -p 15 -eSOCK_SO_SETFIB=15 -eWLANCHP=${VAR_WLAN_CHIP} -u ${VAR_WLAN_SUPP_PERM} ${VAR_WLAN_SUPP_BIN} ${VAR_WLAN_SUPP_OPTS} > /dev/null 2>&1
	WAITFOR "${VAR_WLAN_SUPP_CTRLIF}/${VAR_WLAN_STAIF}" ${VAR_WLAN_SUPP_CTRLIF}/${VAR_WLAN_STAIF} 20

	Print "Starting wlan manager"
	CMN_ON -d -p 16 -eSOCK_SO_SETFIB=15 -eWLANCHP=${VAR_WLAN_CHIP} -A nonroot,allow,clockset,inherit -u 43:0,43,424 wpa_pps ${VAR_WLAN_MNGR_OPTS} > /dev/null 2>&1
	WAITFOR "/pps/services/wifi/status" /pps/services/wifi/status 20
	setfacl -m user:42:rw- /pps/services/wifi/status

	if [[ "${STARTUP_BOOT_PROFILE}" == "backup" ]]; then
		WAITFOR "WIFI control object" /pps/services/wifi/control
		echo "msg::wifi_power\nid::0\ndat::off" >> /pps/services/wifi/control
	fi
}
SERVICE_wpa_HANDLER_stop ()
{
	Terminate wpa_pps
	Terminate ${VAR_WLAN_SUPP_BIN}
}
SERVICE_wpa_HANDLER_shutdown ()
{
	return 0
}
SERVICE_wpa_HANDLER_migrate_domainsunlocked ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	[ -L "/etc/wpa_pps_enterprise.conf" ] && rm -fr "/etc/wpa_pps_enterprise.conf"

	local enterprise_cfg="$(PPS_VALUE /pps/system/perimeter/status enterprise)"
	if [[ -z "${enterprise_cfg}" ]]; then
		local enterprise_cfg="$(PPS_VALUE /pps/system/perimeter/status corpliable_enterprise)"
	fi
	if [ -z "${enterprise_cfg}" ]; then
		[ -e "/var/etc/netsecure/wpa_pps_enterprise.conf" ] && rm -fr "/var/etc/netsecure/wpa_pps_enterprise.conf"
	else
		ADD_GROUP_ACL wpa rx "/accounts/1000-enterprise/sys" "/accounts/1000-enterprise/_startup_data" "/accounts/1000-enterprise/_operational_data" "/accounts/1000-enterprise/_startup_data/sys" "/accounts/1000-enterprise/_operational_data/sys"
		[ ! -L "/etc/wifi_enterprise" ] && CMN_LINK -sfP "/accounts/1000-enterprise/sys/wifi" "/etc/wifi_enterprise"
		[ -e "/var/etc/netsecure/wpa_pps_enterprise.conf" ] && mv "/var/etc/netsecure/wpa_pps_enterprise.conf" "/accounts/1000-enterprise/sys/wifi/_startup_data/"
	fi
}
SERVICE_wpa_HANDLER_migrate_filesystem ()
{
	[ "${OS_VERSION}" == "${OS_RW_VERSION}" ] && return 0
	[ -d "/var/wlan" ] && chown -h -R wpa:wpa /var/wlan
}
SERVICE_wpa_HANDLER_migrate_prestart ()
{
	return 0
}
SERVICE_wpa_VARIABLES ()
{
	if [ "${1}" == "set" ]; then
		VAR_WLAN_P2PDEVIF=$(
		case "${VAR_WLAN_DRV_NAME}" in
			(bcm_dhd|bcm_4334)
				echo "bcm0"
			;;
			(mcp33)
				echo "tiw_p2pdev0"
			;;
			(qcwlan)
				echo "qca1"
			;;
			(*)
				echo ""
			;;
		esac
		)
		VAR_WLAN_SUPP_BIN=$(
		case "${VAR_WLAN_DRV_NAME}" in
			(bcm_dhd|qcwlan|bcm_4334)
				echo "wpa_supplicant"
			;;
			(mcp33)
				echo "wpa_supplicant_ti_08"
			;;
			(*)
				echo ""
			;;
		esac
		)
		VAR_WLAN_SUPP_CTRLIF="/var/wlan/wpa_supplicant"
		VAR_WLAN_SUPP_OPTS=$(
		case "${VAR_WLAN_DRV_NAME}" in
			(bcm_dhd|bcm_4334)
				echo "-t -Dbroadcom -i${VAR_WLAN_STAIF} -c /etc/wpa_supplicant.conf"
			;;
			(mcp33)
				echo "-t -Dwilink -i${VAR_WLAN_STAIF} -c /etc/wpa_supplicant_08.conf "
			;;
			(qcwlan)
				echo "-t -Dqualcomm -i${VAR_WLAN_STAIF} -c /etc/wpa_supplicant.conf"
			;;
			(*)
				echo ""
			;;
		esac
		)
	else
		unset VAR_WLAN_P2PDEVIF
		unset VAR_WLAN_SUPP_BIN
		unset VAR_WLAN_SUPP_CTRLIF
		unset VAR_WLAN_SUPP_OPTS
	fi
}

#*******************************************************************************
#  Startup Framework Functions
#*******************************************************************************

check_sanity ()
{
	if (( ${1?} == -1 )); then
		op='fail'
		/proc/boot/sanityChecking -t ${op} -m "${2}"
	else
		if (( ${1?} < ${VAR_FINAL_SANITY_LEVEL} )); then op='test'; else op='last'; fi
		local configs="${VAR_SANITY_CFG_BOOT}"
		local region0=${HDIFS0+"/dev/${HDIFS0}"}
		local region1=${HDIFS1+"/dev/${HDIFS1}"}
		/proc/boot/sanityChecking -t ${op} -f ${region0:-"NONE"} -s ${region1:-"NONE"} -o ${OFFSET_IFS0:-"-1"} -l 4 -p ${1?} -v 2 ${VAR_SANITY_CFG_FILTER} ${configs} || Warning "sanityChecking ${1} returned $?"
	fi
}

build_runlevel_list() {
	typeset profile_bootvalue profile startup_profile_array run_on_secure
	typeset service service_list service_disabled runlevel_index runlevel_services
	typeset -u capitalized_service

	set -A startup_profile_array

	for profile in ${STARTUP_PROFILES}; do
		profile_bootvalue=$(NTH_TOKEN "${profile}" ":" 1)
		startup_profile_array[${profile_bootvalue}]=${profile}
	done

	BOOT_PROFILE_ID=$(/proc/boot/nvram_bits get boot_profile)
	BOOT_PROFILE_ID=${BOOT_PROFILE_ID##*:}
	BOOT_PROFILE_ID=$(echo ${BOOT_PROFILE_ID})

	if [ -z ${BOOT_PROFILE_ID} ]; then
		BOOT_PROFILE_ID=0
	fi

	if [[ -z "${startup_profile_array[${BOOT_PROFILE_ID}]}" ]]; then
		/proc/boot/nvram_bits clear boot_profile
		Error "Boot mode indicated by ${BOOT_PROFILE_ID} does not exists. Attempting Normal Boot"
		BOOT_PROFILE_ID=0
	fi

	BOOT_PROFILE="${startup_profile_array[${BOOT_PROFILE_ID}]}"
	run_on_secure=$(NTH_TOKEN "${BOOT_PROFILE}" ":" 2)

	if [[ ${IS_INSECUREDEVICE} != "true" && ${run_on_secure} == "False" ]]; then
		/proc/boot/nvram_bits clear boot_profile
		Fatal "Boot mode/profile ${BOOT_PROFILE_ID} is NOT allowed to run on a secure device, aborting boot"
	fi

	eval RUNLEVELS=\${STARTUP_PROFILE_${BOOT_PROFILE_ID}_RUNLEVELS}
	for runlevel_index in ${RUNLEVELS}; do
		eval service_list=\${STARTUP_PROFILE_${BOOT_PROFILE_ID}_RUNLEVEL_${runlevel_index}}
		runlevel_services=""
		for service in ${service_list}; do
			capitalized_service=${service}
			eval service_disabled=\${SERVICE_${capitalized_service}_DISABLED};
			if [[ -z "${service_disabled}" ]]; then
				runlevel_services="${runlevel_services} ${service}"
			fi
		done
		eval RUNLEVEL_${runlevel_index}_SERVICES=\${runlevel_services}
	done
}

switch_run_level() {
	if [ ! -s "${RUNLEVEL_FILE}" ]; then
		Error "Couldn't find the current runlevel"
		return -1
	fi

	local current_runlevel=$(cat "${RUNLEVEL_FILE}")
	if [ ${current_runlevel} == ${1} ]; then
		Print "Already at runlevel ${1}"
		return 0
	fi

	set -A runlevel_array ${RUNLEVELS}
	local number_of_runlevels=${#runlevel_array[@]}
	local current_runlevel_index=""
	local target_runlevel_index=""
	local i=0
	while [ ${i} lt ${number_of_runlevels} ]; do
		if [ "${runlevel_array[${i}]}" == "${1}" ]; then
			target_runlevel_index=${i}
		elif  [ "${runlevel_array[${i}]}" == "${current_runlevel}" ]; then
			current_runlevel_index=${i}
		fi
	done

	if [ -z "${target_runlevel_index}" ]; then
		Error "The target runlevel ${1} is not in the runlevel list"
		return -1
	fi

	if [ -z "${current_runlevel_index}" ]; then
		Error "The current runlevel ${current_runlevel} is not in the runlevel list"
		return -1
	fi

	if [ ${target_runlevel_index} -lt ${current_runlevel_index} ];then
		while [ ${current_runlevel_index} -gt ${target_runlevel_index} ]; do
			stop_runlevel ${runlevel_array[${current_runlevel_index}]}
			current_runlevel_index=$((${current_runlevel_index}-1))
			echo ${runlevel_array[${current_runlevel_index}]} > ${RUNLEVEL_FILE}
		done
	else
		while [ ${current_runlevel_index} -lt ${target_runlevel_index} ]; do
			current_runlevel_index=$(($current_runlevel_index+1))
			start_runlevel ${runlevel_array[${current_runlevel_index}]}
			echo ${runlevel_array[${current_runlevel_index}]} > ${RUNLEVEL_FILE}
		done
	fi
}

shutdown_system() {
	local shutdown_flag=/dev/shmem/shutdown_complete
	[ -e "${shutdown_flag}" ] && rm -f ${shutdown_flag}

	CMN_ON -d /proc/boot/bmetrics
	WAITFOR "${BMETRICS_SRV}" ${BMETRICS_SRV} 2
	[ -e "${BMETRICS_SRV}" ] && ENABLE_BMETRICS="true"
	Info "ENABLE_BMETRICS: ${ENABLE_BMETRICS}"

	if [ -n "${ENABLE_BMETRICS}" ]; then
		QBMETRICS start;
	fi;

	set -A runlevel_array ${RUNLEVELS}
	local i=${#runlevel_array[@]}
	while (( ${i} > 0 )); do
		i=$((${i}-1))
		shutdown_runlevel ${runlevel_array[${i}]}
	done

	touch "${shutdown_flag}"

	if [ -n "${ENABLE_BMETRICS}" ]; then
		local BMETRICS_LOG_DIR="/var/log/bmetrics/shutdown"

		QBMETRICS stop
		QBMETRICS write_metrics ${BMETRICS_LOG_DIR}/shutdown.dat
	fi

	local t_stamp=$(date)
	print "shutdown_completed::${t_stamp}\n" >> /pps/system/startup_scripts/niap_shutdown

}

bmetrics_waitfor_snapshot()
{
	snapSrv=${1}
	while [ 1 ]; do
		snap_time=$(bmetrics_cli snapshot_get ${snapSrv})
		if [ -z "${snap_time}" ] && [ ${bmetricwaitcount} -lt 60 ]; then
			sleep 0.5
			bmetricwaitcount=$((bmetricwaitcount+=1))
		elif [ ${bmetricwaitcount} -lt 60 ]; then
			Print "bmetrics_waitfor_snapshot '$snap_time' $snapSrv"
			break
		else
			Print "bmetrics_waitfor_snapshot '$snap_time' $snapSrv, allotted time expired"
			break
		fi
	done
}



wait_voice_service_up()
{
	local carriermgr=0
	local failsafe_cnt=60
	Print "Waiting for radio voice service up..."
	QBMETRICS_SNAPSHOT wait_voice_service_start
	while [ ${failsafe_cnt} -gt 0 ]; do
		failsafe_cnt=$((failsafe_cnt-=1))
		carriermgr=$(PPS_VALUE /pps/services/carriermanager/config_status '[n]authman_loading')
		if [ ${carriermgr} -gt 1 ]; then
				break
		fi
		sleep 1
	done
	WAITFOR "/pps/services/cellular-voice-service" /pps/services/cellular-voice-service 30
	QBMETRICS_SNAPSHOT wait_voice_service_done
	Print "radio voice service ready."
}



wait_for_oobe_foreground()
{
	local failsafe_cnt=60
	local fgapp_pid=0
	local fgapp_name=
	Print "Waiting for OOBE app in foreground."
	QBMETRICS_SNAPSHOT wait_foreground_oobe_app_start
	while [ ${failsafe_cnt} -gt 0 ]; do
		failsafe_cnt=$((failsafe_cnt-=1))
		fgapp_pid=$(PPS_VALUE /pps/services/navigator/state '[n]fullscreen')
		fgapp_name=$(pidin -p $fgapp_pid -F "%h" | grep OOBE | cut -d" " -f1)
		if [ "${fgapp_name}" = "libOOBE.so" ]; then
			Print "OOBE app is now launched and foreground"
			break
		else
			sleep 1
		fi
	done
	QBMETRICS_SNAPSHOT wait_foreground_oobe_app_done
}



wait_runlevel() {

	local run_level=${1}
	QBMETRICS_START GATE_${runlevel}
	case "${run_level}" in
	0)
		Print "RUN LEVEL 0 - DONE"
		bsl_update_pps
	;;
	1)
		BSL_START_MASK ${BSL_RUNMASK_LEVEL1_ALL}
		local OOBE=$(PPS_VALUE /pps/system/navigator/config 'autorun')
		if [ ${OOBE} -eq 1 ]; then
			Print "RUN LEVEL 1 - complete - OOBE, waiting for radio/OOBE app to be ready ..."
			sud_activate_sysbar quip
			sud_activate_sysbar bluetooth
			wait_voice_service_up ;    # wait up to 60s or earlier for radio voice service to be ready...
			wait_for_oobe_foreground ; # wait up to 60s or earlier for OOBE app to be launched and 'foreground'
			Print "Request Splashscreen Fadeout"
			[ -n "${ENABLE_BMETRICS}" ] && QBMETRICS_SNAPSHOT request_splash_fadeout
			echo "msg::fadeout" >> /pps/system/navigator/control
			QBMETRICS_STOP GATE_${runlevel}
			return
		fi

		case "${BOARD_CONFIG}" in
			factory_mfi*)
				return
			;;
		esac

		Print "RUN LEVEL 1 - GATE on critical events -"

		bmetricwaitcount=0
		bmetrics_waitfor_snapshot Nav_end_sys.dialogservice                               ; # core-app dialog service
		bmetrics_waitfor_snapshot Nav_end_sys.keyboard                                    ; # core-app keyboard
		bmetrics_waitfor_snapshot keyboardimf_ready                                       ; # imf service ready.

		echo '{"command":"textrenderer", "data":"4"}' >> /dev/bootsplash

		bmetrics_waitfor_snapshot Nav_end_sys.pim.messages.gYABgJ8jn83Ok_NEWYplPYozt5w    ; # core-app hub
		bmetrics_waitfor_snapshot Nav_end_sys.phone.gYABgB3m3BHdGLR4aicCyzCVsYQ           ; # core-app phone
		bmetrics_waitfor_snapshot rrm_qct_rrm_init_done                                   ; # wait for radio ready
		bmetrics_waitfor_snapshot hub_start_prep_scn                                      ; # wait for hub splash screen

		Print "RUN LEVEL 1 - GATE complete"
		sud_activate_sysbar quip
		sud_activate_sysbar bluetooth
	;;
	2)
		BSL_START_MASK ${BSL_RUNMASK_LEVEL2_ALL}
		BSL_START_MASK ${BSL_RUNMASK_LEVEL3}
		Print "RUN LEVEL 2 - DONE"
	;;
	final)
		BSL_START_MASK ${BSL_RUNMASK_LEVEL4}
		Print "RUN LEVEL final - DONE"
	;;
	esac

	QBMETRICS_STOP GATE_${runlevel}
	Print "RUN LEVEL ${run_level} complete moving on ..."

	local t_stamp=$(date)
	print "run_level_${run_level}_completed_time::${t_stamp}\n" >> /pps/system/startup_scripts/niap_startup

}

start_runlevel() {
	typeset services s
	eval services=\${RUNLEVEL_${1}_SERVICES}
	Runlevel_Start "${1} ${services}"
	for s in ${services} ; do
		start_service "${s}"
	done
	wait_runlevel ${1}
}

stop_runlevel() {
	typeset service_list reversed_list s

	Runlevel_Stop "${1}"
	reversed_list=""
	eval service_list=\${RUNLEVEL_${1}_SERVICES}
	for s in ${service_list} ; do
		reversed_list="${s} ${reversed_list}"
	done
	for s in ${reversed_list} ; do
		Service_Stop ${s}
		SERVICE_${s} stop
	done
}

shutdown_runlevel() {
	typeset service_list reversed_list s

	Runlevel_Shutdown "${1}"
	reversed_list=""
	eval service_list=\${RUNLEVEL_${1}_SERVICES}
	for s in ${service_list} ; do
		reversed_list="${s} ${reversed_list}"
	done
	for s in ${reversed_list} ; do
		shutdown_service "${s}"
	done
}

start_service() {
	typeset DO_MIGRATE_POINT
	local service=${1}
	Service_Start ${service}
	if [ -n "${ENABLE_BMETRICS}" ]; then
		export BMETRICS_NAME=${service}
		QBMETRICS_START ${service}


		if [ "${ENABLE_KERNEL_TRACE}" == "${service}" ]; then
			Print "kernel trace for service: ${service}"
			if [ -n "${ENABLE_KERNEL_TRACE_TIME}" ]; then
				CMN_ON -d tracelogger -c -f /dev/shmem/boot_${ENABLE_KERNEL_TRACE}.kev -M -S400M -w -s ${ENABLE_KERNEL_TRACE_TIME}
			else
				CMN_ON -d tracelogger -c -f /dev/shmem/boot_${ENABLE_KERNEL_TRACE}.kev -M -S400M -w -s 15
			fi
		fi
	fi

	SERVICE_${service}_VARIABLES "set"
	DO_MIGRATE_POINT=${VAR_MIGRATION_POINT_AFTER}

	if [[ ( "${OS_VERSION}" != "" ) && ( "${OS_RW_VERSION}" != "" ) && ( "${OS_VERSION}" != "${OS_RW_VERSION}" ) ]] && [[ ( "${RADIO_VERSION}" != "" ) && ( "${RADIO_RW_VERSION}" != "" ) && ( "${RADIO_VERSION}" != "${RADIO_RW_VERSION}" ) ]]; then
		migrate_run_prestart ${service}
	fi

	SERVICE_${service}_HANDLER_start
	SERVICE_${service}_VARIABLES "unset"

	if [ -n "${ENABLE_BMETRICS}" ]; then
		QBMETRICS_STOP ${service}
		unset BMETRICS_NAME
		stime=`QBMETRICS service_get ${service}`
		Service_End ${service} - took $stime seconds
	else
		Service_End ${service}
	fi

	if [[ -n "${DO_MIGRATE_POINT}" && -n "${BOOT_PROFILE}" ]]; then
		profile_name=$(NTH_TOKEN "${BOOT_PROFILE}" ":" 0)
		if [[ "${profile_name}" == "default" ]]; then

			migrate_service_name="migrate-${DO_MIGRATE_POINT}"
			if [ -n "${ENABLE_BMETRICS}" ]; then
				Service_Start ${migrate_service_name}
				export BMETRICS_NAME=${migrate_service_name}
				QBMETRICS_START ${migrate_service_name}
			fi

			migrate_run_point ${DO_MIGRATE_POINT}

			if [ -n "${ENABLE_BMETRICS}" ]; then
				QBMETRICS_STOP ${migrate_service_name}
				unset BMETRICS_NAME
				stime=`QBMETRICS service_get ${migrate_service_name}`
				Service_End ${migrate_service_name} - took $stime seconds
			fi

			SERVICE_${service}_VARIABLES "set"
			if [[ -n "${VAR_PRE_MIGRATION_HOOK}" ]]; then
				migration_name="pre-migrate-${DO_MIGRATE_POINT}"
				if [ -n "${ENABLE_BMETRICS}" ]; then
					Migrate_Start ${migration_name}
					export BMETRICS_NAME=${migration_name}
					QBMETRICS_START ${migration_name}
				fi
				if [[ ( "${OS_VERSION}" != "" ) && ( "${OS_RW_VERSION}" != "" ) && ( "${OS_VERSION}" != "${OS_RW_VERSION}" ) ]]; then
					Info "Processing Pre-migration hook \"${VAR_PRE_MIGRATION_HOOK}\" for \"${service}\" at migrate-point \"${DO_MIGRATE_POINT}\""
					${VAR_PRE_MIGRATION_HOOK} ${DO_MIGRATE_POINT}
				fi
				if [ -n "${ENABLE_BMETRICS}" ]; then
					QBMETRICS_STOP ${migration_name}
					unset BMETRICS_NAME
					stime=`QBMETRICS service_get ${migration_name}`
					Migrate_Stop ${migration_name} - took $stime seconds
				fi
			fi
			SERVICE_${service}_VARIABLES "unset"

		fi
	fi
}

stop_service() {
	local service=${1}
	Stopping ${service}
	SERVICE_${service}_VARIABLES "set"
	SERVICE_${service}_HANDLER_stop
	SERVICE_${service}_VARIABLES "unset"
	Service_Stop ${service}
}

restart_service() {
	local service=${1}
	Restarting ${service}
	SERVICE_${service}_VARIABLES "set"
	SERVICE_${service}_HANDLER_stop
	SERVICE_${service}_HANDLER_start
	SERVICE_${service}_VARIABLES "unset"
	Service_Restart ${service}
}

shutdown_service() {
	local service=${1}

	if [ -n "${ENABLE_BMETRICS}" ]; then
		export BMETRICS_NAME="shutdown_${service}"
		QBMETRICS_START "shutdown_${service}"
	fi

	SERVICE_${service}_VARIABLES "set"
	SERVICE_${service}_HANDLER_shutdown
	SERVICE_${service}_VARIABLES "unset"

	if [ -n "${ENABLE_BMETRICS}" ]; then
		local BMETRICS_LOG_DIR="/var/log/bmetrics/shutdown"
		QBMETRICS_STOP "shutdown_${service}"
		unset BMETRICS_NAME
		stime=$(QBMETRICS service_get "shutdown_${service}")
		Service_Shutdown "${service} - took $stime seconds"
		QBMETRICS write_metrics ${BMETRICS_LOG_DIR}/shutdown_error.dat
	else
		Service_Shutdown "${service}"
	fi
}

rotate_bmetrics_log() {
	local BMETRICS_LOG_DIR="/var/log/bmetrics"
	local BMETRICS_NUM_LOGS="5"
	local BMETRICS_BOOT_MODE=${BOOTMODE}

	QBMETRICS stop
	local btime=`QBMETRICS get`
	Print "==============================================="
	Print "Startup Completed in ${btime} seconds"
	Print "==============================================="
	sleep 30
	if [[ -e ${BMETRICS_LOG_DIR}/${BMETRICS_BOOT_MODE}/firstBoot.dat || "${BMETRICS_BOOT_MODE}" == "upgrade" ]]; then
		local COUNT=${BMETRICS_NUM_LOGS}
		while [ ${COUNT} -ge 0 ]; do
			if [ "${COUNT}" != "${BMETRICS_NUM_LOGS}" ]; then
				if [ -e ${BMETRICS_LOG_DIR}/${BMETRICS_BOOT_MODE}/${COUNT}.dat ]; then
					mv ${BMETRICS_LOG_DIR}/${BMETRICS_BOOT_MODE}/${COUNT}.dat ${BMETRICS_LOG_DIR}/${BMETRICS_BOOT_MODE}/$((COUNT+1)).dat
				fi
			fi
			COUNT=$((COUNT-=1))
		done
		QBMETRICS write_metrics ${BMETRICS_LOG_DIR}/${BMETRICS_BOOT_MODE}/0.dat
		Print "Wrote Boot Metrics at: ${BMETRICS_LOG_DIR}/${BMETRICS_BOOT_MODE}/0.dat"
	else
		if [ ! -e "/accounts/1000/appdata/sys.perimeterbrowser.gYABgMgpl40MVrFkZvPEXRuQTGE" ]; then
			launch_msg="msg::prepare\ndat::sys.perimeterbrowser.gYABgMgpl40MVrFkZvPEXRuQTGE"
			pbmode=$(grep "sys.perimeterbrowser.gYABgMgpl40MVrFkZvPEXRuQTGE::dual" /etc/perimeter/perimeter_applications)
			[ -z ${pbmode} ] || launch_msg="${launch_msg},kind=dual"
			echo "${launch_msg}" > /pps/services/launcher/control
		fi

		QBMETRICS write_metrics ${BMETRICS_LOG_DIR}/${BMETRICS_BOOT_MODE}/firstBoot.dat
		Print "Wrote Boot Metrics at: ${BMETRICS_LOG_DIR}/${BMETRICS_BOOT_MODE}/firstBoot.dat"
		rm ${BMETRICS_LOG_DIR}/${BMETRICS_BOOT_MODE}/0.dat
	fi
	slay -fQ bmetrics
}

print_services_list () {
	typeset runlevel services

	print "Service list:"
	for runlevel in ${RUNLEVELS}; do
		eval services=\${RUNLEVEL_${runlevel}_SERVICES}
		print "${runlevel}: ${services}\n"
	done
}

migrate_auto_copy()
{
	local srcdir=${1}
	local mode=${2}

	if [ "${mode}" == "system" ]; then
		echo "Adding new 'system' files and directories"
		for dir in `find ${srcdir} -not -path '*var' -not -path '*apps' -not -path '*accounts' -level 1`; do
			cp -vcpRX ${dir} /
		done

		for dir in `find ${srcdir}/var -not -path '*var/pps' -level 1`; do
			cp -vcpRX ${dir} /var
		done
	elif [ "${mode}" == "accounts" ]; then
		echo "Adding new 'accounts' files and directories"
		for dir in `find ${srcdir} -path '*accounts' -level 1`; do
			cp -vcpRX ${dir} /
		done
	fi
}

migrate_permissions()
{
	local perms_file=${1}
	local mode=${2}

	if [ "${mode}" == "system" ]; then
		[ -e "/var/db/samba" ] && chmod 770 /var/db/samba
		[ -e "/var/run/samba" ] && chmod 770 /var/run/samba
		[ -e "/var/tmp/dtm" ] && chmod 770 /var/tmp/dtm
		[ -e "/var/run" ] && chmod 770 /var/run
		[ -e "/var/flmso" ] && chmod 770 /var/flmso
	fi

	local ROOT_PATH="/"

	echo "Updating '${mode}' filesystem permissions"
	cat "${perms_file}" | grep -v ^# | while IFS=: read FILENAME UID GID MODE FILETYPE
	do
		if [ -n "${FILENAME}" ]; then
			[[ "${FILENAME}" == var/pps* ]] && continue
			[[ "${mode}" == "accounts" && "${FILENAME}" != accounts* ]] && continue
			[[ "${mode}" == "system" && "${FILENAME}" == accounts* ]] && continue
			local cmd="chown -h ${UID}:${GID} ${ROOT_PATH}${FILENAME}"
			echo "${cmd}"
			${cmd}
			local cmd="chmod ${MODE} ${ROOT_PATH}${FILENAME}"
			echo "${cmd}"
			${cmd}
		fi
	done
	chmod 770 /.seed
}

migrate_application_gid()
{
	echo "Migrating Application GID"

	while IFS=":" read app_dname app_kind; do
		if [ "${app_kind}" == ":dual" ]; then
			dual_apps[${#dual_apps[@]}]=${app_dname}
		fi
	done < /etc/perimeter/perimeter_applications

	for perimeter in /accounts/1000 /accounts/1000-enterprise; do
		for folder in appdata _operational_data/appdata _queue_data/appdata _startup_data/appdata; do
			target=${perimeter}/${folder}
			if [ ! -d "${target}" ]; then
				echo "Folder ${target} does not exist, skipping."
				continue
			fi

			set -A perimeter_gid $(ls -nd ${target})
			perimeter_gid=${perimeter_gid[3]}

			find "${target}" -mindepth 1 -maxdepth 1 | while read package_path; do
				package=${package_path##*/}
				if [ ! -d "/apps/${package}" ]; then
					echo "/apps/${package} does not exist, skipping"
					continue
				fi
				if [ -h "/apps/${package}" ]; then
					echo "/apps/${package} is a symlink, skipping"
					continue
				fi

				set -A app_gid $(ls -nd /apps/${package});
				app_gid=${app_gid[3]}
				set -A sandbox_gid $(ls -nd ${target}/${package});
				sandbox_gid=${sandbox_gid[3]}
				for app in ${dual_apps[@]}; do
					if [ "${app}" == "${package}" ]; then
						app_gid="${app_gid}${perimeter_gid}"
						break
					fi
				done

				if (( ${sandbox_gid} != ${app_gid} )); then
					echo "${target}/${package} is incorrect. Changing to GID:${app_gid}"
					echo "find \"${target}/${package}\" ! -type l -exec chgrp -v ${app_gid} '{}' \;"
					find "${target}/${package}" ! -type l -exec chgrp -v ${app_gid} '{}' \;
				else
					echo "${target}/${package} is correct. GID:${app_gid}"
				fi
			done
		done
	done
}

migrate_run_point()
{
	local pointname=${1}
	local services=""
	local s=""

	local BASE_SEED="${BASEFS}/seed/rootfs"

	Info "MIGRATION POINT ${pointname} OS:${OS_VERSION}/${OS_RW_VERSION} RADIO:${RADIO_VERSION}/${RADIO_RW_VERSION}"
	[[ -z "${OS_VERSION}" || ( "${OS_VERSION}" == "${OS_RW_VERSION}" ) ]] && [[ -z "${RADIO_VERSION}" || ("${RADIO_VERSION}" == "${RADIO_RW_VERSION}") ]] && return 0

	Info "Starting Data Migration"

	eval "services=\${STARTUP_PROFILE_${BOOT_PROFILE_ID}_MIGRATE_${pointname}}"
	for s in ${services} ; do
		if [ -n "${ENABLE_BMETRICS}" ]; then
			QBMETRICS_SNAPSHOT migrate_point_${pointname}_${s}
		fi
		Info "Migrating Data for Service \"${s}\" Point ${pointname}"
		SERVICE_${s}_VARIABLES "set"
		SERVICE_${s}_HANDLER_migrate_${pointname}
		SERVICE_${s}_VARIABLES "unset"
	done

}

migrate_run_prestart()
{
	local src_service=${1}
	local pointname="prestart"

	Info "MIGRATION POINT ${pointname} invoked by SERVICE_${src_service} OS:${OS_VERSION}/${OS_RW_VERSION} RADIO:${RADIO_VERSION}/${RADIO_RW_VERSION}"

	if [ -n "${ENABLE_BMETRICS}" ]; then
		QBMETRICS_SNAPSHOT "migrate_point_${pointname}_${src_service}_start"
	fi

	SERVICE_${src_service}_HANDLER_migrate_prestart

	if [ -n "${ENABLE_BMETRICS}" ]; then
		QBMETRICS_SNAPSHOT "migrate_point_${pointname}_${src_service}_finish"
	fi
}
main() {
	if [ ${#} == 0 ]; then
		build_runlevel_list

		[ -e "${BMETRICS_SRV}" ] && ENABLE_BMETRICS="true"

		local runlevel
		for runlevel in ${RUNLEVELS}; do
			start_runlevel ${runlevel}
			echo ${runlevel} > "${RUNLEVEL_FILE}"
		done

		if [ -n "${ENABLE_BMETRICS}" ]; then
			rotate_bmetrics_log
		fi
	elif [ ${#} == 1 ]; then
		build_runlevel_list
		if [ "${1}" == "list" ]; then
			print_services_list
		elif [ "${1}" == "shutdown" ]; then
			shutdown_system
		else
			Print "Usage $0: [[runlevel|shutdown] [0-MAX]] | [SERVICENAME] [start|stop]"
		fi
	elif [ ${#} -ge 2 ]; then
		local service=${1}
		local action=${2}
		shift 2
		if [ ${service} == "runlevel" ]; then
			build_runlevel_list
			switch_run_level ${action}
		else
			case "${action}" in
				start)
					start_service "${service}"
				;;
				stop)
					stop_service "${service}"
				;;
				restart)
					Restarting ${service}
					SERVICE_${service} restart
				;;
				shutdown)
					SERVICE_${service}_HANDLER_shutdown
				;;
				migrate*)
					SERVICE_${service}_HANDLER_${action} ${1+"${@}"}
				;;
				*)
					Print "Usage $0: [[runlevel|shutdown] [0-MAX]] | [SERVICENAME] [start|stop]"
				;;
			esac
		fi
	fi
}
umask 002

ulimit -n 1000

exec 3>&1 4>&2

exec 1>/dev/slog2/info 2>/dev/slog2/error

if [ -z "${__DEFINED_ENV_SH__}" ]; then
	. /base/scripts/env.sh
fi

. ${BASEFS}/scripts/debug.sh

if [ -z "${__DEFINED_COMMON_SH__}" ]; then
	. "${BASEFS}/scripts/common.sh"
fi
. ${BASEFS}/scripts/sudtools.sh
. ${BASEFS}/scripts/bslauncher_utils.sh
. ${BASEFS}/scripts/dar_common.sh

STARTUP_VARIABLES

main "$@"
