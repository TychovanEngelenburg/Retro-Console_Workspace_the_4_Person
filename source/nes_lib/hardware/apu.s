.ifndef APU_S
APU_S = 1

.segment "CODE"
    .proc apu_init
        ; Initialze music
        ldx #<music_data_another_winter ; Load low byte into x
        ldy #>music_data_another_winter ; Load high byte into y
        lda #1 ; 1 = NTSC
        jsr famistudio_init

        ; Initialize sound effects
        ldx #<sounds
        ldy #>sounds
        jsr famistudio_sfx_init

        rts
    .endproc
; endsegment

.endif