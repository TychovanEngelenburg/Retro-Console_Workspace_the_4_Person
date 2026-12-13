.ifndef GAMEPLAY_S
GAMEPLAY_S = 1

.include "nes_lib/constants/constants.inc"
.include "nes_lib/macros.inc"
.include "game/gameplay/timer.s"
.include "game/level/level_loader.s"



.segment "CODE"
    ; ==========================================
    ; StartNewGame
    ; Reset progress and enter gameplay
    ; ==========================================
    .proc StartNewGame
        jsr reset_timer

        lda #0
        sta player_deaths   ; Reset death counter low byte
        sta player_deaths+1 ; reset death counter high byte
        sta current_level   ; Start from the first level

        ; Enter playing state
        CHANGE_STATE #STATE_PLAYING

        ; Restore the gameplay palette after the menu palette.
        jsr ppu_disable
        jsr ppu_load_palette

        ; Load level, player, enemies, pickups
        jmp load_current_level
    .endproc

    .proc KillPlayer
        ; Player died: increment death counter low byte
        inc player_deaths

        ; if low byte didn't overflow skip high byte
        bne @PlaySound
        ; Low byte overflowed (255 -> 0)
        inc player_deaths+1

        @PlaySound:
            PLAY_SFX #SFX_DEATH ; Play the death sound effect

            ; Restart current level
            jmp load_current_level
    .endproc

.endif; GAMEPLAY_S