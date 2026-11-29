; Contributors: Aslan, Georgi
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
            lda #1
            rts
        ;

        @NoCollision:
            lda #0
            rts
        ;
    .endproc ; CollisionRectangles
; endsegment CODE