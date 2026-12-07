; =============================
; Management script that controls the ppu.
;
; Contributors: 
; Tim Strobbe, Tycho van E. 
; =============================

.ifndef PPU_S ; Include guard
PPU_S = 1

.include "constants.inc"



.segment "ZEROPAGE"
    ; =============================
    ; Sprite drawing variables
    ; =============================

    ppu_sprite_x:    .res 1 
    ppu_sprite_y:    .res 1
    ppu_sprite_tile: .res 1
    ppu_sprite_attr :   .res 1

    ppu_sprite_offset : .res 1
    ppu_sprite_count:   .res 1



    ; =============================
    ; Background drawing variables
    ; =============================
    ppu_nametable_addr:   .res 2          

    ; Text drawing variables
    ppu_text_ptr: .res 2
    ppu_tmp: .res 1
    ppu_num_lo: .res 1
    ppu_num_hi: .res 1



    ; =============================
    ; Runtime flags
    ; =============================
    ppu_frame_ready: .res 1
    ppu_ppuctrl_shadow: .res 1
; endsegment ZEROPAGE


.segment "OAM"
    ; =============================
    ; Define oam buffer for sprite writing
    ; =============================
    .export oam
    oam: .res $100  ; sprite buffer, copied to the PPU by ppu_oam_dma
; End segment OAM



