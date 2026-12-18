#!/bin/sh
# Restore a full flash backup to the dongle over USB rescue (FEL mode).
# THIS WRITES THE WHOLE CHIP, including the bootloader. Only ever use a backup taken from
# THIS SAME dongle (tools/fel-backup.sh). The dongle must be in FEL mode on USB.
#
# Usage: tools/fel-restore.sh <backup.bin>
set -eu
XFEL=${XFEL:-xfel}
IMG=${1:?usage: tools/fel-restore.sh <backup.bin>}
[ -f "$IMG" ] || { echo "No such file: $IMG"; exit 1; }
command -v "$XFEL" >/dev/null 2>&1 || { echo "xfel not found; set XFEL=/path/to/xfel."; exit 1; }
"$XFEL" version 2>/dev/null | grep -q AWUSBFEX || { echo "No dongle in FEL mode on USB."; exit 2; }

# If the backup has a checksum file, confirm the backup itself is intact first.
if [ -f "$IMG.sha256" ]; then
  ( cd "$(dirname "$IMG")" && shasum -a 256 -c "$(basename "$IMG").sha256" ) \
    || { echo "The backup file is corrupt (checksum failed). Refusing to write it."; exit 3; }
fi

if "$XFEL" spinor 2>/dev/null | grep -qiE 'byte'; then TYPE=spinor
elif "$XFEL" spinand 2>/dev/null | grep -qiE 'byte'; then TYPE=spinand
else echo "Could not identify the flash chip."; exit 4; fi
SIZE=$(wc -c < "$IMG")

echo "About to WRITE $SIZE bytes from:"
echo "  $IMG"
echo "to the dongle ($TYPE), overwriting EVERYTHING including the bootloader."
echo "Only continue if this backup came from THIS dongle."
printf 'Type exactly  restore  to go ahead: '
read -r ans; [ "$ans" = restore ] || { echo "Cancelled."; exit 1; }

"$XFEL" "$TYPE" write 0 "$IMG"
echo "Reading back to verify..."
"$XFEL" "$TYPE" read 0 "$SIZE" "$IMG.readback"
if cmp -s "$IMG" "$IMG.readback"; then
  rm -f "$IMG.readback"; echo "Restore verified. Unplug and replug the dongle."
else
  rm -f "$IMG.readback"; echo "READBACK MISMATCH. Do not power-cycle; retry the restore."; exit 5
fi
