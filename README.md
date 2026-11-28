# FreeCAS Base

The FreeDOS-based base operating system for **FreeCAS** (Free Compute
Architectural System).

This repository is the **OS layer**: FreeDOS 1.4, the boot configuration, and a
reproducible image builder. It is licensed **GPLv2**.

The FreeCAS userland — shell, desktops, SDK — lives in a separate repository
under a different license:

> **[FreeCAS-Software](https://github.com/Canyon-Lake-Labs/FreeCAS-Software)** — Canyon
> Lake Labs License 2.0 (CLL-2.0), source-available, not open source.

Keeping them apart is deliberate. FreeDOS is GPLv2 and cannot be relicensed, so
the base must stay GPLv2. The userland is original Canyon Lake Labs code and can
carry CLL-2.0. One repo cannot lawfully hold both under one license.

![FreeCAS Base booting](docs/freecas-base-boot.png)

*The image built by this repo, booting FreeDOS 1.4 in QEMU.*

## What is here

| Path | What it is |
|---|---|
| `freedos/FDCONFIG.SYS` | Kernel config: `HIMEMX`, `DOS=HIGH,UMB`, `SHELL=... /P=\FDAUTO.BAT` |
| `freedos/FDAUTO.BAT` | Boot script: sets `PATH`, prompt, launches the userland if present |
| `freedos/AUTOEXEC.BAT` | Stub for a stock `COMMAND.COM` boot path |
| `freedos/FREECAS.TXT` | Readme copied into the image as `C:\FREECAS\README.TXT` |
| `scripts/fetch-freedos.sh` | Fetches and pins the FreeDOS kernel and FreeCOM sources |
| `scripts/mkimage.sh` | Builds `build/freecas-base.img` from the official FreeDOS 1.4 Lite image |
| `vm/` | Container that boots the image in QEMU and serves the console over noVNC |
| `docs/` | Architecture, building, trademarks, screenshot |

## Build

Requirements: `curl`, `unzip`, `python3`, `mtools`, and optionally `qemu-system-i386`.

```sh
make image
```

This downloads the official FreeDOS 1.4 Lite image (17 MB, cached in
`build/cache/`), writes the FreeCAS boot configuration and drive layout, and
produces `build/freecas-base.img`.

```sh
make freedos        # fetch FreeDOS kernel + FreeCOM sources into vendor/
make image          # build the bootable image
```

Test it:

```sh
qemu-system-i386 -drive file=build/freecas-base.img,format=raw -boot c
```

Boots to `C:\>` and prints the FreeCAS Base banner.

## Adding the userland

The base looks for `C:\FREECAS\BIN\FREECAS.EXE` at boot. It does not contain that
binary and does not download it.

To combine the two projects, build the userland from the
[FreeCAS-Software](https://github.com/Canyon-Lake-Labs/FreeCAS-Software) repo, then pass
it in as a payload:

```sh
make image FREECAS_PAYLOAD=/path/to/payload
```

Any files in the payload directory are copied onto `C:` after the base is laid
down. Put the DOS build at `FREECAS/BIN/FREECAS.EXE` in the payload and the boot
script will launch it.

The base stays GPLv2 either way. The payload keeps its own license. Shipping the
two together is aggregation, not a combined work, as long as the userland is a
separate program.

![FreeCAS Desktop running on the base](docs/freecas-desktop.png)

*The FreeCAS Desktop payload (VGA mode 12h) running on this base in QEMU.*

## Run as a VM container

```sh
make vm        # builds build/freecas-base.img, then the freecas-vm container
docker run -d --name freecas --restart unless-stopped \
  -p 127.0.0.1:6080:6080 freecas-vm:1.0
```

Open <http://127.0.0.1:6080/>. QEMU boots the image and noVNC serves the console.
See [`vm/README.md`](vm/README.md).

## Historical: UniCAS

UniCAS 1.0, the predecessor of FreeCAS, is preserved on the **`old` branch** of
this repository. That branch is a separate work licensed under the Canyon Lake
Labs License 2.0 (CLL-2.0). It is not GPLv2, and it is not part of this base.

## License

- Original scripts, configuration, and documentation in this repository:
  **GNU GPL version 2 only** (`GPL-2.0-only`). See `LICENSE`.
- FreeDOS and its components: **GPLv2**, by the FreeDOS project and contributors.
  See `NOTICE.md`.

"FreeDOS" is the name of a separate project. Canyon Lake Labs is not affiliated
with or endorsed by the FreeDOS project.
