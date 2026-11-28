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
.include "resources/resources.inc"
.include "macros.inc"

.include "memory/zeropage.s"

.include "cartridge/header.s"
.include "cartridge/vectors.s"

.include "interrupts/reset.s"
.include "interrupts/nmi.s"

.include "ppu.s"
.include "input.s"

.include "enemies/enemy_loader.s"
.include "enemies/enemy_update.s"
.include "enemies/enemy_collision.s"
.include "collision/rectangle_rectangle.s"

.include "gameplay/gameplay.s"

.include "audio/famistudio_ca65.s"

.segment "RODATA"
    .include "resources/audio/testSong.s"
    .include "resources/audio/testEffect.s"
; endsegment "RODATA"

; ==========================================
; MAIN GAME LOOP
; ==========================================
.segment "CODE"

    .proc MainLoop
        ; Update game logic
        @wait:
            ; Wait for NMI to signal the next frame.
            lda ppu_frame_ready
            beq @wait
        ;

        ; Consume the frame signal.
        lda #0
        sta ppu_frame_ready

        ; ONLY update if the game is playing
        lda game_state
        bne @SkipUpdates

        jsr read_input ; read controller input and change sprite position accordingly
        jsr UpdateEnemies   ; Update all enemies
        jsr UpdateGameplay  ; Updates Gameplay logic

    @SkipUpdates:
        ; Prepare the OAM buffer.
        jsr ppu_clear_oam
        
        ; Draw player
        DRAW_SPRITE rectAX, rectAY, #SPRITE_SQUARE, #(SPRITE_PALETTE_1)

        ; Draw enemy 0 (horizontal movement)
        DRAW_SPRITE enemy_x, enemy_y, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2)

        ; Draw enemy 1 (vertical movement)
        DRAW_SPRITE enemy_x+1, enemy_y+1, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2)

        ; Draw enemy 3 (circular movement)
        DRAW_SPRITE enemy_x+2, enemy_y+2, #SPRITE_CIRCLE, #(SPRITE_PALETTE_2)

        jmp MainLoop
    .endproc

; endsegment CODE

.endif ; MAIN_S