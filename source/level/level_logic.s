; =============================
; Script that handles logic relating to the level
;
; Contributors: 
; Tycho van E. 
; =============================

.ifndef LEVEL_LOGIC_S
LEVEL_LOGIC_S = 1



.segment "ZEROPAGE"
    lvl_selected_addr: .res 2     ; 16 bit pointer to level definition 

    lvl_world_x: .res 1     ; World position input
    lvl_world_y: .res 1     ; World position input
    lvl_tile_x:  .res 1     ; Output for world_to_tile.    Input for get_selected_attributes
    lvl_tile_y:  .res 1     ; Output for world_to_tile.    Input for get_selected_attributes

    lvl_tile_offset_out: .res 2    ; Tile index based on selected x and y. Output from get_tile_offset

    lvl_tile_pointer:    .res 2    ; Internal pointer to selected address + offset
    lvl_tile_attr_out:   .res 1    ; Output from get_selected_attributes


    lvl_move_x: .res 1 ; Desired x position of the player
    lvl_move_y: .res 1 ; Desired y position of the player
    lvl_right_x: .res 1 ; X position of the player's right-most pixel
    lvl_bottom_y: .res 1 ; Y position of the player's bottom-most pixel

; endsegment ZEROPAGE



.segment "CODE"
    ; =============================
    ; First get tile offset, then write related attributes into output.
    ; 
    ; Example of how you could this:
    ;   LDA lvl_attributes_out
    ;   AND #TILE_WALL
    ;   BEQ handle_wall_hit 
    ; =============================
    .proc get_selected_attributes
        jsr get_tile_offset

        clc 

        ; Add offset to address, low byte
        lda lvl_selected_addr
        adc lvl_tile_offset_out
        sta lvl_tile_pointer

        ; Add offset to address, high byte
        lda lvl_selected_addr    + 1
        adc lvl_tile_offset_out  + 1
        sta lvl_tile_pointer     + 1
        
        ; Get tile attributes
        ldy #$00 ; Add empty Y to tile pointer, indirect accessing requires Y register use 
        lda (lvl_tile_pointer), Y
        sta lvl_tile_attr_out

        rts
    .endproc ; get_selected_attributes



    ; =============================
    ; Get tile offset based on grid x and y pos,
    ; write it into output.
    ; =============================
    .proc  get_tile_offset
        ; Add y pos selected tile * 32 (Y * SCREEN_TILE_WIDTH) 
        lda lvl_tile_y  ; Set low byte to y pos
        sta lvl_tile_offset_out 

        lda #$00            ; clear high byte
        sta lvl_tile_offset_out + 1

        ; Shift lvl_tile_offset left 5x, this multiplies by 32 (SCREEN_TILE_WIDTH)
        .repeat 5
            ASL lvl_tile_offset_out         ; Shift low byte left 
            ROL lvl_tile_offset_out + 1     ; Rotate overflow carry frol low byte into high
        .endrepeat
 
        clc         ; Make sure theres no carry

        lda lvl_tile_offset_out
        adc lvl_tile_x  ; Add x pos selected tile to low byte
        sta lvl_tile_offset_out
        
        lda lvl_tile_offset_out + 1     ; Add any carry to the high byte
        adc #$00
        sta lvl_tile_offset_out + 1

        rts
    .endproc


    ; =============================
    ; Convert world_x and world_y to grid tile positions
    ; Store these in tile_x and tile_y
    ; When out of bounds tiles wrap around to the other side of the screen
    ; =============================
    .proc world_to_tile
        lda lvl_world_x
        lsr     ; /= 2
        lsr     ; /= 2
        lsr     ; /= 2
        and #(SCREEN_TILE_WIDTH - 1) ; functions as x = x % 32 
        sta lvl_tile_x


        ; Convert world Y position to tile Y position
        lda lvl_world_y
        lsr     ; /= 2
        lsr     ; /= 2
        lsr     ; /= 2

        ; wrap y to 30 
        @wrap_check_y:
        cmp SCREEN_TILE_HEIGHT
        bcc @valid_y ; if y < tile height

        ; else
        SEC
        SBC SCREEN_TILE_HEIGHT  ; y -= tile height
        jmp @wrap_check_y       ; repeat check until no longer out of set bounds
        
        @valid_y:

        sta lvl_tile_y

        rts
    
    .endproc ; world_to_tile



        ; TODO IN FUTURE:
    ; Only check in direction player is moving.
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
       lda lvl_move_x ; Load the player's x position in the level
       clc ; Prepare for addition
       adc #(PLAYER_HIT_SIZE - 1) ; Calculate the Top Right position
       bcs @blocked ; If the top right position is outside of the screen the movement should be blocked.
       sta lvl_right_x ; Store that position in the variable

       ; Preparing bottom y position for calculation
       lda lvl_move_y ; Load the player's y positon in the level
       clc ; Prepare for additon
       adc #(PLAYER_HIT_SIZE - 1) ; Calculate the Bottom Left position
       bcs @blocked ; If the bottom left position is outside of the screen the movement should be blocked.
       sta lvl_bottom_y ; Store that position in the variable

       ; Top Left check (lvl_move_x, lvl_move_y)
       lda lvl_move_x ; Load the player's x position
       sta lvl_world_x ; Store that position in the world x position
       lda lvl_move_y ; Load the player's y position
       sta lvl_world_y ; Store that psotion in the world y position
       jsr is_point_walkable ; Perform the walkable check
       beq @blocked ; If the zero flag is set, jump ahead, aka point is not walkable

       ; Top Right check (lvl_right_x, lvl_move_y)
       lda lvl_right_x ; Load the player's right x position
       sta lvl_world_x ; Store that position in the world x position
       lda lvl_move_y ; Load the player's top y position
       sta lvl_world_y ; Store that position in the world y position
       jsr is_point_walkable ; Perform the walkable check
       beq @blocked ; If the zero flag is set, jump ahead, aka point is not walkable

       ; Bottom Left check (lvl_move_x, lvl_bottom_y)
       lda lvl_move_x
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
   .endproc ; is_position_walkable
; endsegment CODE


.endif ; LEVEL_LOGIC_S