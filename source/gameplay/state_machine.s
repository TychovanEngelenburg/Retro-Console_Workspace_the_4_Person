; contributions by Georgi


.ifndef STATE_MACHINE_S
STATE_MACHINE_S = 1

.include "constants.inc"
.include "gameplay/states/menu_state.s"
.include "gameplay/states/playing_state.s"
.include "gameplay/states/paused_state.s"
.include "gameplay/states/gameover_state.s"


.segment "ZEROPAGE"
    next_state:     .res 1
    game_state:     .res 1
; endsegment ZEROPAGE

.segment "CODE"
    .proc change_gamestate
        lda next_state

        ; Don't transition if we're already in this state
        cmp game_state
        beq @Done
            ; Exit current state
            jsr onexit_state_current

            ; Change state
            lda next_state
            sta game_state

            ; Enter new state
            jsr onenter_state_current
        @Done:  
        
        rts
    .endproc ; try_set_gamestate

    .proc onenter_state_current
        lda game_state

        cmp #STATE_MENU
        beq @Menu

        cmp #STATE_PLAYING
        beq @Playing

        cmp #STATE_PAUSED
        beq @Paused

        cmp #STATE_GAME_OVER
        beq @GameOver

        rts

        @Menu:
            jmp onenter_menu
        ;

        @Playing:
            jmp onenter_playing
        ;

        @Paused:
            jmp onenter_paused
        ;

        @GameOver:
            jmp onenter_gameover
        ;
    .endproc ; onenter_state_current



    .proc update_state_current
        lda game_state

        cmp #STATE_MENU
        beq @Menu

        cmp #STATE_PLAYING
        beq @Playing

        cmp #STATE_PAUSED
        beq @Paused

        cmp #STATE_GAME_OVER
        beq @GameOver

        rts

        @Menu:
            jmp update_menu
        ;

        @Playing:
            jmp update_playing
        ;

        @Paused:
            jmp update_paused
        ;

        @GameOver:
            jmp update_gameover
        ;
    .endproc



    .proc draw_state_current
        ; Prepare the OAM buffer.
        jsr ppu_clear_oam

        ; Get the current game state and jump to its handler 
        lda game_state
        cmp #STATE_MENU
        beq @Menu

        cmp #STATE_PLAYING
        beq @Playing

        cmp #STATE_PAUSED
        beq @Paused

        cmp #STATE_GAME_OVER
        beq @GameOver

        rts

        ; Handle drawing based on gotten state
        @Menu:
            jmp draw_menu
        ;

        @Playing:
            jmp draw_playing
        ;

        @Paused:
            jmp draw_paused
        ;

        @GameOver:
            jmp draw_gameover
        ;

    .endproc ; draw_state_current



    .proc onexit_state_current
        lda game_state

        cmp #STATE_MENU
        beq @Menu

        cmp #STATE_PLAYING
        beq @Playing

        cmp #STATE_PAUSED
        beq @Paused

        cmp #STATE_GAME_OVER
        beq @GameOver

        rts

        @Menu:
            jmp onexit_menu
        ;

        @Playing:
            jmp onexit_playing
        ;

        @Paused:
            jmp onexit_paused
        ;

        @GameOver:
            jmp onexit_gameover
        ;
    .endproc ; onexit_state_current
; endsegment CODE


.endif ; STATE_MACHINE_S