#!/bin/sh
set -eu

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT
cd "$workdir"

printf 'int main(void) { return 0; }\n' > generic.c
m68k-elf-gcc -ffreestanding -c generic.c -o generic.o
m68k-elf-objdump -f generic.o
printf '#include <rosco_m68k/machine.h>\nint main(void) { return 0; }\n' > rosco.c
m68k-elf-rosco-gcc rosco.c -o rosco.elf
m68k-elf-rosco-objdump -f rosco.elf
printf ' section .text\nmain:\n rts\n' > test.s
vasmm68k_mot -Fbin -o test.bin test.s
test -s test.bin
srec_cat test.bin -Binary -o test.hex -Intel
test -s test.hex
command -v xosera-copasm
