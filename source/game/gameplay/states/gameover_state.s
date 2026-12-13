; ==========================================
; Handle logic updates and drawing while in the gameover state
;
; Contributors: 
; Georgi Georgiev, Tycho van E. 
; =============================

.ifndef GAMEOVER_STATE_S
GAMEOVER_STATE_S = 1

.include "nes_lib/constants/constants.inc"
.include "nes_lib/macros.inc"
.include "nes_lib/hardware/input.s"



.segment "CODE"
    ; TEMPORARILY DISABLED SINCE NOT IN USE
    ; =============================
    ; Handle what happens when game shifts to this state
    ; =============================
    .proc onenter_gameover
    	lda #SELECTED_NEW_GAME
        sta menu_selection
        sta menu_selection_old
        jmp DrawMenuScreen
    .endproc ; onenter_gameover



    ; =============================
    ; Update runtime logic
    ; =============================
    .proc update_gameover
        lda menu_selection
        sta menu_selection_old
        
        ldx #SELECTED_MENU  
        ldy #SELECTED_NEW_GAME
        jsr UpdateMenuSelection

        lda menu_selection
        cmp menu_selection_old
        beq @CheckStartPressed

        jsr RedrawMenuBox

        @CheckStartPressed:
            jsr IsStartPressed
            beq @StartNotPressed
                lda menu_selection ; Load current selected button

                cmp #SELECTED_NEW_GAME
                beq @PlayAgain

                cmp #SELECTED_MENU
                beq @GoToMenu
            @StartNotPressed: 
        ;
        
        rts  

        ; Handle start button
        @PlayAgain:
            jmp StartNewGame
        ;
        @GoToMenu:
            CHANGE_STATE #STATE_MENU
            rts
        ;

    .endproc ; update_gameover



    ; =============================
    ; Set drawing data used for sprites
    ; =============================
    .proc draw_gameover
        rts
    .endproc ; draw_gameover



    ; =============================
    ; Handle on screen text drawing (called in NMI)
    ; =============================
    .proc draw_hud_gameover
        DRAW_STAT_16 #20, #8, player_deaths
        DRAW_STAT_16 #20, #9, current_time
        rts
    .endproc ; draw_hud_playing



    ; =============================
    ; Handle what happens when game shifts out of this state
    ; =============================
    .proc onexit_gameover
        rts
    .endproc ; onexit_gameover
; endsegment CODE

.endif ; GAMEOVER_STATE_S