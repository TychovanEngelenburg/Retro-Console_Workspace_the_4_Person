; ==========================================
; Handle logic updates and drawing while in the gameplay state
;
; Contributors: 
; Georgi Georgiev, Tycho van E. 
; =============================

.ifndef PLAYING_STATE_S
PLAYING_STATE_S = 1

.include "nes_lib/constants/constants.inc"
.include "nes_lib/macros.inc"
.include "nes_lib/hardware/input.s"
.include "game/gameplay/timer.s"
.include "game/objects/goal.s"
.include "game/objects/pickups.s"
.include "game/enemies/enemy_loader.s"
.include "game/enemies/enemy_update.s"
.include "game/enemies/enemy_collision.s"
.include "game/level/level_loader.s"
.include "debug/cheatcode.s"


.segment "CODE"
    ; =============================
    ; Handle what happens when game shifts to this state
    ; =============================
    .proc onenter_playing  
        rts
    .endproc ; onenter_playing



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
            jsr KillPlayer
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

        jsr DrawEnemies

        jmp draw_pickups    ; Draw all pickups, tail call, so this automatically does rts

    .endproc



    ; =============================
    ; Handle on screen text drawing (called in NMI)
    ; =============================
    .proc draw_hud_playing
        DRAW_STAT_16 #$1, #$1, player_deaths
        DRAW_STAT_16 #$1, #$2, current_time 
        rts
    .endproc ; draw_hud_playing



    ; =============================
    ; Handle what happens when game shifts out of this state
    ; =============================
    .proc onexit_playing
        rts
    .endproc ; onexit_playing
; endsegment CODE

.endif ; PLAYING_STATE_S