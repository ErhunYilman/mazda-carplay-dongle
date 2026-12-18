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

### Level 2 — USB rescue (FEL) *(not set up yet — this is the phase 2 job)*
Allwinner chips like this one have a rescue mode built into the chip itself, called **FEL**.
In FEL the chip waits for a computer over USB, below the bootloader, so it can rescue a dongle
whose own software no longer starts. The host tool is [`xfel`](https://github.com/xboot/xfel).

We have **not** confirmed any of this on our dongle yet. Before we rely on it we must, with the
owner:
1. Find how to enter FEL on our unit (a button or test pads inside, or a software trigger).
2. Confirm `xfel` sees it.
3. Take a **full backup of the flash chip** and keep it safe (the only true way back, because it
   includes the parts the vendor update file never touches).
4. Restore that backup and confirm the dongle still works.

Until all four are done, treat Level 1 as our only safety net.

## The rule for safe development
**Do not flash anything that could stop the Wi-Fi or the settings page from starting until
Level 2 works.** A new picture or name is safe at Level 1. Our own program, a changed startup
order, or anything touching Wi-Fi is not — it waits for Level 2.

See [ROADMAP.md](../ROADMAP.md), phase 2.
