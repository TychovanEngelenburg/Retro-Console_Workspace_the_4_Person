; Contributors: Aslan, Georgi, Tycho
.ifndef RECTANGLE_RECTANGLE_S
RECTANGLE_RECTANGLE_S = 1

.segment "CODE"
    .proc CollisionRectangles
        ; A right edge vs B left edge
        lda rectAX
        clc
        adc rectAWidth
        bcs @CheckBRight
        cmp rectBX
        bcc @NoCollision
        beq @NoCollision

        @CheckBRight:
            ; B right edge vs A left edge
            lda rectBX
            clc
            adc rectBWidth
            bcs @CheckABottom
            cmp rectAX
            bcc @NoCollision
            beq @NoCollision
        ;

        @CheckABottom:
            ; A bottom edge vs B top edge
            lda rectAY
            clc
            adc rectAHeight
            bcs @CheckBBottom
            cmp rectBY
            bcc @NoCollision
            beq @NoCollision
        ;
        
        @CheckBBottom:
            ; B bottom edge vs A top edge
            lda rectBY
            clc
            adc rectBHeight
            bcs @Collision
            cmp rectAY
            bcc @NoCollision
            beq @NoCollision
        ;

        @Collision:
            sec
            rts
        ;

        @NoCollision:
            clc
            rts
        ;
    .endproc ; CollisionRectangles


    .proc player_to_rect_a
        lda player_pos_x            ; Store xPos
        clc
        adc #PLAYER_HIT_OFFSET_X    ; Account for hitbox offset
        sta rectAX

        lda player_pos_y            ; Store yPos     
        clc
        adc #PLAYER_HIT_OFFSET_Y    ; Account for hitbox offset
        sta rectAY

        lda #PLAYER_HIT_WIDTH   ; Store Width
        sta rectAWidth   
        
        lda #PLAYER_HIT_HEIGHT  ; store Height
        sta rectAHeight

        rts
    .endproc ; player_to_rect_a
; endsegment CODE

.endif ; RECTANGLE_RECTANGLE_S
