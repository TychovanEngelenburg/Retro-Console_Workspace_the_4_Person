; =============================
; This is a simple data script which loads and holds external resource files.
;
; Contributors: 
; Tycho van E. 
; =============================

.ifndef RESOURCES_INC ; Include guard
RESOURCES_INC = 1



.segment "RODATA"

  ; Nametables
  WorldMap1:  .incbin "nametables/world1.nam"       
  WorldMap2:  .incbin "nametables/world2.nam"  
  WorldMap3:  .incbin "nametables/world3.nam" 
  WorldMap4:  .incbin "nametables/world4.nam" 
  WorldMap5:  .incbin "nametables/world5.nam" 



  ; Powers of 10 table
  pow10_lo: .byte <10000, <1000, <100, <10
  pow10_hi: .byte >10000, >1000, >100, >10  

  ; Palettes
  PaletteData:
    ; Background palettes
    .incbin "palettes/BackgroundPalette.pal"

    ; Sprite palettes
    .byte $22, $28, $16, $0f
    .byte $0f, $16, $11, $0f
    .byte $0f, $12, $1a, $0f
    .byte $0f, $38, $15, $0f
  ;
  ; Text (Write the variable name and whatever text you want to write to the screen here)
  ; If you would like to write a number afterwards, like LIVES: 3, you should write that in nmi.s, with the calculated end address of the text already drawn (example there)
    text_lives: .asciiz "LIVES:"
    text_menu_title: .asciiz "THE WORLD'S HARDEST GAME"
    text_menu_play: .asciiz "PLAY"
    text_menu_modes: .asciiz "GAME MODES"
    text_end_title: .asciiz "YOU WIN"
    text_end_play_again: .asciiz "PLAY AGAIN"
    text_end_menu: .asciiz "MENU"

; endsegment RODATA

.segment "TILES"
  
  ; Tiles
  .incbin "tilesheets/PatternTable.chr"

; endsegment TILES

.endif ; RESOURCES_INC