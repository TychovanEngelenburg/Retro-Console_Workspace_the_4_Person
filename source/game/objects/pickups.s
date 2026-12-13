; =============================
; Set up and handle pick-up behavior
;
; Contributors:
; Georgi, Tycho van E.
; =============================


.ifndef PICKUP_LOADER_S
PICKUP_LOADER_S = 1

.include "nes_lib/constants/constants.inc"



.segment "ZEROPAGE"
    ; number of pickups currently loaded
    pickup_count: .res 1

    ; current positions pickups
    pickup_pos_x: .res MAX_PICKUPS
    pickup_pos_y: .res MAX_PICKUPS

    ; Pointer to pickup definitions stored in ROM
    pickup_data_ptr: .res 2     

; endsegment ZEROPAGE



.segment "CODE"
    ; =============================
    ; Set up pickups according to data gotten from pickup_data_ptr
    ; =============================
    .proc load_pickups
        ldx #0 ; Load to be used as pickup index in loop
        ldy #0 ; Load to be used as pickup data offset
        
        ; Fetch and store pickup count for looping.
        lda (pickup_data_ptr), y
        sta pickup_count
        iny
        

        ; Loop through the active pickups while in range and prepare their data
        @LoopActive:
            ; Check if loop is still in range
            cpx #MAX_PICKUPS
            bcs @Done   

            ; Check if this pickup is meant to be active
            cpx pickup_count
            bcs @LoopInactive 


            ; Set pickup xPos
            lda (pickup_data_ptr),Y
            sta pickup_pos_x, x
            iny

            ; Set pickup yPos
            lda (pickup_data_ptr), Y
            sta pickup_pos_y, x
            iny


            ; Go back to start of loop, x++
            inx
            jmp @LoopActive
        ;


        ; Loop through the remainder of pickups which are not used this level.
        ; Hide them.
        @LoopInactive:
            ; Check if loop is still in range
            cpx #MAX_PICKUPS 
            bcs @Done   ; Exit loop


            ; Set position to 255 (off-screen), pickup inactive
            lda #$FF
            sta pickup_pos_x, x
            sta pickup_pos_y, x


            ; Go back to start of loop, x++
            inx
            jmp @LoopInactive
        ;


        @Done:
            rts
        ;

    .endproc



    ; =============================
    ; Loop through pickups and handle their collisions with the player.
    ; =============================
    .proc check_pickup_collisions     
        ; Prepare rectA as player
        jsr player_to_rect_a
        
        ; Set RectB width and height to pickup width and height, since this is the same for all pickups
        lda #PICKUP_HIT_HEIGHT  ; Store width
        sta rectBHeight

        lda #PICKUP_HIT_WIDTH   ; Store height
        sta rectBWidth


        ldx #0 ; Load to be used as pickup index in loop
        @PickupLoop:
            ; Check if still within looping range
            cpx #MAX_PICKUPS
            bcs @Done  ; x >= max pickups == carry set

            cpx pickup_count
            bcs @Done ; x >=  pickup_count == carry set

            ; Skip inactive pickups
            lda pickup_pos_y, x
            cmp #$FF    ; Y position 255 == offscreen/inactive 
            beq @NextPickup


            ; Load pickup hitbox X pos into RectBX for collision checking
            lda pickup_pos_x, x
            clc
            adc #PICKUP_HIT_OFFSET_X    ; Account for hitbox offset
            sta rectBX

            ; Load pickup hitbox Y pos into RectBY for collision checking
            lda pickup_pos_y, x
            clc
            adc #PICKUP_HIT_OFFSET_Y    ; Account for hitbox offset
            sta rectBY
            

            ; Check Rectangle Overlap
            jsr CollisionRectangles
            bcc @NextPickup    ; Carry set = collision

            ; Handle collision
            lda #$FF ; Set position offscreen
            sta pickup_pos_x, x
            sta pickup_pos_y, x

            txa ; Copy x into a
            pha ; Push a to the stack
            PLAY_SFX #SFX_PICKUP ; Sound effect playing uses X
            pla ; Pull a from the stack
            tax ; Copy a into x again

            ; Go back to loop start, x++
            @NextPickup:
                inx     
                jmp @PickupLoop
            ;
        ;

        @Done:
            rts
        ;
    .endproc



    .proc draw_pickups
        ldx #0

        @DrawPickups:
            ; Check if still within looping range
            cpx #MAX_PICKUPS
            bcs @Done
            
            cpx pickup_count
            bcs @Done
            
            ; Skip inactive pickups
            lda pickup_pos_y, x
            cmp #$FF    ; Y position 255 == offscreen/inactive 
            beq @NextPickup
            


            ; Use ppu_sprite as a proxy variable. This means it will later
            ; be set to itself in the DRAW_SPRITE macro and cost performance.
                lda pickup_pos_x, x
                sta ppu_sprite_x
                
                lda pickup_pos_y, x
                sta ppu_sprite_y
            ;

            txa
            pha
            DRAW_SPRITE ppu_sprite_x, ppu_sprite_y, #SPRITE_CIRCLE, #(SPRITE_PALETTE_3)
            pla
            tax

            ; Go back to loop start, x++
            @NextPickup:
            inx
            jmp @DrawPickups
            
        ;

        @Done:
            rts
        ;
    .endproc ; draw_pickups
; endsegment CODE

.endif ; PICKUP_LOADER_S