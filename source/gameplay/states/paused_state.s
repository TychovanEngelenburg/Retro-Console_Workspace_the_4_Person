; contributions by Georgi

.ifndef PAUSED_STATE_S
PAUSED_STATE_S = 1

.include "constants.inc"
.include "macros.inc"
.include "input.s"



.segment "CODE"
    .proc onenter_paused
        rts
    .endproc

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

    .proc draw_paused   
        ; Draw the playing state
        jsr draw_playing

        ; TODO: Draw paused text over top of playing state
        rts
    .endproc

    .proc onexit_paused
        rts
    .endproc
; endsegment CODE

.endif ; PAUSED_STATE_S