.ifndef CHEATCODE_S
CHEATCODE_S = 1

.include "nes_lib/constants_internal.inc"
.include "nes_lib/hardware/input.s"
.include "game/memory/zeropage.s"

.segment "RODATA"
    ; Constant defined here since cheatcode.s is a debug/developer tool.
    CODE_LENGTH = 9
    CheatCode:
        .byte BUTTON_UP
        .byte BUTTON_UP

        .byte BUTTON_DOWN
        .byte BUTTON_DOWN
        
        .byte BUTTON_LEFT
        .byte BUTTON_RIGHT
        
        .byte BUTTON_LEFT
        .byte BUTTON_RIGHT
        
        .byte BUTTON_B
        .byte BUTTON_A
        
        ; .byte BUTTON_START ; removed as to not cause issues with pausing
    ;
; endsegment RODATA



.segment "ZEROPAGE"

    current_step: .res 1

; endsegment ZEROPAGE



.segment "CODE"
    .proc update_debug_cheatcheck
    
        ; Get newly pressed buttons
        lda buttons
        eor buttons_old
        and buttons

        ; No new button pressed
        beq @Done

        ; Check if the pressed button matches the current step
        ldx current_step
        cmp CheatCode, x
        beq @CorrectButton


        ; Incorrect button: reset sequence
        lda #0
        sta current_step

        ; Check if this button starts a new sequence
        lda buttons
        eor buttons_old
        and buttons

        cmp CheatCode
        bne @Done

        inc current_step
        rts


        @CorrectButton:
            inc current_step

            ; Check if the entire sequence was entered
            lda current_step
            cmp #CODE_LENGTH
            bne @Done

            ; Reset sequence
            lda #0
            sta current_step

            ; Attempt to advance to the next level
            jsr increase_level
            bcc @Done

            ; Load the next level
            jmp load_current_level
        ;    

        
        @Done:
            rts
        ;
        
    .endproc ; update_debug_cheatcheck
; endsegment CODE

.endif ; CHEATCODE_S