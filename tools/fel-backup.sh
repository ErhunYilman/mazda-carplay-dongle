#!/bin/sh
# Full backup of the dongle's flash over USB rescue (FEL mode). Reads only; writes NOTHING
# to the dongle. The dongle must be in FEL mode and connected to this Mac by USB cable.
# See docs/recovery.md for how to enter FEL.
#
# Usage: tools/fel-backup.sh [output-file]
#   default output: blobs/factory-flash-<date>.bin  (ignored by git; keep a copy elsewhere)
set -eu
XFEL=${XFEL:-xfel}
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
OUT=${1:-"$ROOT/blobs/factory-flash-$(date +%Y%m%d-%H%M%S).bin"}

command -v "$XFEL" >/dev/null 2>&1 || { echo "xfel not found. Install it, or set XFEL=/path/to/xfel."; exit 1; }
"$XFEL" version 2>/dev/null | grep -q AWUSBFEX || {
  echo "No dongle in FEL mode on USB. Connect it by USB and put it in FEL (docs/recovery.md)."; exit 2; }
echo "FEL device:"; "$XFEL" version

# Identify the flash: SPI NOR or SPI NAND, and its size.
TYPE=; INFO=
if INFO=$("$XFEL" spinor 2>/dev/null) && echo "$INFO" | grep -qiE 'byte'; then TYPE=spinor
elif INFO=$("$XFEL" spinand 2>/dev/null) && echo "$INFO" | grep -qiE 'byte'; then TYPE=spinand
else echo "Could not identify the flash chip. Raw output:"; "$XFEL" spinor 2>&1 || true; "$XFEL" spinand 2>&1 || true; exit 3; fi
echo "Flash ($TYPE): $INFO"
SIZE=$(echo "$INFO" | grep -oiE '[0-9]+ *byte' | grep -oE '[0-9]+' | head -1)
[ -n "$SIZE" ] || { echo "Could not read the flash size; aborting."; exit 4; }
echo "Size: $SIZE bytes"

mkdir -p "$(dirname "$OUT")"
echo "Reading the whole chip to: $OUT   (a few minutes)"
"$XFEL" "$TYPE" read 0 "$SIZE" "$OUT"
echo "Reading a second time to check the backup is stable..."
"$XFEL" "$TYPE" read 0 "$SIZE" "$OUT.verify"
if cmp -s "$OUT" "$OUT.verify"; then
  rm -f "$OUT.verify"
  shasum -a 256 "$OUT" | tee "$OUT.sha256"
  echo "Backup OK and stable: $OUT"
  echo "Keep a SECOND copy somewhere safe. This file is your only full way back."
else
  rm -f "$OUT.verify"
  echo "The two reads differ: the backup is NOT reliable. Check the USB cable and retry."; exit 5
fi
