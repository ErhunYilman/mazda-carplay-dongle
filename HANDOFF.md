# AI handoff

Read this first. It holds what you need to continue without the earlier conversations.
**Every commit must update this file** (see "Rules"). Keep it true and short: correct or remove old statements instead of only adding new ones.

## Goal
Build our own custom software for this dongle, with new features, and replace the vendor's parts step by step. The version line was reset at the owner's request (2026-12-29): **1.0.0 is now our own software's first release** — the whole current state (name, splash, hidden vendor text, true black, USB-rescue trigger, and our own Mazda OTA), built on the vendor's stock image as our base. The phases, ideas and open questions are in `ROADMAP.md`.

## Current state
_Last updated: 2026-12-29_

- **Installed on the dongle:** the old 1.1.0, confirmed over Wi-Fi 2026-12-19 (version file, settings page, and the rescue endpoint `fel.sh` all respond). Our new 1.0.0 has not been built into an image or flashed yet.
- **Version reset to 1.0.0 (owner's choice, 2026-12-29):** this cleanup is our software's 1.0.0. The old GitHub releases `v1.0.0` and `v1.1.0` are to be **deleted** and 1.0.0 re-cut from the current state (overrides rule 5, by the owner's explicit decision). `VERSION` is `1.0.0`. The owner runs the delete + publish commands (GitHub blocks releases from our session); the earlier `v1.0.0-rc.1` prerelease is left as is, and the unpublished `1.1.1` image in project files is superseded.
- **Phase:** 1 released. Phase 2 (safe development) in progress. Phase 4 (own settings page) started: the cloud/OTA part is now ours — see next line.
- **Mazda OTA (our cloud part):** the cloud module the firmware shipped with is replaced by our own `src/overlay/ota/www/js/cpbox.js`. It points nowhere outside the dongle (reads a local manifest `lan/mzota.json`), the problem-report form no longer uploads anything, and the old cloud upload library plus unused translations are removed via `src/remove.txt` (~553 KB freed). Written, **not flashed**, and not built into an image here (build needs macOS). The vendor CarPlay/Android-Auto programs are untouched.
- **Features:** the owner wants new ones but has not chosen them yet.
- **Confirmed in the car (1.0.0-rc.1):** name `Mazda`, splash shows, the dongle's own text is hidden.

### Not confirmed yet
- 1.1.1 on the dongle: that `mzreport.txt` says `true black: applied` (the dongle's own `dd` and `wc` are untested), and that black looks black on the car's screen.
- The 1.0.0 splash on the car's screen.
- That CarPlay Simulator on a Mac cannot use the dongle. Read from the programs, not tried by cable.
- That CarPlay connects. The owner has not reported on this for either version.
- Bluetooth address: `id=host` gave `"bt": null` after flashing 1.0.0. The same happened after an earlier flash and it came back later. `btapp` was running as `-NMazda`.

### Next step
1. Ask the owner how 1.0.0 did in the car.
2. Phase 2: trigger FEL with `http://192.168.1.101/cgi-bin/fel.sh?token=REBOOT-TO-FEL` (1.1.0 is
   installed and the endpoint responds, but FEL has NOT been exercised yet), connect by USB, run
   `tools/fel-backup.sh`, then do a restore drill. `xfel` is built at `/opt/homebrew/bin/xfel`.
   Only after the drill works, flash anything riskier (e.g. changing the internal `2807`).
3. Ask which features the owner wants first, and add them to `ROADMAP.md`.

## What this is
The owner's own wireless CarPlay dongle (Model Z1, Allwinner V851s, Tina Linux, project `ly2807`), used in a Mazda. We started from the dongle's stock image — it is **our base now, and we do not take vendor updates**. The build unpacks that base, adds or changes files, packs it again and uploads it through the dongle's update page.

So far we changed a script, pictures, a font and a web page, and added our own (the rescue trigger). The stock **programs** are still in place; replacing them with our own is the plan. One thing waits on that: the internal model code `2807` in `app/system.json` stays only because those stock programs read it as the hardware model (see README). It becomes fully ours once we replace them.

`README.md` covers building, flashing, restoring and version numbers. Do not repeat that here.

| File | Purpose |
|---|---|
| `ROADMAP.md` | Goal, phases, features, what is possible and what is unknown |
| `docs/recovery.md` | How to recover the dongle; the rule for what is safe to flash |
| `docs/testing.md` | What can be tested without the car, and why a Mac cannot be the car's screen |
| `docs/hardware.md` | What we know about this dongle (confirmed vs assumed) |
| `CONTRIBUTING.md`, `SECURITY.md` | The rules, and privacy for this private repo |
| `.github/`, `.githooks/` | Issue/PR templates, CI checks, the commit check |
| `blobs/` | Per-device files like a flash backup; not in git |
| `VERSION`, `config.env` | Version number and device name |
| `src/hook.sh` | Added to `app/lyLink.sh`: sets the name, writes a startup report |
| `src/black.sh` | Added to `app/lyLink.sh`: makes black true black on the dongle's own screens |
| `src/design.png` | Splash source |
| `src/overlay/` | Extra files added to the firmware at their served path (e.g. `ota/www/cgi-bin/fel.sh`, our `ota/www/js/cpbox.js` = Mazda OTA, `ota/www/lan/mzota.json`) |
| `src/remove.txt` | Vendor files dropped from our build (served paths); read by `build.sh` and `desk-check.py` |
| `build.sh`, `flash.sh`, `tools/` | Build, upload, and helpers (unpack/resize/pack); `tools/fel-backup.sh` and `tools/fel-restore.sh` for USB rescue; `tools/desk-check.py` checks an image and the dongle without the car |
| `original-firmware/update.img` | Our firmware base (the stock image we started from); also the deepest restore. Never delete it |
| `dist/` | Build output, not in Git. Released images are on GitHub |

## Rules
1. **Every commit updates `HANDOFF.md`**: "Current state" when it changed, and always a line in "Commit log". `.githooks/pre-commit` refuses the commit otherwise. Turn the check on once per clone with `git config core.hooksPath .githooks`. Never bypass it with `--no-verify`.
2. **Ask before flashing**, and flash only an image that was built and compared with the previous one. The owner has to unplug and replug the dongle afterwards.
3. **Do not change `appver` in `app/system.json` while the stock programs run.** They read the hardware model from its middle part (`2807`); it becomes ours to change once we replace them. Not an update concern — see README.
4. **Keep the repository private.** It holds vendor firmware and third-party logos. Never commit serial numbers, MAC addresses or passwords.
5. Never change a published release. Publish a new version instead.
6. Short commit titles that say what the commit does (`Update splash design`, `Release 1.0.1`), one change per commit. The owner dislikes feature lists in titles.
7. Explain things to the owner in plain language.
8. Keep CarPlay working after every release. Add our own parts next to the vendor's first, and replace them only when ours works.

## How the dongle works
Confirmed from the dongle's own report, or by reading the programs:
- **Boot:** `/etc/profile` sets `PRODUCT_NAME`, `BT_NAME` and `WIFI_NAME` to the stored name plus an id (`AIBox-BT-2D14`). `/sbin/ly_boot.sh` then copies our `app/lyLink.sh` to `/tmp` and runs it, and that starts everything else. The system partition is not in the update file, so for now we work around it (see `ROADMAP.md`).
- **Name:** the hotspot, Bluetooth, the settings page and CarPlay all take it from those three variables, so they must match.
- **Name format:** `lylinkapp` builds a device address from the 4 characters after the last dash. Without a dash it uses a valid built-in address. A dash followed by anything other than 4 hex characters gives an invalid address.
- **Splash:** the dongle picks a file by screen shape and scales it. This car uses `1024x480.png`, stretched to 1280x480, so `tools/fit.swift` squeezes the design to compensate.
- **Black level:** `liblyx264.so` (unpacked from `app/lylink` to `/tmp/app` at each start) turns the splash and menus into video. It labels them full range but converts with limited-range numbers, so black goes out as 16. `src/black.sh` corrects the numbers in the unpacked copy: one byte at 0x1d6d0 (the +16) and nine words at 0x1e078 (BT.601 coefficients, 8.24 fixed point; the fourth word is not a coefficient and stays the same). It changes the numbers rather than the label, because then black is black whether or not a screen obeys the label. From reading the programs, the phone's CarPlay picture does not go through this library.
- **Text on the splash:** name and build number are drawn with `app/my.ttf`. All its characters are blank, which hides any other text drawn with it too. `color` in `system.json` has no effect in the program we could check.
- **Settings page:** served from `/tmp/ota/www`, where files from our `ota/www/lan/` also appear. That is how the version file and startup report can be read.
- **Own programs:** they must be built for 32-bit ARM (hard float) with the musl C library. The vendor used GCC 6.4.1 from OpenWrt/Linaro. We have not built one yet.
- **Authentication chip:** the programs talk to Apple's authentication chip over I2C (`/dev/i2c-*`). CarPlay needs it.
- **Main CarPlay program:** `rcpservice` sits in the packed file `app/lylink`. It can be unpacked off the dongle by running the vendor's `lypack d app/lylink OUTDIR` in ARM emulation (`qemu-arm-static` with Alpine's armv7 musl, zlib and libstdc++). So far we read only its USB and splash code; the rest is inferred from `raaservice`.
- **USB:** to the car the dongle is an iPhone (`iphone_*` gadget drivers), then it switches to USB host on the car's request.
- **Splash video:** made fresh from the image at each start by `liblyx264.so`, which also runs off the dongle, so the real splash can be seen without the car (`docs/testing.md`). Black is sent as true black since 1.1.1.

## Limits and pitfalls
- **Recovery:** if the dongle's Wi-Fi page loads, the original can be flashed back. If it does not load, we have no tested way back. Anything that can stop Wi-Fi or the startup script from working is therefore risky until phase 2 is done.
- **No shell:** we have no login or live view of the dongle. The startup report (`src/hook.sh`) is the only way to look inside.
- **Space:** the `customer` part may be at most 4,366,336 bytes. The Mazda OTA cleanup freed ~553 KB (the old look-only build left only ~4 KB spare). A busier splash needs fewer colours (`COLOURS` in `tools/topng.py`). `tools/pack.py` stops if it is too big.
- **Memory:** the logos are copied to RAM at startup, so keep the PNGs compressed.
- **Network:** the owner's wired network also uses `192.168.1.x`. Always use `curl --interface en0`. The Mac tends to hop back to the home Wi-Fi.
- **`update` in `id=host`:** 0 is idle, 1 and 2 are busy, 3 means ready for a replug. At 3 the dongle is waiting in recovery mode, with white LEDs.
- **"Online Update"** on the settings page is now our Mazda OTA; it reads a local manifest and points nowhere outside the dongle, so it can no longer pull the vendor's version. (The vendor's version did exactly that.)
- `id=logcat` output is encrypted and of no use.
- **Recovery today** is only the web-UI reflash (`docs/recovery.md`, Level 1). The deeper USB
  rescue is not set up yet, so a flash that kills the Wi-Fi would currently be unrecoverable
  without it. This is the phase 2 job.

## What did not work
- Five test builds (v1 to v5) tried to rename the dongle by editing `/mnt/UDISK/cf.db`. That file does not exist on this dongle, and the name was never stored there.
- Their test markers were only written if that file existed, so "the script never runs" was a wrong conclusion. Lesson: markers must not depend on the thing being tested.
- An older handoff and notes outside this repository still contain those mistakes. This file replaces them.

## Commit log
Newest first, one line per commit: date, title, and anything the next session should know.
- 2026-12-29: **Release 1.0.0.** Removed vendor branding from everything we control, then reset the version line to 1.0.0 as our own software's first release (owner's choice). De-branded: cpbox.js comments, our docs, and the USB MTP product/serial strings in `app/mtpservice.conf` (`smartlinkBox`/`LY…` → `Mazda`). **Kept (load-bearing):** `2807`/`ly2807` model code, the `ly*` program/file names the unseen rootfs calls by path, and driver names (`8733bs`, `rtl8723fs`) — renaming breaks boot/CarPlay. **Kept (legal):** third-party open-source notices (e.g. WeUI). **Deferred (flash-risk):** the vendor brand + dead cloud key/addresses still inside the compiled binaries (`index.cgi`, `mdnsd`, `raaservice`, `lylinkapp`) — invisible to a user; editing `index.cgi` risks our flash/read lifeline, so it waits for our own page (phase 4) / the phase-2 recovery net. `VERSION`, `CHANGELOG`, docs updated; milestone "1.0.0" created and PR attached. Not built/flashed. Owner deletes the old `v1.0.0`/`v1.1.0` GitHub releases and re-cuts 1.0.0 (our session can't publish/delete releases). Same branch/PR as the Mazda OTA cleanup below.
- 2026-12-29: **Replace the vendor cloud with our own Mazda OTA.** `src/overlay/ota/www/js/cpbox.js` + `lan/mzota.json`, `src/remove.txt` drops the old cloud SDK and unused translations, build.sh drops the SDK `<script>` and rebrands the footer, desk-check honours `remove.txt`. Points nowhere outside the dongle; problem-report upload gone; ~553 KB freed. Verified the patch/removal logic against the unpacked vendor tree and that cpbox.js parses; NOT built into an image (needs macOS) and NOT flashed. The CarPlay/Android-Auto programs are untouched. The vendor access key still sits, unused, inside the `index.cgi` binary — removing it means editing that binary (our flash+read lifeline), deferred. Version number/milestone for this "1.0 of our software" is an open question with the owner (v1.0.0 and v1.1.0 are already published, so it can't simply reuse 1.0.0).
- 2026-12-29: **Send true black (1.1.1).** `src/black.sh`, applied at startup; stock files unchanged. Checked by running the vendor's splash code off the dongle: black 16 before, 0 after. When doing that, set `PRODUCT_NAME`, or the code stops before stretching the splash. Released as 1.1.1, not confirmed on the dongle.
- 2026-12-29: **Correct the splash findings.** The splash is not served from an old copy: that code is dead in this firmware. The real splash video can be made off the dongle. No firmware change.
- 2026-12-29: **Add desk check for testing without the car.** `tools/desk-check.py` and `docs/testing.md`. Passes on the released 1.1.0 image; the dongle part was only tried against a fake dongle. No firmware change.
- 2026-12-19: **Release 1.1.0.** Flashed and confirmed over Wi-Fi (version + rescue endpoint live); published as Latest on GitHub. The FEL trigger itself has not been exercised yet.
- 2026-12-19: **Reframe as our firmware.** Docs say the stock image is our base and we take no vendor updates; the internal `2807` stays only while the stock programs read it, and becomes ours once we replace them. USB rescue kept as the safety net for that work. No firmware change.
- 2026-12-18: **Add USB-rescue trigger (1.1.0).** `src/overlay/ota/www/cgi-bin/fel.sh` reboots to FEL over Wi-Fi; `build.sh` now copies `src/overlay/`. Built, not flashed; FEL flag method not yet confirmed on our unit.
- 2026-12-18: **Add USB-rescue scripts.** `tools/fel-backup.sh` / `fel-restore.sh` (xfel), recovery.md Level 2 now concrete. Not yet run on the dongle: needs xfel built and the dongle in FEL. No firmware change.
- 2026-12-18: **Fix CI shell check.** It used `sh` (dash on CI) on bash scripts; now uses each script's shebang.
- 2026-12-18: **Start safe development (phase 2).** Added recovery and hardware docs, contributing/security notes, issue/PR templates, CI checks and a `blobs/` backup slot. Researched comparable projects (notably CatPlay and its V851s port). No firmware change.
- 2026-12-18: **Set direction to custom software.** New `ROADMAP.md`; all instructions now aim at own software and features. No firmware change.
- 2026-12-18: **Require handoff update in every commit.** Added this file, the commit check and the AI instructions. No firmware change.
- 2026-12-18: **Release 1.0.0.** Flashed and read back over Wi-Fi.
- 2026-12-18: **Adopt semantic versioning.** Settings page shows our version. The old "v6" became `1.0.0-rc.1`.
- 2026-12-18: **Update splash design.** Full-colour design, 256 colours for the car's size.
- 2026-12-18: **Initial commit.** The version first confirmed in the car.
