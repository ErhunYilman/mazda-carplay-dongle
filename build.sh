#!/bin/bash
# Builds dist/mazda-dongle-v<VERSION>.img from the vendor original plus src/.
# Needs macOS with python3, swift, and squashfs tools (brew install squashfs).
set -euo pipefail
R="$(cd "$(dirname "$0")" && pwd)"; V="$(tr -d '[:space:]' < "$R/VERSION")"; . "$R/config.env"
OUT="${1:-$R/dist/mazda-dongle-v$V.img}"; ORIG="$R/original-firmware/update.img"; T="$R/tools"; B="$(mktemp -d)"
export PYTHONDONTWRITEBYTECODE=1
[[ "$V" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-[0-9A-Za-z.-]+)?$ ]] || { echo "VERSION must look like 1.0.0, got: $V"; exit 1; }
[[ "$NAME" =~ ^[A-Za-z0-9]{1,13}$ || "$NAME" =~ ^[A-Za-z0-9]{1,13}-[0-9A-F]{4}$ ]] || { echo "Unsafe NAME: $NAME (see config.env)"; exit 1; }
(cd "$R/original-firmware" && shasum -a 256 -c update.img.sha256)
[ ! -e "$OUT" ] || { echo "$OUT already exists. Raise the number in VERSION, or move that file away."; exit 1; }
mkdir -p "$(dirname "$OUT")" "$B/x" "$B/s"
python3 -I "$T/extract.py" "$T" "$ORIG" "$B/x" | tail -1
unsquashfs -q -n -d "$B/fs" "$B/x/customer" >/dev/null 2>&1 || true   # only dev/console fails without root; it is re-added below
[ -f "$B/fs/app/lyLink.sh" ] || { echo "could not unpack the original"; exit 1; }
# splash + invisible overlay font
swift "$T/fit.swift" "$R/src/design.png" "$B/s" >/dev/null; python3 -I "$T/topng.py" "$B/s" >/dev/null; python3 -I "$T/blankfont.py" "$B/fs/app/my.ttf" "$B/s/my.ttf"
cp "$B"/s/{800x480,1024x480,768x884}.png "$B/fs/app/logo/"; cp "$B/s/my.ttf" "$B/fs/app/my.ttf"; chmod 755 "$B"/fs/app/logo/*.png "$B/fs/app/my.ttf"
# name hook
python3 -I - "$NAME" "$V" "$R/src/hook.sh" "$B/fs/app/lyLink.sh" <<'PY'
import sys
name,ver,hook,link=sys.argv[1:]; h=open(hook).read().replace('@NAME@',name).replace('@VERSION@',ver); s=open(link).read(); a='echo "WORKDIR=$WORKDIR"\n'
assert s.count(a)==1; open(link,'w').write(s.replace(a,a+'\n'+h,1))
PY
# true black on the dongle's own screens; the positions in black.sh only fit this exact vendor file
echo "ed908d447decdadb5b6772f234a10a1d9169ead8066f14e5bab6175d534c85e6  $B/fs/app/lylink" | shasum -a 256 -c - >/dev/null || { echo "app/lylink changed: src/black.sh no longer fits"; exit 1; }
python3 -I - "$V" "$R/src/black.sh" "$B/fs/app/lyLink.sh" <<'PY'
import sys
ver,add,link=sys.argv[1:]; h=open(add).read().replace('@VERSION@',ver); s=open(link).read(); a='lypack d $WORKDIR/lylink /tmp/app\n'
assert s.count(a)==1; open(link,'w').write(s.replace(a,a+h,1))
PY
# version shown on the dongle's settings page. "appver" in app/system.json must stay as it is:
# its middle part (2807) is the hardware model, which the programs depend on.
python3 -I - "$V" "$B/fs/ota/www/index.html" <<'PY'
import sys
ver,page=sys.argv[1:]; s=open(page,encoding='utf-8',newline='').read(); a='si("fw_no", mData.appver);'
assert s.count(a)==1; open(page,'w',encoding='utf-8',newline='').write(s.replace(a,f'si("fw_no", "{ver}");'))
PY
# Mazda OTA: drop the old cloud SDK <script> include and rebrand the page footer.
# Our src/overlay replaces js/cpbox.js with the Mazda OTA module (points nowhere outside the dongle).
python3 -I - "$B/fs/ota/www/index.html" <<'PY'
import sys
page=sys.argv[1]; s=open(page,encoding='utf-8',newline='').read()
a='\t<script src="/js/aliyun-oss-sdk.min.js"></script>\r\n'
assert s.count(a)==1, 'old cloud sdk include not found'; s=s.replace(a,'',1)
b='Copyright\u00a92020 - 2028'
assert s.count(b)==1, 'footer not found'; s=s.replace(b,'Mazda OTA',1)
open(page,'w',encoding='utf-8',newline='').write(s)
PY
# overlay: our own extra files, copied onto the vendor tree at their served path
if [ -d "$R/src/overlay" ]; then
  ( cd "$R/src/overlay" && find . -type f ! -name '.DS_Store' ) | sed 's|^\./||' | while IFS= read -r rel; do
    mkdir -p "$B/fs/$(dirname "$rel")"
    cp "$R/src/overlay/$rel" "$B/fs/$rel"
    case "$rel" in *.sh) chmod 755 "$B/fs/$rel" ;; esac
  done
fi
# rebrand the vendor's USB MTP product/serial strings (text config; USB ids are left untouched).
if [ -f "$B/fs/app/mtpservice.conf" ]; then
  python3 -I - "$B/fs/app/mtpservice.conf" <<'PY'
import sys
p=sys.argv[1]; s=open(p).read()
for a,b in (('product "smartlinkBox"','product "Mazda"'),('serial "LY0123456789"','serial "MAZDA0000001"')):
    if a in s: s=s.replace(a,b,1)
open(p,'w').write(s)
PY
fi
# remove vendor files we no longer ship (src/remove.txt). Web-UI only; nothing that affects boot or CarPlay.
if [ -f "$R/src/remove.txt" ]; then
  while IFS= read -r rel; do
    case "$rel" in ''|'#'*) continue ;; esac
    [ -e "$B/fs/$rel" ] && rm -f "$B/fs/$rel" || { echo "remove.txt: not in the base: $rel"; exit 1; }
  done < "$R/src/remove.txt"
fi
sh -n "$B/fs/app/lyLink.sh"; echo "$V" > "$B/fs/ota/www/lan/mzbuild.txt"; chmod 755 "$B/fs/ota/www/lan/mzbuild.txt"
mksquashfs "$B/fs" "$B/customer" -comp xz -b 262144 -noappend -all-root -no-progress -no-xattrs -p "dev/console c 600 0 0 5 1" >/dev/null 2>&1
python3 -I "$T/pack.py" "$T" "$ORIG" "$B/customer" "$OUT"
cp "$B/s/preview-1280x480.png" "${OUT%.img}-preview.png"
(cd "$(dirname "$OUT")" && shasum -a 256 "$(basename "$OUT")" | tee "$(basename "$OUT").sha256")
echo "Built v$V (name: $NAME): $OUT"
