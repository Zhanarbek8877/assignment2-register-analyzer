default rel
global main

section .data
    ; --- Part 1A: General-Purpose Registers variables ---
    value_a     dq 100
    value_b     dq 250
    value_c     dq 500
    byte_data   db 0x3A
    word_data   dw 0x1234

    ; --- Part 2B: Memory Addressing array ---
    numbers     dq 10, 20, 30, 40, 50

    ; --- Part 4: Bitwise Operations variables ---
    bit_a       db 0x3C
    bit_b       db 0x0F

section .bss
    ; Variables to store retrieved memory addressing results
    res_indirect    resq 1
    res_indexed     resq 1
    res_disp_1      resq 1
    res_disp_2      resq 1
    res_disp_4      resq 1

    ; Variables to store bitwise operation results
    res_and         resb 1
    res_or          resb 1
    res_xor         resb 1
    res_not         resb 1

section .text
main:
    mov rbp, rsp            ; for correct debugging in SASM

    ; =========================================================================
    ; 1) REGISTER OPERATIONS AND ORGANIZATION
    ; =========================================================================
    ; --- Task 1: Register Assignment ---
    mov rax, [value_a]      ; RAX = 100 (0x64)
    mov rbx, [value_b]      ; RBX = 250 (0xFA)
    mov rcx, [value_c]      ; RCX = 500 (0x1F4)
    xor rdx, rdx            ; Clear RDX before loading smaller parts
    mov al, [byte_data]     ; AL = 0x3A (modifies lowest byte of RAX!)
    mov dx, [word_data]     ; DX = 0x1234

    ; --- Task 2: Register Relationships Experiment ---
    mov rax, 0x123456789ABCDEF0 ; [BREAKPOINT 1]: Inspect RAX, EAX, AX, AH, AL
    mov al, 0x55                ; [BREAKPOINT 2]: RAX becomes 0x123456789ABCDE55
    mov ax, 0x1122              ; [BREAKPOINT 3]: RAX becomes 0x123456789ABC1122
    mov eax, 0xAABBCCDD         ; [BREAKPOINT 4]: RAX becomes 0x00000000AABBCCDD (upper 32 bits cleared!)

    ; =========================================================================
    ; 2) ADDRESSING MODES
    ; =========================================================================
    ; --- Part A: Register and Immediate Addressing ---
    mov rbx, 42             ; Just a sample value in RBX
    mov rax, rbx            ; Register addressing (src: RBX, dst: RAX)
    mov rcx, 100            ; Immediate addressing (src: 100, dst: RCX)
    mov rdx, 0x1234         ; Immediate addressing (src: 0x1234, dst: RDX)

    ; --- Part B: Memory Addressing ---
    ; Task 1: Direct Memory Addressing
    mov rax, [numbers]              ; Load numbers[0] = 10

    ; Task 2: Register Indirect Addressing
    lea rbx, [numbers]              ; Load effective address of array into RBX
    mov rax, [rbx]                  ; Access numbers[0] = 10 via [RBX]
    mov [res_indirect], rax         ; Store in memory variable

    ; Task 3: Based-Indexed Addressing
    lea rbx, [numbers]              ; Base address
    mov rcx, 2                      ; Index = 2
    mov rax, [rbx + rcx*8]          ; numbers[2] = 30 (scale = 8 bytes)
    mov [res_indexed], rax          ; Store in memory variable

    ; Task 4: Displacement and Indexed Addressing
    lea rbx, [numbers]
    ; Second element: numbers[1] = 20 (displacement = 8)
    mov rax, [rbx + 8]
    mov [res_disp_1], rax

    ; Third element: numbers[2] = 30 (base + index*scale)
    mov rcx, 2
    mov rax, [rbx + rcx*8]
    mov [res_disp_2], rax

    ; Fifth element: numbers[4] = 50 (displacement = 32)
    mov rax, [rbx + 32]
    mov [res_disp_4], rax

    ; =========================================================================
    ; 3) PROCESSOR FLAGS
    ; =========================================================================
    ; --- Part A: Zero Flag (ZF) ---
    mov rax, 25
    sub rax, 25             ; [BREAKPOINT 5]: Result = 0, ZF=1, CF=0, SF=0, OF=0

    ; --- Part B & C: Carry Flag (CF) and Sign Flag (SF) ---
    xor rax, rax
    mov ax, 3
    sub ax, 5               ; [BREAKPOINT 6]: Result = 0xFFFE (-2), ZF=0, CF=1, SF=1, OF=0

    ; --- Part D: Overflow Flag (OF) ---
    xor rax, rax
    mov al, 127
    add al, 1               ; [BREAKPOINT 7]: Result = 0x80 (-128), ZF=0, CF=0, SF=1, OF=1

    ; =========================================================================
    ; 4) BITWISE OPERATIONS
    ; =========================================================================
    ; --- Part A: AND ---
    xor rax, rax
    mov al, [bit_a]         ; AL = 0x3C (0011 1100)
    and al, [bit_b]         ; AL = 0x0C (0000 1100)
    mov [res_and], al       ; [BREAKPOINT 8]: Inspect AL

    ; --- Part B: OR ---
    mov al, [bit_a]         ; AL = 0x3C (0011 1100)
    or  al, [bit_b]         ; AL = 0x3F (0011 1111)
    mov [res_or], al        ; [BREAKPOINT 9]: Inspect AL

    ; --- Part C: XOR ---
    mov al, [bit_a]         ; AL = 0x3C (0011 1100)
    xor al, [bit_b]         ; AL = 0x33 (0011 0011)
    mov [res_xor], al       ; [BREAKPOINT 10]: Inspect AL

    ; --- Part D: NOT ---
    mov al, [bit_a]         ; AL = 0x3C (0011 1100)
    not al                  ; AL = 0xC3 (1100 0011) — Flags are NOT modified!
    mov [res_not], al       ; [BREAKPOINT 11]: Inspect AL

    ; Exit program cleanly
    xor rax, rax
    ret