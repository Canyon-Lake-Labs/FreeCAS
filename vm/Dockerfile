# FreeCAS VM: boots the FreeDOS base in QEMU and serves it over noVNC.
#
# SPDX-License-Identifier: GPL-2.0-only
#
# Build the guest image first, in the repository root:
#
#   make image FREECAS_PAYLOAD=/path/to/FreeCAS-Software/build/payload
#   docker build -f vm/Dockerfile -t freecas-vm:1.0 .
#
# The build context is the repository root. `build/freecas-base.img` is copied
# into the image and is not committed to git.

FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
      qemu-system-x86 novnc websockify python3 ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && rm -f /usr/share/novnc/index.html

COPY build/freecas-base.img /vm/freecas-base.img
COPY vm/index.html /usr/share/novnc/index.html

EXPOSE 6080
ENV QEMU_MEM=32

# -snapshot keeps the guest image read-only; a restart is a fresh boot.
# -vnc listens on localhost inside the container; websockify exposes it on 6080.
CMD ["/bin/sh", "-c", "qemu-system-i386 -m ${QEMU_MEM} -snapshot -drive file=/vm/freecas-base.img,format=raw -boot c -nic none -display none -vnc 127.0.0.1:0 -rtc base=localtime & exec websockify --web /usr/share/novnc 6080 127.0.0.1:5900"]
