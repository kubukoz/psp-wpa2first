# Run inside `nix develop`, or use `nix build`.
PSPSDK := $(shell psp-config --pspsdk-path)
CFLAGS := -O1 -G0 -Wall -Wextra -D_PSP_FW_VERSION=661 -I$(PSPSDK)/include
LDFLAGS := -nostartfiles -nostdlib -Wl,-q,-T$(PSPSDK)/lib/linkfile.prx -Wl,-zmax-page-size=128

.DELETE_ON_ERROR:
.PHONY: all clean
all: build/wpa2first.prx

build/wpa2first.elf: main.c
	mkdir -p build
	psp-gcc $(CFLAGS) $< $(LDFLAGS) $(PSPSDK)/lib/prxexports.o -L$(PSPSDK)/lib -lpspmodinfo -lpspkernel -o $@
	psp-fixup-imports $@

build/wpa2first.prx: build/wpa2first.elf
	psp-prxgen $< $@

clean:
	rm -rf build
