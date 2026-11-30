; Contributor: Aslan

.segment "RODATA"

; ==========================================
; TRIGONOMETRY LOOKUP TABLE for rotation
; !! The angle should be in accumulator before calling !!
; Results will be in accumulator ( trigonometric value ) and trigonometrySign variable ( + or - )
;
; The table contains 64 entries representing the sine values for 64 angles of the first quadrant only
; An additional entry has the value at exactly the quarter turn

; The other quadrants are calculated by reversing the entries
;  First quadrant ( $0 -> $3F ): Simple entry fetch from the lookup table
; Second quadrant ( $40 -> $7F ): Fetching the entries in the REVERSE DIRECTION after modulo of a quarter turn
;  Third quadrant ( $80 -> $BF ): Fetching the entries in NORMAL DIRECTION after modulo but with a NEGATIVE sign
; Fourth quadrant ( $C0 -> $FF ): Fetching the entries in the REVERSE DIRECTION after modulo and with a NEGATIVE sign

; The cosine is calculated by simply adding a quarter turn to the angle and calling the sine function
; ==========================================

QuarterSineLookup65: ; The lookup table with 65 entries for the first quarter ( $0 -> $40 )
  .byte $00, $03, $06, $09, $0C, $10, $13, $16, $19, $1C, $1F, $22, $25, $28, $2B, $2E
  .byte $31, $33, $36, $39, $3C, $3F, $41, $44, $47, $49, $4C, $4E, $51, $53, $55, $58
  .byte $5A, $5C, $5E, $60, $62, $64, $66, $68, $6A, $6B, $6D, $6F, $70, $71, $73, $74
  .byte $75, $76, $78, $79, $7A, $7A, $7B, $7C, $7D, $7D, $7E, $7E, $7E, $7F, $7F, $7F
  .byte $7F ; Final entry representing the exact quarter turn sine value used for correct mirroring

.segment "CODE"
.proc GetSine

	sta trigonometryPhase	; Save original phase/angle since it will be altered to find the quadrant
	.repeat 6       		; Assembly loop ( this will not be an actual loop, it will just write lsr 6 times )
    	lsr					; Get bit 7 and 6 into bit 1 and 0 respectively
	.endrepeat
							; The only possibilities for the accumulator are now 0, 1, 2, and 3 representing each quadrant
							; This works since previously bit 7 and 6 together represented chunks of 64 bits
	cmp #$00
    	beq @FirstQuadrant
    cmp #$01
    	beq @SecondQuadrant
    cmp #$02
    	beq @ThirdQuadrant
    ; Fourth quadrant ( because no other branch was called )
		lda #$01
    	sta trigonometrySign	; Fourth quadrant has a negative sine, noted with value 1

								; Now we want to get ( 64 - A ) to get the entries in reverse
								; To avoid unnecessary storing of variables this is done by an exclusive logical OR trick
		lda trigonometryPhase	; Load the original angle again
    	and #$3F            	; Strip away bit 7 and 6 leaving only a value of 0 -> 63 in the Accumulator
		eor #$3F				; This returns ( 63 - A ) by flipping the values of the 6 least significant bits
								; We actually wanted to get ( 64 - A ) because this takes care of the exact quarter edge case
								; In its stead we perfrom ( ( 63 - A ) + 1 )
		clc
    	adc #$01       			; Increment by 1 to obtain ( 64 - A )
    	jmp @FetchEntry
		
	
	@FirstQuadrant:

		lda #$00
		sta trigonometrySign	; First quadrant has a positive sine, noted with value 0
		lda trigonometryPhase	; Load the original angle again
    	and #$3F            	; Strip away bit 7 and 6 leaving only a value of 0 -> 63 in the Accumulator
		jmp @FetchEntry			; Get the magnitude of the sine

	@SecondQuadrant:

		lda #$00
    	sta trigonometrySign	; Second quadrant has a positive sine, noted with value 0

								; Now we want to get 64 - A to get the entries in reverse
								; To avoid unnecessary storing of variables this is done by an exclusive logical OR trick
		lda trigonometryPhase	; Load the original angle again
    	and #$3F            	; Strip away bit 7 and 6 leaving only a value of 0 -> 63 in the Accumulator
		eor #$3F				; This returns ( 63 - A ) by flipping the values of the 6 least significant bits
								; We actually wanted to get ( 64 - A ) because this takes care of the exact quarter edge case
								; In its stead we perfrom ( ( 63 - A ) + 1 )
		clc
    	adc #$01       			; Increment by 1 to obtain ( 64 - A )
    	jmp @FetchEntry

	@ThirdQuadrant:

		lda #$01
		sta trigonometrySign	; Third quadrant has a negative sine, noted with value 1
		lda trigonometryPhase	; Load the original angle again
    	and #$3F            	; Strip away bit 7 and 6 leaving only a value of 0 -> 63 in the Accumulator
		jmp @FetchEntry			; Get the magnitude of the sine

	@FetchEntry:

		tax							; The phase needs to be in X or Y to be used as offset
		lda QuarterSineLookup65,x	; Actually fetch the value from the lookup table using x as offset
		rts

.endproc

; To get the cosine all you have to do is increment the angle by a quarter turn and call it as if it were a sine
; The input angle still needs to be in the accumulator and the output is still in the accumulator and trigonometrySign
.proc GetCosine

    clc
    adc #$40
    jsr GetSine
    rts

.endproc
