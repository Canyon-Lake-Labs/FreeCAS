# Stage 1 compiles DOS: Modern Edition (C++17, software rendering). Stage 2 is the runtime:
# Xvfb -> x11vnc -> noVNC, booting the classic Python UniCAS shell by default, or `dos` with
# UNICAS_BOOT=modern.
FROM debian:bookworm-slim AS build
RUN apt-get update && apt-get install -y --no-install-recommends \
      g++ cmake make pkg-config libx11-dev libxext-dev libfreetype-dev libpng-dev \
      zlib1g-dev libssl-dev fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*
COPY dos /src
RUN cmake -S /src -B /build -DCMAKE_BUILD_TYPE=Release >/dev/null \
    && cmake --build /build -j"$(nproc)" --target dos dos_tests \
    && cd /tmp && /build/dos_tests

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
      xvfb x11vnc novnc websockify xterm xfonts-base python3 python3-tk procps \
      fonts-dejavu-core libx11-6 libxext6 libfreetype6 libpng16-16 zlib1g libssl3 \
    && rm -rf /var/lib/apt/lists/* \
    && useradd -m -u 1000 unicas
COPY shell/*.py /opt/unicas/
COPY --from=build /build/dos /opt/unicas/dos
COPY entrypoint.sh /opt/unicas/entrypoint.sh
RUN chmod +x /opt/unicas/entrypoint.sh && rm -f /usr/share/novnc/index.html
COPY index.html /usr/share/novnc/index.html
USER unicas
ENV UNICAS_ROOT=/drive DISPLAY=:0 DOS_SIZE=1280x800
EXPOSE 6080
CMD ["/opt/unicas/entrypoint.sh"]
