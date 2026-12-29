# Changelog

What changed in each firmware version. Plans are in [ROADMAP.md](ROADMAP.md).

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions follow [Semantic Versioning](https://semver.org/).

## [1.0.0] - 2026-12-29
First release of our own software. The version line was reset here at the owner's request: this is
our 1.0.0, and the earlier look-only releases on GitHub (`v1.0.0`, `v1.1.0`) are removed. It is the
whole current state of the firmware, built on the vendor's stock image as our base.

### Added
- Wi-Fi, Bluetooth and CarPlay name `Mazda`.
- A full-screen splash of our own.
- Our version number on the dongle's settings page.
- USB-rescue trigger: `http://192.168.1.101/cgi-bin/fel.sh?token=REBOOT-TO-FEL` reboots the dongle
  into the chip's FEL rescue mode over Wi-Fi. See [docs/recovery.md](docs/recovery.md).
- Our own **Mazda OTA** (`ota/www/js/cpbox.js`), replacing the cloud module the firmware shipped with. The
  update check reads a local manifest on the dongle and contacts no outside server; point
  `MAZDA_OTA_BASE` at our own server to enable real updates later.

### Changed
- Black on the dongle's own screens (splash and menus) is sent as true black, not brightness 16.
  The picture from the phone is unaffected.

### Removed
- The dongle's own name and build number drawn on top of the splash.
- The settings page's problem-report form no longer uploads device logs or anything you type to the
  vendor's cloud.
- The old cloud upload library (`js/aliyun-oss-sdk.min.js`, ~536 KB) and the settings-page translations
  we don't ship (English and Simplified Chinese kept). About 553 KB freed in the app partition.

Based on the vendor's stock firmware `26041414.2807.2`, which stays as our base.

## History before the 1.0.0 reset
These were interim, look-only builds. `v1.0.0-rc.1` was the first version confirmed in the car (name
`Mazda`, full-screen splash, vendor splash text hidden). `1.0.0` added the version number on the
settings page and a full-colour splash. `1.1.0` added the USB-rescue trigger and the build overlay.
`1.1.1` sent true black (built, never published as a GitHub release). All of this is folded into the
1.0.0 above.

[1.0.0]: https://github.com/ErhunYilman/mazda-carplay-dongle/releases/tag/v1.0.0
[1.0.0-rc.1]: https://github.com/ErhunYilman/mazda-carplay-dongle/releases/tag/v1.0.0-rc.1
