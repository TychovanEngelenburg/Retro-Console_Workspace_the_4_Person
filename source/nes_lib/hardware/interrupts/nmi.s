; ==========================================
; NMI (Non Maskable Interrupt)
; This is called at the start of vblank, and used for ppu timing
;
; Contributors: 
; Tim Strobbe, Tycho van E. 
; =============================

.ifndef NMI_S
NMI_S = 1

.include "nes_lib/constants/constants.inc"
.include "game/gameplay/state_machine.s"
.include "nes_lib/macros.inc"

  ; =============================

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

    ; TODO: nmi.s should not know anything game related
    ; Also hud drawing probably shouldnt be a separate draw?
    jsr draw_hud_state_current


    ; THIS IS IMPORTANT BECAUSE OF TEXT DRAWING!!!!!
    ; Reset the scroll after writing ppu data!
    lda #0
    sta PPUSCROLL
    sta PPUSCROLL
    lda ppu_ppuctrl_shadow
    sta PPUCTRL
    
    ; Update audio/apu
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