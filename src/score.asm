

;b- value to add
;c - position  
add_score:
    push    bc
    ;save prev score
    ld      hl,score_0000
    ld      de,prev_score_0000
[4] ldi     ;cp
    pop     bc

	ld hl,score_0000 - 2560
.common_code:
	ld a,b
	ld b,10
	add hl,bc
	add (hl)
	ld (hl),a
	sub b
	ret c
	ld (hl),a
	inc c
.add_loop:
	dec c
	ret z
	dec hl		;; You can test the value in C here to determine when to increment lives (eg. ld a,c:cp 2:call z,inc_lives)
	inc (hl)
	ld a,(hl)
	sub b
	ret nz
	ld (hl),a
	jr .add_loop  




;hl - initiated str
;a  - number
paint_one_number:
[3]		rlca		;numberx8
		add			NUMBERS_FIRST_DIGIT_SRC_X
		;we need to update just src X first byte (lower byte)
		ld		(hl),a
		;hl ready
		jp		DoCopy_plain    



paint_score:
        ld      c,SCORE_LAST_DIGIT_DST_X
        ld      hl,prev_score_0000+3
        ld      de,score_0000+3
        ld      b,4
.loop:

        ld      a,(de)
        cp      (hl)
        ret     z

        ;we presume first left digit has changed at least
        ;populate hmmm_score_str srcX and dstX
        ;ld      a,(score_0000+3)            ;4 digits, so max 9999 00
        ld      a,c
        ld      (hmmm_score_str+4),a    ;lo dstX
        sub     8
        ld      c,a         ;save for later

        push    hl
        push    bc

        ld      a,(de)
        ld      hl,hmmm_score_str
        call    paint_one_number

        pop     bc
        pop     hl
        
        dec     hl
        dec     de

        djnz    .loop


        ret