; Contributors: Georgi

.ifndef ENEMY_LOADER_S
ENEMY_LOADER_S = 1

.segment "CODE"

; ==========================================
; LoadEnemies function
; takes input:
;   enemy_data_ptr = address of enemy data
; 
; uses the data format of:
;   the first byte is number of enemies
;   then it has 5 bytes per enemy each storing their:
;   XPOS, YPOS, Type of movement, Distance they travel from origin, Speed
; ==========================================



.proc LoadEnemies
    ; Read the number of enemies
    ldy #0
    lda (enemy_data_ptr), Y

    ; limit the amount of possibly loaded enemies to zeropage's MAX_ENEMIES
    cmp #(MAX_ENEMIES +1)
    bcc @CountValid
    lda #MAX_ENEMIES

@CountValid:
    sta enemy_count

    ; X = enemy index
    ; Y = position in enemy data
    ldx #0
    ldy #1

@LoadNext:
    cpx enemy_count
    bcs @Done

    ; Starting xPos
    lda (enemy_data_ptr),Y
    sta enemy_origin_x, X
    sta enemy_x, X
    iny

    ; Starting yPos
    lda (enemy_data_ptr), Y
    sta enemy_origin_y, X
    sta enemy_y, X
    iny

    ;Movement Type
    lda (enemy_data_ptr), Y
    sta enemy_type, X
    iny

    ; Movement Distance
    lda (enemy_data_ptr), Y
    sta enemy_distance, X
    iny

    ; Movement Speed
    lda (enemy_data_ptr), Y
    sta enemy_speed, X
    iny

    ; Reset Movement State
    lda #0
    sta enemy_direction, X
    sta enemy_progress, X

    ; Next Enemy
    inx
    jmp @LoadNext

@Done:
    rts

.endproc

.proc ClearEnemies

    ; No active enemies
    lda #0
    sta enemy_count

    ; Move all enemy sprites offscreen
    lda #$FF
    ldx #0

@ClearNext:
    sta enemy_y, X

    inx
    cpx #MAX_ENEMIES
    bcc @ClearNext

    rts
.endproc



.endif ; ENEMY_LOADER_S