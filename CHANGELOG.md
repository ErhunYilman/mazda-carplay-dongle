# Changelog

What changed in each firmware version. Plans are in [ROADMAP.md](ROADMAP.md).

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions follow [Semantic Versioning](https://semver.org/).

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
