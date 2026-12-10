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
        .byte 4*8, 14*8
        .byte 27*8, 13*8, 3*8, 4*8  ; Goal definition (X, Y, Width, Height)
        .word Level1Pickups
        .word Level1Enemies
    ;

    Level1Enemies:
        .byte 3  ; Number of Enemies
        .byte 160, 100, MOVE_HORIZONTAL, 40, 1
        .byte 60, 80, MOVE_VERTICAL, 30, 2
        .byte 200, 120, MOVE_CIRCULAR, 20, 1
    ;

    Level1Pickups:
        ; Number of pickups
        .byte 0
        .byte 10*8, 14*8
    ;
; endsegment RODATA
.endif ; LEVEL_1_INC