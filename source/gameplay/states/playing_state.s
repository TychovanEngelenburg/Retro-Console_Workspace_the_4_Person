; ==========================================
; Handle logic updates and drawing while in the gameplay state
;
; Contributors: 
; Georgi Georgiev, Tycho van E. 
; =============================

.ifndef PLAYING_STATE_S
PLAYING_STATE_S = 1

.include "constants.inc"
.include "macros.inc"
.include "input.s"
.include "gameplay/timer.s"
.include "gameplay/goal/goal.s"
.include "gameplay/pickups/pickups.s"
.include "enemies/enemy_loader.s"
.include "enemies/enemy_update.s"
.include "enemies/enemy_collision.s"
.include "level/level_loader.s"
.include "debug/cheatcode.s"


.segment "CODE"
    ; TEMPORARILY DISABLED SINCE NOT IN USE
    ; ; =============================
    ; ; Handle what happens when game shifts to this state
    ; ; =============================
    ; .proc onenter_playing  
    ;     rts
    ; .endproc ; onenter_playing



    ; =============================
    ; Update runtime logic
    ; =============================
    .proc update_playing
        ; Check for pause input
        jsr IsStartPressed
        beq @StartNotPressed
            CHANGE_STATE #STATE_PAUSED
            rts ; Do not continue updating
        @StartNotPressed:

        jsr update_debug_cheatcheck ; Check if debug cheatcode is triggered

        jsr update_player_input     ; Update player movement based on input
        jsr UpdateEnemies           ; Update all enemies

        ;Check if player touched an enemy (if they died)
        jsr CheckEnemyCollisions
        beq @NoCollisions
            ; Player died: increment death counter
            inc player_deaths

            ; Play death sound
            PLAY_SFX #SFX_DEATH ; Play the death sound effect

            ; Restart current level
            jmp load_current_level
        @NoCollisions:


        jsr check_pickup_collisions     ; Check if the player is touching any pickup
       
        ; Check if goal reached/game over
        jsr check_goal                  ; Check if the player 
        bcc @GoalNotTriggered
            ; Handle goal being triggered

            PLAY_SFX #SFX_FINISH_LEVEL
        
            jsr increase_level
            bcs @NextLevel ; Do not load next level if level hasnt increased
            
            @GameFinished:
                CHANGE_STATE #STATE_GAME_OVER
                rts
            ;

            @NextLevel: 
            
                jsr load_current_level
            ;
        @GoalNotTriggered:


        jmp update_timer    ; Update game time, tail call, so this automatically does rts
    .endproc ; update_playing



    ; =============================
    ; Set drawing data used for sprites
    ; =============================
    .proc draw_playing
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

        jmp draw_pickups    ; Draw all pickups, tail call, so this automatically does rts

    .endproc



    ; =============================
    ; Handle on screen text drawing (called in NMI)
    ; =============================
    .proc draw_hud_playing
        DRAW_STAT #$1, #$1, player_deaths
        DRAW_STAT_16 #$1, #$2, current_time 
        rts
    .endproc ; draw_hud_playing



    ; TEMPORARILY DISABLED SINCE NOT IN USE
    ; ; =============================
    ; ; Handle what happens when game shifts out of this state
    ; ; =============================
    ; .proc onexit_playing
    ;     rts
    ; .endproc ; onexit_playing
; endsegment CODE

.endif ; PLAYING_STATE_S