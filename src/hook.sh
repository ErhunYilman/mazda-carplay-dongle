# --- mz @VERSION@: device name (process environment only, nothing persistent) ---
MZ_OLD="$WIFI_NAME"
MZ_NEW="@NAME@"
MZ_OBT="$BT_NAME"; MZ_OPR="$PRODUCT_NAME"
if [ -n "$MZ_OLD" ] && [ "$LY_BOOT_MODE" != "update" ];then
	export WIFI_NAME="$MZ_NEW"
	if [ "$BT_NAME" = "$MZ_OLD" ];then export BT_NAME="$MZ_NEW"; fi
	if [ "$PRODUCT_NAME" = "$MZ_OLD" ];then export PRODUCT_NAME="$MZ_NEW"; fi
fi
# report for http://192.168.1.101/lan/mzreport.txt (tmpfs, read-only checks, no passphrase)
(
	n=0
	while [ $n -lt 90 ] && [ ! -d /tmp/ota/www/lan ];do sleep 1; n=$(($n + 1)); done
	R=/tmp/ota/www/lan/mzreport.txt
	echo "@VERSION@ hook ran mode=[$LY_BOOT_MODE] workdir=[$WORKDIR]" > $R
	echo "before wifi=[$MZ_OLD] bt=[$MZ_OBT] product=[$MZ_OPR]" >> $R
	echo "after  wifi=[$WIFI_NAME] bt=[$BT_NAME] product=[$PRODUCT_NAME]" >> $R
	sleep 15
	echo "custom_name=[`fw_printenv -n custom_name 2>&1`]" >> $R
	echo "ssid: `grep '^ssid=' /tmp/hostapd.conf 2>&1`" >> $R
	echo "btapp: `ps | grep '[b]tapp'`" >> $R
	echo "true black: `cat /tmp/mzblack 2>&1`" >> $R
	echo "cf.db: `ls -la /mnt/UDISK/cf.db 2>&1`" >> $R
	echo "name lines in system scripts:" >> $R
	grep -rnE 'custom_name|(WIFI|BT|PRODUCT)_NAME=|lyLink\.sh' /etc /usr/bin/*.sh /usr/sbin/*.sh /sbin/*.sh /bin/*.sh 2>/dev/null | grep -v PASS | head -n 40 >> $R
) > /dev/null 2>&1 &
# --- end mz @VERSION@ ---
