; contributions by Georgi


.ifndef GAME_STATES_S
GAME_STATES_S = 1

.include "gameplay/timer.s"

.segment "CODE"

; ==========================================
; StartNewGame
; Reset progress and enter gameplay
; ==========================================
.proc StartNewGame
    ; Reset death counter
    lda #0
    sta player_deaths

    jsr reset_timer

    ; Start from the first level
    sta current_level


    ; Enter playing state
    lda #STATE_PLAYING
    sta game_state

    ; Load level, player, enemies, pickups
    jsr load_current_level

    rts
.endproc


; ==========================================
; ReturnToMenu
; Return to main menu state
; ==========================================
.proc ReturnToMenu
    lda #STATE_MENU
    sta game_state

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


; ==========================================
; Main Menu
; ==========================================
.proc UpdateMenu
    jsr IsStartPressed
    beq @Done

    jsr StartNewGame

@Done:
    rts
.endproc


; ==========================================
; Game Over
; ==========================================
.proc UpdateGameOver
    jsr IsStartPressed
    beq @Done

    jsr ReturnToMenu

@Done:
    rts
.endproc

.endif ; GAME_STATES_S