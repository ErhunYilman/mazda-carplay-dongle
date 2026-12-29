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

## The dongle keeps its own copy of the splash
Read from `rcpservice`. The first time it needs a splash it turns the PNG into a video file,
`/mnt/UDISK/<width>x<height>-<id>.h264`, and later starts reuse that file if it exists.
- `<id>` is the part of the product name after the dash, or `0000` without a dash. For `Mazda` it is always `0000`.
- Updates do not write `/mnt/UDISK`, and we found nothing in the update file that removes the copy after
  a flash. The recovery system might; we cannot read it.
- So a **new splash may not show after flashing**: the car can keep getting the one from 1.0.0-rc.1.
  Not confirmed on the dongle. The startup report does not list these files yet.
