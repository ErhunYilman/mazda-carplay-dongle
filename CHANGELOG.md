# Changelog

What changed in each firmware version. Plans are in [ROADMAP.md](ROADMAP.md).

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]
Our own software: the cloud part is now ours and points nowhere outside the dongle.
### Changed
- Replaced the vendor's Alibaba Cloud module with our own **Mazda OTA** (`js/cpbox.js`). The update
  check now reads a local manifest on the dongle (`lan/mzota.json`), so it contacts no outside
  server and reports "up to date" until we point it at our own. The settings page's problem-report
  form no longer uploads device logs or anything you type to the vendor's cloud.
### Removed
- The Alibaba Cloud OSS SDK (`js/aliyun-oss-sdk.min.js`, ~536 KB) — only the vendor's cloud upload
  used it.
- Settings-page translations we don't ship (kept: English and Simplified Chinese).
- Together this frees ~553 KB in the app partition, which previously had ~4 KB spare.

_Not flashed. The vendor CarPlay/Android-Auto programs are untouched. The access key still sits,
unused, inside the settings-page binary `index.cgi`; removing it means editing that binary and is
deferred (see HANDOFF)._

## [1.1.1] - 2026-12-29
### Fixed
- Black on the dongle's own screens (splash and menus) is now sent as true black. It was sent as
  brightness 16 of 255, which can show as dark grey. The picture from the phone should not change.

## [1.1.0] - 2026-12-18
### Added
- USB-rescue trigger: `http://192.168.1.101/cgi-bin/fel.sh?token=REBOOT-TO-FEL` reboots the dongle
  into the chip's FEL rescue mode over Wi-Fi, so a full flash backup can be taken without opening
  the case. See [docs/recovery.md](docs/recovery.md).
- Build overlay: files under `src/overlay/` are added to the firmware at their served path.

## [1.0.0] - 2026-12-18
### Added
- The dongle's settings page shows this project's version number.

### Changed
- New full-colour splash design.
- Version numbers now have three parts. The earlier "v6" became `1.0.0-rc.1`.

## [1.0.0-rc.1] - 2026-12-18
Built and installed under the name "v6". First version that worked in the car.
### Added
- Wi-Fi and Bluetooth name `Mazda`.
- Full-screen splash.

### Removed
- The dongle's name and build number on top of the splash.

Based on vendor firmware 26041414.2807.2.

[1.1.1]: https://github.com/ErhunYilman/mazda-carplay-dongle/releases/tag/v1.1.1
[1.1.0]: https://github.com/ErhunYilman/mazda-carplay-dongle/releases/tag/v1.1.0
[1.0.0]: https://github.com/ErhunYilman/mazda-carplay-dongle/releases/tag/v1.0.0
[1.0.0-rc.1]: https://github.com/ErhunYilman/mazda-carplay-dongle/releases/tag/v1.0.0-rc.1
