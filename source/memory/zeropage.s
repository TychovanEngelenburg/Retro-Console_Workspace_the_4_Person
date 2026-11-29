.ifndef ZEROPAGE_S
ZEROPAGE_S = 1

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

circleAX:		.res 1
circleAY:		.res 1
circleARadius:	.res 1

circleBX:		.res 1
circleBY:		.res 1
circleBRadius:	.res 1

; Multiplication
factorA:			    .res 1
factorB:			    .res 1
productLower8:		    .res 1
productHigher8:		    .res 1
multiplicandLower8:	    .res 1
multiplicandHigher8:    .res 1

; Circle collision
circleDX:		    .res 1
circleDY:		    .res 1
circleRadiusSum:	.res 1
circleDistanceLow:	.res 1
circleDistanceHigh:	.res 1

; Controller
buttons:		.res 1
buttons_old:    .res 1

; Graphics
color_index:		.res 1

; ==========================================
; ENEMY SYSTEM
; ==========================================

; moved to constants.inc!
; MAX_ENEMIES = 8

; ;how enemies can move/ Enemy Movement Types
; MOVE_HORIZONTAL = 0
; MOVE_VERTICAL   = 1
; MOVE_CIRCULAR   = 2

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

; ==========================================
; GAMEPLAY
; ==========================================

player_lives:       .res 1
game_state:         .res 1

.endif ; ZEROPAGE_S