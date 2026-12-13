; ==========================================
; Handle logic updates and drawing while in the paused state
;
; Contributors: 
; Georgi Georgiev, Tycho van E. 
; =============================

.ifndef PAUSED_STATE_S
PAUSED_STATE_S = 1

.include "nes_lib/constants/constants.inc"
.include "resources/resources.inc"
.include "nes_lib/macros.inc"
.include "nes_lib/hardware/input.s"



.segment "CODE"
    ; =============================
    ; Handle what happens when game shifts to this state
    ; =============================
    .proc onenter_paused
         ; Save the six map tiles underneath the pause label.
        lda #PAUSE_TEXT_X
        sta map_tile_x
        lda #PAUSE_TEXT_Y
        sta map_tile_y
        jsr get_tile_offset

        clc
        lda map_selected_addr
        adc map_tile_offset_out
        sta paused_text_ptr
        lda map_selected_addr + 1
        adc map_tile_offset_out + 1
        sta paused_text_ptr + 1

        ldy #0
        @SaveTiles:
            lda (paused_text_ptr), y
            sta paused_tile_backup, y
            iny
        ;
        
        cpy #6
        bne @SaveTiles

        ; Draw the label with rendering disabled, then resume normal rendering.
        jsr ppu_disable
        jsr ppu_wait_vblank
        
        DRAW_TEXT #13, #14, text_paused

        jmp ppu_enable
    .endproc



    ; =============================
    ; Update runtime logic
    ; =============================
    .proc update_paused
        ; Check if pause input, if so go back to playing state
        jsr IsStartPressed
        beq @StartNotPressed
            ; Change state to playing
            CHANGE_STATE #STATE_PLAYING
            rts ; Do not continue updating
        @StartNotPressed:

        rts
    .endproc



    ; =============================
    ; Set drawing data used for sprites
    ; =============================
    .proc draw_paused   
        ; Draw the playing state
        jsr draw_playing
        rts
    .endproc



    ; =============================
    ; Handle on screen text drawing (called in NMI)
    ; =============================
    .proc draw_hud_paused
            ; Draw the playing hud
        ; jsr draw_hud_playing
        DRAW_TEXT #PAUSE_TEXT_X, #PAUSE_TEXT_Y, text_paused

        rts
    .endproc ; draw_hud_paused



    ; =============================
    ; Handle what happens when game shifts out of this state
    ; =============================
    .proc onexit_paused
        ; Restore the original map tiles so resuming does not leave a hole in the map.
        jsr ppu_disable
        jsr ppu_wait_vblank

        lda #0
        sta paused_text_index

        @RestoreTiles:
            ldx paused_text_index
            lda paused_tile_backup, x
            sta ppu_num_lo

            txa
            clc
            adc #PAUSE_TEXT_X
            tax
            ldy #PAUSE_TEXT_Y
            lda ppu_num_lo
            jsr WriteMenuTile

            inc paused_text_index
        ;

        lda paused_text_index
        cmp #6
        bne @RestoreTiles

        jmp ppu_enable

    .endproc
; endsegment CODE

.endif ; PAUSED_STATE_S