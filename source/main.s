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
.include "gameplay/game_states.s"
.include "gameplay/goal/goal.s"
.include "gameplay/pickups/pickups.s"
.include  "gameplay/timer.s"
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
        ; TODO: Move to audio initialisation in apu.s?

        ; Initialze music
        ldx #<music_data_another_winter ; Load low byte into x
        ldy #>music_data_another_winter ; Load high byte into y
        lda #1 ; 1 = NTSC
        jsr famistudio_init

        ; Initialize sound effects
        ldx #<sounds
        ldy #>sounds
        jsr famistudio_sfx_init
        ;;;;;;;;;;;;;;;;;;

        ; Play song 0
        lda #0 ; Reset the accumulator
        jsr famistudio_music_play

        ; Initialize game state
        lda #STATE_MENU
        sta game_state

        ; Initialize counters
        lda #0
        sta player_deaths
        sta current_level

        ; Load the first level for now
        ; (temporary until menu rendering is implemented)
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

        ; Read controller in every state
        jsr read_input

        ; Decide which state to update
        lda game_state

        cmp #STATE_MENU
        beq @Menu

        cmp #STATE_PLAYING
        beq @Playing

        cmp #STATE_GAME_OVER
        beq @GameOver

        jmp @Draw

    @Menu:
        jsr UpdateMenu
        jmp @Draw

    @Playing:
        jsr update_player_input
        jsr update
        jmp @Draw

    @GameOver:
        jsr UpdateGameOver

    @Draw:
        jsr draw
        jmp main
    .endproc



    ; =============================
    ; Handle frame by frame logic updates
    ; =============================
    .proc update
        jsr UpdateEnemies   ; Update all enemies
        jsr UpdateGameplay  ; Updates Gameplay logic

        ; Stop processing this frame if the player died
        lda game_state
        cmp #STATE_PLAYING
        bne @Done

        jsr check_pickup_collisions
        jsr check_goal

        jsr update_timer

    @Done:
        rts

    .endproc ; update



    ; =============================
    ; Draw on the screen
    ; =============================
    .proc draw
        ; Prepare the OAM buffer.
        jsr ppu_clear_oam


        lda game_state
        cmp #STATE_PLAYING
        beq @DrawLevel
        jmp @Done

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
            DRAW_SPRITE enemy_x+9, enemy_y+9, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2) 
            DRAW_SPRITE enemy_x+10, enemy_y+10, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2) 
            DRAW_SPRITE enemy_x+11, enemy_y+11, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2) 

            jsr draw_pickups


    @Done:
        rts
    .endproc ; draw
; endsegment CODE

.endif ; MAIN_S
