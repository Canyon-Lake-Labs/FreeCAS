# Building (base)

## Requirements

- `curl`, `unzip`, `python3`
- `mtools` (`mcopy`, `mmd`, `mdir`)
- optional: `qemu-system-i386` for testing
- optional: `git` for `make freedos`

Debian/Ubuntu:

```sh
sudo apt-get install curl unzip python3 mtools qemu-system-x86 git
```

## Build the image

```sh
make image
```

Output: `build/freecas-base.img` (32 MB, FAT16, MBR).

The first run downloads the official FreeDOS 1.4 Lite image (17 MB) into
`build/cache/`. Later runs reuse it.

Under the hood, `scripts/mkimage.sh`:

1. copies the FreeDOS Lite image,
2. reads the MBR to find the FAT partition offset,
3. writes `FDCONFIG.SYS`, `FDAUTO.BAT`, `AUTOEXEC.BAT`, and the license/readme,
4. optionally copies a payload directory onto `C:`,
5. verifies the result with `mdir`.

## Test

```sh
qemu-system-i386 -drive file=build/freecas-base.img,format=raw -boot c
```

Or open the image in DOSBox-X. You should see the FreeCAS Base banner and a
`C:\>` prompt.

## Add the userland

Build it in the separate [FreeCAS-Software](https://github.com/Canyon-Lake-Labs/FreeCAS-Software)
repository, then:

```sh
make image FREECAS_PAYLOAD=/path/to/payload
```

The payload is copied onto `C:` after the base. For the boot script to launch it,
the binary must be at:

```
payload/FREECAS/BIN/FREECAS.EXE
```

If it is absent, the image still boots to the FreeDOS prompt.

## FreeDOS sources

```sh
make freedos
```

Clones and pins:

- `https://github.com/FDOS/kernel` at tag `ke2046`
- `https://github.com/FDOS/freecom` at `master`

into `vendor/freedos/` (gitignored), and writes the resolved commit hashes to
`vendor/freedos/VERSIONS.txt`.

These are for reference and for satisfying the GPL source requirement. The image
itself is built from the official FreeDOS 1.4 Lite distribution, not from these
checkouts.

## GPL compliance

`build/freecas-base.img` contains FreeDOS binaries under GPLv2. Before you publish
an image:

- include `LICENSE` (GPLv2) — the build script also puts it inside the image,
- include `freecas-VERSIONS.txt` from the build directory,
- provide the FreeDOS 1.4 corresponding source, or a valid written three-year
  offer.

See `NOTICE.md` for the exact obligation and upstream links.

## Troubleshooting

- **`mcopy: command not found`** — install `mtools`.
- **`not an MBR image`** — the cached base image is corrupt; delete
  `build/cache/` and rebuild.
- **QEMU asks for a boot device** — pass `-boot c` and make sure the image path is
  correct.
- **`failed to find romfile "efi-e1000.rom"`** — add `-nic none` to QEMU.
