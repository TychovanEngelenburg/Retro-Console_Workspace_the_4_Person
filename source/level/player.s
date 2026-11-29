.ifndef PLAYER_S
PLAYER_S = 1

.include "level_logic.s"


.segment "ZEROPAGE"
    player_pos_x : .res 1
    player_pos_y : .res 1

    player_pos_x_subp : .res 1
    player_pos_y_subp : .res 1

    ; lvl_right_x : .res 1
    ; lvl_bottom_y : .res 1

    ; player_next_x : .res 1
    ; player_next_y : .res 1
; endsegment ZEROPAGE

.segment "CODE"
    .proc is_point_walkable
        lda lvl_world_y ; load into A and divide by 8
        lsr     ; /= 2
        lsr     ; /= 2
        lsr     ; /= 2

       cmp #SCREEN_TILE_HEIGHT
       bcs @blocked ; The screen only has 30 rows, so you cannot move below that
       sta lvl_tile_y ; Store the calculated tile in a variable

        lda lvl_world_x  ; load into A and divide by 8
        lsr     ; /= 2
        lsr     ; /= 2
        lsr     ; /= 2

       sta lvl_tile_x

       jsr get_selected_attributes
       lda lvl_tile_attr_out

       ; Only allow the movement if the tile is a walkable tile or a start/finish tile.
       cmp #TILE_WALKABLE
       beq @walkable
       cmp #TILE_START_FINISH
       beq @walkable

       @blocked: ; Sets the zero flag to 1
           lda #0
           rts
       @walkable: ; Sets the zero flag to 0
           lda #1
           rts
   .endproc ; is_point_walkable

   .proc is_position_walkable
       ; Preparing right x position for calculation
       lda player_next_x ; Load the player's x position in the level
       clc ; Prepare for addition
       adc #(PLAYER_HIT_SIZE - 1) ; Calculate the Top Right position
       bcs @blocked ; If the top right position is outside of the screen the movement should be blocked.
       sta lvl_right_x ; Store that position in the variable

       ; Preparing bottom y position for calculation
       lda player_next_y ; Load the player's y positon in the level
       clc ; Prepare for additon
       adc #(PLAYER_HIT_SIZE - 1) ; Calculate the Bottom Left position
       bcs @blocked ; If the bottom left position is outside of the screen the movement should be blocked.
       sta lvl_bottom_y ; Store that position in the variable

       ; Top Left check (player_next_x, player_next_y)
       lda player_next_x ; Load the player's x position
       sta lvl_world_x ; Store that position in the world x position
       lda player_next_y ; Load the player's y position
       sta lvl_world_y ; Store that psotion in the world y position
       jsr is_point_walkable ; Perform the walkable check
       beq @blocked ; If the zero flag is set, jump ahead, aka point is not walkable

       ; Top Right check (lvl_right_x, player_next_y)
       lda lvl_right_x ; Load the player's right x position
       sta lvl_world_x ; Store that position in the world x position
       lda player_next_y ; Load the player's top y position
       sta lvl_world_y ; Store that position in the world y position
       jsr is_point_walkable ; Perform the walkable check
       beq @blocked ; If the zero flag is set, jump ahead, aka point is not walkable

       ; Bottom Left check (player_next_x, lvl_bottom_y)
       lda player_next_x
       sta lvl_world_x
       lda lvl_bottom_y
       sta lvl_world_y
       jsr is_point_walkable
       beq @blocked

       ; Bottom Right check (lvl_right_x, lvl_bottom_y)
       lda lvl_right_x
       sta lvl_world_x
       lda lvl_bottom_y
       sta lvl_world_y
       jsr is_point_walkable
       beq @blocked

       lda #1 ; Set the zero flag to 0, tell the caller that movement is allowed
       rts

       @blocked:
           lda #0 ; Set the zero flag to 1, tell the claler that movement is not allowed
           rts
        ;
   .endproc ; is_position_walkable







   ; Tycho's implementation
    .proc is_point_walkable_other
        jsr world_to_tile
        jsr get_selected_attributes

        ; Only allow the movement if the tile is a walkable tile or a start/finish tile.
        lda lvl_tile_attr_out
        cmp #TILE_WALL
        beq @blocked
        
        ; Set carry to 0 (walkable)
           clc
           rts
        ;

       @blocked: ; Set carry to 1 (not walkable)
           sec
           rts
        ;
    .endproc ; is_point_walkable_other


    .proc player_move_right
        ; Handle sub-pixel movement
        clc 
        lda player_pos_x_subp       ; Load subpixel pos
        adc #PLAYER_SPEED_SUBP      ; Add subpixel movement for this frame
        sta player_pos_x_subp       ; Store new position, while keeping its overflow as carry

        ; Handle pixel movement
        lda player_pos_x    ; Load the player's x position in the level
        adc #PLAYER_SPEED   ; Add movement for this frame + carry overflow from subpixel movement! 
        sta player_pos_x    ; Store new position

        ; Get right side collider x (x pos still loaded)
        clc                             ; Clear carry, it will not be needed
        adc #(PLAYER_HIT_WIDTH - 1)     ; Add player width to player x
        sta lvl_world_x                 ; Store that position in the world x position for tile checking

        ; Check if top right is in a walkable tile
        lda player_pos_y    ; Load the player's top y position
        sta lvl_world_y     ; Store that position in the world y position for tile checking
        jsr is_point_walkable_other     ; Store result as boolean bit in carry
        bcs @collision                  ; If collision skip to collision handling

        ; Check if bottom right is in a walkable tile
        clc
        lda player_pos_y                ; Load the player's top y position
        adc #(PLAYER_HIT_HEIGHT - 1)    ; Add player height to player y
        sta lvl_world_y                 ; Store that position in the world y position for tile checking

        jsr is_point_walkable_other     ; Store result as boolean bit in carry
        bcc @no_collision               ; If no collision, skip over collision handling

        @collision:
            jsr world_to_tile   ; Update tile from previously set world pos 
            jsr tile_to_world   ; Get the top left of the last loaded tile

            lda lvl_world_x
            sec
            sbc #PLAYER_HIT_WIDTH
            sta player_pos_x
        ;

        @no_collision:
            rts
        ; 
    .endproc

    .proc player_move_left
        ; Handle sub-pixel movement
        sec
        lda player_pos_x_subp       ; Load subpixel pos
        sbc #PLAYER_SPEED_SUBP      ; Subtract subpixel movement for this frame
        sta player_pos_x_subp       ; Store new position, while keeping its borrow as carry

        ; Handle pixel movement
        lda player_pos_x    ; Load the player's x position in the level
        sbc #PLAYER_SPEED   ; Subtract movement for this frame + borrow from subpixel movement!
        sta player_pos_x    ; Store new position
        sta lvl_world_x     ; Left side collider x is just the player x. Store it for tile checking

        ; Check if top left is in a walkable tile
        lda player_pos_y    ; Load the player's top y position
        sta lvl_world_y     ; Store that position in the world y position for tile checking
        jsr is_point_walkable_other     ; Store result as boolean bit in carry
        bcs @collision                  ; If collision skip to collision handling

        ; Check if bottom left is in a walkable tile
        clc
        lda player_pos_y                ; Load the player's top y position
        adc #(PLAYER_HIT_HEIGHT - 1)    ; Add player height to player y
        sta lvl_world_y                 ; Store that position in the world y position for tile checking

        jsr is_point_walkable_other     ; Store result as boolean bit in carry
        bcc @no_collision               ; If no collision, skip over collision handling

        @collision:
            lda lvl_world_x
            and #TILE_MASK          ; Left edge of the wall tile
            clc
            adc #TILE_SIZE          ; Right edge of the wall tile, player sits flush against it
            sta player_pos_x
            lda #$00
            sta player_pos_x_subp   ; Drop leftover subpixel movement
        ;

        @no_collision:
            rts
        ;
    .endproc

    .proc player_move_down
        ; Handle sub-pixel movement
        clc
        lda player_pos_y_subp       ; Load subpixel pos
        adc #PLAYER_SPEED_SUBP      ; Add subpixel movement for this frame
        sta player_pos_y_subp       ; Store new position, while keeping its overflow as carry

        ; Handle pixel movement
        lda player_pos_y    ; Load the player's y position in the level
        adc #PLAYER_SPEED   ; Add movement for this frame + carry overflow from subpixel movement!
        cmp #SCREEN_HEIGHT  ; The screen is 240 tall, not 256, so wrap manually
        bcc @no_wrap
        sbc #SCREEN_HEIGHT  ; Carry is already set by the cmp
        @no_wrap:
        sta player_pos_y    ; Store new position

        ; Get bottom side collider y (y pos still loaded)
        clc                             ; Clear carry, it will not be needed
        adc #(PLAYER_HIT_HEIGHT - 1)    ; Add player height to player y
        sta lvl_world_y                 ; Store that position in the world y position for tile checking

        ; Check if bottom left is in a walkable tile
        lda player_pos_x    ; Load the player's left x position
        sta lvl_world_x     ; Store that position in the world x position for tile checking
        jsr is_point_walkable_other     ; Store result as boolean bit in carry
        bcs @collision                  ; If collision skip to collision handling

        ; Check if bottom right is in a walkable tile
        clc
        lda player_pos_x                ; Load the player's left x position
        adc #(PLAYER_HIT_WIDTH - 1)     ; Add player width to player x
        sta lvl_world_x                 ; Store that position in the world x position for tile checking

        jsr is_point_walkable_other     ; Store result as boolean bit in carry
        bcc @no_collision               ; If no collision, skip over collision handling

        @collision:
            lda lvl_world_y
            and #TILE_MASK          ; Top edge of the wall tile
            sec
            sbc #PLAYER_HIT_HEIGHT  ; Player's bottom pixel sits in the last row before the wall
            sta player_pos_y
            lda #$00
            sta player_pos_y_subp   ; Drop leftover subpixel movement
        ;

        @no_collision:
            rts
        ;
    .endproc

    .proc player_move_up
        ; Handle sub-pixel movement
        sec                         ; Set carry so subtraction += 1
        lda player_pos_y_subp       ; Load subpixel pos
        sbc #PLAYER_SPEED_SUBP      ; Subtract subpixel movement for this frame
        sta player_pos_y_subp       ; Store new position, while keeping its borrow as carry

        ; Handle pixel movement
        lda player_pos_y    ; Load the player's y position in the level
        sbc #PLAYER_SPEED   ; Subtract movement for this frame + borrow from subpixel movement!
        bcs @no_wrap        ; No borrow means we did not go below 0
        sec
        sbc #(256 - SCREEN_HEIGHT)  ; Wrapped to 256-n, we want 240-n
        @no_wrap:
        sta player_pos_y    ; Store new position
        sta lvl_world_y     ; Top side collider y is just the player y. Store it for tile checking

        ; Check if top left is in a walkable tile
        lda player_pos_x    ; Load the player's left x position
        sta lvl_world_x     ; Store that position in the world x position for tile checking
        jsr is_point_walkable_other     ; Store result as boolean bit in carry
        bcs @collision                  ; If collision skip to collision handling

        ; Check if top right is in a walkable tile
        clc
        lda player_pos_x                ; Load the player's left x position
        adc #(PLAYER_HIT_WIDTH - 1)     ; Add player width to player x
        sta lvl_world_x                 ; Store that position in the world x position for tile checking

        jsr is_point_walkable_other     ; Store result as boolean bit in carry
        bcc @no_collision               ; If no collision, skip over collision handling

        @collision:
            lda lvl_world_y
            and #TILE_MASK          ; Top edge of the wall tile
            clc
            adc #TILE_SIZE          ; Bottom edge of the wall tile, player sits flush below it
            cmp #SCREEN_HEIGHT      ; Wall in the last row means the edge wraps to 0
            bcc @store
            sbc #SCREEN_HEIGHT
            @store:
            sta player_pos_y
            lda #$00
            sta player_pos_y_subp   ; Drop leftover subpixel movement
        ;

        @no_collision:
            rts
        ;
    .endproc


; endsegment CODE

.endif ; PLAYER_S 