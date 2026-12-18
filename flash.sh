#!/bin/bash
# Usage: ./flash.sh IMAGE.img     Join the dongle's Wi-Fi first. WIFI_IF=en0 by default.
# Restore the vendor original with: ./flash.sh original-firmware/update.img
set -euo pipefail
IMG="${1:?usage: ./flash.sh IMAGE.img}"; IF="${WIFI_IF:-en0}"; U="http://192.168.1.101/cgi-bin/index.cgi"
[ -f "$IMG.sha256" ] || { echo "Missing $IMG.sha256"; exit 1; }
(cd "$(dirname "$IMG")" && shasum -a 256 -c "$(basename "$IMG").sha256")
host(){ curl -s -m 8 --interface "$IF" "$U?id=host" || true; }
state(){ host | grep -oE '"update": *[0-9]+' | grep -oE '[0-9]+$' || true; }
H="$(host)"
echo "$H" | grep -q '"appver" : "[0-9]*\.2807\.' || { echo "No 2807 dongle found on $IF. Are you on its Wi-Fi?"; exit 1; }
echo "$H" | grep -q '"update": 0' || { echo "The dongle is busy or already waiting for a restart."; exit 1; }
echo "Dongle: $(echo "$H" | grep -oE '"name": "[^"]*"')"
read -r -p "Flash $(basename "$IMG")? Keep the dongle powered. [y/N] " a; [ "$a" = y ] || { echo "Cancelled"; exit 1; }
R="$(curl -s -m 180 --interface "$IF" -F "file=@\"$IMG\";filename=update.img" "$U?id=upload")"; echo "$R"
echo "$R" | grep -q '"code": 0' || { echo "Upload failed"; exit 1; }
for _ in $(seq 1 80); do s="$(state)"; echo "status: ${s:-no answer}"; [ "$s" = 3 ] && { echo "Ready. Unplug for 5 seconds, plug back in, wait 1-2 minutes."; exit 0; }; sleep 3; done
echo "Not ready after 4 minutes. Keep it plugged in and check $U?id=host"; exit 1
