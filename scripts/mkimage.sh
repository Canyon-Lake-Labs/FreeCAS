#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
#
# FreeCAS Base image builder.
#
# Starts from the official FreeDOS 1.4 Lite image and adds the FreeCAS boot
# configuration. It does not contain the FreeCAS userland; pass a payload with
# FREECAS_PAYLOAD=/path/to/payload to add one (for example a DOS build from the
# FreeCAS-Software repository).
#
# Requires: curl, unzip, python3, mtools (mcopy, mmd, mdir).

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build"
CACHE="$BUILD/cache"
IMG="$BUILD/freecas-base.img"
BASE_ZIP="$CACHE/FD14-LiteUSB.zip"
BASE_IMG="$CACHE/FD14LITE.img"
BASE_URL="https://www.ibiblio.org/pub/micro/pc-stuff/freedos/files/distributions/1.4/FD14-LiteUSB.zip"
PAYLOAD="${FREECAS_PAYLOAD:-}"

need() {
    command -v "$1" >/dev/null 2>&1 || {
        echo "error: $1 is required ($2)" >&2
        exit 1
    }
}

need curl "download the FreeDOS image"
need unzip "extract the FreeDOS image"
need python3 "read the partition offset"
need mcopy "write files into the image (install mtools)"
need mmd "create directories in the image (install mtools)"
need mdir "verify the image (install mtools)"

mkdir -p "$CACHE"

if [ ! -f "$BASE_IMG" ]; then
    if [ ! -f "$BASE_ZIP" ]; then
        echo "==> downloading FreeDOS 1.4 Lite ($(basename "$BASE_URL"))"
        curl -fL --retry 3 --retry-delay 2 -o "$BASE_ZIP" "$BASE_URL"
    fi
    echo "==> extracting FD14LITE.img"
    unzip -o -q "$BASE_ZIP" FD14LITE.img -d "$CACHE"
fi

echo "==> copying base image"
rm -f "$IMG"
cp -f "$BASE_IMG" "$IMG"

# The FreeDOS Lite image is MBR-partitioned. Find the FAT partition offset so
# mtools can address it with image@@offset.
OFFSET="$(python3 - "$IMG" <<'PY'
import struct, sys
with open(sys.argv[1], "rb") as f:
    mbr = f.read(512)
if len(mbr) < 512 or mbr[510:512] != b"\x55\xaa":
    raise SystemExit("not an MBR image")
starts = []
for i in range(4):
    e = mbr[446 + i * 16: 446 + (i + 1) * 16]
    if e[4] != 0:
        starts.append(struct.unpack("<I", e[8:12])[0])
if not starts:
    raise SystemExit("no partition found")
print(min(starts) * 512)
PY
)"

MTOOLS=(-i "${IMG}@@${OFFSET}")

echo "==> writing FreeCAS Boot files (partition offset $OFFSET)"
mmd "${MTOOLS[@]}" ::/FREECAS 2>/dev/null || true
mmd "${MTOOLS[@]}" ::/FREECAS/BIN 2>/dev/null || true

# CuteMouse ships in the FreeDOS package tree, not as an installed binary.
# The desktop needs it for mouse support.
echo "==> installing CuteMouse"
mcopy -o "${MTOOLS[@]}" ::/packages/base/ctmouse.zip "$CACHE/ctmouse.zip"
rm -rf "$CACHE/ctmouse"
mkdir -p "$CACHE/ctmouse"
unzip -o -j -q "$CACHE/ctmouse.zip" BIN/CTMOUSE.EXE -d "$CACHE/ctmouse"
mcopy -o "${MTOOLS[@]}" "$CACHE/ctmouse/CTMOUSE.EXE" ::/FREECAS/BIN/CTMOUSE.EXE

mcopy -o "${MTOOLS[@]}" "$ROOT/freedos/FDCONFIG.SYS" ::/FDCONFIG.SYS
mcopy -o "${MTOOLS[@]}" "$ROOT/freedos/FDAUTO.BAT"   ::/FDAUTO.BAT
mcopy -o "${MTOOLS[@]}" "$ROOT/freedos/AUTOEXEC.BAT" ::/AUTOEXEC.BAT
mcopy -o "${MTOOLS[@]}" "$ROOT/freedos/FREECAS.TXT"  ::/FREECAS/README.TXT
mcopy -o "${MTOOLS[@]}" "$ROOT/LICENSE"              ::/FREECAS/LICENSE.TXT

if [ -n "$PAYLOAD" ]; then
    if [ ! -d "$PAYLOAD" ]; then
        echo "error: FREECAS_PAYLOAD is not a directory: $PAYLOAD" >&2
        exit 1
    fi
    echo "==> copying payload from $PAYLOAD"
    mcopy -s -o "${MTOOLS[@]}" "$PAYLOAD/"* ::/
    if [ -f "$PAYLOAD/FREECAS/BIN/FREECAS.EXE" ]; then
        echo "    userland found at C:\\FREECAS\\BIN\\FREECAS.EXE; it will be launched at boot"
    else
        echo "    note: no FREECAS/BIN/FREECAS.EXE in the payload; the image will boot to a FreeDOS prompt"
    fi
fi

# Keep the GPL source record with the image.
cp -f "$ROOT/vendor/freedos/VERSIONS.txt" "$BUILD/freecas-VERSIONS.txt" 2>/dev/null || true

echo
echo "==> verifying"
mdir "${MTOOLS[@]}" ::/ | head -20
echo
mdir "${MTOOLS[@]}" ::/FREECAS | head -20

echo
echo "Built: $IMG"
echo
echo "Test it with:"
echo "  qemu-system-i386 -drive file=$IMG,format=raw -boot c -nic none"
echo "  dosbox-x -c \"boot $IMG\""
echo
echo "GPLv2: this image contains FreeDOS binaries. If you distribute it, you must"
echo "provide the corresponding source for those binaries. See NOTICE.md."
