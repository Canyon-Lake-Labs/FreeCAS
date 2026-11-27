.RECIPEPREFIX = >
.PHONY: all image freedos vm test clean help

all: image

help:
> @echo "FreeCAS Base targets:"
> @echo "  make image    build build/freecas-base.img"
> @echo "  make vm       build the freecas-vm container (needs Docker)"
> @echo "  make freedos  fetch FreeDOS kernel and FreeCOM sources into vendor/"
> @echo "  make test     boot-test the image with QEMU (needs qemu-system-i386)"
> @echo "  make clean    remove build output"
> @echo
> @echo "Add the userland with:"
> @echo "  make image FREECAS_PAYLOAD=/path/to/payload"

image:
> ./scripts/mkimage.sh

vm: image
> docker build -f vm/Dockerfile -t freecas-vm:1.0 .

freedos:
> ./scripts/fetch-freedos.sh

test:
> qemu-system-i386 -drive file=build/freecas-base.img,format=raw -boot c -nic none

clean:
> rm -rf build
