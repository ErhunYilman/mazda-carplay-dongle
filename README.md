# Mazda CarPlay dongle

Our own firmware for a wireless CarPlay dongle (Model Z1, Allwinner V851s, project `ly2807`). It started from the dongle's stock image, which is now **our base** — we don't take vendor updates. The goal is fully custom software with new features, built up from there.

**Now, in 1.0.0:** the dongle is called **Mazda**, has its own full-screen splash, and no longer shows the vendor's text on it.
**Next:** a safe way to develop and recover, our first own program, our own settings page, then new features. See [ROADMAP.md](ROADMAP.md).

![Splash](docs/splash.png)

Ready-to-flash images are under **Releases**. Changes per version are in [CHANGELOG.md](CHANGELOG.md).

## Documentation
- [ROADMAP.md](ROADMAP.md) — the goal, the phases and what is possible
- [docs/recovery.md](docs/recovery.md) — how to get the dongle back if a flash goes wrong
- [docs/testing.md](docs/testing.md) — what can be tested without the car
- [docs/hardware.md](docs/hardware.md) — what we know about this dongle
- [CONTRIBUTING.md](CONTRIBUTING.md) — the rules for changes (people and AI)
- [HANDOFF.md](HANDOFF.md) — full context for the next session

> Keep this repository private. It contains the stock firmware we started from and third-party logos.

## Version numbers
This project uses [Semantic Versioning](https://semver.org/): `MAJOR.MINOR.PATCH`.

| Raise | When | Example |
|---|---|---|
| MAJOR | Phones have to pair again, an existing feature goes away, or the base underneath changes | New device name, replacing a core vendor program |
| MINOR | A new feature, or the dongle behaves differently | Our own settings page |
| PATCH | Only pictures or small fixes | New splash |

The numbers to the right go back to 0. A published version is never changed; a fix gets a new number. Test builds get a suffix, such as `1.1.0-rc.1`.

## Make a new version
Building needs macOS with Python 3, Swift (Xcode command line tools) and `brew install squashfs`.

1. Change something. Today that means `src/design.png` (splash, ideally 2560x960 or the same 8:3 shape; other shapes get black edges), `NAME` in `config.env`, or `src/hook.sh` (runs at startup). To add your own files to the firmware, drop them under `src/overlay/` at the path they should have on the dongle. Commit each change on its own.
2. Raise the number in `VERSION` (for example 1.0.0 becomes 1.0.1) and add an entry to `CHANGELOG.md`.
3. Run `./build.sh`. The image and a preview land in `dist/`.
   Check it with `tools/desk-check.py --image-only`.
4. Join the dongle's Wi-Fi and run `./flash.sh dist/mazda-dongle-v1.0.1.img`.
5. Once it works, commit, tag and publish:
   ```bash
   git add VERSION CHANGELOG.md HANDOFF.md
   git commit -m "Release 1.0.1"
   git tag -a v1.0.1 -m "v1.0.1"
   git push origin main v1.0.1
   gh release create v1.0.1 dist/mazda-dongle-v1.0.1.img dist/mazda-dongle-v1.0.1.img.sha256 --verify-tag --title "1.0.1" --notes "What changed"
   ```

### Every commit updates the handoff
[HANDOFF.md](HANDOFF.md) tells the next person or AI session where things stand. A commit without an update to it is refused. Turn this check on once after cloning:
```bash
git config core.hooksPath .githooks
```

### Commit messages
- Say what the commit does, as an instruction: `Update splash design`, `Change device name`, `Fix flash script timeout`.
- Keep the first line under about 50 characters, with no full stop. Put any explanation in the body, after a blank line.
- One change per commit. Only the version bump is called `Release X.Y.Z`.
- Details of a version belong in `CHANGELOG.md` and the GitHub release, not in the commit title.

## Go back to the original
Join the dongle's Wi-Fi and run `./flash.sh original-firmware/update.img`. Updates only write the `boot` and `customer` partitions, so this works as long as the dongle's web page still loads.

The settings page's updater is now our own **Mazda OTA** (`ota/www/js/cpbox.js`), which reads a local
manifest on the dongle and contacts no outside server, so it cannot pull the vendor's firmware. To
offer real updates later, point `MAZDA_OTA_BASE` in that file at our own server.

## How it works today
| Part | File in the firmware | What we change |
|---|---|---|
| Name | `app/lyLink.sh` | `src/hook.sh` sets `WIFI_NAME`, `BT_NAME` and `PRODUCT_NAME` before the apps start |
| Splash | `app/logo/*.png` | Made from `src/design.png`. The car uses `1024x480.png`, stretched to 1280x480 |
| Dongle text | `app/my.ttf` | Every character is blank, so the name and build number are invisible |
| Version | `ota/www/index.html`, `ota/www/lan/mzbuild.txt` | The settings page and a small text file show our version |
| USB-rescue trigger | `ota/www/cgi-bin/fel.sh` (from `src/overlay/`) | Reboots the dongle into USB rescue mode on request; see [docs/recovery.md](docs/recovery.md) |
| Cloud / updates | `ota/www/js/cpbox.js` (from `src/overlay/`) | Our own **Mazda OTA**, replacing the cloud module the firmware shipped with. Points nowhere outside the dongle. The old cloud upload library and unused translations are removed via `src/remove.txt` |

**Name rule:** use no dash, or a dash followed by exactly 4 hex characters. `lylinkapp` builds a device address from the part after the dash, so `Mazda-CarPlay` would produce an invalid one. `build.sh` refuses unsafe names.

**The internal model code `26041414.2807.2`.** This is ours to change, with one catch: the **stock programs we still run** (`lylinkapp`, `raaservice`, `lyhostapd`, the settings CGI) read the middle part, `2807`, as the dongle's hardware model and branch on it (LEDs, resolutions, CarPlay handling). So while those programs are still in place, `2807` must stay in `app/system.json` or they misbehave. The version **we** show (settings page, releases) is already `1.x`. Once we replace those programs (the roadmap), nothing reads `2807` and the internal number becomes fully ours too. This is a runtime dependency, not anything to do with vendor updates.

**Image format:** `update.img` is a 45-byte MD5 line plus a cpio archive (`sw-description`, `customer`, `kernel`). `customer` is an xz SquashFS of at most 4,366,336 bytes. There is no signature check.

## Check a dongle
On its Wi-Fi:
- `http://192.168.1.101/lan/mzbuild.txt` shows the installed version.
- `http://192.168.1.101/lan/mzreport.txt` is the startup report.

If a Mac is also on a wired `192.168.1.x` network, use `curl --interface en0`. `flash.sh` already does.
