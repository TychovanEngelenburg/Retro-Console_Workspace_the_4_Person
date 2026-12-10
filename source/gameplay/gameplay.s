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

    jsr KillPlayer


	@Done:
    	rts

.endproc

.proc KillPlayer

    ; Player died: increment death counter
    inc player_deaths

    lda #0 ; sound effect index ( 0 = first effect track in testEffect.s )
    ldx #FAMISTUDIO_SFX_CH0
    jsr famistudio_sfx_play

    ; Restart current level
    jsr load_current_level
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
