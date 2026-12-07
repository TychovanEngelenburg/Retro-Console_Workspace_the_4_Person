; =============================
; Level definition that holds all relevant information for loading this level.
;
; Contributors:
; Georgi, Tycho van E.
; =============================


.ifndef LEVEL_4_INC
LEVEL_4_INC = 1

.segment "RODATA"
    Level4:
        .word WorldMap4             ; World map file
        .byte 2*8, 15*8             ; Player spawnpos (X, Y)
        .byte 28*8, 8*8, 3*8, 13*8  ; Goal definition (X, Y, Width, Height)
        .word Level4Pickups         ; Pickups
        .word Level4Enemies         ; Enemies
    ;

    Level4Enemies:
        .byte 12  ; Number of Enemies

        ; Enemy definitions
        .byte 8*8, 10*8, MOVE_CIRCULAR, 30, 3
        .byte 8*8, 15*8, MOVE_HORIZONTAL, 30, 2
        .byte 8*8, 20*8, MOVE_CIRCULAR, 30, 3
        .byte 8*8, 25*8, MOVE_HORIZONTAL, 30, 2
        .byte 16*8, 10*8, MOVE_CIRCULAR, 30, 3
        .byte 16*8, 15*8, MOVE_VERTICAL, 30, 2
        .byte 16*8, 20*8, MOVE_CIRCULAR, 30, 3
        .byte 16*8, 25*8, MOVE_VERTICAL, 30, 2
        .byte 24*8, 10*8, MOVE_CIRCULAR, 30, 3
        .byte 24*8, 15*8, MOVE_HORIZONTAL, 30, 2
        .byte 24*8, 20*8, MOVE_CIRCULAR, 30, 3
        .byte 24*8, 25*8, MOVE_HORIZONTAL, 30, 2
        



    ;

    Level4Pickups:
        ; Number of pickups
        .byte 6
        .byte 16*8, 9*8
        .byte 16*8, 12*8
        .byte 16*8, 15*8
        .byte 16*8, 18*8
        .byte 16*8, 21*8
        .byte 16*8, 24*8

    ;
; endsegment RODATA
.endif ; LEVEL_4_INC