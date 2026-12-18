# Recovery: how to get the dongle back

Read this before flashing anything that is not just a new picture. The goal of "safe
development" is that we always have a tested way back **before** we try something that could
stop the dongle from starting.

## The recovery ladder

From easiest to deepest. Each level rescues the one above it.

### Level 0 — normal
A new version boots, Wi-Fi comes up, the settings page loads. Nothing to recover.

### Level 1 — reflash through the dongle's own page *(works today)*
If the dongle still starts its Wi-Fi and the page at `http://192.168.1.101` loads, flash the
vendor original back:

```bash
./flash.sh original-firmware/update.img
```

This is the path we have used for every version so far. It writes only the `boot` and
`customer` partitions, never the bootloader or the `recovery` partition, so the dongle keeps
the ability to do it again.

**Level 1 fails if** a bad build stops the Wi-Fi or the web server from starting. Then the
page never loads and there is nothing to upload to.

### Level 2 — USB rescue (FEL) *(being set up — phase 2)*
Allwinner chips like this one have a rescue mode built into the chip itself, called **FEL**. In
FEL the chip waits for a computer over USB, below the bootloader, so it can rescue a dongle whose
own software no longer starts. The host tool is [`xfel`](https://github.com/xboot/xfel).

**Tool.** Build xfel once on the Mac (needs `libusb`, already installed):
```bash
git clone --depth 1 https://github.com/xboot/xfel
cd xfel && make && cp xfel /opt/homebrew/bin/
xfel version      # should print AWUSBFEX ... when a dongle is in FEL
```

**Entering FEL on our dongle — not yet confirmed.** We keep the factory bootloader and recovery
partition, so the factory routes should still work. Options, least invasive first, to try with
the owner:
1. **Power-cycle timing / a button**, if the case has one. Connect the dongle to the Mac by USB,
   then watch for it with `xfel version` while powering it on.
2. **Hardware test pads** inside the case (short during power-on). This needs opening the box; we
   would find the pads together.
3. **A software trigger (built in, from 1.1.0, preferred)** — while on the dongle's Wi-Fi, open:
   `http://192.168.1.101/cgi-bin/fel.sh?token=REBOOT-TO-FEL`
   The dongle sets the chip's FEL flag and reboots into FEL after about 3 seconds, so you can drop
   into FEL over Wi-Fi without opening the box. If the flag does not take on this unit, the dongle
   just reboots normally (safe) and we fall back to option 1 or 2. The reboot is warm, so
   Bluetooth may need a power cycle afterwards (known on this radio). To cancel FEL without
   flashing: `xfel write32 0x07090108 0 && xfel reset`, or simply unplug and replug.

**Backup (reads only, safe):** once `xfel version` sees the dongle:
```bash
tools/fel-backup.sh         # full chip -> blobs/factory-flash-<date>.bin, read twice and compared
```
Keep a second copy of that file somewhere safe. It is the only complete way back.

**Restore (writes the whole chip):**
```bash
tools/fel-restore.sh blobs/factory-flash-<date>.bin
```
It checks the backup, asks you to confirm, writes, then reads back and compares.

**Not proven yet:** we have not entered FEL, taken a backup, or tested a restore on this unit.
Until the restore drill has worked once, Level 1 is still our real safety net.

## The rule for safe development
**Do not flash anything that could stop the Wi-Fi or the settings page from starting until
Level 2 works.** A new picture or name is safe at Level 1. Our own program, a changed startup
order, or anything touching Wi-Fi is not — it waits for Level 2.

See [ROADMAP.md](../ROADMAP.md), phase 2.
