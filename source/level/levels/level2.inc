; =============================
; Level definition that holds all relevant information for loading this level.
;
; Contributors:
; Georgi, Tycho van E.
; =============================


.ifndef LEVEL_2_INC
LEVEL_2_INC = 1

.segment "RODATA"
    Level2:
        .word WorldMap2
        .byte 100, 100
        .word Level2Enemies
    ;

    Level2Enemies:
        .byte 4  ; Number of Enemies
        .byte 10*8, 14*8, MOVE_VERTICAL, 40, 1
        .byte 10*8, 18*8, MOVE_VERTICAL, 40, 1

        .byte 22*8, 14*8, MOVE_VERTICAL, 40, 1
        .byte 22*8, 18*8, MOVE_VERTICAL, 40, 1
    ;
; endsegment RODATA
.endif ; LEVEL_2_INC