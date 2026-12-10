; contributions by Georgi

.ifndef MENU_STATE_S
MENU_STATE_S = 1

.include "input.s"
.include "gameplay/gameplay.s"



.segment "CODE"
    .proc onenter_menu
        rts
    .endproc

    .proc update_menu
        jsr IsStartPressed
        beq @StartNotPressed
            jmp StartNewGame ; Start new game, do not continue updating
        @StartNotPressed:

        rts
    .endproc

    .proc draw_menu
        rts
    .endproc

    .proc onexit_menu
        rts
    .endproc
; endsegment CODE

.endif ; MENU_STATE_S