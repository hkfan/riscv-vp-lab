#!/bin/bash

parameters="-M virt -serial /dev/null -nographic -bios none -kernel boot.elf"
if [ "$1" = 'debug' ]; then
    parameters="$parameters -s -S"
fi
qemu-system-riscv64 $parameters
