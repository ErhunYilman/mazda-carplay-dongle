# Roadmap

**Goal:** turn this dongle into our own product, with our own software and new features. We started from the dongle's stock image — it is our base, and we do not take vendor updates. The version line was reset (2026-12-29): **1.0.0 is our own software's first release** — that base plus our name, look, true black, USB-rescue trigger and our own Mazda OTA.

The stock programs get replaced piece by piece, and the dongle has to keep working in the car after every release. One milestone rides on that: once our own code replaces the stock programs, nothing reads the internal model code `2807` any more, so the dongle can report our version (`1.x`) internally too, not just on the settings page. The phases are a proposal. The owner decides the order and the features.

| Phase | What | Done when | Status |
|---|---|---|---|
| 1. Our look | Name, splash, hidden vendor text, version number | 1.0.0 released | Released, car test open |
| 2. Safe development | A tested way back from a bad flash, and a way to look inside the running dongle | USB rescue works end to end (see below), and we can read the dongle's files, logs and free memory | In progress |
| 3. First own program | Build our own program for the dongle and start it next to the vendor's | Our program runs after every restart without affecting CarPlay | Not started |
| 4. Own settings page | Replace the vendor's web page | Our page covers the settings we need, and no longer offers vendor updates | Started: cloud/OTA part is now ours (Mazda OTA), points nowhere outside the dongle |
| 5. New features | The owner's feature list | Set per feature | Waiting for the list |
| 6. Replace vendor parts | Swap out vendor programs where that gives us something | Set per part | Not started |

## Phase 2 in detail (current)
Today our only safety net is reflashing through the dongle's own web page, which needs the Wi-Fi
and that page to still start ([docs/recovery.md](docs/recovery.md), Level 1). That is fine for a
picture, but not for our own software. Phase 2 builds the net below it, with the owner:

1. **USB rescue (FEL).** Find how to put our dongle into the chip's USB rescue mode, confirm the
   `xfel` tool sees it, take a **full backup of the flash chip** (into `blobs/`, see
   [SECURITY.md](SECURITY.md)), then restore it and confirm the dongle still works.
2. **A tested recovery drill.** Deliberately break a test build, recover it with the backup, and
   write down exactly what worked.
3. **A way to look inside.** Extend the startup report, or find a shell, so we can read files,
   logs and free memory and RAM on the running dongle.

Only after step 2 do we flash anything that could stop the Wi-Fi or the settings page.

## Features
Chosen: none yet. The owner will decide.

Ideas to react to, **not agreed**:
- Change the name and splash from the settings page, without flashing.
- Install our own updates from the settings page.
- Choose what happens at startup, such as which phone connects first.

## What we know we can and cannot do
**Possible today**
- Our startup script runs on every start, and the vendor's programs are started from it. So we can add our own programs, or start something else instead.
- We can replace anything in the app partition, including the settings page. The update file also contains the kernel.

**Limits**
- **Space:** the old cloud upload library (`aliyun-oss-sdk.min.js`, 536 KB) and unused translations are now removed (Mazda OTA cleanup), freeing ~553 KB in the app partition, which previously had ~4 KB spare. Removing Android Auto (the `raaservice`/`mtpservice`/`btapp` programs) would free more, but that is the owner's choice and carries more risk — it waits for the phase-2 recovery net.
- **System partition:** it is not in the update file, so we work around it for now. The update file names its target partitions, so writing others may be possible. Do not try that before phase 2 is done.
- **CarPlay itself:** Apple's protocol needs the authentication chip in the dongle and the vendor's closed libraries (`libwcarplay_new.so`, `libiap_new.so`, `rcpservice`). Writing our own version would be a very large job, so plan to keep these until last, possibly for good.

**Not known yet**
- Free memory, free space on `/mnt/UDISK`, and how fast the processor is in practice.
- Whether a dongle that no longer starts Wi-Fi can be recovered over USB.
- What `rcpservice` does exactly.
- The flash type and size, and the exact FEL procedure for our unit.

## Worth watching: CatPlay
[CatPlay](https://github.com/catplay-labs/catplay) is an open-source CarPlay stack (a full rewrite,
no vendor SDK) with a community [port to a sibling dongle](https://github.com/xulu1998/catplay-v851s)
(LY2734, also Allwinner V851s + RTL8733BS) and a Mazda 3 listed as working. That is a different OEM
model, so nothing is guaranteed to fit ours, but it is the most relevant reference for where this
project could go: eventually our own system instead of the vendor's. Their recovery and FEL notes are
a good starting point for phase 2. This is a direction to consider, not a decision.
