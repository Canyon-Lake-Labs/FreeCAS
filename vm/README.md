# FreeCAS VM (container)

Runs the FreeDOS base in QEMU and serves the VGA console over noVNC on port
6080. This is the deployment form of the base: it boots the image built by
`make image`.

## Build

1. Build the guest image in the repository root:

   ```sh
   make image FREECAS_PAYLOAD=/path/to/FreeCAS-Software/build/payload
   ```

   The payload is optional. Without it, the VM boots to the FreeDOS prompt.

2. Build the container:

   ```sh
   docker build -f vm/Dockerfile -t freecas-vm:1.0 .
   ```

## Run

```sh
docker run -d --name freecas --restart unless-stopped \
  -p 127.0.0.1:6080:6080 \
  freecas-vm:1.0
```

Open <http://127.0.0.1:6080/>. noVNC connects automatically.

The container uses `-snapshot`, so the guest disk is discarded on restart. To
persist changes inside the guest, remove `-snapshot` from the `CMD` and keep the
container's writable layer.

## What runs inside

- FreeDOS 1.4 (GPLv2)
- the FreeCAS base configuration
- optionally `C:\FREECAS\BIN\FREECAS.EXE` from the separate
  [FreeCAS-Software](https://github.com/Canyon-Lake-Labs/FreeCAS-Software) repository

The two parts keep their own licenses. If you publish this container image, you
must satisfy GPLv2 for the FreeDOS parts and CLL-2.0 for the userland parts (if
included). See `NOTICE.md`.

## Notes

- No authentication. Bind to localhost and put an authenticating proxy or tunnel
  in front of it.
- 32 MB of guest RAM is enough for the text shell. Raise `QEMU_MEM` for larger
  payloads.
- The VNC port is not published to the host; only websockify on 6080 is.
