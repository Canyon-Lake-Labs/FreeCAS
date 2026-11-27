# Architecture (base)

This repository is layer 0 and layer 1 of FreeCAS. The userland is a separate
repository.

```
┌──────────────────────────────────────────────────────────────┐
│ 3  FreeCAS userland   shell · desktop · SDK                  │  separate repo, CLL-2.0
├──────────────────────────────────────────────────────────────┤
│ 2  Attachment point   C:\FREECAS\BIN\FREECAS.EXE              │  optional payload
├──────────────────────────────────────────────────────────────┤
│ 1  FreeDOS 1.4        KERNEL.SYS · FreeCOM · utilities        │  GPLv2
├──────────────────────────────────────────────────────────────┤
│ 0  Firmware           BIOS / VM firmware (CSM for UEFI)       │  —
└──────────────────────────────────────────────────────────────┘
```

## Layer 0 — firmware

BIOS or VM firmware. FreeDOS needs BIOS boot; on a UEFI-only machine, enable CSM
or use a VM. The image is MBR-partitioned and FAT16.

## Layer 1 — FreeDOS

The base uses the official FreeDOS 1.4 Lite image as the bootable starting point:

- boot sector and `KERNEL.SYS`
- `COMMAND.COM` (FreeCOM)
- FAT16 with long-file-name entries
- the FreeDOS utilities under `\FREEDOS\BIN`

It does not modify the kernel or FreeCOM. It replaces two configuration files:

| File | Purpose |
|---|---|
| `FDCONFIG.SYS` | `HIMEMX`, `DOS=HIGH,UMB`, `SHELL=... /P=\FDAUTO.BAT` |
| `FDAUTO.BAT` | sets `PATH`, `TEMP`, `PROMPT`, prints the banner, launches the userland |

`AUTOEXEC.BAT` calls `FDAUTO.BAT` so a stock `COMMAND.COM` boot behaves the same.

## Boot flow

```
BIOS → boot sector → KERNEL.SYS → FDCONFIG.SYS
     → COMMAND.COM /P=\FDAUTO.BAT → FreeDOS prompt
     → if C:\FREECAS\BIN\FREECAS.EXE exists → launch it
```

## Layer 2 — the attachment point

The base knows exactly one thing about the userland: the path
`C:\FREECAS\BIN\FREECAS.EXE`. If that file exists, `FDAUTO.BAT` runs it. If it
does not, the machine stays at the FreeDOS prompt and prints where to get it.

That single path is the whole interface. It keeps the two repositories
independent and keeps the license boundary clean:

- the base never contains userland code,
- the userland never contains FreeDOS code,
- the combined image is aggregation, not a derivative work.

## Design rules

1. **Do not modify the FreeDOS kernel or FreeCOM.** Configure them; do not patch
   them. If you must patch, the patch is GPLv2 and belongs upstream.
2. **Do not add userland code here.** The base stays GPLv2 and generic.
3. **Keep the attachment path stable.** `C:\FREECAS\BIN\FREECAS.EXE` is the
   contract.
4. **Pin versions.** `scripts/fetch-freedos.sh` records commit hashes in
   `vendor/freedos/VERSIONS.txt`; keep that with any image you publish.

## What this base does not do

- It does not include a DOS build of the FreeCAS userland.
- It does not install the FreeDOS packages; it uses the Lite image layout.
- It does not configure networking, sound, or CD-ROM drivers beyond what the Lite
  image ships.
