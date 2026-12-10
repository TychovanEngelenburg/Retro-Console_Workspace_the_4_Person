; ==========================================
; Handle logic updates and drawing while in the paused state
;
; Contributors: 
; Georgi Georgiev, Tycho van E. 
; =============================

.ifndef PAUSED_STATE_S
PAUSED_STATE_S = 1

.include "constants.inc"
.include "macros.inc"
.include "input.s"



.segment "CODE"
    ; TEMPORARILY DISABLED SINCE NOT IN USE
    ; ; =============================
    ; ; Handle what happens when game shifts to this state
    ; ; =============================
    ; .proc onenter_paused
    ;     rts
    ; .endproc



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

        ; TODO: Draw paused text over top of playing state
        rts
    .endproc



    ; =============================
    ; Handle on screen text drawing (called in NMI)
    ; =============================
    .proc draw_hud_paused
        jsr draw_hud_playing
        rts
    .endproc ; draw_hud_paused



    ; TEMPORARILY DISABLED SINCE NOT IN USE
    ; ; =============================
    ; ; Handle what happens when game shifts out of this state
    ; ; =============================
    ; .proc onexit_paused
    ;     rts
    ; .endproc
; endsegment CODE

.endif ; PAUSED_STATE_S