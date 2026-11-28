# NOTICE

FreeCAS Base — the FreeDOS-based boot layer for FreeCAS.
Copyright (c) 2026 Canyon Lake Labs.

## License

Everything in this repository that Canyon Lake Labs wrote — the scripts, the
FreeDOS configuration files, the documentation, and the image recipe — is
licensed under the **GNU General Public License, version 2 only**
(`GPL-2.0-only`). The full text is in [`LICENSE`](LICENSE).

FreeDOS and its components are licensed under **GPLv2** by the FreeDOS project
and its contributors. Their copyright and license notices are their own.

## FreeDOS components

This repository does not vendor FreeDOS. It fetches FreeDOS source on demand and
builds images from the official FreeDOS 1.4 Lite distribution.

| Component | Upstream | License |
|---|---|---|
| FreeDOS kernel (`KERNEL.SYS`) | <https://github.com/FDOS/kernel> | GPL-2.0 |
| FreeCOM (`COMMAND.COM`) | <https://github.com/FDOS/freecom> | GPL-2.0 |
| FreeDOS 1.4 Lite image | <https://www.freedos.org/download/> | GPL-2.0 for the core; per-package terms for utilities |
| Other FreeDOS utilities | <https://github.com/FDOS> | Mostly GPL-2.0; check each repository |
| CuteMouse (`CTMOUSE.EXE`) | FreeDOS 1.4 package tree | GPL-2.0 — extracted into the image by `scripts/mkimage.sh` |

## GPLv2 compliance when you distribute an image

`build/freecas-base.img` contains FreeDOS binaries. If you distribute that image,
or any image built from this repo, you must:

1. Include the full text of GPLv2 (`LICENSE`, and `C:\FREECAS\LICENSE.TXT` in the
   image).
2. Provide the complete corresponding source for the FreeDOS binaries you
   distribute, or a written offer valid for three years.
3. Keep all FreeDOS copyright and license notices intact.
4. Not add any restriction on the FreeDOS components.

`scripts/fetch-freedos.sh` pins the kernel and FreeCOM versions in
`vendor/freedos/VERSIONS.txt`. The official FreeDOS 1.4 source is available from
<https://www.freedos.org/download/> and the `FDOS` repositories on GitHub. If you
need a self-contained source bundle for a release, include the FreeDOS 1.4 source
archive alongside the image.

## Trademarks

"FreeDOS" is the name of a separate project. Canyon Lake Labs is not affiliated
with, endorsed by, or sponsored by the FreeDOS project. See
[`docs/TRADEMARKS.md`](docs/TRADEMARKS.md).

"FreeCAS" and "Canyon Lake Labs" are names of Canyon Lake Labs.

## Security

Report vulnerabilities privately to <support@canyonlakelabs.com>.
