; Handle logic updates and drawing while in the game-over state.
.ifndef GAMEOVER_STATE_S
GAMEOVER_STATE_S = 1

.include "constants.inc"
.include "macros.inc"
.include "input.s"

.segment "CODE"

.proc onenter_gameover

	lda #SELECTED_NEW_GAME
	sta menu_selection
	sta menu_selection_old
	jmp DrawMenuScreen

.endproc

.proc update_gameover

	lda menu_selection
	sta menu_selection_old
	ldx #SELECTED_MENU
	ldy #SELECTED_NEW_GAME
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
		beq @PlayAgain
		lda menu_selection
		cmp #SELECTED_MENU
		beq @GoToMenu

	@Done:

		rts

	@PlayAgain:

		jmp StartNewGame

	@GoToMenu:

		CHANGE_STATE #STATE_MENU
		rts

.endproc

.endif ; GAMEOVER_STATE_S
