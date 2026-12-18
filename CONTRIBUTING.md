# Contributing

For anyone working on this project, people and AI tools alike. The full context is in
[HANDOFF.md](HANDOFF.md); this is the short list.

## Set up once per clone
```bash
git config core.hooksPath .githooks
```
This turns on the check that every commit updates `HANDOFF.md`.

## Rules
1. **Every commit updates [HANDOFF.md](HANDOFF.md)**: fix "Current state" if it changed, and add
   a line to "Commit log". The commit is refused otherwise. Never use `--no-verify`.
2. **Ask the owner before flashing the dongle.** Flash only an image that was built and compared
   with the previous one.
3. **Keep CarPlay working after every release.** Add our own parts next to the vendor's first;
   replace a vendor part only once ours works.
4. **Don't flash anything that could stop the Wi-Fi or settings page until USB rescue works.**
   See [docs/recovery.md](docs/recovery.md).
5. **Never change `appver` in `app/system.json`.** The vendor programs read the hardware model
   from it.
6. **Keep this repository private.** It holds vendor firmware and third-party logos. Never commit
   serial numbers, MAC addresses or passwords.
7. One change per commit. Short commit titles that say what the commit does (`Update splash
   design`, `Release 1.0.1`). Details go in `CHANGELOG.md` and the release.

## Versions
Semantic Versioning (`MAJOR.MINOR.PATCH`). See the table in [README.md](README.md).
