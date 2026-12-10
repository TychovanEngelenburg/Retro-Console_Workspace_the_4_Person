; =============================
; Level definition that holds all relevant information for loading this level.
;
; Contributors:
; Georgi, Tycho van E.
; =============================


.ifndef LEVEL_5_INC
LEVEL_5_INC = 1

.segment "RODATA"
    Level5:
        .word WorldMap5             ; World map file
        .byte 16*8, 7*8             ; Player spawnpos (X, Y)
        .byte 3*8, 17*8, 1*8, 13*8  ; Goal definition (X, Y, Width, Height)
        .word Level5Pickups         ; Pickups
        .word Level5Enemies         ; Enemies
    ;

    Level5Enemies:
        .byte 8  ; Number of Enemies

        ; Enemy definitions
        .byte 16*8, 18*8, MOVE_CIRCULAR, 0, 3
        .byte 16*8, 18*8, MOVE_CIRCULAR, 10, 3
        .byte 16*8, 18*8, MOVE_CIRCULAR, 20, 3
        .byte 16*8, 18*8, MOVE_CIRCULAR, 30, 3
        .byte 16*8, 18*8, MOVE_CIRCULAR, 40, 3
        .byte 16*8, 18*8, MOVE_CIRCULAR, 50, 3
        .byte 16*8, 18*8, MOVE_CIRCULAR, 60, 3
        .byte 16*8, 18*8, MOVE_CIRCULAR, 70, 3



        
    ;

    Level5Pickups:
        ; Number of pickups
        .byte 4
        .byte 16*8, 9*8
        .byte 16*8, 25*8
        .byte 24*8, 22*8
        .byte 11*8, 11*8


    ;
; endsegment RODATA
.endif ; LEVEL_5_INC