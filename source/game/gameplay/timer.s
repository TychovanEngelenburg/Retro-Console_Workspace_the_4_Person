.ifndef TIMER_S
TIMER_S = 1

; =============================
; Toggle-able timer 
;
; Contributors: 
; Tycho van E. 
; =============================

.include "nes_lib/constants/constants.inc"

.segment "ZEROPAGE"
    current_time: .res 16
    frame_count: .res 1
; endsegment ZEROPAGE

.segment "CODE"

    .proc update_timer
        inc frame_count

        lda frame_count
        cmp #FRAMES_PER_SECOND
        bne @NoUpdateSeconds

        @PerSecond:
            lda #0
            sta frame_count

            clc
            lda current_time    ; Load low byte
            adc #$01            ; Add 1 (second)
            sta current_time    ; Store new low byte

            lda current_time + 1    ; Load high byte
            adc #$00                ; Add carry from low byte overflow
            sta current_time + 1    ; Store new high byte
        ;

        @NoUpdateSeconds:
        
        rts
    .endproc ; update_timer

    .proc reset_timer
        ; Set all timer registers to 0
        lda #0
        sta frame_count        
        sta current_time 
        sta current_time + 1
        rts
    .endproc ; reset_timer
; endsegment CODE

.endif ; TIMER_S