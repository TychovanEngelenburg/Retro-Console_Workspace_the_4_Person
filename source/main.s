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


.include "gameplay/state_machine.s"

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
        lda #STATE_NONE ; Reset gamestate to none so onenter is called correctly
        sta game_state
        CHANGE_STATE #STATE_MENU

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

        jsr update_state_current
        jsr draw_state_current

        jmp main
    .endproc
; endsegment CODE

.endif ; MAIN_S
