; =============================
; This script handles the startup process.
; So setup before the game and clearing/getting memory ready.
;
; Contributors: 
; Tycho van E.
; =============================

.ifndef RESET_S
RESET_S = 1

.include "nes_lib/macros.inc"
.include "resources/resources.inc"

.include "nes_lib/constants/constants.inc"
.include "game/level/map_logic.s"



.segment "STARTUP"
  ; Unused, but needs to be defined for the build to be successful.
; endsegment STARTUP



.segment "CODE"

  .proc reset_handler
    sei   ; Disable IRQs
    cld   ; Disable decimal mode

    ; disable APU frame IRQ
    ldx #APU_FRAME_IRQ_DISABLE
    stx APU_FRAME   ; disable APU frame IRQ

    ; Set stack pointer to its starting value
    ldx #$ff  ; X = 255
    txs       ; Stack pointer = x  

    ; disable DMC IRQ 
    inx           ; X = 0
    stx APU_DMC   

    jsr ppu_disable       ; Turn off the PPU       
    jsr ppu_wait_vblank   ; Wait for vblank so nothing ppu related is happening anymore

    ; Clear all ram, this can't be a process because stack is wiped (so return adress would be lost)
    ; There is also currently no further need for clearing all ram other than at reset to prepare the project.
    lda #$00      ; A = 0, all memory in ram will be set to this (X is still 0)
    @clear_ram: 
      sta $0000, x  ; zero page
      sta $0100, x  ; stack
      sta $0200, x  ; oam buffer (cleared properly later)
      sta $0300, x  ; general RAM
      sta $0400, x
      sta $0500, x
      sta $0600, x
      sta $0700, x

      inx
      bne @clear_ram  ; if x != 0 continue loop (x wraps as unsigned byte)
    ;


    jsr ppu_wait_vblank   ; Wait until another vblank for the PPU to be ready

    ; Sprite and oam clearing
    jsr ppu_clear_oam
    jsr ppu_load_palette  
    jsr ppu_oam_dma

    
    jsr ppu_clear_nametable ; Background and nametable clearing
   
    ; Start with no pending frame.
    lda #0
    sta ppu_frame_ready  
    
    jsr apu_init ; Initialize the apu
    
    jsr setup ; Handle gameplay setup in main.s
    
    jsr ppu_enable  ; Turn the PPU back on


    jmp main ; Automatically flows into forever
  .endproc ; reset_handler

; endsegment CODE

.endif ; RESETS_S