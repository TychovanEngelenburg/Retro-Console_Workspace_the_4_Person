; ==========================================
; Handle logic updates and drawing while in the main menu state
;
; Contributors: 
; Aslan, Georgi Georgiev, Tycho van E. 
; =============================

.ifndef MENU_STATE_S
MENU_STATE_S = 1

.include "nes_lib/constants/constants.inc"
.include "nes_lib/macros.inc"
.include "nes_lib/hardware/input.s"
.include "game/gameplay/gameplay.s"
.include "game/ui/menu_ui.s"



.segment "CODE"
    ; =============================
    ; Handle what happens when game shifts to this state
    ; =============================
    .proc onenter_menu
        lda #SELECTED_NEW_GAME
        sta menu_selection
        sta menu_selection_old
        jmp DrawMenuScreen
    .endproc



    ; =============================
    ; Update runtime logic
    ; =============================
    .proc update_menu
        lda menu_selection
        sta menu_selection_old

        ldx #SELECTED_NEW_GAME
        ldy #SELECTED_GAME_MODES
        jsr UpdateMenuSelection

        lda menu_selection
        cmp menu_selection_old
        beq @CheckStartPressed ; Skip redraw if no change in selection

        
        jsr RedrawMenuBox

        @CheckStartPressed:
            jsr IsStartPressed
            beq @StartNotPressed
                lda menu_selection ; Load current selected button

                cmp #SELECTED_NEW_GAME 
                beq @Play

                cmp #SELECTED_GAME_MODES   
                beq @ChangeMode
            @StartNotPressed:
        ;
        rts

        ; Handle start button
        @Play:
            jmp StartNewGame
        ;

        @ChangeMode:
            lda game_modes
            eor #MODE_LAVAWALL
            sta game_modes
            jmp RedrawMenuMode
        ;
    .endproc



    ; =============================
    ; Set drawing data used for sprites
    ; =============================
    .proc draw_menu
        rts
    .endproc



    ; =============================
    ; Handle on screen text drawing (called in NMI)
    ; =============================
    .proc draw_hud_menu
        rts
    .endproc ; draw_hud_menu



    ; =============================
    ; Handle what happens when game shifts out of this state
    ; =============================
    .proc onexit_menu
        rts
    .endproc
; endsegment CODE

.endif ; MENU_STATE_S