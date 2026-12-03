; =============================
; Include file with macros (used like C++ preprocessor defines)
; This is mainly used for simplifying usage of interfaces.
;
; Contributors: 
; Aslan Poturak, Georgi Georgiev, Tim Strobbe, Tycho van E. 
; =============================
   
.ifndef MAIN_S
MAIN_S = 1



; ==========================================
; FILE INCLUDES
; ==========================================
.include "constants.inc"
.include "macros.inc"


.include "cartridge/header.s"
.include "cartridge/vectors.s"

.include "mathematics/multiply8x8.s"
.include "mathematics/trigonometry.s"
.include "collision/rectangle_rectangle.s"

.include "enemies/enemy_loader.s"
.include "enemies/enemy_update.s"
.include "enemies/enemy_collision.s"

.include "gameplay/gameplay.s"
.include "gameplay/goal/goal.s"
.include "gameplay/pickups/pickups.s"

.include "interrupts/reset.s"
.include "interrupts/nmi.s"

.include "level/level_loader.s"

.include "memory/zeropage.s"

.include "resources/resources.inc"

.include "ppu.s"
.include "input.s"

.include "audio/famistudio_ca65.s"



.segment "RODATA"
    .include "resources/audio/testSong.s"
    .include "resources/audio/testEffect.s"
; endsegment "RODATA"


; ==========================================
; MAIN GAME LOOP
; ==========================================
.segment "CODE"
    ; =============================
    ; Start (Called once upon starting program)
    ; Use this to setup game related data
    ; =============================
    .proc setup
        ;;;;;;;;;;;;;;;
    ; Why is this here?
    ; TODO: Move to audio initialisation in apu.s?
    ; This script should not set game related data. Move that to main.s setup?

    ; Initialze music
    ldx #<music_data_another_winter ; Load low byte into x
    ldy #>music_data_another_winter ; Load high byte into y
    lda #1 ; 1 = NTSC
    jsr famistudio_init

    ; Initialize sound effects
    ldx #<sounds
    ldy #>sounds
    jsr famistudio_sfx_init

    ; Playing a song
    lda #0 ; Reset the accumulator
    jsr famistudio_music_play
    ;;;;;;;;;;;;;;;;;;

        ; Initiate Game State
        lda #3
        sta player_lives

        lda #0 ; TODO: Look into bitmasking this
        sta game_state

        ; Load starting level
        lda #0
        sta current_level
        jsr load_current_level

        rts
    .endproc ; setup



    ; =============================
    ; Handle what gets called when each frame
    ; =============================
    .proc main
        ; Update game logic
        @wait_for_frame:
            ; Wait for NMI to signal the next frame.
            lda ppu_frame_ready
            beq @wait_for_frame
        ;

        lda #0
        sta ppu_frame_ready ; Reset signal

        ; TODO: Add paused state
        lda game_state          ; ONLY update if the game is in playing state
        bne @skip_to_drawing

        jsr read_input ; read controller input and change sprite position accordingly
        jsr update

        @skip_to_drawing:

        jsr draw
        
        jmp main ; Infinitely repeat this process
    .endproc



    ; =============================
    ; Handle frame by frame logic updates
    ; =============================
    .proc update
        jsr UpdateEnemies   ; Update all enemies
        jsr UpdateGameplay  ; Updates Gameplay logic

        jsr check_pickup_collisions
        jsr check_goal

    .endproc ; update



    ; =============================
    ; Draw on the screen
    ; =============================
    .proc draw
        ; Prepare the OAM buffer.
        jsr ppu_clear_oam

        @DrawLevel:            
            ; Draw player
            DRAW_SPRITE player_pos_x, player_pos_y, #SPRITE_SQUARE, #(SPRITE_PALETTE_1)

            ; Draw enemies
            ; TODO: loop sprite buffer, draw all enemies. 
            DRAW_SPRITE enemy_x, enemy_y,     #SPRITE_CIRCLE, #(SPRITE_PALETTE_2) ; Draw enemy 0 (horizontal movement)
            DRAW_SPRITE enemy_x+1, enemy_y+1, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2)  ; Draw enemy 1 (vertical movement)       
            DRAW_SPRITE enemy_x+2, enemy_y+2, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2)  ; Draw enemy 3 (circular movement)
            DRAW_SPRITE enemy_x+3, enemy_y+3, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2)  
            DRAW_SPRITE enemy_x+4, enemy_y+4, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2)  
            DRAW_SPRITE enemy_x+5, enemy_y+5, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2) 
            DRAW_SPRITE enemy_x+6, enemy_y+6, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2) 
            DRAW_SPRITE enemy_x+7, enemy_y+7, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2) 
            DRAW_SPRITE enemy_x+8, enemy_y+8, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2) 
        
            jsr draw_pickups
        ;
        rts
    .endproc ; draw
; endsegment CODE

.endif ; MAIN_S
