.ifndef ZEROPAGE_S
ZEROPAGE_S = 1

.include "game/constants_game.inc"



.segment "ZEROPAGE"
    ; ==========================================
    ; ZERO PAGE ($00 - $FF)
    ; Create variables and assign location in zero page
    ; ==========================================

    ; Collision detection
    rectAX:			.res 1
    rectAY:			.res 1
    rectAWidth:		.res 1
    rectAHeight:    .res 1

    rectBX:			.res 1
    rectBY:			.res 1
    rectBWidth:		.res 1
    rectBHeight:	.res 1

    ; Multiplication
    factorA:			    .res 1
    factorB:			    .res 1
    productLower8:		    .res 1
    productHigher8:		    .res 1
    multiplicandLower8:	    .res 1
    multiplicandHigher8:    .res 1

    ; Trigonometry
    trigonometryPhase:	.res 1
    trigonometrySign:	.res 1

    ; Controller
    buttons:		.res 1
    buttons_old:    .res 1

    ; Menu and game mode selection
    menu_selection:     .res 1
    menu_selection_old: .res 1
    game_modes:         .res 1

    ; Menu selection box drawing
    menu_box_x:      .res 1
    menu_box_y:      .res 1
    menu_box_right:  .res 1
    menu_box_bottom: .res 1
    menu_box_col:    .res 1
    menu_box_row:    .res 1
    menu_box_tile:   .res 1

    ; Pause text background restoration
    paused_text_ptr:    .res 2
    paused_tile_backup: .res 6
    paused_text_index:  .res 1

    ; ==========================================
    ; ENEMY SYSTEM
    ; ==========================================

    ; number of enemies currently loaded
    enemy_count: .res 1

    ; starting position for enemies, the center of the movement pattern
    enemy_origin_x:     .res MAX_ENEMIES
    enemy_origin_y:     .res MAX_ENEMIES

    ; current positions
    enemy_x:            .res MAX_ENEMIES
    enemy_y:            .res MAX_ENEMIES

    ;enemy configurations
    enemy_type:         .res MAX_ENEMIES
    enemy_distance:     .res MAX_ENEMIES
    enemy_speed:        .res MAX_ENEMIES

    ;movement state
    enemy_direction:    .res MAX_ENEMIES
    enemy_progress:     .res MAX_ENEMIES

    ; temporary movement boundaries
    enemy_min:          .res 1
    enemy_max:          .res 1

    ; Pointer to enemy definitions stored in ROM
    enemy_data_ptr: .res 2

    ; Variables for circular movement
    circularEnemyIndex: .res 1
    circularOffset:     .res 1

.endif ; ZEROPAGE_S
