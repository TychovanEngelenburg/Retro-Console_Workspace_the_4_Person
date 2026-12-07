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

.endif ; MACROS_INC