; =============================
; Handling the "finish" trigger zone. 
; When the player touches this (and is valid for level completion)
; it will trigger an event.
;
; Contributors:
; Tycho van E.
; =============================

.ifndef GOAL_S
GOAL_S = 1

.include "collision/rectangle_rectangle.s"
.include "constants.inc"



.segment "ZEROPAGE"
    ; Goal hitbox definitions
    goal_hit_x: .res 1
    goal_hit_y: .res 1
    goal_hit_width:  .res 1
    goal_hit_height: .res 1
; endsegment ZEROPAGE



.segment "CODE"
    ; =============================
    ; Events
    ; =============================
    .proc event_goal_triggered
        ; Advance to next level
        jsr increase_level

        ; If the final level was completed,
        ; don't load another level
        lda game_state
        cmp #STATE_PLAYING
        bne @Skip_Loading

        jsr load_current_level

@Skip_Loading:
    rts
   .endproc ; event_goal_triggered
    

    ; =============================
    ; Check if the player is 
    ; colliding with the goal and all pickups are collected
    ; 
    ; Carry set = valid collision
    ; Calls event_goal_triggered on valid collision
    ; =============================
    .proc check_goal     
        ; Prepare rectA for collisions as player
        jsr player_to_rect_a

        ; Prepare rectB for collisions as goal
        lda goal_hit_x      ; Store xPos
        sta rectBX
        
        lda goal_hit_y      ; Store yPos
        sta rectBY
        
        lda goal_hit_width  ; Store Width
        sta rectBWidth
        
        lda goal_hit_height ; Store Height
        sta rectBHeight



        ; Check Rectangle Overlap
        jsr CollisionRectangles
        bcc @InvalidTrigger ; No carry == collision == not valid to trigger
  
        ; Loop through pickups to check if all are disabled (off-screen)
        ldx #0 ; Load to be used as pickup index in loop
        @LoopPickups:
            ; Check if loop still in range
            cpx pickup_count 
            bcs @ValidTrigger

            ; Check if pickup is on screen, if not, collision is not valid
            lda pickup_pos_y, x
            cmp #$FF                ; Y == 255 == off-screen
            bne @InvalidTrigger 

            ; Go back to loop start, x++
            inx  
            jmp @LoopPickups
        ;
      
        @ValidTrigger:
            sec ; Set carry flag as indicator
            jsr event_goal_triggered
            rts
        ;

        @InvalidTrigger:
            clc ; Clear carry flag as indicator
            rts
        ;
    .endproc ; check_goal

; endsegment CODE

.endif ; GOAL_S