; =============================
; Simple include file holding all internal
; constants and bit-masks.
;
; Contributors: 
; Tim Strobbe, Georgi Georgiev, Tycho van E. 
; =============================

.ifndef CONSTANTS_INTERNAL_INC ; Include guard
CONSTANTS_INTERNAL_INC = 1



; Graphics
; =============================
; Screen
; =============================
    SCREEN_WIDTH  = 255 ; CANT BE 256 DUE TO OVERFLOW!!!!!!!
    SCREEN_HEIGHT = 240

    SCREEN_TILE_WIDTH  = 32
    SCREEN_TILE_HEIGHT = 30

    FRAMES_PER_SECOND = 60
;

; =============================
; OAM
; =============================
    OAM_SPRITE_SIZE = 4
    OAM_MAX_SPRITES = 64
    
    ; Oam data byte offsets 
    ; (so OAM buffer location + this value is the location of the desired data)
    OAM_Y          = 0  
    OAM_TILE       = 1 
    OAM_ATTRIBUTES = 2
    OAM_X          = 3
;



; ppu
; =============================
; PPU Registers
; =============================
    PPUCTRL   = $2000
    PPUMASK   = $2001
    PPUSTATUS = $2002
    OAMADDR   = $2003
    PPUSCROLL = $2005
    PPUADDR   = $2006
    PPUDATA   = $2007

    PALETTE_RAM = $3F00
    OAMDMA    = $4014
;

; =============================
; PPU masks
; =============================

    ; PPUCTRL Masks
    PPUCTRL_NAMETABLE_1         = %00000001
    PPUCTRL_NAMETABLE_2         = %00000010
    PPUCTRL_VRAM_INCREMENT_32   = %00000100
    PPUCTRL_SPRITE_TABLE_1      = %00001000
    PPUCTRL_BG_TABLE_1          = %00010000
    PPUCTRL_SPRITE_SIZE_8X16    = %00100000
    ; PPUCTRL_MASTER_SLAVE      = %01000000 DO NOT USE. This is broken.
    PPUCTRL_NMI_ENABLED         = %10000000

    ; PPUMASK Masks
    PPUMASK_GRAYSCALE         = %00000001
    PPUMASK_SHOW_BG_LEFT      = %00000010
    PPUMASK_SHOW_SPRITES_LEFT = %00000100
    PPUMASK_SHOW_BACKGROUND   = %00001000
    PPUMASK_SHOW_SPRITES      = %00010000
    PPUMASK_EMPHASIZE_RED     = %00100000
    PPUMASK_EMPHASIZE_GREEN   = %01000000
    PPUMASK_EMPHASIZE_BLUE    = %10000000

    ; PPUSTATUS Masks
    PPUSTATUS_VBLANK            = %10000000
    PPUSTATUS_SPRITE_ZERO       = %01000000
    PPUSTATUS_SPRITE_OVERFLOW   = %00100000
;



; apu
; =============================
; APU (Startup and control)
; =============================
    APU_DMC     = $4010
    APUSTATUS   = $4015
    APU_FRAME   = $4017

    ; APU Masks
    APU_FRAME_IRQ_DISABLE = %01000000  ; $40 - Disable frame IRQ (4-step mode)
    APU_DMC_IRQ_DISABLE   = %00000000  ; $00 - Disable DMC IRQ and looping
    APU_SILENCE_ALL       = %00000000  ; $00 - Disable all 5 audio channels
;



; input
; =============================
; Controller
; =============================
    ; Registers
    GAMEPAD_1 = $4016
    GAMEPAD_2 = $4017
    ; GAMEPAD_3 = $4016   ; Only relevant for FourScore
    ; GAMEPAD_4 = $4017   ; Only relevant for FourScore

    ; Button Masks
    BUTTON_A      = %10000000
    BUTTON_B      = %01000000
    BUTTON_SELECT = %00100000
    BUTTON_START  = %00010000
    BUTTON_UP     = %00001000
    BUTTON_DOWN   = %00000100
    BUTTON_LEFT   = %00000010
    BUTTON_RIGHT  = %00000001
;

.endif ; CONSTANTS_INTERNAL_INC