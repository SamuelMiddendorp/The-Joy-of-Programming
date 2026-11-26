bits 16
org 0x7c00
WIDTH       equ 320
HEIGHT      equ 200
VIDEO_MEM   equ 0xA000
SAND        equ 0x2b
PLATFORM    equ 0x0F
ROW_LENGTH  equ 192

main:
    mov ax, 0x13
    int 0x10
    push VIDEO_MEM
    pop es
    call place_platform
    call draw_banner
    jmp main_loop
jmp $

place_platform:
    xor di, di
    place:
        cmp di, WIDTH * HEIGHT + 1
        jae end_place 
        mov [es:di], PLATFORM
        add di, WIDTH
        jmp place
    end_place:
        ret
delay:
    xor cx, cx
    xor bx, bx
    mov ah, 0x86
    int 0x15
    ret
spawn_pixel: 
    xor di, di
    mov [es:di + 80], SAND
    mov [es:di + 100], SAND
    mov [es:di + 120], SAND
    mov [es:di + 140], SAND
    mov [es:di + 160], SAND
    mov [es:di + 180], SAND
    mov [es:di + 200], SAND
    mov [es:di + 220], SAND
    mov [es:di + 240], SAND
    ret
main_loop:
    call spawn_pixel
    call delay
    call delay
    mov di, WIDTH * HEIGHT
    pixel_loop:
        cmp di, 0
        je main_loop
        cmp di, WIDTH * (HEIGHT - 1)
        jae next
        cmp [es:di], SAND
        jne next
        check_below:
            cmp [es:di + WIDTH], 0
            jne check_left
            mov [es:di], 0
            mov [es:di + WIDTH], SAND
            jmp next
        check_left:
            cmp [es:di + WIDTH - 1], 0
            jne check_right
            mov [es:di], 0
            mov [es:di + WIDTH - 1], SAND
            jmp next
        check_right:
            cmp [es:di + WIDTH + 1], 0
            jne next
            mov [es:di], 0
            mov [es:di + WIDTH + 1], SAND
            jmp next
    next:
        dec di
        jmp pixel_loop
draw_banner:
    push si
    mov di, 50 * WIDTH + 80 
    mov si, banner
    mov bl, [si]
    jmp begin_draw_byte
    next_row:
        add di, (WIDTH * 4) - ROW_LENGTH
        jmp next_byte
    begin_draw_byte:
        mov al, 0
        mov cl, 0b10000000
        cmp byte bl, "L"
        je next_row 
        cmp byte bl, "E"
        je end 
    draw_byte:
        cmp al, 8
        je next_byte
        test bl, cl
        jnz draw
        continue:
        inc al 
        inc di
        inc di
        inc di
        inc di
        shr cl, 1
        jmp draw_byte
    draw:
        mov [es:di], PLATFORM
        mov [es:di + 1], PLATFORM
        mov [es:di + 2], PLATFORM
        mov [es:di + 3], PLATFORM
        mov [es:di + WIDTH], PLATFORM
        mov [es:di + WIDTH + 1], PLATFORM
        mov [es:di + WIDTH + 2], PLATFORM
        mov [es:di + WIDTH + 3], PLATFORM
        mov [es:di + (WIDTH * 2)], PLATFORM
        mov [es:di + (WIDTH * 2) + 1], PLATFORM
        mov [es:di + (WIDTH * 2) + 2], PLATFORM
        mov [es:di + (WIDTH * 2) + 3], PLATFORM
        mov [es:di + (WIDTH * 3)], PLATFORM
        mov [es:di + (WIDTH * 3) + 1], PLATFORM
        mov [es:di + (WIDTH * 3) + 2], PLATFORM
        mov [es:di + (WIDTH * 3) + 3], PLATFORM
        jmp continue
    next_byte:
        inc si
        mov bl, [si]
        jmp begin_draw_byte
    end:
        pop si
        ret
banner:
    ;     T     H      E     _     J       0       Y     _   O        F
    db 0b111_0_101_0, 0b111_000_11, 0b1_0_111_0_10, 0b1_000_111_0, 0b111_00000, 0b00000000, "L"
    db 0b010_0_101_0, 0b100_000_00, 0b1_0_101_0_10, 0b1_000_101_0, 0b100_00000, 0b00000000, "L"
    db 0b010_0_111_0, 0b110_000_00, 0b1_0_101_0_11, 0b1_000_101_0, 0b110_00000, 0b00000000, "L"
    db 0b010_0_101_0, 0b100_000_10, 0b1_0_101_0_01, 0b0_000_101_0, 0b100_00000, 0b00000000, "L"
    db 0b010_0_101_0, 0b111_000_11, 0b1_0_111_0_01, 0b0_000_111_0, 0b100_00000, 0b00000000, "L"
    db 0b00000000, 0b00000000, 0b00000000, 0b00000000, 0b00000000, 0b00000000, "L"
    ;     P     R        0     G      R       A        M     M        I     N        G
    db 0b111_0_111_0, 0b111_0_111_0, 0b111_0_111_0, 0b101_0_101_0, 0b111_0_101_0, 0b111_00000, "L"
    db 0b101_0_101_0, 0b101_0_100_0, 0b101_0_101_0, 0b111_0_111_0, 0b010_0_111_0, 0b100_00000, "L"
    db 0b111_0_110_0, 0b101_0_111_0, 0b110_0_111_0, 0b111_0_111_0, 0b010_0_111_0, 0b111_00000, "L"
    db 0b100_0_101_0, 0b101_0_101_0, 0b101_0_101_0, 0b101_0_101_0, 0b010_0_111_0, 0b101_00000, "L"
    db 0b100_0_101_0, 0b111_0_111_0, 0b101_0_101_0, 0b101_0_101_0, 0b111_0_101_0, 0b111_00000, "E"


times 510 - ($ - $$) db 0
dw 0xAA55