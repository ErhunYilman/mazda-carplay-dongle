# Hardware

What we know about this specific dongle. "Confirmed" means read from the device or its
firmware. "Assumed" means likely but not yet checked on our unit.

## The dongle
| | |
|---|---|
| Product | Wireless CarPlay dongle, Model Z1, FCC ID `2A7G5-Z1` |
| SoC | Allwinner **V851s** (Cortex-A7, ARMv7, 32-bit), confirmed |
| Vendor project | `ly2807`, firmware `26041414.2807.2`, confirmed |
| Vendor kernel | Linux 4.9.191, confirmed |
| Wi-Fi / Bluetooth | Realtek **RTL8733BS** (`modules/8733bs.ko`), confirmed |
| Apple MFi chip | Present, reached over I2C (`/dev/i2c-*`), confirmed. CarPlay needs it |
| Storage | Flash behind MTD (`/dev/mtdblock*`, jffs2/ext4 helpers in the vendor scripts). NOR vs NAND and the size are **not** confirmed |
| Config web UI | `http://192.168.1.101` over the dongle's own Wi-Fi |

## Flash partitions
Named in the vendor update manifest and scripts. Offsets and sizes are **not** confirmed for
our unit.

| Partition | What | In the update file? |
|---|---|---|
| `boot` | Kernel | Yes (we replace it, unchanged so far) |
| `customer` | The app partition we change (scripts, pictures, font, web page) | Yes |
| `recovery` | Vendor recovery system | No — never written by an update |
| `UDISK` (`/mnt/UDISK`) | Persistent storage: Bluetooth MAC, pairings, settings | No |

Because `recovery` and the bootloader are never written by an update, a dongle whose web page
still loads can always be reflashed (see [recovery.md](recovery.md), Level 1).

## For building our own programs
Our own code must be built for **32-bit ARM, hard-float, musl libc**. The vendor used GCC 6.4.1
(OpenWrt/Linaro). We have not built or run our own program on the dongle yet.

## A close relative (for reference)
The open-source **CatPlay** project has a port to a sibling dongle (LY2734, also V851s +
RTL8733BS). Its notes on FEL, flash layout and recovery are a useful starting point, but that
unit is a different OEM model, so nothing there is guaranteed to match ours. See
[ROADMAP.md](../ROADMAP.md).
