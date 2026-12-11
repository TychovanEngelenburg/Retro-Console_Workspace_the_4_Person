; Handle logic updates and drawing while in the main menu state.
.ifndef MENU_STATE_S
MENU_STATE_S = 1

.include "input.s"
.include "gameplay/gameplay.s"

.segment "CODE"

.proc onenter_menu

	lda #SELECTED_NEW_GAME
	sta menu_selection
	sta menu_selection_old
	jmp DrawMenuScreen

.endproc

.proc update_menu

	lda menu_selection
	sta menu_selection_old
	ldx #SELECTED_NEW_GAME
	ldy #SELECTED_GAME_MODES
	jsr UpdateMenuSelection

	lda menu_selection
	cmp menu_selection_old
	beq @CheckButton
	jsr RedrawMenuBox

	@CheckButton:

		jsr IsButtonPressed
		beq @Done
		lda menu_selection
		cmp #SELECTED_NEW_GAME
		beq @Play
		cmp #SELECTED_GAME_MODES
		beq @GameModes
		rts

	@Play:

		jmp StartNewGame

	@GameModes:

		; The Game Modes screen is not implemented yet.

	@Done:

		rts

.endproc

.endif ; MENU_STATE_S
