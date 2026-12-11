; contributions by Georgi and Tim

.ifndef INPUT_S ; Include guard
INPUT_S = 1
.include "level/player.s"

.segment "CODE"
    .proc read_input
        ; Input Detection
        ; Move the last parsed buttons to old
        lda buttons 
        sta buttons_old 
        
        ; Ready input detection
        lda #1
        sta CONTROLLER1     ; strobe on: the controller captures the button states
        sta buttons   ; Reset buttons to %00000001

        lsr a       ; Shift A right, its value is now %00000000
        sta CONTROLLER1   ; Strobe off, buttons can now be read sequentially

        @read_input:
            lda CONTROLLER1         ; next button arrives in bit 0
            lsr a             ; shift bit 0 to carry
            rol buttons       ; shift carry into buttons
            bcc @read_input   ; if carry == 0

            rts
        .endproc


        ; ==========================================
        ; Handle player movement
        ; ==========================================
        .proc update_player_input
        ; Check if A was pressed this frame specifically
        lda buttons
        and #BUTTON_LEFT
        beq LEFT_NOT_PRESSED   ; if left == 0
            jsr player_move_left
            lda player_died_this_frame
            bne RETURN
    
            ; lda rectAX ; get the current X position
            ; sec ; set the carry flag, for substraction
            ; sbc #1 ; move 1 to the left
            ; sta player_next_x ; Store the desired new position in the right variable
            ; lda rectAY
            ; sta player_next_y ; The y position is unchanged here, we just load it in the right variable.
            ; jsr is_position_walkable ; Do position check
            ; beq LEFT_NOT_PRESSED ; The zero flag is set, meaing movement is blocked, move on
            ; lda player_next_x ; Bring the wanted position back
            ; sta rectAX ; store the new position


        LEFT_NOT_PRESSED:
            lda buttons
            and #BUTTON_RIGHT
            beq RIGHT_NOT_PRESSED
                jsr player_move_right
                lda player_died_this_frame
                bne RETURN

                ; lda rectAX ; get current x position
                ; clc ; clear carry for addition
                ; adc #1 ; add one to the accumulator
                ; sta player_next_x ; Store the desired new position in the right variable
                ; lda rectAY
                ; sta player_next_y ; The y position is unchanged here, we just load it in
                ; jsr is_position_walkable ; Do position check
                ; beq RIGHT_NOT_PRESSED ; The zero flag is set, meaing movement is blocked, move on
                ; lda player_next_x ; Bring the wanted position back
                ; sta rectAX ; store the new position
        
        RIGHT_NOT_PRESSED:
            lda buttons
            and #BUTTON_UP
            beq UP_NOT_PRESSED
                jsr player_move_up
                lda player_died_this_frame
                bne RETURN

                ; lda rectAY ; get current y position
                ; sec ; set carry flag for substraction
                ; sbc #1 ; move 1 up
                ; sta player_next_y ; Store the desired new position in the right variable
                ; lda rectAX
                ; sta player_next_x ; The x position is unchanged here, we just load it in
                ; jsr is_position_walkable ; Do position check
                ; beq UP_NOT_PRESSED ; The zero flag is set, meaning movement is blocked, move on
                ; lda player_next_y ; Bring the wanted position back
                ; sta rectAY ; store the new position

        UP_NOT_PRESSED:
            lda buttons
            ; eor #$ff        ; Invert: 1 = not held last frame
            ; and buttons     ; Keep only buttons that are held
            and #BUTTON_DOWN
            beq RETURN
                jsr player_move_down
                lda player_died_this_frame
                bne RETURN

                ; lda rectAY ; get current y position
                ; clc ; clear the carry flag for addition
                ; adc #1 ; add 1 to the accumulator
                ; sta player_next_y ; Store the desired new position in the right variable
                ; lda rectAX
                ; sta player_next_x ; The x position is unchanged here, we just load it in
                ; jsr is_position_walkable ; Do position check
                ; beq RETURN ; The zero flag is set, meaning movement is blocked, move on
                ; lda player_next_y ; Bring the wanted position back
                ; sta rectAY ; store the new position

        RETURN:
        @Done:
            rts
    .endproc



; ==========================================
; Detect a new press of the Start button
; A = 1 if newly pressed, otherwise 0
; ==========================================
.proc IsStartPressed
    lda buttons
    and #BUTTON_START
    beq @NotPressed

    lda buttons_old
    and #BUTTON_START
    bne @NotPressed

    lda #1
    rts

@NotPressed:
    lda #0
    rts
.endproc

; End segment CODE
.endif ; INPUT_S