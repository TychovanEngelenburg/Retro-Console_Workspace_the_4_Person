.ifndef GAMEPLAY_S
GAMEPLAY_S = 1

.segment "CODE"

.proc UpdateGameplay
    ; Only update if game is playing
    lda game_state
    cmp #STATE_PLAYING
    bne @Done
    
    ;Check if player touched an enemy
    jsr CheckEnemyCollisions
    beq @Done

    ; Player died: increment death counter
    inc player_deaths

    PLAY_SFX #SFX_DEATH ; Play the death sound effect

    ; Restart current level
    jsr load_current_level

@Done:
    rts

.endproc

; ==========================================
; RestartCurrentLevel
; Reset player and enemy positions
; Keep remaining lives unchanged
; ==========================================

.proc RestartCurrentLevel
    jsr load_current_level
    rts

.endproc

.endif; GAMEPLAY_S