; ==========================================
; Handle state setting and updating
;
; Contributors:
; Georgi Georgiev, Tycho van E.
; =============================

.ifndef STATE_MACHINE_S
STATE_MACHINE_S = 1

.include "constants.inc"
.include "gameplay/states/menu_state.s"
.include "gameplay/states/playing_state.s"
.include "gameplay/states/paused_state.s"
.include "gameplay/states/gameover_state.s"
.include "gameplay/menu_ui.s"

.segment "ZEROPAGE"
    next_state:     .res 1
    game_state:     .res 1
; endsegment ZEROPAGE

.segment "CODE"
; =============================
; Change the gamestate to the selected and handle the necessary switch (if applicable).
; =============================
.proc change_gamestate

	lda next_state
	cmp game_state
	beq @Done
	sta game_state
	jsr onenter_state_current

	@Done:

		rts

.endproc

.proc onenter_state_current

	lda game_state

	cmp #STATE_MENU
	beq @Menu

	;cmp #STATE_PLAYING
	;beq @Playing

	;cmp #STATE_PAUSED
	;beq @Paused

	cmp #STATE_GAME_OVER
	beq @GameOver

	rts

	@Menu:

		jmp onenter_menu

	@GameOver:

		jmp onenter_gameover

.endproc

.proc update_state_current

	lda game_state

	cmp #STATE_MENU
	beq @Menu

	cmp #STATE_PLAYING
	beq @Playing

	cmp #STATE_PAUSED
	beq @Paused

	cmp #STATE_GAME_OVER
	beq @GameOver

	rts

	@Menu:

		jmp update_menu
		;

	@Playing:

		jmp update_playing
		;

	@Paused:

		jmp update_paused
		;

	@GameOver:

		jmp update_gameover
		;

.endproc

; =============================
; Set drawing data used for sprites
; =============================

.proc draw_state_current	; Menu and Game over don't use normal drawing so they have been removed

	; Prepare the OAM buffer.
	jsr ppu_clear_oam

	; Get the current game state and jump to its handler
	lda game_state

	cmp #STATE_PLAYING
	beq @Playing

	cmp #STATE_PAUSED
	beq @Paused

	rts

	; Handle drawing based on gotten state

	@Playing:

		jmp draw_playing
		;

	@Paused:

		jmp draw_paused
		;

.endproc ; draw_state_current

; =============================
; Handle on screen text drawing (called in NMI)
; =============================

.proc draw_hud_state_current	; Menu and Game over don't use normal drawing so they have been removed

	; Get the current game state and jump to its handler
	lda game_state

	cmp #STATE_PLAYING
	beq @Playing

	cmp #STATE_PAUSED
	beq @Paused

	rts

	; Handle drawing based on gotten state

	@Playing:

		jmp draw_hud_playing
		;

	@Paused:

		jmp draw_hud_paused
		;

.endproc

.endif ; STATE_MACHINE_S
