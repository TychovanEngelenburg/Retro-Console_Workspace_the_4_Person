; contributions by Georgi


.ifndef GAME_STATES_S
GAME_STATES_S = 1

.segment "CODE"

; ==========================================
; StartNewGame
; Reset progress and enter gameplay
; ==========================================
.proc StartNewGame
    ; Reset death counter
    lda #0
    sta player_deaths

    ; Start from the first level
    sta current_level


    ; Enter playing state
    lda #STATE_PLAYING
    sta game_state
	
    ; Load level, player, enemies, pickups
	jsr ppu_disable
	jsr ppu_load_palette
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

	lda #SELECTED_NEW_GAME
    sta menu_selection

	jsr ClearScreen
    jsr DrawMenuText
    jsr DrawBox

    jsr ppu_wait_vblank
    jsr ppu_enable

    rts

.endproc

; ==========================================
; Detect a new press of the Start button
; A = 1 if newly pressed, otherwise 0
; ==========================================
.proc IsButtonPressed

	; First check whether either A or SELECT was already pressed since you only want fresh presses
    lda buttons_old
    and #BUTTON_A
    bne @NotPressed

    lda buttons_old
    and #BUTTON_SELECT
    bne @NotPressed
	
	; Then actually check whether they are currently pressed
    lda buttons
    and #BUTTON_A
    bne @Pressed

    lda buttons
    and #BUTTON_SELECT
    bne @Pressed

    lda #0		; Set zero flag to false ( 1 )
    rts

	@NotPressed:

	    lda #0		; Set zero flag to false ( 1 )
	    rts

	@Pressed:

		lda #1		; Set zero flag to true ( 0 )
		rts

.endproc

; ==========================================
; Change the currently selected ( not pressed ) button
; ==========================================

; X = lowest selection, Y = highest selection
.proc UpdateMenuSelection

    ; Check if Up is newly pressed
    lda buttons
    and #BUTTON_UP
    beq @CheckDown
    lda buttons_old
    and #BUTTON_UP
    bne @CheckDown

    cpx menu_selection
    beq @WrapUp
    dec menu_selection
    rts

@WrapUp:

    tya
    sta menu_selection
    rts

@CheckDown:

    ; Check if down is newly pressed
    lda buttons
    and #BUTTON_DOWN
    beq @Done
    lda buttons_old
    and #BUTTON_DOWN
    bne @Done

    cpy menu_selection
    beq @WrapDown
    inc menu_selection
    rts

	@WrapDown:

    	txa
    	sta menu_selection

	@Done:

    	rts

.endproc

; ==========================================
; Main Menu
; ==========================================

.proc UpdateMenu
    
	lda menu_selection
    sta menu_selection_old

    ldx #SELECTED_NEW_GAME
    ldy #SELECTED_GAME_MODES
    jsr UpdateMenuSelection

    lda menu_selection
    cmp menu_selection_old
    beq @CheckButton

    jsr ppu_disable
    jsr RemoveBox
    jsr DrawBox
    jsr ppu_wait_vblank
    jsr ppu_enable

	@CheckButton:

	    jsr IsButtonPressed
	    beq @Done

	    lda menu_selection
	    cmp #SELECTED_NEW_GAME
	    beq @PlayAgain

    ; Game Modes action to be made

	@PlayAgain:

		jsr StartNewGame

	@Done:

	    rts

.endproc


; ==========================================
; Game Over
; ==========================================
.proc UpdateGameOver

	lda menu_selection
    sta menu_selection_old

	ldx #SELECTED_MENU		; Lowest option to loop
	ldy #SELECTED_NEW_GAME	; Highest option to loop
	jsr UpdateMenuSelection	; Change which menu button is selected ( not yet pressed )

	lda menu_selection
    cmp menu_selection_old
    beq @CheckButton

    jsr ppu_disable
    jsr RemoveBox
    jsr DrawBox
    jsr ppu_wait_vblank
    jsr ppu_enable

	@CheckButton:

		jsr IsButtonPressed
	    beq @Done				; No button pressed so skip

		lda menu_selection
		cmp #SELECTED_NEW_GAME
		beq @PlayAgain

		lda menu_selection
		cmp #SELECTED_MENU
		beq @GoToMenu

	@PlayAgain:

		jsr StartNewGame
		jmp @Done

	@GoToMenu:

		jsr ReturnToMenu
		jmp @Done

	@Done:
		rts

.endproc

; ==========================================
; Drawing Procedures
; ==========================================

.proc ClearScreen

    jsr ppu_disable
    jsr ppu_clear_nametable ; Fill the nametable and attributes with tile 0

    ; Set all 16 background palette entries to NES black ($0F)
    bit PPUSTATUS           ; Reset the PPU address latch
    lda #$3F
    sta PPUADDR
    lda #$00
    sta PPUADDR             ; Palette address $3F00

    lda #$0F
    ldx #16

	@blackPalette:

	    sta PPUDATA
	    dex
	    bne @blackPalette
		
		bit PPUSTATUS
	    lda #$3F
	    sta PPUADDR
	    lda #$01
	    sta PPUADDR             ; Palette 0, color 1

	    lda #MENU_LIGHT_BLUE
	    sta PPUDATA				; 3F01
		sta PPUDATA				; 3F02

	    rts

