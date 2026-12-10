.ifndef NMI_S
NMI_S = 1

.include "constants.inc"

  ; =============================
  ; NMI (Non Maskable Interrupt)
  ; This is called at the start of vblank
  ; =============================

.segment "CODE"
  ; NMI is called at the start of every vblank (period in between drawing frames)
  .proc nmi
    pha  ; Push current A, X and Y to stack to preserve them
    txa
    pha
    tya
    pha

    jsr ppu_oam_dma  ; Copy sprite buffer to PPU.

	lda game_state
    cmp #STATE_PLAYING
    bne @SkipLives

    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Why is this here and hardcoded:
    ; TODO: Move to hud.s? 
    ; This script should not handle anything game specific or directly set ppu data

    ; Draw player lives row 1 column 8 ($2028)
    ; $2000 + 32 + 8 = $2028
    bit PPUSTATUS
    ; Store the high byte
    lda #$20
    sta PPUADDR
    ; Store the low byte
    lda #$28
    sta PPUADDR
    ; Add '0' to the accumulator so it starts at the numbers and skips whatever characters are in front of the numbers in the tilesheet
    lda player_deaths
    clc
    adc #'0' ; Turn number into ascii tile ('0' = $30)
    sta PPUDATA

@SkipLives:
    ; Reset the scroll after writing ppu data!
    lda #0
    sta PPUSCROLL
    sta PPUSCROLL
    lda ppu_ppuctrl_shadow
    sta PPUCTRL
    
    ;;;;;;;;;;;;;;;;;;;;


    jsr famistudio_update ; Update music and sfx once per frame.

    lda #1
    sta ppu_frame_ready   ; Tell main new frame ready

    pla
    tay
    pla
    tax
    pla   ; Return previous A from stack 
    rti
	.endproc
; endsegment CODE

.endif ; NMI_S
