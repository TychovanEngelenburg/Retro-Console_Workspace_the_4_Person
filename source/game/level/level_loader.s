
; =============================
; This script handles selecting and loading levels.
;
; Contributors: Tycho van E.
; =============================

.ifndef LEVEL_LOADER_S
LEVEL_LOADER_S = 1

.include "game/level/levels/level1.inc"
.include "game/level/levels/level2.inc"
.include "game/level/levels/level3.inc"
.include "game/level/levels/level4.inc"
.include "game/level/levels/level5.inc"


.include "game/objects/pickups.s"
.include "game/enemies/enemy_loader.s"



.segment "RODATA"

    LevelTable:
        ; Count of how many levels are included
        .byte 5     ; Count    

        ; Define levels here (read in order):
        .word Level2    ; current_level == 1
        .word Level1    ; current_level == 0
        .word Level5    ; current_level == 1
        .word Level3    ; current_level == 1
        .word Level4    ; current_level == 1


    ;

; endsegment RODATA




.segment "ZEROPAGE"
    current_level: .res 1   
    level_data_ptr: .res 2
; endsegment ZEROPAGE



.segment "CODE"
    ; =============================
    ; Increment the level index if possible. 
    ; Otherwise trigger event_last_level_reached.
    ;
    ; Carry set = level increased successfully
    ; Carry clear = last level reached (would have been out of range)
    ; =============================
    .proc increase_level
        lda current_level ; Get next level index
        clc
        adc #1

        cmp LevelTable             
        bcs @OutOfRange     ; If next index is out of range do not increase

        sta current_level     ; Store new increased index
        sec
        rts
        
        @OutOfRange:
            clc
            rts
        ; 
    .endproc ; increase_level



    ; =============================
    ; Update the pointer to the correct level data.
    ; This is automatically called when loading the level.
    ; =============================
    .proc update_lvl_ptr
        lda current_level
        asl  ; Account for 16 bit addresses (2 bytes)
        tax

        ; Get the selected level's address, account for byte 0 being count
        lda LevelTable + 1, X   ; Write low byte
        sta level_data_ptr

        lda LevelTable + 2, X   ; Write high byte
        sta level_data_ptr + 1

        rts
    .endproc



    ; =============================
    ; Load the currently selected (current_level) level
    ; =============================
    .proc load_current_level
        jsr ppu_disable     ; Disable the ppu while loading
        jsr ClearEnemies    ; Clear all current enemies off the screen
        jsr update_lvl_ptr

        ldy #0  ; Current byte offset in level data

        ; =============================
        ; Map loading
        ; =============================
        lda (level_data_ptr), Y  ; Get map low byte
        sta map_selected_addr       ; Write map logic low byte
        sta ppu_nametable_addr      ; Write it to ppu nametable low byte
        iny

        lda (level_data_ptr), Y  ; Get map high byte
        sta map_selected_addr + 1   ; Write map logic high byte
        sta ppu_nametable_addr + 1  ; Write it to ppu nametable high byte
        iny


        ; The actual refreshing of the background happens at the end of loading!


        ; =============================
        ; Player spawn 
        ; =============================
        ; Set player X
        lda (level_data_ptr), Y
        sta player_pos_x
        iny

        ; Set player Y
        lda (level_data_ptr), Y
        sta player_pos_y
        iny



        ; =============================
        ; Goal loading
        ; =============================
        ; Set goal X
        lda (level_data_ptr), Y
        sta goal_hit_x
        iny

        ; Set goal Y
        lda (level_data_ptr), Y
        sta goal_hit_y
        iny

        ; Set goal width
        lda (level_data_ptr), Y
        sta goal_hit_width
        iny

        ; Set goal height
        lda (level_data_ptr), Y
        sta goal_hit_height
        iny



        ; =============================
        ; Pickup loading
        ; =============================
        ; Load pickup data low byte
        lda (level_data_ptr), Y
        sta pickup_data_ptr
        iny

        ; Load pickup data high byte
        lda (level_data_ptr), Y
        sta pickup_data_ptr + 1
        iny

        tya     ; push y to not lose it
        pha
        jsr load_pickups
        pla     ; pull y again
        tay



        ; =============================
        ; Enemy loading
        ; =============================
        ; Load enemy data low byte
        lda (level_data_ptr), Y
        sta enemy_data_ptr
        iny

        ; Load enemy data high byte
        lda (level_data_ptr), Y
        sta enemy_data_ptr + 1
        iny

        tya     ; push y to not lose it
        pha
        jsr LoadEnemies
        pla     ; pull y again
        tay



        ; =============================
        ; Update map background
        ; =============================
        jsr ppu_write_nametable
        jmp ppu_enable
    .endproc

.endif ; LEVEL_LOADER_S
