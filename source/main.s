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
.include "nes_lib/constants/constants.inc"
.include "nes_lib/macros.inc"


.include "cartridge/header.s"
.include "cartridge/vectors.s"

.include "nes_lib/mathematics/multiply8x8.s"
.include "nes_lib/mathematics/trigonometry.s"
.include "game/collision/rectangle_rectangle.s"


.include "game/gameplay/state_machine.s"

.include "nes_lib/hardware/interrupts/reset.s"
.include "nes_lib/hardware/interrupts/nmi.s"

.include "game/level/level_loader.s"

.include "game/memory/zeropage.s"

.include "resources/resources.inc"

.include "nes_lib/hardware/ppu.s"
.include "nes_lib/hardware/input.s"
.include "nes_lib/hardware/apu.s"

.include "nes_lib/audio/famistudio_ca65.s"



.segment "RODATA"
    .include "resources/audio/main_song.s"
    .include "resources/audio/sound_effects.s"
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
        PLAY_SONG #MAIN_SONG ; Play the main song

        ; Initialize counters
        lda #0
        sta player_deaths
        sta current_level
        
        lda #MODE_STANDARD
        sta game_modes
        
        ; Initialize game state
        lda #STATE_NONE ; Reset gamestate to none so onenter is called correctly
        sta game_state
        CHANGE_STATE #STATE_MENU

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

        jsr update_state_current
        jsr draw_state_current

        jmp main
    .endproc
; endsegment CODE

.endif ; MAIN_S
