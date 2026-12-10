; contributions by Georgi

.ifndef GAMEOVER_STATE_S
GAMEOVER_STATE_S = 1

.include "constants.inc"
.include "macros.inc"
.include "input.s"



.segment "CODE"
    .proc onenter_gameover
        rts
    .endproc ; onenter_gameover

    .proc update_gameover
        jsr IsStartPressed
        beq @StartNotPressed
            CHANGE_STATE #STATE_MENU
            rts ; Do not continue updating
        @StartNotPressed:

        rts
    .endproc ; update_gameover

    .proc draw_gameover
        ; Draw the playing state
        jsr draw_playing

        ; TODO: Draw paused text over top of playing state
        rts
    .endproc ; draw_gameover

    .proc onexit_gameover
        rts
    .endproc ; onexit_gameover
; endsegment CODE

.endif ; GAMEOVER_STATE_S