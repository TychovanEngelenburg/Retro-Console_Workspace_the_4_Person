; Contributors: Aslan

; Shared menu input and background-screen drawing helpers.
.ifndef MENU_UI_S
MENU_UI_S = 1

.include "nes_lib/constants_internal.inc"
.include "game/constants_game.inc"
.include "nes_lib/macros.inc"

.segment "CODE"

; X = lowest selection, Y = highest selection.
.proc UpdateMenuSelection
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

.proc DrawMenuScreen
    jsr ClearScreen

    lda game_state
    cmp #STATE_GAME_OVER
    beq @GameOver

    jsr DrawMenuText
    jmp @DrawBox

    @GameOver:
        jsr DrawGameOverText

    @DrawBox:
        jsr DrawBox
        jsr ppu_wait_vblank
        jmp ppu_enable
.endproc

.proc RedrawMenuBox
    jsr ppu_disable
    jsr RemoveBox
    jsr DrawBox
    jsr ppu_wait_vblank
    jmp ppu_enable
.endproc

.proc RedrawMenuMode
    jsr ppu_disable
    jsr DrawMenuModeValue
    jsr ppu_wait_vblank
    jmp ppu_enable
.endproc

.proc ClearScreen
    jsr ppu_disable
    jsr ppu_clear_nametable

    ; Set all 16 background palette entries to black.
    bit PPUSTATUS
    lda #$3F
    sta PPUADDR
    lda #$00
    sta PPUADDR
    lda #$0F
    ldx #16

    @BlackPalette:
        sta PPUDATA
        dex
        bne @BlackPalette

        bit PPUSTATUS
        lda #$3F
        sta PPUADDR
        lda #$01
        sta PPUADDR
        lda #MENU_LIGHT_BLUE
        sta PPUDATA
        sta PPUDATA
        rts
.endproc

.proc WriteMenuTile
    pha
    bit PPUSTATUS

    tya
    lsr a
    lsr a
    lsr a
    clc
    adc #$20
    sta PPUADDR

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
    DRAW_TEXT #11, #5, text_menu_title
    DRAW_TEXT #(MENUBOX1_X + ((MENUBOX_WIDTH - 4) / 2)), #(MENUBOX1_Y + ((MENUBOX_HEIGHT - 1) / 2)), text_menu_play
    DRAW_TEXT #(MENUBOX2_X + ((MENUBOX_WIDTH - 9) / 2)), #23, text_menu_modes
    jsr DrawMenuModeValue
    rts
.endproc

.proc DrawMenuModeValue
    lda game_modes
    and #MODE_LAVAWALL
    bne @LavaWall

    @Standard:
        DRAW_TEXT #11, #24, text_mode_standard
        rts
    ;

    @LavaWall:
        DRAW_TEXT #11, #24, text_mode_lavawall
        rts
.endproc

.proc DrawGameOverText
    DRAW_TEXT #11, #5, text_end_title
    DRAW_TEXT #(MENUBOX1_X + ((MENUBOX_WIDTH - 10) / 2)), #(MENUBOX1_Y + ((MENUBOX_HEIGHT - 1) / 2)), text_end_play_again
    DRAW_TEXT #(MENUBOX2_X + ((MENUBOX_WIDTH - 4) / 2)), #(MENUBOX2_Y + ((MENUBOX_HEIGHT - 1) / 2)), text_end_menu
    DRAW_TEXT #8, #8, text_end_deaths
    DRAW_TEXT #8, #9, text_end_time
    rts
.endproc

.proc DrawBox
    lda menu_selection
    cmp #SELECTED_NEW_GAME
    beq @Play
    cmp #SELECTED_GAME_MODES
    beq @Second
    cmp #SELECTED_MENU
    beq @Second
    rts

    @Play:
        lda #MENUBOX1_X
        sta menu_box_x
        lda #MENUBOX1_Y
        sta menu_box_y
        jmp @SetTile

    @Second:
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
    beq @Second
    cmp #SELECTED_MENU
    beq @Second
    rts

    @Play:
        lda #MENUBOX1_X
        sta menu_box_x
        lda #MENUBOX1_Y
        sta menu_box_y
        jmp @SetTile

    @Second:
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

.endif ; MENU_UI_S
