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
        .word WorldMap2             ; World map file
        .byte 2*8, 15*8             ; Player spawnpos (X, Y)
        .byte 28*8, 8*8, 3*8, 13*8  ; Goal definition (X, Y, Width, Height)
        .word Level2Pickups         ; Pickups
        .word Level2Enemies         ; Enemies
    ;

    Level2Enemies:
        .byte 4  ; Number of Enemies

        ; Enemy definitions
        .byte 10*8, 14*8, MOVE_VERTICAL, 40, 1
        .byte 10*8, 18*8, MOVE_VERTICAL, 40, 1
        .byte 22*8, 14*8, MOVE_VERTICAL, 40, 1
        .byte 22*8, 18*8, MOVE_VERTICAL, 40, 1
    ;

    Level2Pickups:
        ; Number of pickups
        .byte 1 
        .byte 16*8, 12*8
    ;
; endsegment RODATA
.endif ; LEVEL_2_INC