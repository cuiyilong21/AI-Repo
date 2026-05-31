# Makefile for N205 minimal firmware

TARGET    = riscv64-elf
CC        = $(TARGET)-gcc
AS        = $(TARGET)-as
LD        = $(TARGET)-ld
OBJCOPY   = $(TARGET)-objcopy
OBJDUMP   = $(TARGET)-objdump

# N205 core: RV32IMAC
# RV32I + M(integer mul/div) + A(atomic) + C(compressed)
ARCH      = rv32imac
ABI       = ilp32

CFLAGS    = -march=$(ARCH) -mabi=$(ABI) -O2 -g
CFLAGS   += -Wall -ffreestanding -nostdlib -nostartfiles
CFLAGS   += -fno-common -fno-builtin

ASFLAGS   = -march=$(ARCH) -mabi=$(ABI) -g

LDFLAGS   = -melf32lriscv -T link.ld -nostdlib

TARGETS   = firmware.elf firmware.bin firmware.lst

.PHONY: all clean qemu qemu-debug

all: $(TARGETS)

firmware.elf: startup.o main.o link.ld
	$(CC) $(CFLAGS) -T link.ld -nostdlib -o $@ startup.o main.o

firmware.bin: firmware.elf
	$(OBJCOPY) -O binary $< $@

firmware.lst: firmware.elf
	$(OBJDUMP) -d -S $< > $@

startup.o: startup.S
	$(CC) $(CFLAGS) -c -o $@ $<

main.o: main.c
	$(CC) $(CFLAGS) -c -o $@ $<

# Run on QEMU (virt machine, RV32)
qemu: firmware.elf
	qemu-system-riscv32 -machine virt \
		-nographic \
		-m 128M \
		-bios none \
		-kernel firmware.elf

# Run QEMU with GDB stub on port 1234
qemu-debug: firmware.elf
	qemu-system-riscv32 -machine virt \
		-nographic \
		-m 128M \
		-bios none \
		-kernel firmware.elf \
		-S -gdb tcp::1234

clean:
	rm -f $(TARGETS) *.o
