# Building the car side ourselves

Can we build our own "car" so the dongle has something to talk to at the desk, instead of
driving to the Mazda? This is what the dongle actually needs from a car, read from the firmware,
and what each option would cost.

## What the dongle expects from a car

Read from the unpacked CarPlay programs (`rcpservice`, `librcarplay.so`, `libriap2.so`,
unpacked with the vendor's `lypack` under ARM emulation). The dongle was also run far enough under
emulation to confirm this is the live path, not dead code.

1. **The dongle pretends to be an iPhone.** It builds a USB gadget with Apple's IDs
   (`idVendor 0x05AC`, `idProduct 0x12A8`, product string `iPhone`) and waits.
2. **The car must swap USB roles.** When the car sends Apple's role-switch request, the dongle
   runs `switchToHost`: it becomes the USB host and the car becomes a USB device, exposing an
   iAP2 control interface and a CDC-NCM network interface. A normal PC or a normal USB port will
   not do this swap, which is why a plain Mac or a plain Raspberry Pi cannot stand in for the car.
3. **The car must prove it has a genuine Apple chip.** Over iAP2 the dongle asks the car for its
   Apple authentication certificate and sends a challenge; the car has to sign it. The firmware
   calls this "Authentication HU success" (`libriap2.so`, `devAuthHandleMsg`). **The dongle is the
   verifier here** — it does not need any Apple secret of its own, but the thing on the other end
   does. A fake car with no real Apple authentication coprocessor is rejected at this step.
4. **Then the real CarPlay session.** A network comes up over NCM, the car is found over mDNS
   (`_airplay._tcp`), and the dongle opens an AirPlay/RTSP session with pairing, an encrypted
   channel, H.264 screen frames and two-way audio. The dongle *receives* that video and audio from
   the phone over its own Wi-Fi and forwards it to the car.

So "the car side" is, in full, a **CarPlay head unit**: USB role-switch, a genuine Apple MFi
authentication chip, and a complete AirPlay receiver stack. That is a large hardware + software
project, and the authentication chip is the part that cannot be faked in software.

## Options, cheapest effort first

| Option | What it tests | Hardware | Effort | Verdict |
|---|---|---|---|---|
| Splash rendered off the dongle | The splash picture only | none | done | Already have it |
| Apple CarPlay Simulator + iPhone | The CarPlay UI at the car's shape | none (have it) | done | Already working; does **not** use the dongle |
| Aftermarket **wired** CarPlay stereo on a bench 12 V supply | The dongle's whole USB path, for real | ~$60–150 stereo + 12 V supply | plug in | **Cheapest way to really test the dongle** |
| Build our own car (SBC + Apple auth chip + open receiver) | The dongle's whole USB path | ~$60–100, **+ a real Apple MFi chip (hard to buy)** | weeks | Not worth it as a test shortcut |
| Firmware "tap": dongle streams the phone's CarPlay video over its own Wi-Fi to the Mac | Real CarPlay video through the dongle, no car | none | moderate | Promising, but needs a firmware change — hold until recovery exists |

### Why not build the car
It would mean adapting an open-source CarPlay receiver (LIVI, AllPlay, carplayd and similar all
implement the head-unit side with an Apple chip over I²C) to also do the role-switch the dongle
wants, and sourcing a genuine Apple authentication coprocessor, which is sold only through Apple's
MFi program and is the real blocker. Those projects also mostly target talking to a real iPhone,
not to a Carlinkit-style dongle, so nothing is guaranteed to line up. For the goal of *seeing the
dongle work without the car*, a cheap wired-CarPlay stereo does the same job in an afternoon.

### The firmware "tap" idea
Because we own the firmware and the dongle already receives the phone's CarPlay video, we could add
our own code that copies that video out over the dongle's Wi-Fi to a viewer on the Mac. That would
show real CarPlay through the dongle with no extra hardware. It needs a firmware change on a device
that currently has **no tested way back** if a flash kills the Wi-Fi, so it belongs after the
phase 2 USB-rescue drill, not before.

## Bottom line
Yes, we *could* build the car side, but it is a full CarPlay head unit with a genuine Apple chip —
far more work than the testing problem deserves. For testing the dongle without the Mazda, a cheap
**wired** CarPlay stereo on the bench is the practical answer. The slick no-hardware route (stream
the dongle's own output to the Mac) is a firmware feature to build once we have a safety net.