.segment "CODE"
    ; =============================
    ; Turn off NMI and rendering.
    ; =============================
    .proc ppu_disable
        lda #0
        sta PPUCTRL   ; NMI off
        sta PPUMASK   ; rendering off
        rts
    .endproc    ; ppu_off




    ; =============================
    ; Wipe ppu nametable ram
    ; =============================
    .proc ppu_clear_nametable
        bit PPUSTATUS       ; Reset PPU address latch

        lda #$20
        sta PPUADDR     ; Write high byte of address ($2000)
        lda #$00
        sta PPUADDR     ; Write low byte of address ($2000)

        ldx #$04    ; Loop 4 times 256 bytes = 1024 bytes
        
        ldy #$00
        lda #$00    
        @ClearLoop:
            sta PPUDATA     ; Write value to VRAM
            
            dey
            bne @ClearLoop
            
            dex
            bne @ClearLoop
        ;

        rts
    .endproc ; ppu_clear_nametable



    ; =============================
    ; Hold until the start of next vblank is detected
    ; (using PPU status vblank flag).
    ; =============================
    .proc ppu_wait_vblank
        bit PPUSTATUS         ; Copy bit 7 (vblank flag) into N
        bpl ppu_wait_vblank   ; if N != 0 go to ppu_wait_vblank
        rts
    .endproc    ; ppu_wait_vblank



    ; =============================
    ; Copy 32 bytes of PaletteData to $3F00. Rendering must be off
    ; =============================
    .proc ppu_load_palette
        bit PPUSTATUS     ; Reset the PPU address latch

        ; store PPU adress -> $3F00 (start of palette RAM)
        lda #$3f
        sta PPUADDR   ; Write high byte PPU adress
        lda #$00
        sta PPUADDR   ; Write low byte PPU adress
        
        ldx #0    ; X = 0 
        @loop:

        ; Write pallate data at index x to PPUdata
        lda PaletteData, x
        sta PPUDATA
        
        inx           ; index x++
        cpx #32    
        bne @loop     ; if x != 32 repeat loop
        rts           ; else return
    .endproc    ; ppu_load_palette



    ; =============================
    ; Turn on NMI and sprite rendering
    ; =============================
    .proc ppu_enable
        bit PPUSTATUS     ; Reset the address latch

        ; Set scrolling
        lda #0
        sta PPUSCROLL     ; Reset scroll X to 0
        sta PPUSCROLL     ; Reset scroll Y to 0

        ; Load PPUCTL masks from constants.s into PPUMASK
        lda #(PPUCTRL_NMI_ENABLED | PPUCTRL_BG_TABLE_1)
        sta ppu_ppuctrl_shadow
        sta PPUCTRL

        ; Load PPUMASK masks from constants.s into PPUMASK
        lda #(PPUMASK_SHOW_SPRITES | PPUMASK_SHOW_BACKGROUND | PPUMASK_SHOW_BG_LEFT)
        sta PPUMASK
        rts
    .endproc    ; ppu_enable



    ; Sprite drawing and OAM

    ; =============================
    ; Move all 64 sprites in the oam buffer below the visible screen
    ; =============================
    .proc ppu_clear_oam
        lda #$0  ; A = 255
        ldx #0    ; X = 0
        @hide:
            sta oam, x    ; Sets byte x of OAM to 255

            inx
            bne @hide     ; if x != 0 loop (x wraps as unsigned byte)
        ;

        jsr ppu_clear_sprite_index

        rts
    .endproc    ; ppu_hide_sprites



    ; =============================
    ; Clears the old sprites and resets the next free slot.
    ; =============================
    .proc ppu_clear_sprite_index
        lda #0              ; A = 0
        sta ppu_sprite_offset    ; Reset sprite offset
        sta ppu_sprite_count     ; Reset sprite count

        rts
    .endproc



    ; =============================
    ; Draw one sprite based on variables:
    ; spriteX     = horizontal position
    ; spriteY     = vertical position
    ; spriteTile  = tile index
    ; spriteAttr  = palette and sprite attributes
    ; Each call automatically adcances to the next available OAM slot
    ; =============================
    .proc ppu_push_sprite
        lda ppu_sprite_count 
        cmp #OAM_MAX_SPRITES
        beq @done   ; if spritecount > 64 (max available in oam) do not execute

        ldx ppu_sprite_offset    ; Get the next OAM slot

        ; Write Y position
        ; The way OAM works y needs to be subtracted 1
        lda ppu_sprite_y     ; Load sprite y
        sec             ; Set carry so no borrow possible
        sbc #1          ; Move sprite up 1
        sta oam + OAM_Y, x      ; Write byte to current sprite

        ; Write tile index.
        lda ppu_sprite_tile
        sta oam + OAM_TILE, x

        ; Write attributes.
        lda ppu_sprite_attr
        sta oam + OAM_ATTRIBUTES, x

        ; Write X position
        lda ppu_sprite_x
        sta oam + OAM_X, x        

        ; Advance to the next slot.
        lda ppu_sprite_offset   ; Get sprite memory offset
        clc                     ; Clear any previously set carry
        adc #OAM_SPRITE_SIZE    ; Sprite offset += 4
        sta ppu_sprite_offset   ; Store new offset

        inc ppu_sprite_count    ; Add newly drawn sprite to count

        @done:
        rts
    .endproc    ; Push sprite



    ; =============================
    ; Copy OAM buffer to PPU. 
    ; Call at the start of nmi
    ; =============================
    .proc ppu_oam_dma
        lda #$00      ; Set OAMADDR to 0   
        sta OAMADDR   

        lda #>oam  ; Set OAMDMA to high byte OAM 
        sta OAMDMA

        rts
    .endproc    ; ppu_oam_dma



    ; Background drawing and Nametables

    ; =============================
    ; Load the selected nametable into the ppu
    ;
    ; Before calling: 
    ;   map_selected_addr must point at the level you want to draw
    ;   Turn off ppu (jsr ppu_disable). Do not forget to turn it back on
    ; =============================
    .proc ppu_write_nametable
        ; Set PPUADDR to $2000 to write nametable
        bit PPUSTATUS     ; Reset PPUADR latch
        lda #$20        ; Write high byte
        sta PPUADDR     ;
        lda #$00        ; Write low byte
        sta PPUADDR     

        ldx #4 ; page count left to copy; 4 x 256 = 1024
        ldy #0                 
        @copy:
            lda (ppu_nametable_addr), y    ; read one byte from ROM at loaded_level_addr + Y
            sta PPUDATA                     ; Write it to the PPU; the PPU address then moves up by 1
            
            iny         ; Next byte in this page
            bne @copy   ; Y wraps to 0 after 256 bytes; until then keep copying
            
            inc ppu_nametable_addr + 1  ; Increase address with 256 bytes
            
            dex       ; Pages left (x) -= 1                   
            bne @copy ; If x != 0 
        ;

        rts                        
    .endproc ; ppu_write_nametable

    ; Sets PPUADDR to X = col and Y = row
    .proc ppu_set_cursor
        bit PPUSTATUS ; Make sure the next write is the first write
        tya ; Copy the row (which is in y) to a
        ; Convert into tile coordinates
        lsr
        lsr
        lsr
        clc ; Clear the carry flag for addition
        adc #$20 ; Add the start address
        sta PPUADDR ; Store high byte

        tya ; Copy the row (which is in y) to a
        ; x32
        asl
        asl
        asl
        asl
        asl
        stx ppu_tmp ; Save the column into a temporary variable because 6502 cannot perform ORA on X
        ora ppu_tmp ; Combines A and column into one byte
        sta PPUADDR ; Store the low byte
        rts
    .endproc

    ; X = column, Y = row, ppu_num_lo = value
    .proc ppu_draw_8bit
        jsr ppu_set_cursor ; Set the cursor at the correct ppu address
        lda #0
        sta ppu_num_hi ; Store the high byte in A
        ldy #2 ; Start at the 100s (prints 3 digits)
        jmp ppu_draw_digits
    .endproc

    ; X = column, Y = row, ppu_num_lo/hi = 16-bit value
    .proc ppu_draw_16bit
        jsr ppu_set_cursor ; Set the cursor at the correct ppu address
        ldy #0 ; Start at 10000s (prints 5 digits)
        jmp ppu_draw_digits
    .endproc

    .proc ppu_draw_digits
        @next:
            ldx #'0' ; Reset the value back to 0
        @loop:
            sec ; Set the carry flag for subtraction
            lda ppu_num_lo ; Load the low byte
            sbc pow10_lo, y ; Subtract value at index y in the table from A (Y = 4 => 10,000)
            sta ppu_tmp ; Store the result in a temporary variable

            ; No second SEC, only do that before the low byte.
            lda ppu_num_hi ; Load the high byte
            sbc pow10_hi, y ; Subtract value at index y in the table from A (Y = 4 => 10,000)
            bcc @draw_digit

            sta ppu_num_hi ; Put the result of the subtraction in the real value
            lda ppu_tmp ; Bring back the result of the low byte
            sta ppu_num_lo ; Put the result of the subtraction in the real value
            inx ; Increment the digit
            bne @loop
        @draw_digit:
            stx PPUDATA ; Push the digit to the ppu
            iny ; Increment y
            cpy #4
            bne @next ; if Y hasn't reached the final digit, continue to the next

            lda ppu_num_lo
            clc ; Clear the carry flag for addition
            adc #'0'
            sta PPUDATA
            rts
    .endproc


    ; Unused right now, I don't know if we will use this in the future?
    .proc ppu_draw_text
        bit PPUSTATUS ; Reset PPUADR latch, the next write is treated as the high byte.

        ; High byte = $20 + (row >> 3)
        tya ; Copy the row (which is in y) to a
        ; Row is now in a
        ; Convert into tile coordinates by diving by 2, 3 times
        lsr a
        lsr a
        lsr a
        clc ; Clear the carry flag prior to addition
        adc #$20 ; Gives the start of the nametable ($2000), which gives $20, $21, $22 or $23
        sta PPUADDR ; Send the high byte to PPUADDR

        ; Low byte = ((row & 7) << 5) | col
        tya ; Copy the original row back into a
        ; x32, x2^5
        asl a
        asl a
        asl a
        asl a
        asl a
        stx ppu_tmp ; Save the column into a temporary variable because 6502 CPU can't perform ORA on X register.
        ora ppu_tmp ; Combines A and column (ppu_tmp) into one byte
        sta PPUADDR ; Sends the low byte to PPUADDR

        ; Write characters until 0 byte
        ldy #0 ; Reset y so we can use it as a loop index

        @loop:
            lda (ppu_text_ptr), y ; Read the 16-bit base address and add y to it, it then loads that character's byte into A
            beq @done ; .asciiz automatically puts a 0 at the end of the string. When lda reads '0' the zero flag is set and it jumps out of the loop
            sta PPUDATA ; Write the character in the PPUDATA, PPU automatically moves the cursor one tile to the right every write
            iny ; Move to the next character in the string
            bne @loop ; Go back to the top of the loop
        @done:
            rts
    .endproc ; ppu_draw_text

; End segment CODE


.endif ; PPU_S