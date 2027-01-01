firmware.elf : linker.ld start.s main.c
	riscv64-unknown-elf-gcc \
	-march=rv32i -mabi=ilp32 \
	-mcmodel=medany \
	-ffreestanding -nostdlib -nostartfiles -O0 -g \
	-T linker.ld \
	start.s main.c -o firmware.elf

debug :
	qemu-system-riscv32 -machine virt -bios none -nographic -kernel firmware.elf -S -s  

clean :
	rm -rf firmware.elf