; =============================
; Include file with macros (used like C++ preprocessor defines)
; This is mainly used for simplifying usage of interfaces.
;
; Contributors: 
; Tim Strobbe, Tycho van E. 
; =============================

.ifndef MACROS_INC
MACROS_INC = 1

; Drawing

; =============================  
; DRAW_SPRITE(xpos, ypos, tile, attr)
; 
; Set ppu sprite drawing arguments  and push a new sprite for this frame.
;
; Parameters:
;   xpos = Horizontal position the sprite will be drawn at
;   ypos = Vertical position the sprite will be drawn at (%FF = off screen)
;   tile = Index on loaded pattern table. These indexes can be found in constants.s
;   attr = Settings for this sprite. These can be masked using SPRITE masks in constants.s
;           (example attr: #(SPRITE_PALETTE_0 | SPRITE_FLIP_HORIZONTAL).
; =============================  
.macro DRAW_SPRITE xpos, ypos, tile, attr
    lda xpos
    sta ppu_sprite_x

    lda tile
    sta ppu_sprite_tile
    
    lda attr
    sta ppu_sprite_attr
    
    lda ypos
    sta ppu_sprite_y

    jsr ppu_push_sprite
.endmacro ; DRAW_SPRITE



; =============================  
; Set the PPUADDR to the given 16 bit adress
; =============================  
.macro SET_PPUADDR adress
    lda #>adress
    sta PPUADDR     ; Write high byte
    lda #<adress
    sta PPUADDR     ; Write low byte 
.endmacro ; SET_PPUADDR

.macro DRAW_STAT startColumn, startRow, stat
    lda stat ; Load the desired stat's value into A
    sta ppu_num_lo ; Store that value in the low byte
    ldx startColumn ; Store the column in X
    ldy startRow ; Store the row in Y
    jsr ppu_draw_8bit
.endmacro

.macro DRAW_STAT_16 startColumn, startRow, stat
    lda stat ; Load the desired stat's low byte value into A
    sta ppu_num_lo ; Store that value into the low byte
    lda stat + 1 ; Load the desired stat's high byte value into A
    sta ppu_num_hi ; Store that value into the hight byte
    ldx startColumn ; Store the column in X
    ldy startRow ; Store the row in Y
    jsr ppu_draw_16bit
.endmacro

; Unused right now, I don't know if we will use this in the future?
.macro DRAW_TEXT column, row, text_addr
    ; Low byte
    lda #<(text_addr)
    sta ppu_text_ptr
    ; High byte
    lda #>(text_addr)
    sta ppu_text_ptr + 1

    ldx column
    ldy row
    jsr ppu_draw_text
.endmacro

.macro CHANGE_STATE state
    lda state
    sta next_state
    jsr change_gamestate
.endmacro

.endif ; MACROS_INC