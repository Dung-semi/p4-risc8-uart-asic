; ============================================================================
; boot_echo.asm  -  RISC8 test program
; ----------------------------------------------------------------------------
; 1. Prints "OK!\r\n" on the UART. Each character is computed with a
;    different instruction, so the message only appears if the ALU works.
; 2. Then echoes every byte received on UART RX back on UART TX,
;    passing it through data RAM (tests LD / ST to RAM).
;
; Registers:  r7 = 0xF0 TX data   r6 = 0xF1 status   r5 = 0xF2 RX data
;             r3 = 0x01 TX-busy mask   r1, r2, r4 = temporaries
; Build:      ./scripts/asm8 programs/boot_echo.asm src/prog_rom.v
;             (build the assembler once: g++ -std=c++17 -O2 -o scripts/asm8 scripts/asm8.cpp)
; ============================================================================

        LDI  r7, 0xF0          ; UART TX data address
        LDI  r6, 0xF1          ; UART status address
        LDI  r5, 0xF2          ; UART RX data address
        LDI  r3, 0x00
        ADDI r3, 0x01          ; r3 = 1 (TX busy mask)       tests ADDI

; ---- 'O' = 0x27 + 0x28 = 0x4F                               tests ADD
        LDI  r1, 0x27
        LDI  r2, 0x28
        ADD  r4, r1, r2
wait1:  LD   r2, [r6]          ; read status
        AND  r2, r2, r3        ; keep tx_busy bit             tests AND
        BNEZ r2, wait1         ; busy -> wait                 tests BNEZ
        ST   r4, [r7]          ; send                         tests ST

; ---- 'K' = 0x50 - 0x05 = 0x4B                               tests SUB
        LDI  r1, 0x50
        LDI  r2, 0x05
        SUB  r4, r1, r2
wait2:  LD   r2, [r6]
        AND  r2, r2, r3
        BNEZ r2, wait2
        ST   r4, [r7]

; ---- '!' = 0x42 >> 1 = 0x21                                 tests SHR
        LDI  r1, 0x42
        SHR  r4, r1
wait3:  LD   r2, [r6]
        AND  r2, r2, r3
        BNEZ r2, wait3
        ST   r4, [r7]

; ---- '\r' = 0x08 | 0x05 = 0x0D                              tests OR
        LDI  r1, 0x08
        LDI  r2, 0x05
        OR   r4, r1, r2
wait4:  LD   r2, [r6]
        AND  r2, r2, r3
        BNEZ r2, wait4
        ST   r4, [r7]

; ---- '\n' = 0x0F ^ 0x05 = 0x0A                              tests XOR
        LDI  r1, 0x0F
        LDI  r2, 0x05
        XOR  r4, r1, r2
wait5:  LD   r2, [r6]
        AND  r2, r2, r3
        BNEZ r2, wait5
        ST   r4, [r7]

; ---- echo loop ------------------------------------------------------------
echo:   LDI  r1, 0x01
        SHL  r1, r1            ; r1 = 0x02 (rx_valid mask)    tests SHL
        LD   r2, [r6]          ; read status
        AND  r2, r2, r1
        BEQZ r2, echo          ; nothing received -> wait     tests BEQZ
        LD   r4, [r5]          ; read RX byte (clears rx_valid)
        ST   r4, [r0]          ; RAM[0] = byte (r0 is always 0)
        LD   r4, [r0]          ; read it back from RAM        tests LD (RAM)
wait6:  LD   r2, [r6]
        AND  r2, r2, r3
        BNEZ r2, wait6
        ST   r4, [r7]          ; echo it
        JMP  echo              ;                              tests JMP
