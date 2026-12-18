#!/bin/sh
# Rescue trigger: reboots the dongle into the chip's USB rescue mode (FEL).
# Use from a browser or curl while on the dongle's Wi-Fi:
#     http://192.168.1.101/cgi-bin/fel.sh?token=REBOOT-TO-FEL
# Then connect the dongle to a computer by USB and run `xfel version`.
# For development and recovery. See docs/recovery.md.
printf 'Content-type: text/plain\r\n\r\n'
case "$QUERY_STRING" in
  *token=REBOOT-TO-FEL*) ;;
  *) echo "Add ?token=REBOOT-TO-FEL to confirm. Nothing was done."; exit 0 ;;
esac
echo "OK. Rebooting into USB rescue mode (FEL) in about 3 seconds."
echo "Now connect the dongle to a computer by USB and run: xfel version"
echo "To cancel without flashing: in FEL run  xfel write32 0x07090108 0 && xfel reset  (or just unplug/replug)."
# Do the reboot after the reply has been sent.
(
  sleep 3
  REG=0x07090108; VAL=0x5aa5a55a    # sunxi RTC general-purpose register: FEL request magic
  if [ -w /sys/class/sunxi_dump/write ]; then
    echo "$REG $VAL" > /sys/class/sunxi_dump/write
  elif command -v devmem >/dev/null 2>&1; then
    devmem "$REG" 32 "$VAL"
  fi
  sync
  reboot
) >/dev/null 2>&1 &
exit 0
