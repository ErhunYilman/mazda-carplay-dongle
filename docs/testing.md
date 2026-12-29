# Testing without the car

## At the desk
```bash
./build.sh
tools/desk-check.py --image-only     # the new image, before flashing
tools/desk-check.py                  # after flashing and replugging, on the dongle's Wi-Fi
```
It only reads. It checks the image (checksums, size, version, name, scripts, splash sizes, and that
the stock programs are untouched), saves the splash from the image as the car stretches it, and
asks the dongle which version and name it is running.

| Can be checked at the desk | Still needs a CarPlay screen |
|---|---|
| Image contents, splash layout, script syntax | That the splash really appears, and which one |
| Installed version, name, hotspot, settings page | That CarPlay connects, with sound and touch |
| Our own programs and pages that use Wi-Fi | How it looks on the Mazda's panel; startup timing in the car |

## Why the Mac cannot be the car's screen
Read from the unpacked programs and the kernel, **not tried with a real cable yet**:
- To a car, the dongle looks like an iPhone on USB. The car then sends a "switch roles" request: the
  dongle becomes the USB host and the car becomes the USB device. macOS offers no way for an app to do that.
- Apple's CarPlay Simulator takes another route: it talks to the iPhone's `lockdownd` service through
  "Apple USB Multiplexor". Our dongle shows an interface with that name, but its driver has no code to
  send or receive data, and none of the programs contain `lockdownd` or `carkit`.
- Open-source CarPlay receivers for the Mac (LIVI, AllPlay) use that same iPhone route.

**Test that settles it:** plug the dongle into the Mac, wait a minute, open CarPlay Simulator (in Apple's
Additional Tools for Xcode). Expected: it stays on connecting. If a picture appears, this page is wrong.

A real CarPlay head unit on a 12 V supply does work as a stand-in for the car in principle. It must
support **wired** CarPlay; screens that only do wireless CarPlay cannot use the dongle.

## Seeing the splash the dongle really sends
The dongle's own splash code (`liblyx264.so`, inside the packed `app/lylink`) runs on a Linux computer under
`qemu-arm-static`, with Alpine's armv7 musl, zlib and libstdc++ and a small stub for `liblog.so`.
Calling `ly_startEncode2(1280, 480, 1024, 480, "26041414.2807.2", 0)` and then `ly_getH264data3(buffer)`
gives the H.264 video for the car, made from the image's `logo/` and `my.ttf`. Set `PRODUCT_NAME` first, or
the code stops before stretching the splash. The unpacked libraries,
`logo/`, `my.ttf` and `system.json` must sit beside the program. Done by hand so far; there is no script yet.

What it showed for 1.1.0:
- The splash fills the screen as designed and the dongle's own text is hidden. It does not move.
- Black is sent as brightness 16 while the video is marked full range. A screen that follows the mark shows
  dark grey instead of black. The stock splash does the same. Not checked on the car.
  1.1.1 sends black as 0 instead (`src/black.sh`).

**No old splash is kept.** `rcpservice` has code to reuse a splash video in `/mnt/UDISK`, but the function that
should create it (`ly_png2yuv`) is empty in this firmware. The splash is made fresh from the image each time.
