; =============================
; Level definition that holds all relevant information for loading this level.
;
; Contributors:
; Georgi, Tycho van E.
; =============================


.ifndef LEVEL_3_INC
LEVEL_3_INC = 1

.segment "RODATA"
    Level3:
        .word WorldMap3             ; World map file
        .byte 2*8, 15*8             ; Player spawnpos (X, Y)
        .byte 28*8, 8*8, 3*8, 13*8  ; Goal definition (X, Y, Width, Height)
        .word Level3Pickups         ; Pickups
        .word Level3Enemies         ; Enemies
    ;

    Level3Enemies:
        .byte 4  ; Number of Enemies

        ; Enemy definitions
        .byte 10*8, 14*8, MOVE_VERTICAL, 40, 1
        .byte 10*8, 18*8, MOVE_VERTICAL, 40, 1
        .byte 9*8,  24*8, MOVE_VERTICAL, 40, 1
        .byte 9*8,  20*8, MOVE_VERTICAL, 40, 1
        .byte 22*8, 14*8, MOVE_VERTICAL, 40, 1
        .byte 22*8, 18*8, MOVE_VERTICAL, 40, 1
    ;

    Level3Pickups:
        ; Number of pickups
        .byte 1 
        .byte 16*8, 13*8
    ;
; endsegment RODATA
.endif ; LEVEL_3_INC