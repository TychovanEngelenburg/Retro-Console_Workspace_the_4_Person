; Contributors: Georgi

.ifndef ENEMY_UPDATE_S
ENEMY_UPDATE_S = 1

.segment "CODE"

; ==========================================
; UpdateEnemies
; Updates every active enemy once per frame
; ==========================================

.proc UpdateEnemies
    ldx #0

@NextEnemy:
    cpx enemy_count
    bcs @Done

    lda enemy_type, X
    cmp #MOVE_HORIZONTAL
    bne @CheckVertical
    jsr MoveEnemyHorizontal
    jmp @Continue

@CheckVertical:
    cmp #MOVE_VERTICAL
    bne @Continue
    jsr MoveEnemyVertical

@Continue:
    inx
    jmp @NextEnemy

@Done:
    rts
.endproc

; ==========================================
; Horizontal movement
; X = current enemy index
; ==========================================

.proc MoveEnemyHorizontal
    ; Calculate left boundary
    lda enemy_origin_x, X
    sec
    sbc enemy_distance,X
    sta enemy_min

    ; Calculate right boundary
    lda enemy_origin_x, X
    clc
    adc enemy_distance, X
    sta enemy_max

    ; Check Movement direction
    lda enemy_direction, X
    bne @MoveLeft

@MoveRight:
    ;Move towards right boundary
    lda enemy_x, X
    clc
    adc enemy_speed, X

    ; Clamp at the right boundary
    bcs @ReachedRight
    cmp enemy_max
    bcs @ReachedRight

    sta enemy_x, X
    rts

@ReachedRight:
    lda enemy_max
    sta enemy_x,X

    lda #1
    sta enemy_direction, X
    rts

@MoveLeft:
    ; Move toward the left boundary
    lda enemy_x,X
    sec
    sbc enemy_speed,X

    ; Clamp at the left boundary
    bcc @ReachedLeft
    cmp enemy_min
    bcc @ReachedLeft
    beq @ReachedLeft

    sta enemy_x,X
    rts

@ReachedLeft:
    lda enemy_min
    sta enemy_x, X

    lda #0
    sta enemy_direction, X
    rts


.endproc

; ==========================================
; Vertical movement
; X = current enemy index
; ==========================================

.proc MoveEnemyVertical

    ;Calculate top boundary
    lda enemy_origin_y, X
    sec
    sbc enemy_distance, X
    sta enemy_min

    ; Calculate bottom boundary
    lda enemy_origin_y, X
    clc
    adc enemy_distance, X
    sta enemy_max

    ; Check movement Direction
    lda enemy_direction, X
    bne @MoveUp

@MoveDown:
    lda enemy_y, X
    clc
    adc enemy_speed,X

    bcs @ReachedBottom
    cmp enemy_max
    bcs @ReachedBottom

    sta enemy_y, X
    rts

@ReachedBottom:
    lda enemy_max
    sta enemy_y, X

    lda #1
    sta enemy_direction, X
    rts

@MoveUp:
    lda enemy_y,X
    sec
    sbc enemy_speed,X

    bcc @ReachedTop
    cmp enemy_min
    bcc @ReachedTop
    beq @ReachedTop

    sta enemy_y, X
    rts

@ReachedTop:
    lda enemy_min
    sta enemy_y,X

    lda #0
    sta enemy_direction,X
    rts


.endproc

.endif ; ENEMY_UPDATE_S