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
        .byte 9  ; Number of Enemies
        .byte 7*8, 14*8, MOVE_VERTICAL, 40, 2
        .byte 10*8, 14*8, MOVE_VERTICAL, 40, 2
        .byte 13*8, 14*8, MOVE_VERTICAL, 40, 2
        .byte 16*8, 14*8, MOVE_VERTICAL, 40, 2
        .byte 19*8, 14*8, MOVE_VERTICAL, 40, 2
        .byte 22*8, 14*8, MOVE_VERTICAL, 40, 2
        .byte 15*8, 10*8, MOVE_HORIZONTAL, 80, 2
        .byte 15*8, 18*8, MOVE_HORIZONTAL, 80, 2
        .byte 15*8, 14*8, MOVE_HORIZONTAL, 80, 2


    ;

    Level1Pickups:
        ; Number of pickups
        .byte 2
        
        .byte 18*8, 17*8
        .byte 6*8, 10*8


    ;
; endsegment RODATA
.endif ; LEVEL_1_INC