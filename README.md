# Mazda CarPlay dongle firmware

Custom firmware for a wireless CarPlay dongle (Model Z1, Allwinner V851s, project `ly2807`): it shows up as **Mazda**, with a full-screen Mazda-style splash and none of the dongle's own text on top.

![v6 splash](docs/splash-v6.png)

Ready-to-flash images are under **Releases**. Changes per version are in [CHANGELOG.md](CHANGELOG.md).

> Keep this repository private. It contains the vendor's firmware and third-party logos.

## Make a new version
1. Change something: `src/design.png` (splash, ideally 2560x960 or the same 8:3 shape; other shapes get black edges), `NAME` in `config.env`, or `src/hook.sh`. Commit each change on its own.
2. Raise the number in `VERSION` (6 becomes 7) and add an entry to `CHANGELOG.md`.
3. Run `./build.sh`. The image and a preview land in `dist/`.
4. Join the dongle's Wi-Fi and run `./flash.sh dist/mazda-dongle-v7.img`.
5. Once it works in the car, commit, tag and publish:
   ```bash
   git add VERSION CHANGELOG.md
   git commit -m "Release v7"
   git tag -a v7 -m "v7"
   git push origin main v7
   gh release create v7 dist/mazda-dongle-v7.img dist/mazda-dongle-v7.img.sha256 --verify-tag --title v7 --notes "What changed"
   ```

### Commit messages
- Say what the commit does, as an instruction: `Update splash design`, `Change device name`, `Fix flash script timeout`.
- Keep the first line under about 50 characters, with no full stop. Put any explanation in the body, after a blank line.
- One change per commit. Only the version bump is called `Release vN`.
- Details of a version belong in `CHANGELOG.md` and the GitHub release, not in the commit title.

Building needs macOS with Python 3, Swift (Xcode command line tools) and `brew install squashfs`.

## Go back to the original
Join the dongle's Wi-Fi and run `./flash.sh original-firmware/update.img`. Updates only write the `boot` and `customer` partitions, so this works as long as the dongle's web page still loads.

Do not use "Online Update" on the dongle's settings page: it replaces the name, splash and font.

## How it works
| Part | File in the firmware | What we change |
|---|---|---|
| Name | `app/lyLink.sh` | `src/hook.sh` sets `WIFI_NAME`, `BT_NAME` and `PRODUCT_NAME` before the apps start |
| Splash | `app/logo/*.png` | Made from `src/design.png`. The car uses `1024x480.png`, stretched to 1280x480 |
| Dongle text | `app/my.ttf` | Every character is blank, so the name and build number are invisible |
| Version marker | `ota/www/lan/mzbuild.txt` | Shows which version is installed |

**Name rule:** use no dash, or a dash followed by exactly 4 hex characters. `lylinkapp` builds a device address from the part after the dash, so `Mazda-CarPlay` would produce an invalid one. `build.sh` refuses unsafe names.

**Image format:** `update.img` is a 45-byte MD5 line plus a cpio archive (`sw-description`, `customer`, `kernel`). `customer` is an xz SquashFS of at most 4,366,336 bytes. There is no signature check.

## Check a dongle
On its Wi-Fi:
- `http://192.168.1.101/lan/mzbuild.txt` shows the installed version.
- `http://192.168.1.101/lan/mzv6.txt` is the startup report (use the installed version number).

If a Mac is also on a wired `192.168.1.x` network, use `curl --interface en0`. `flash.sh` already does.
