.ifndef GAMEPLAY_S
GAMEPLAY_S = 1

.include "constants.inc"
.include "macros.inc"
.include "gameplay/timer.s"
.include "level/level_loader.s"



.segment "CODE"
    ; ==========================================
    ; StartNewGame
    ; Reset progress and enter gameplay
    ; ==========================================
    .proc StartNewGame
        jsr reset_timer

        lda #0
        sta player_deaths   ; Reset death counter
        sta current_level   ; Start from the first level

        ; Enter playing state
        CHANGE_STATE #STATE_PLAYING

        ; Load level, player, enemies, pickups
        jmp load_current_level
    .endproc
.endif; GAMEPLAY_S