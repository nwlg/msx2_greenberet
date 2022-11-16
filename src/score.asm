enemy_scores_by_id_table:
;PROTA_ID	                equ     1
    db  3;ENEMY_GUY0_ID               equ     2
    db  0;ACTOR_DYING_ID				equ		3
    db  1;ENEMY_GUNGUY_ID				equ		4
    db  0;ENEMY_BULLET_ID				equ		5
    db  1;ENEMY_REGULARGUY_ID			equ		6
    db  2;ENEMY_JUMPINGGUY_ID			equ		7
    db  4;ITEM_BAZOOKA_ID				equ		8
    db  0;BAZOOKA_FIRE_ID				equ		9
    db  0;BAZOOKA_BULLET_ID			equ		10
    db  0;PROTA_GRANADE_LAUNCHED		equ		11
    db  0;PROTA_GRANADE_EXPLOSION		equ		12
    db  2;ENEMY_LANDMINE				equ		13
    db  0;HARMLESS_EXPLOSION			equ		14
    db  3;ENEMY_ARTILLERY_GUY			equ		15
    db  0;ENEMY_ARTILLERY_SHELL		equ		16
    db  0;ENEMY_ARTILLERY_SHELL_EXPLOSION			equ		17
    db  0;ENEMY_PARACHUTE_PRE_ID		equ		18
    db  0;ENEMY_PARACHUTE_ID			equ		19
    db  3;ENEMY_PARACHUTE_GUY_ID		equ		20
    db  0;ENEMY_BOSS_1_MASTER_ID		equ		21
    db  0;ENEMY_BOSS_1_TRUCK_ID		equ		22
    db  0;ENEMY_BOSS_2_MASTER_ID		equ		23
    db  2;ENEMY_BOSS_2_DOG_ID			equ		24
    db  0;ACTOR_DOG_DYING_ID			equ		25
    db  0;ENEMY_BOSS_3_MASTER_ID		equ		26
    db  4;ENEMY_BOSS_3_GYROCOPTER_ID	equ		27
    db  0;ENEMY_BOSS_4_MASTER_ID		equ		28
    db  4;ENEMY_BOSS_4_BURNER_ID		equ		29
    db  0;ENEMY_BOSS_3_FALLING_SHELL	equ		30
    db  0;ENEMY_BOSS_4_BAZOOKA_FIRE_ID	equ		31






;a - actor Id
add_score_automatic_enemy:
    sub     2   ;prota is not in the table
    ld      hl,enemy_scores_by_id_table
    call    ADD_HL_A
    ld      b,[hl]
    ld      c,3



add_score_checking_extra_hiscore:
    call    add_score

    ;check on hiscore
    ld      de,[hiscore_bin]
    ld      hl,[score_bin]
    xor     a
    sbc     hl,de
    jr      c,1f        ; NC means new highscore
    add     hl,de       ;restore
    ld      [hiscore_bin],hl
    ld      hl,score_0000
    ld      de,record_0000
[4] ldi     

    call    paint_hiscore

    
1:
    ;extra      prev_score_bin<EXTRA SCORE(40000)=<score_bin
    ld      de,EXTRA
    ld      hl,[prev_score_bin]
    xor     a
    sbc     hl,de       ;if C -> prev_score_bin<EXTRA, keep checking
    ret     nc  ;nc means prev_score_bin==EXTRA or >EXTRA

    ld      de,EXTRA
    ld      hl,[score_bin]
    xor     a
    sbc     hl,de       ;if C -> prev_score_bin<EXTRA, keep checking
    ret     c

    ;ok, extra life
    ld              a,SFX_PICK
	call	        play_sfx_number

    ;set lives anumber on screen
    ld      hl,Lives
    inc     (hl)
    ld      a,(hl)
    ld		hl,hmmm_lives_str
    call	paint_one_number

    ret




;b- value to add
;c - position  
add_score:
    push    bc
    ;save prev score
    ld      hl,score_0000
    ld      de,prev_score_0000
[4] ldi     ;cp
    pop     bc

    ld      hl,[score_bin]
    ld      [prev_score_bin],hl
    ld      a,b
    call    ADD_A_HL
    ld      [score_bin],hl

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




paint_hiscore:
        ld      c,HISCORE_LAST_DIGIT_DST_X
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
        ld      (hmmm_hiscore_str+4),a    ;lo dstX  
        sub     8
        ld      c,a         ;save for later

        push    hl
        push    bc

        ld      a,(de)
        ld      hl,hmmm_hiscore_str
        call    paint_one_number

        pop     bc
        pop     hl
        
        dec     hl
        dec     de

        djnz    .loop
        ret




paint_score:
        ;call    paint_hiscore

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