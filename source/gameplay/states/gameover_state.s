; ==========================================
; Handle logic updates and drawing while in the gameover state
;
; Contributors: 
; Georgi Georgiev, Tycho van E. 
; =============================

.ifndef GAMEOVER_STATE_S
GAMEOVER_STATE_S = 1

.include "constants.inc"
.include "macros.inc"
.include "input.s"



.segment "CODE"
    ; TEMPORARILY DISABLED SINCE NOT IN USE
    ; ; =============================
    ; ; Handle what happens when game shifts to this state
    ; ; =============================
    ; .proc onenter_gameover
    ;     rts
    ; .endproc ; onenter_gameover



    ; =============================
    ; Update runtime logic
    ; =============================
    .proc update_gameover
        jsr IsStartPressed
        beq @StartNotPressed
            CHANGE_STATE #STATE_MENU
            rts ; Do not continue updating
        @StartNotPressed:

        rts
    .endproc ; update_gameover



    ; =============================
    ; Set drawing data used for sprites
    ; =============================
    .proc draw_gameover
        ; Draw the playing state
        jsr draw_playing

        ; TODO: Draw paused text over top of playing state
        rts
    .endproc ; draw_gameover



    ; =============================
    ; Handle on screen text drawing (called in NMI)
    ; =============================
    .proc draw_hud_gameover
        rts
    .endproc ; draw_hud_playing



    ; TEMPORARILY DISABLED SINCE NOT IN USE
    ; ; =============================
    ; ; Handle what happens when game shifts out of this state
    ; ; =============================
    ; .proc onexit_gameover
    ;     rts
    ; .endproc ; onexit_gameover
; endsegment CODE

.endif ; GAMEOVER_STATE_S