# AI handoff

Read this first. It holds what you need to continue without the earlier conversations.
**Every commit must update this file** (see "Rules"). Keep it true and short: correct or remove old statements instead of only adding new ones.

## Current state
_Last updated: 2026-12-18_

- **Installed on the dongle:** 1.0.0, read back over Wi-Fi on 2026-12-18.
- **Latest release:** 1.0.0. Work happens on `main`.
- **Confirmed in the car (1.0.0-rc.1):** name `Mazda`, splash shows, the dongle's own text is hidden.

### Not confirmed yet
- The 1.0.0 splash on the car's screen.
- That CarPlay connects. The owner has not reported on this for either version.
- Bluetooth address: `id=host` gave `"bt": null` after flashing 1.0.0. The same happened after an earlier flash and it came back later. `btapp` was running as `-NMazda`.

### Next step
Ask the owner how 1.0.0 did in the car. No other work is planned.

## What this is
Custom firmware for the owner's wireless CarPlay dongle (Model Z1, Allwinner V851s, Tina Linux, project `ly2807`), used in a Mazda with a 1280x480 screen. We modify the vendor's update file and upload it through the dongle's own update page. The vendor's programs are never changed, only scripts, pictures, a font and a web page.

`README.md` covers building, flashing, restoring and version numbers. Do not repeat that here.

| File | Purpose |
|---|---|
| `VERSION`, `config.env` | Version number and device name |
| `src/hook.sh` | Added to `app/lyLink.sh`: sets the name, writes a startup report |
| `src/design.png` | Splash source |
| `build.sh`, `flash.sh`, `tools/` | Build, upload, and helpers for unpacking, resizing and packing |
| `original-firmware/update.img` | Vendor original, the only way back. Never change or delete it |
| `dist/` | Build output, not in Git. Released images are on GitHub |

## Rules
1. **Every commit updates `HANDOFF.md`**: "Current state" when it changed, and always a line in "Commit log". `.githooks/pre-commit` refuses the commit otherwise. Turn the check on once per clone with `git config core.hooksPath .githooks`. Never bypass it with `--no-verify`.
2. **Ask before flashing**, and flash only an image that was built and compared with the previous one. The owner has to unplug and replug the dongle afterwards.
3. **Do not change `appver` in `app/system.json`.** The programs read the hardware model from its middle part (`26041414.2807.2`).
4. **Keep the repository private.** It holds vendor firmware and third-party logos. Never commit serial numbers, MAC addresses or passwords.
5. Never change a published release. Publish a new version instead.
6. Short commit titles that say what the commit does (`Update splash design`, `Release 1.0.1`), one change per commit. The owner dislikes feature lists in titles.
7. Explain things to the owner in plain language.

## How the dongle works
Confirmed from the dongle's own report, or by reading the programs:
- **Boot:** `/etc/profile` sets `PRODUCT_NAME`, `BT_NAME` and `WIFI_NAME` to the stored name plus an id (`AIBox-BT-2D14`). `/sbin/ly_boot.sh` then copies our `app/lyLink.sh` to `/tmp` and runs it, and that starts everything else. The system partition is not in the update file, so we cannot change it.
- **Name:** the hotspot, Bluetooth, the settings page and CarPlay all take it from those three variables, so they must match.
- **Name format:** `lylinkapp` builds a device address from the 4 characters after the last dash. Without a dash it uses a valid built-in address. A dash followed by anything other than 4 hex characters gives an invalid address.
- **Splash:** the dongle picks a file by screen shape and scales it. This car uses `1024x480.png`, stretched to 1280x480, so `tools/fit.swift` squeezes the design to compensate.
- **Text on the splash:** name and build number are drawn with `app/my.ttf`. All its characters are blank, which hides any other text drawn with it too. `color` in `system.json` has no effect in the program we could check.
- **Settings page:** served from `/tmp/ota/www`, where files from our `ota/www/lan/` also appear. That is how the version file and startup report can be read.
- **Main CarPlay program:** `rcpservice` sits in the packed file `app/lylink`. We have not looked inside. What we say about it is inferred from `raaservice`, the Android Auto program.

## Limits and pitfalls
- **Space:** the `customer` part may be at most 4,366,336 bytes. 1.0.0 leaves 4,096. A busier splash needs fewer colours (`COLOURS` in `tools/topng.py`). `tools/pack.py` stops if it is too big.
- **Memory:** the logos are copied to RAM at startup, so keep the PNGs compressed.
- **Network:** the owner's wired network also uses `192.168.1.x`. Always use `curl --interface en0`. The Mac tends to hop back to the home Wi-Fi.
- **`update` in `id=host`:** 0 is idle, 1 and 2 are busy, 3 means ready for a replug. At 3 the dongle is waiting in recovery mode, with white LEDs.
- **"Online Update"** on the settings page installs the vendor's version over ours.
- `id=logcat` output is encrypted and of no use.

## What did not work
- Five test builds (v1 to v5) tried to rename the dongle by editing `/mnt/UDISK/cf.db`. That file does not exist on this dongle, and the name was never stored there.
- Their test markers were only written if that file existed, so "the script never runs" was a wrong conclusion. Lesson: markers must not depend on the thing being tested.
- An older handoff and notes outside this repository still contain those mistakes. This file replaces them.

## Commit log
Newest first, one line per commit: date, title, and anything the next session should know.
- 2026-12-18: **Require handoff update in every commit.** Added this file, the commit check and the AI instructions. No firmware change.
- 2026-12-18: **Release 1.0.0.** Flashed and read back over Wi-Fi.
- 2026-12-18: **Adopt semantic versioning.** Settings page shows our version. The old "v6" became `1.0.0-rc.1`.
- 2026-12-18: **Update splash design.** Full-colour design, 256 colours for the car's size.
- 2026-12-18: **Initial commit.** The version first confirmed in the car.
