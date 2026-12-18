# blobs/ — files from your own dongle, never committed

Only this README is tracked. Everything else here is ignored by git, because it is specific to
one physical dongle and some of it is sensitive (device identity).

Put here, when phase 2 (USB rescue) is set up:

| File | What | Why |
|---|---|---|
| `factory-flash.bin` | A full backup of this dongle's flash chip, taken over USB (FEL) before anything risky is written | The only complete way back. It includes the parts the vendor update file never touches. Keep a second copy somewhere safe |

See [../docs/recovery.md](../docs/recovery.md).
