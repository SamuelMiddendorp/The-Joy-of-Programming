nasm -f bin boot_final.asm -o boot.bin
qemu-system-x86_64.exe boot.bin -full-screen