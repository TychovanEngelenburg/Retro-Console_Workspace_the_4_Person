; Contributors: Georgi, Aslan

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

    lda enemy_type,x
    cmp #MOVE_HORIZONTAL
    beq @Horizontal
    cmp #MOVE_VERTICAL
    beq @Vertical
    cmp #MOVE_CIRCULAR
    beq @Circular
    jmp @Continue

@Horizontal:
    jsr MoveEnemyHorizontal
    jmp @Continue

@Vertical:
    jsr MoveEnemyVertical
    jmp @Continue

@Circular:
    jsr MoveEnemyCircular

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

; ==========================================
; Circular movement
; X = current enemy index
; ==========================================

.proc MoveEnemyCircular
    stx circularEnemyIndex

    ; Advance the phase
    lda enemy_progress,x
    clc
    adc enemy_speed,x
    sta enemy_progress,x

    ; Calculate X offset: radius * cos( phase ) / 128
    lda enemy_progress,x
    jsr GetCosine
    sta factorB

    ldx circularEnemyIndex
    lda enemy_distance,x
    sta factorA
    jsr Multiply8x8

    ; Round the product before dividing by 128
    clc
    lda productLower8
    adc #$40
    sta productLower8
    lda productHigher8
    adc #$00
    sta productHigher8

    ; product >> 7 = integer pixel offset
    lda productLower8
    asl
    lda productHigher8
    rol
    sta circularOffset

    ldx circularEnemyIndex
    lda trigonometrySign
    bne @SubtractX

@AddX:
    lda enemy_origin_x,x
    clc
    adc circularOffset
    sta enemy_x,x
    jmp @CalculateY

@SubtractX:
    lda enemy_origin_x,x
    sec
    sbc circularOffset
    sta enemy_x,x

@CalculateY:
    ; Calculate Y offset: radius * sin( phase ) / 128
    ldx circularEnemyIndex
    lda enemy_progress,x
    jsr GetSine
    sta factorB

    ldx circularEnemyIndex
    lda enemy_distance,x
    sta factorA
    jsr Multiply8x8

    ; Round the product before dividing by 128
    clc
    lda productLower8
    adc #$40
    sta productLower8
    lda productHigher8
    adc #$00
    sta productHigher8

    lda productLower8
    asl
    lda productHigher8
    rol
    sta circularOffset

    ldx circularEnemyIndex
    lda trigonometrySign
    bne @SubtractY

@AddY:
    lda enemy_origin_y,x
    clc
    adc circularOffset
    sta enemy_y,x
    jmp @Done

@SubtractY:
    lda enemy_origin_y,x
    sec
    sbc circularOffset
    sta enemy_y,x

@Done:
    ; The trig and multiply routines use X, so restore the enemy index
    ldx circularEnemyIndex
    rts
.endproc

; ==========================================
; Draw all active enemies
; ==========================================
.proc DrawEnemies
    ldx #0

@NextEnemy:
    cpx #MAX_ENEMIES
    bcs @Done

    cpx enemy_count
    bcs @Done

    ; Skip inactive enemies
    lda enemy_y, x
    cmp #$FF
    beq @SkipEnemy

    ; Set sprite position
    lda enemy_x, x
    sta ppu_sprite_x

    lda enemy_y, x
    sta ppu_sprite_y

    ; Preserve X during drawing
    txa
    pha

    DRAW_SPRITE ppu_sprite_x, ppu_sprite_y, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2)

    pla
    tax

@SkipEnemy:
    inx
    jmp @NextEnemy

@Done:
    rts
.endproc

.endif ; ENEMY_UPDATE_S
