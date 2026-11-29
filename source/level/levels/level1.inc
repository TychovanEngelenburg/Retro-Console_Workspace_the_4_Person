; =============================
; Level definition that holds all relevant information for loading this level.
;
; Contributors:
; Georgi, Tycho van E.
; =============================


.ifndef LEVEL_1_INC
LEVEL_1_INC = 1

.segment "RODATA"
    Level1:
        .word WorldMap1
        .byte 100, 100
        .word Level1Enemies
    ;

    Level1Enemies:
        .byte 3  ; Number of Enemies
        .byte 160, 100, MOVE_HORIZONTAL, 40, 1
        .byte 60, 80, MOVE_VERTICAL, 30, 2
        .byte 200, 120, MOVE_CIRCULAR, 20, 1
    ;
; endsegment RODATA
.endif ; LEVEL_1_INC