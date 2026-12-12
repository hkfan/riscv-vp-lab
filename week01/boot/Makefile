boot.elf: start.s
	riscv64-unknown-elf-as -g -o start.o start.s
	riscv64-unknown-elf-ld -o boot.elf -nostdlib -Ttext=0x80000000 start.o
clean:
	rm start.o
	rm boot.elf
