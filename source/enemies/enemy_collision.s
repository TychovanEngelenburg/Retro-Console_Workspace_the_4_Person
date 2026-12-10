; Contributors: Georgi
.ifndef ENEMY_COLLISION_S
ENEMY_COLLISION_S = 1

.segment "CODE"

.proc CheckEnemyCollisions
    ; Set 6x6 hitbox dimensions
    lda #6
    sta rectAWidth
    sta rectAHeight
    sta rectBWidth
    sta rectBHeight

    lda player_pos_x
    sta rectAX
    
    lda player_pos_y
    sta rectAY

    ; Center player hitbox inside 8x8 sprite
    inc rectAX
    inc rectAY

    ldx #0

@NextEnemy:
    cpx enemy_count
    bcs @NoCollision

    ;Center Enemy HitBox Inside 8x8 Sprite
    lda enemy_x,X
    clc
    adc #1
    sta rectBX

    lda enemy_y,X
    clc
    adc #1
    sta rectBY
    
    ; Check Rectangle Overlap
    jsr CollisionRectangles

    bcs @Collision

    inx 
    jmp @NextEnemy

@Collision:
    ; restore player sprite coordinates
    dec rectAX
    dec rectAY
    lda #1

    rts

@NoCollision:
     ; restore player sprite coordinates
    dec rectAX
    dec rectAY
    lda #0

    rts

.endproc

.endif ; ENEMY_COLLISION_S