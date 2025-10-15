norom

macro org(offset)
    org $10+((<offset>-$8000))
	base <offset>
endmacro

;Disable writing to the score counter
%org($84FA)
	nop
	nop
	nop
	nop
	nop
	nop
	
;Replace Level Number with Framerule
%org($867C)
	ldy $077f
	nop			;Replaces INY instruction
	
;Give Mario his flashing palette for 1-1 Flagpole Glitch
%org($8F97)
	rts
	
FPGHash:
	db $0C, $08, $0D, $07 ;Ideal 1-1 Flagpole Glitch value (0C8D70)
	
	ldx #$03
-	lda $07df,x
	cmp FPGHash,x
	bne +
	dex
	bpl -
	lda #$ff
	bmi ++
+	lda #$00
++	sta $079f
	rts
	
%org($B14C)
	
	jsr UpdateSubpixelSpeed
	
;Disable writing to the score counter
%org($B8A2)
	nop
	nop
	nop
	nop
	nop
	nop
	
;Display subpixel speed instead of Coin Tally
%org($BBFE)
	rts
	nop
	
UpdateSubpixelSpeed:
	ldx #$00
	lda $0705,x
	sta $01
	ldy #$16
	jsr UpdateTopScore
	ldx #$00
	jsr UpdateSockHash
	lda $077f
	and #$03
	cmp #$02
	bne +
	lda #$02
	jsr $8F06
	ldy $0300
	lda $02fb,y
	bne +
	lda #$24
	sta $02fb,y
+	jsr $8f9c
	jsr $af93
	rts
	
;Brick shatters will not update score
%org($BE15)
	nop
	nop
	nop
	nop
	nop
	nop
	
;Update Sockfolder Hash
%org($C632)
UpdateSockHash:
	lda $0400,x
	sta $03
	lda $86,x
	sta $02
	lda $6d,x
	sta $01
	lda $ce,x
	eor #$ff
	lsr
	lsr
	lsr
	bcc +
	pha
	clc
	lda #$80
	adc $03
	sta $03
	lda $02
	adc #$02
	sta $02
	lda $01
	adc #$00
	sta $01
	pla
+	sta $04
	asl
	asl
	adc $04
	adc $02
	sta $02
	lda $01
	adc #$00
	sta $01
	ldx #$02
-	ldy #$07
	jsr StoreSockHash
	dex
	bpl -
	rts
	
;Replace Fireworks with Custom Code
%org($C7B3)
	db $95, $d3
	
%org($D2EA)
	db $0e, $d3
	
;Update Top Score
%org($D2F2)
UpdateTopScore:
	txa
	asl
	sta $00
	tya
	adc $00
	tay
	lda $01,x
	and #$0f
	sta $07d8,y
	lda $01,x
	lsr
	lsr
	lsr
	lsr
	sta $07d7,y
	rts
	
;Do not award points from the game timer
%org($D33F)
	nop
	nop
	nop