; =============================
; Simple include file holding all internal
; constants and bit-masks.
;
; Contributors: 
; Georgi Georgiev, Tycho van E. 
; =============================

.ifndef CONSTANTS_INC ; Include guard
CONSTANTS_INC = 1

; =============================
; Selection menu
; =============================
    MODE_STANDARD   = %00000000
    MODE_LAVAWALL   = %00000001

    MENU_LIGHT_BLUE = $31
    MENUBOX_WIDTH   = 26
    MENUBOX_HEIGHT  = 7

    MENUBOX1_X = 3
    MENUBOX1_Y = 12
    MENUBOX2_X = 3
    MENUBOX2_Y = 21

    MENUBOX_TILE = TILE_WALKABLE
    MENUBOX_BLANK_TILE = TILE_EMPTY

    SELECTED_MENU = 0
    SELECTED_NEW_GAME = 1
    SELECTED_GAME_MODES = 2

    PAUSE_TEXT_X    = 13
    PAUSE_TEXT_Y    = 14
;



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
    PPUSTATUS_SPRITE_ZERO     = %01000000
    PPUSTATUS_SPRITE_OVERFLOW = %00100000
;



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



; =============================
; Controller
; =============================
    ; Registers
    CONTROLLER1 = $4016
    CONTROLLER2 = $4017
    ; CONTROLLER3 = $4016   ; Only relevant for FourScore
    ; CONTROLLER4 = $4017   ; Only relevant for FourScore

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



; =============================
; Nametable/Sprites/
; =============================
    TILE_SHIFT = 3                          ; 3 = 8px tiles, 4 = 16px tiles (How many bitshifts to convert tile grid pos to pixel and vice versa)
    TILE_SIZE  = 1 << TILE_SHIFT            ; Actual pixel size value per tile            
    TILE_MASK  = ($FF - (TILE_SIZE - 1))    ; Masks out everything but the bits needed for tile size

    ; Sprite Attribute Masks
    SPRITE_FLIP_VERTICAL   = %10000000
    SPRITE_FLIP_HORIZONTAL = %01000000
    SPRITE_PRIORITY_BG     = %00100000

    SPRITE_PALETTE_0       = %00000000
    SPRITE_PALETTE_1       = %00000001
    SPRITE_PALETTE_2       = %00000010
    SPRITE_PALETTE_3       = %00000011


    ; Sprite Tile IDs (Nametable 0 Id's)
    SPRITE_EMPTY  = 0
    SPRITE_SQUARE = 1
    SPRITE_CIRCLE = 2
    SPRITE_SMILEY = 3

    ; Background Tile IDs (Nametable 1 Id's)
    TILE_EMPTY        = 0
    TILE_WALL         = 1
    TILE_WALKABLE     = 2
    TILE_START_FINISH = 3
;



; =============================
; GAME STATES
; =============================
    STATE_MENU      = 0
    STATE_PLAYING   = 1
    STATE_PAUSED    = 2
    STATE_GAME_OVER = 3

    STATE_NONE      = $ff
;

; =============================
; Player
; =============================
    ; Hitbox
    PLAYER_HIT_WIDTH = 8
    PLAYER_HIT_HEIGHT = 8
    PLAYER_HIT_OFFSET_X = 0
    PLAYER_HIT_OFFSET_Y = 0

    ; Movement
    PLAYER_SPEED = 1
    PLAYER_SPEED_SUBP = 0   ; Sub-pixel speed. Is added to sub-pixel position, which overflows into position. So this speed is n/256 px per frame
;



; =============================
; Pickups
; =============================
    MAX_PICKUPS         = 6

    ; Hitbox
    PICKUP_HIT_WIDTH    = 6
    PICKUP_HIT_HEIGHT   = 6
    PICKUP_HIT_OFFSET_X = 1
    PICKUP_HIT_OFFSET_Y = 1
;

; =============================
; Songs & Sound Effects
; =============================
    MAIN_SONG = 0

    SFX_DEATH = 0
    SFX_PICKUP = 1
    SFX_FINISH_LEVEL = 2


; =============================
; Enemies
; =============================
    MAX_ENEMIES = 12

    ;how enemies can move/ Enemy Movement Types
    MOVE_HORIZONTAL = 0
    MOVE_VERTICAL   = 1
    MOVE_CIRCULAR   = 2
;
.endif ; CONSTANTS_INC