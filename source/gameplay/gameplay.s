.ifndef GAMEPLAY_S
GAMEPLAY_S = 1

.include "constants.inc"
.include "macros.inc"
.include "gameplay/timer.s"
.include "level/level_loader.s"

.segment "CODE"

.proc StartNewGame

	jsr reset_timer
	lda #0
	sta player_deaths
	sta current_level
	CHANGE_STATE #STATE_PLAYING
	; Restore the gameplay palette after the menu palette.
	jsr ppu_disable
	jsr ppu_load_palette
	jmp load_current_level

.endproc

.proc KillPlayer

	inc player_deaths
	lda #1
	sta player_died_this_frame
	PLAY_SFX #SFX_DEATH
	jsr load_current_level
	rts

.endproc

.endif ; GAMEPLAY_S
