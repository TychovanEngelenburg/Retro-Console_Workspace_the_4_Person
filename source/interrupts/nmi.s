.ifndef NMI_S
NMI_S = 1

.include "constants.inc"
.include "gameplay/timer.s"
.include "macros.inc"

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


    ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
    ; Why is this here and hardcoded:
    ; TODO: Move to hud.s? 
    ; This script should not handle anything game specific or directly set ppu data

    DRAW_STAT #$1, #$1, player_deaths
    DRAW_STAT_16 #$1, #$2, current_time 
    
    ; THIS IS IMPORTANT BECAUSE OF TEXT DRAWING!!!!!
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