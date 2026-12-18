# Roadmap

**Goal:** turn this dongle into our own product, with our own software and new features. 1.0.0 is the starting point: the vendor's software with our name and look.

The vendor's software gets replaced piece by piece, and the dongle has to keep working in the car after every release. The phases are a proposal. The owner decides the order and the features.

| Phase | What | Done when | Status |
|---|---|---|---|
| 1. Our look | Name, splash, hidden vendor text, version number | 1.0.0 released | Released, car test open |
| 2. Safe development | A tested way back from a bad flash, and a way to look inside the running dongle | We can recover a dongle that no longer starts Wi-Fi, and read its files, logs and memory use | Not started |
| 3. First own program | Build our own program for the dongle and start it next to the vendor's | Our program runs after every restart without affecting CarPlay | Not started |
| 4. Own settings page | Replace the vendor's web page | Our page covers the settings we need, and no longer offers vendor updates | Not started |
| 5. New features | The owner's feature list | Set per feature | Waiting for the list |
| 6. Replace vendor parts | Swap out vendor programs where that gives us something | Set per part | Not started |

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
- **Space:** the app partition is full, with 4 KB left. The vendor page's upload library (`aliyun-oss-sdk.min.js`, 536 KB unpacked) can go once we have our own page. Removing Android Auto would free more, but that is the owner's choice.
- **System partition:** it is not in the update file, so we work around it for now. The update file names its target partitions, so writing others may be possible. Do not try that before phase 2 is done.
- **CarPlay itself:** Apple's protocol needs the authentication chip in the dongle and the vendor's closed libraries (`libwcarplay_new.so`, `libiap_new.so`, `rcpservice`). Writing our own version would be a very large job, so plan to keep these until last, possibly for good.

**Not known yet**
- Free memory, free space on `/mnt/UDISK`, and how fast the processor is in practice.
- Whether a dongle that no longer starts Wi-Fi can be recovered over USB.
- What `rcpservice` does exactly.