.endproc

.proc WriteMenuTile

    pha
    bit PPUSTATUS

    ; High byte = $20 + (row / 8)
    tya
    lsr a
    lsr a
    lsr a
    clc
    adc #$20
    sta PPUADDR

    ; Low byte = (row * 32) + column
    tya
    asl a
    asl a
    asl a
    asl a
    asl a
    stx ppu_tmp
    ora ppu_tmp
    sta PPUADDR

    pla
    sta PPUDATA
    rts

.endproc

.proc DrawMenuText

    DRAW_TEXT #( MENUBOX1_X + (( MENUBOX_WIDTH - 23 ) / 2 )), #5, text_menu_title
    DRAW_TEXT #( MENUBOX1_X + (( MENUBOX_WIDTH - 4 ) / 2 )), #( MENUBOX1_Y + (( MENUBOX_HEIGHT - 1 ) / 2 )), text_menu_play
    DRAW_TEXT #( MENUBOX2_X + (( MENUBOX_WIDTH - 10 ) / 2 )), #( MENUBOX2_Y + (( MENUBOX_HEIGHT - 1 ) / 2 )), text_menu_modes

    rts

.endproc

.proc DrawGameOverText

    DRAW_TEXT #( MENUBOX1_X + (( MENUBOX_WIDTH - 7 ) / 2 )), #5, text_end_title
    DRAW_TEXT #( MENUBOX1_X + (( MENUBOX_WIDTH - 10 ) / 2 )), #( MENUBOX1_Y + (( MENUBOX_HEIGHT - 1 ) / 2 )), text_end_play_again
    DRAW_TEXT #( MENUBOX2_X + (( MENUBOX_WIDTH - 4 ) / 2 )), #( MENUBOX2_Y + (( MENUBOX_HEIGHT - 1 ) / 2 )), text_end_menu
    
	rts

.endproc

.proc DrawBox

    lda menu_selection
	cmp #SELECTED_NEW_GAME
	beq @Play
	cmp #SELECTED_GAME_MODES
	beq @Modes
	cmp #SELECTED_MENU
	beq @Modes
	rts

	@Play:

	    lda #MENUBOX1_X
	    sta menu_box_x
	    lda #MENUBOX1_Y
	    sta menu_box_y
	    jmp @SetTile

	@Modes:

	    lda #MENUBOX2_X
	    sta menu_box_x
	    lda #MENUBOX2_Y
	    sta menu_box_y

	@SetTile:

	    lda #MENUBOX_TILE
	    sta menu_box_tile
	    jmp DrawMenuBoxTiles

.endproc

.proc RemoveBox

	lda menu_selection_old
	cmp #SELECTED_NEW_GAME
	beq @Play
	cmp #SELECTED_GAME_MODES
	beq @Modes
	cmp #SELECTED_MENU
	beq @Modes
	rts

	@Play:

	    lda #MENUBOX1_X
	    sta menu_box_x
	    lda #MENUBOX1_Y
	    sta menu_box_y
	    jmp @SetTile

	@Modes:

	    lda #MENUBOX2_X
	    sta menu_box_x
	    lda #MENUBOX2_Y
	    sta menu_box_y

	@SetTile:

	    lda #MENUBOX_BLANK_TILE
	    sta menu_box_tile
	    jmp DrawMenuBoxTiles

.endproc

.proc DrawMenuBoxTiles

    lda menu_box_x
    clc
    adc #(MENUBOX_WIDTH - 1)
    sta menu_box_right

    lda menu_box_y
    clc
    adc #(MENUBOX_HEIGHT - 1)
    sta menu_box_bottom

    ; Top edge
    lda menu_box_x
    sta menu_box_col
	@Top:

	    ldx menu_box_col
	    ldy menu_box_y
	    lda menu_box_tile
	    jsr WriteMenuTile

	    lda menu_box_col
	    cmp menu_box_right
	    beq @BottomStart
	    inc menu_box_col
	    jmp @Top

    ; Bottom edge
	@BottomStart:

	    lda menu_box_x
	    sta menu_box_col

	@Bottom:

	    ldx menu_box_col
	    ldy menu_box_bottom
	    lda menu_box_tile
	    jsr WriteMenuTile

	    lda menu_box_col
	    cmp menu_box_right
	    beq @SidesStart
	    inc menu_box_col
	    jmp @Bottom

    ; Left and right edges between top and bottom
	@SidesStart:

	    lda menu_box_y
	    clc
	    adc #1
	    sta menu_box_row

	@Sides:

	    lda menu_box_row
	    cmp menu_box_bottom
	    beq @Done

	    ldx menu_box_x
	    ldy menu_box_row
	    lda menu_box_tile
	    jsr WriteMenuTile

	    ldx menu_box_right
	    ldy menu_box_row
	    lda menu_box_tile
	    jsr WriteMenuTile

	    inc menu_box_row
	    jmp @Sides

	@Done:

	    rts

.endproc
.endif ; GAME_STATES_S
