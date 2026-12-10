; ==========================================
; Handle logic updates and drawing while in the main menu state
;
; Contributors: 
; Georgi Georgiev, Tycho van E. 
; =============================

.ifndef MENU_STATE_S
MENU_STATE_S = 1

.include "input.s"
.include "gameplay/gameplay.s"



.segment "CODE"
    ; TEMPORARILY DISABLED SINCE NOT IN USE
    ; ; =============================
    ; ; Handle what happens when game shifts to this state
    ; ; =============================
    ; .proc onenter_menu
    ;     rts
    ; .endproc



    ; =============================
    ; Update runtime logic
    ; =============================
    .proc update_menu
        jsr IsStartPressed
        beq @StartNotPressed
            jmp StartNewGame ; Start new game, do not continue updating
        @StartNotPressed:

        rts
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



    ; TEMPORARILY DISABLED SINCE NOT IN USE
    ; ; =============================
    ; ; Handle what happens when game shifts out of this state
    ; ; =============================
    ; .proc onexit_menu
    ;     rts
    ; .endproc
; endsegment CODE

.endif ; MENU_STATE_S