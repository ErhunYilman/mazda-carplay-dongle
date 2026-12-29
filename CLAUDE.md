# Project instructions

The goal is our own custom software and new features on this dongle, not just a changed name and picture. The version line was reset (2026-12-29): 1.0.0 is our own software's first release — see HANDOFF.md.

@HANDOFF.md
@ROADMAP.md

## Required
- Before your first commit in a clone, run `git config core.hooksPath .githooks`. It turns on the check below.
- **Every commit must update `HANDOFF.md`.** Update "Current state" when it changed, always add a line to "Commit log", and correct anything the commit made untrue. Stage it together with the change.
- If the check refuses a commit, update the handoff. Never use `--no-verify`, and never weaken or remove the check unless the owner asks for that.
- **Ask before flashing the dongle.**
- Update `ROADMAP.md` when a phase moves or the owner chooses a feature. Ideas stay marked as ideas until the owner agrees.

## How to work on new features
- Build on what is confirmed. Mark guesses as guesses, and test them in a way that cannot give a false result.
- Keep CarPlay working after every release. Add our own parts next to the vendor's first, and replace them only when ours works.
- A failure in our own program must never stop the dongle from starting: run it in the background and after the vendor's startup.
- Check the size and memory cost of anything new. Space on the dongle is very tight.
- Follow the other rules in `HANDOFF.md`.
