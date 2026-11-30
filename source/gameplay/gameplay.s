.ifndef GAMEPLAY_S
GAMEPLAY_S = 1

.segment "CODE"

.proc UpdateGameplay
    ; Only Update if game is playing
    lda game_state
    bne @Done
    
    ;Check if player touched an enemy
    jsr CheckEnemyCollisions
    beq @Done

    ;Player Died
    dec player_lives
    lda #0 ; sound effect index (0 = first effect track in testEffect.s)
    ldx #FAMISTUDIO_SFX_CH0
    jsr famistudio_sfx_play

    ;Check if player has any lives left
    lda player_lives
    beq @GameOver

    ; Restart current level
    jsr increase_level ; for debug purposes cycle to the next level
    jsr load_current_level
    ; jsr RestartCurrentLevel

    rts

@GameOver:
    jsr famistudio_music_stop
    lda #1 ; TODO: look into bitmasking this
    sta game_state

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

    ; ; Temporary Level 1 spawn position
    ; lda #100
    ; sta player_pos_x
    ; sta player_pos_y

    ; ;Reload Level 1 Enemies
    ; lda #<Level1Enemies
    ; sta enemy_data_ptr

    ; lda #>Level1Enemies
    ; sta enemy_data_ptr+1

    ; jsr LoadEnemies
    rts

.endproc

.endif; GAMEPLAY_S