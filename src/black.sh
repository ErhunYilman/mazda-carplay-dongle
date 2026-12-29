
# --- mz @VERSION@: true black ---
# The dongle's own screens (splash, menus) are labelled full range, where black is 0, but the vendor's
# colour conversion makes black 16, which can show as dark grey. This gives the unpacked copy in RAM
# full-range numbers. Done on a second copy: if any step fails, the vendor's library is used as it was.
# build.sh checks that the library is the one these positions belong to. Not used for the phone's picture.
MZ_L=/tmp/app/liblyx264.so
if cp $MZ_L $MZ_L.mz \
	&& printf '\000' | dd of=$MZ_L.mz bs=1 seek=120528 conv=notrunc \
	&& printf '\104\213\114\000\241\105\226\000\033\057\035\000\111\131\125\126\111\062\253\377\270\315\324\377\377\377\177\000\336\320\224\377\043\057\353\377' | dd of=$MZ_L.mz bs=1 seek=123000 conv=notrunc \
	&& [ "$(wc -c < $MZ_L.mz)" -eq 816108 ] && mv $MZ_L.mz $MZ_L
then echo applied > /tmp/mzblack; else rm -f $MZ_L.mz; echo "not applied" > /tmp/mzblack; fi 2> /dev/null
# --- end true black ---
