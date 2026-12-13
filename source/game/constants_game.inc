; =============================
; Simple include file holding all game related
; constants and bit-masks.
;
; Contributors: 
; Aslan, Tim Strobbe, Georgi Georgiev, Tycho van E. 
; =============================

.ifndef CONSTANTS_GAME_INC ; Include guard
CONSTANTS_GAME_INC = 1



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

.endif ; CONSTANTS_GAME_INC