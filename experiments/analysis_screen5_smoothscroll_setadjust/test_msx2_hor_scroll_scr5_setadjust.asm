	output "test_sc5_setadjust.rom"



VDP_ADDR equ 0x99
VDP_DATA equ 0x98		

PSG_A	equ	0a0h	;reg address
PSG_W	equ	0a1h	;reg data WR
PSG_R	equ	0a2h	;reg data

		
JIFFY	 equ #FC9E
		
ENASLT	equ	#0024		
FORCLR equ 0xF3E9  ; Foreground color (+1 = background color , +1 border)
CLIKSW equ 0xF3DB  ; bios click switch
RSLREG	EQU	#0138	; READ PRIMARY SLOT REGISTER
EXPTBL	EQU	#FCC1	; EXPANDED SLOT TABLE

HTIMI		equ #FD9F

CACHE_COLUMNS			equ		31;27
CACHE_ROWS				equ		16

SCENE_CHANGE_COUNTER	equ		3
NUMBER_OF_TICKS_PER_FRAME	equ	3;5;4
SCROLL_SPEED			equ		#0280

	STRUCT	ACTOR
ID		    	BYTE				    
Status		    BYTE
Ydec		    BYTE
Y		    	BYTE
Xdec		    BYTE
X		    	BYTE
Moving		    BYTE				    ; 0=Does not move
SpeedYdec	    BYTE
SpeedY		    BYTE
SpeedXdec	    BYTE
SpeedX		    BYTE

SpriteId		BYTE					;0-15 for this demo
Counter			BYTE	
	
LogicUpdatePtr	WORD	
	
	ENDS














		org		#4000
			
		db "AB"
		word BEGIN
		word 0,0,0,0,0,0

BEGIN:

		di
		im 		1
		ld 		sp,0xF380

		xor		a
		ld		[#6000],a
		inc		a
		ld		[#7700],a

		xor	a		
		ld	[CLIKSW],a	

		ld		a,5
		call 	0x005f				;screen 5

		ld		bc,#0a08			;disable hw sprites
		call	#0047		;WRTVDP
		
		ld		bc,#0107			;border color 1
		call	#0047		;WRTVDP

		ld		bc,#0009			;vdp 60hz & 192 lines
		call	#0047		;WRTVDP


		call	enable_rom_page2



		;default set adjust
		;a already 0
		out		(#99),a
		ld		A,18+128
		out		(#99),a			;set offset






		;Clean VRAM
		ld		hl,hmmv_clean_all		
		call	DoCopy_plain_short
		call	WaitCopyToFinish

/*		
		ld		a,2
		ld		[#7700],a		
		xor		a
		ld		hl,#0000
		call	SetVdp_Write		
		ld		hl,#8000
		ld		de,#4000
		call	myldirvm
		xor		a
		ld		hl,#8000
		call	SetVdp_Write		
		ld		hl,#8000
		ld		de,#4000
		call	myldirvm

		ld		a,3
		ld		[#7700],a		
		xor		a
		ld		hl,#4000
		call	SetVdp_Write		
		ld		hl,#8000
		ld		de,#2000
		call	myldirvm
		xor		a
		ld		hl,#8000+#4000
		call	SetVdp_Write		
		ld		hl,#8000
		ld		de,#2000
		call	myldirvm
	*/	

		ld		a,1
		ld		[#7700],a		


		
		;load tileset patterns and colors
		ld		a,1
		ld		hl,#0000
		call	SetVdp_Write
		ld		hl,bitmap_tileset
		ld		de,#2000
		call	myldirvm
		
		ld		a,1
		ld		hl,#8000
		call	SetVdp_Write
		ld		hl,sprites
		ld		de,32*128
		call	myldirvm



		ld		hl,bitmap_tileset_pal
		call	SetPalet






	;RAM init stuff

		;screen 26x14, caches CACHE_COLUMNS x CACHE_ROWS
		; init caches to #ff (cache failure)
		call	reset_cache_0
		call	reset_cache_1
		
		;init copy structures
		ld		hl,hmmm_str_init
		ld		de,hmmm_str+8
		ld		bc,7		
		ldir
		ld		hl,hmmm_small_str_init
		ld		de,hmmm_small_str+8
		ld		bc,7		
		ldir

		ld		hl,lmmm_str_init
		ld		de,lmmm_str+8
		ld		bc,7		
		ldir		
		;srcy for lmmm_str is always 8+512+256
		ld		hl,8+512+256
		ld		(lmmm_str+2),hl
		
		
		;init vars
		ld		hl,map
		ld		[topleft_map_pivote],hl
		ld		hl,0
		ld		[map_step_counter],hl
		xor		a
		ld		[map_step_counter+2],a
		ld		[last_offset_buffer_0],a
		ld		[last_offset_buffer_1],a
		ld		[current_offset],a
		ld		[drawing_page],a
		ld		[vblank_flag],a
		ld		[ticks],a
		ld		(framePainted),a
		
		inc		a
		ld		[displaying_page],a
		ld		a,#FF
		ld		(actors+(ACTOR*10)+1),a
		
		ld		hl,character0
		ld		de,actors
		ld		bc,characters_init_end-character0
		ldir		
		
		xor		a
		;a already set
		call	setpage

		call	setIM2tableAndHook		;disables interrupts
		ei
;		di
;		ld		a,#c3
;		ld		[HTIMI],a
;		ld		hl,isr
;		ld		[HTIMI+1],hl
;		ei


main_loop:
;[2]		halt

		di


		xor 	a
		ei
		ld 		(vblank_flag),a

.loop:
		ld 		a,(vblank_flag)
		;bit 	2, a
		;cp		5;7;5
		;jr 		z, main_loop
		or		a
		jr 		z, .loop
		;jr 		c, main_loop

		xor 	a
		ld 		(vblank_flag),a

		ld		a,[ticks]
		cp		NUMBER_OF_TICKS_PER_FRAME
		jr 		c, .loop

		xor 	a
		ld 		(vblank_flag),a
		ld 		(ticks),a
	
		
		call	read_controller
		ld		bc,14
		cp		3
		jr		z,.right
		;cp		7
		;jr		z,.left
		
		jr.		1f

.right
	
		ld		hl,[map_step_counter+0] ;takes [map_step_counter+0] and [map_step_counter+1] (fractional and lower integer byte)
		ld		de,SCROLL_SPEED
		add		hl,de
		ld		[map_step_counter+0],hl
		ld		a,[map_step_counter+2]	;higher integer byte
		adc		0						;add carry from previous add hl,de
		ld		[map_step_counter+2],a
		
/*		
[2]		inc		hl
		ld		[map_step_counter],hl
		ld		a,l
		and		00000111b		
		jr		nz,.skipavancepivote		
		ld		hl,[topleft_map_pivote]
		add		hl,bc
		ld		[topleft_map_pivote],hl
*/
		ld		hl,[map_step_counter+1] 	;integer bit
		;/8
		  ; T-Cycles: 44
		  ; Bytes: 11
		  ; Trashed: A
		  LD A, L
		  SRL H
		  RRA
		  SRL H
		  RRA
		  SRL H
		  RRA
		  LD L, A
	
		;hl*2
		add		hl,hl	
		push	hl
		;hl*4
		add		hl,hl
		push	hl
		;hl*8
		add		hl,hl		;8
		pop		de			;
		add		hl,de		;+*4
		pop		de			;
		add		hl,de		;+*2
	
		ld		de,map
		add		hl,de
		ld		[topleft_map_pivote],hl

/*x*14 = x*8 + x*4 + x*2 
	    8      4     2
	    16     8     4 = 28
	    24    12     6 = 42  
*/	    



.skipavancepivote:

		
/*

		ld		a,[current_offset]
[1]		inc		a
		and		00000111b
		ld		[current_offset],a
		cp		7;6;7
		jr.		nz,1f
;DON'T TOUCH A !!!!!		
		ld		hl,[topleft_map_pivote]
		add		hl,bc
		ld		[topleft_map_pivote],hl
		
*/		
		

;		jr.		1f		
;.left
;		ld		hl,[topleft_map_pivote]
;		jr		nz,1f
;		xor		a
;		sbc		hl,bc
;		ld		[topleft_map_pivote],hl
;		
;		ld		hl,[map_step_counter]
;		dec		hl
;		ld		[map_step_counter],hl
1:
		;ld		de,cache0
		;call	paint_offset_1


		;a has got the right value
		;;;;;ld		a,[current_offset]
		/*
		ld		a,[map_step_counter]
		and		00000111b
		out		(#99),a
		ld		A,18+128
		out		(#99),a			;set adjust
*/
		;select cache
		ld		a,[drawing_page]
		or		a
		jr		nz,.page1
;page0
;		call	reset_cache_0_if_new_offset
		ld		de,cache0	
		jr.		.cont0
.page1:
;		call	reset_cache_1_if_new_offset
		ld		de,cache1
		
.cont0:
		ld		[current_cache_ptr],de
		
		call	paint_screen
		call	UpdateAllActors

		call	WaitCopyToFinish
		call	flip_drawing_displaying_pages
		ld		a,1
		ld		(framePainted),a


		jp		main_loop

;current_offset 	0  -  0 , 0  
;				1  -  0 , -1









read_controller:
		xor		a
		jp		#d5




paint_screen:
		;ld		a,[current_offset]
		;or		a
		;jr.		z,paint_offset_0
		;jr.		paint_offset_1
		jr.		paint_offset_0



;de - cache0 or cache1 ptr
paint_offset_0: ;so CACHE_COLUMNS-1 x CACHE_ROWS-2
		ld		hl,[topleft_map_pivote]
		;de		cache0 or cache1
		
		
		;be aware Map is TRANSPOSED!
		;init X loop
		ld		ix,0+8										;+8;;;;;;;;;;;
		ld		b,CACHE_COLUMNS-1			;x counter
.loopX:
		push	bc						;save y counter			;(1)

		ld		[hmmm_str+4],ix			;dst x is set for all y inner loop
		;init Y loop
		ld		iy,0+8+8
		ld		b,CACHE_ROWS-2					;y counter				
.loopY:
		push	bc							
		
		push	de
		push	hl
		
		
		ld		a,[de]
		cp		[hl]				;cache hit?
		jr.		z,.cache_hit		;true-> don't draw, don't update cache
		;no cache hit
		ld		a,[hl]
		ld		[de],a				;update cache
		;draw 
		;a contains tile Id
		call	getTileSrc			;hl ptr to tile srcx srcy location on VRAM
		ld		de,hmmm_str
[4]		ldi								;srcx, srcy copied

		;ld		[hmmm_str+4],ix			;dst x
		ld		[hmmm_str+6],iy			;dst y 
		
		ld		hl,hmmm_str
		call	DoCopy



.cache_hit:		
;next
		ld		de,8
		add		iy,de

		pop		hl															;(3)
		pop		de

		inc		hl						;next y in map (it's transposed)
		inc		de						;next y in cache (it's transposed)
		
		pop		bc						;b counter from 15 to 1 (15 times)  ;(2)
		djnz	.loopY
				
		inc		de						;de finished with 15 but cache is x16 per column
		inc		de						;advance 2 to start new column
		
		ld		bc,8
		add		ix,bc				

		pop		bc																
		djnz	.loopX
		ret		









;4 pixels offset
;de - cache0 or cache1 ptr
paint_offset_1: ;so CACHE_ROWSxCACHE_COLUMNS
		;first column and last column are just 4 pixels wide

		ld		hl,[topleft_map_pivote]
		;de		cache0 or cache1
		
		
		;be aware Map is TRANSPOSED!
		;init X loop
		ld		ix,0+8							;+8;;;;;;;;;;;
		ld		[hmmm_small_str+4],ix			;dst x is set for all y inner loop


;;;;;;;First column
		;init Y loop
		ld		iy,0+8+8
		ld		b,CACHE_ROWS-2					;y counter									;*************************************************************************************		
.loopY_first_column:
		push	bc							
		
		push	de
		push	hl
		
		
		ld		a,[de]
		cp		[hl]				;cache hit?
		jr.		z,.cache_hit_first_column		;true-> don't draw, don't update cache
		;no cache hit
		ld		a,[hl]
		ld		[de],a				;update cache
		;draw 
		;a contains tile Id
		call	getTileSrc			;hl ptr to tile srcx srcy location on VRAM
		;hl is set
		ld		e,[hl]
		inc		hl
		ld		d,[hl]
										;de holds Y source
		push	hl
		ld		hl,4
		add		hl,de					;hl = srcX + 8
		ld		[hmmm_small_str+0],hl			;set srcX on copy structure		
		pop		hl
		inc		hl
		ld		de,hmmm_small_str+2		
[2]		ldi								;2 bytes for Y							;srcx, srcy copied

		;ld		[hmmm_small_str+4],ix			;dst x
		ld		[hmmm_small_str+6],iy			;dst y 
		
		ld		hl,hmmm_small_str
		call	DoCopy

.cache_hit_first_column:		
;next
		ld		de,8
		add		iy,de

		pop		hl															;(3)
		pop		de

		inc		hl						;next y in map (it's transposed)
		inc		de						;next y in cache (it's transposed)
		
		pop		bc						;b counter from 15 to 1 (15 times)  ;(2)
		djnz	.loopY_first_column
				
		inc		de						;de finished with 15 but cache is x16 per column
		inc		de						;advance 2 to start new column				



;;;;;;;;; now the rest of the columns but the last one (27th)
		ld		ix,4+8							;+8;;;;;;;;;;;
		ld		[hmmm_small_str+4],ix			;dst x is set for all y inner loop
		
		ld		b,CACHE_COLUMNS-2;25 27-2					;x counter
.loopX:
		push	bc						;save y counter			;(1)

		ld		[hmmm_str+4],ix			;dst x is set for all y inner loop
		;init Y loop
		ld		iy,0+8+8
		ld		b,CACHE_ROWS-2					;y counter				
.loopY:
		push	bc							
		
		push	de
		push	hl
		
		
		ld		a,[de]
		cp		[hl]				;cache hit?
		jr.		z,.cache_hit		;true-> don't draw, don't update cache
		;no cache hit
		ld		a,[hl]
		ld		[de],a				;update cache
		;draw 
		;a contains tile Id
		call	getTileSrc			;hl ptr to tile srcx srcy location on VRAM
		ld		de,hmmm_str
[4]		ldi								;srcx, srcy copied

		;ld		[hmmm_str+4],ix			;dst x
		ld		[hmmm_str+6],iy			;dst y 
		
		ld		hl,hmmm_str
		call	DoCopy
.cache_hit:		
;next
		ld		de,8
		add		iy,de

		pop		hl															;(3)
		pop		de

		inc		hl						;next y in map (it's transposed)
		inc		de						;next y in cache (it's transposed)
		
		pop		bc						;b counter from 15 to 1 (15 times)  ;(2)
		djnz	.loopY
				
		inc		de						;de finished with 15 but cache is x16 per column
		inc		de						;advance 2 to start new column

		ld		bc,8
		add		ix,bc				

		pop		bc																
		djnz	.loopX
		
		
		

;;;;;;;Last column
		ld		ix,4+((CACHE_COLUMNS-2)*8)+8							;+8;;;;;;;;;;;
		ld		[hmmm_small_str+4],ix			;dst x is set for all y inner loop


		;init Y loop
		ld		iy,0+8+8
		ld		b,CACHE_ROWS-2					;y counter				
.loopY_last_column:
		push	bc							
		
		push	de
		push	hl
		
		
		ld		a,[de]
		cp		[hl]				;cache hit?
		jr.		z,.cache_hit_last_column		;true-> don't draw, don't update cache
		;no cache hit
		ld		a,[hl]
		ld		[de],a				;update cache
		;draw 
		;a contains tile Id
		call	getTileSrc			;hl ptr to tile srcx srcy location on VRAM
		ld		de,hmmm_small_str
[4]		ldi								;srcx, srcy copied

		;ld		[hmmm_small_str+4],ix			;dst x
		ld		[hmmm_small_str+6],iy			;dst y 
		
		ld		hl,hmmm_small_str
		call	DoCopy

.cache_hit_last_column:		
;next
		ld		de,8
		add		iy,de

		pop		hl															;(3)
		pop		de

		inc		hl						;next y in map (it's transposed)
		inc		de						;next y in cache (it's transposed)
		
		pop		bc						;b counter from 15 to 1 (15 times)  ;(2)
		djnz	.loopY_last_column
		

		ret		




reset_cache_0:
		ld		hl,cache0
		ld		de,cache0+1
		ld		(hl),#ff
		ld		bc,CACHE_ROWS*CACHE_COLUMNS-1
		ldir
		ld		a,[current_offset]
		ld		[last_offset_buffer_0],a
		ret


reset_cache_1:
		ld		hl,cache1
		ld		de,cache1+1
		ld		(hl),#ff
		ld		bc,CACHE_ROWS*CACHE_COLUMNS-1
		ldir
		ld		a,[current_offset]
		ld		[last_offset_buffer_1],a
		ret















;a - super tile id
; return 
;	hl - ready pointing at the next four bytes with x and y source values 
; modifies af,hl,de
getTileSrc:
		ld		h,0
		ld		l,a
		add		hl,hl		;x2
		add		hl,hl		;x4
		ld		de,tiles2copycoordsTable	
		add		hl,de
		ret



flip_drawing_displaying_pages:
	 ld	  	a,[drawing_page]
	 ld		[displaying_page],a
	 ld		e,a
	 inc  	a
	 and  	#01
	 ld		[drawing_page],a
     ;;call	setpage
	 ret





	;htimi hook
isr:
		push	af
		push	hl
			
			
		in		a,[#99]
		bit		7,a			;1->VDP VBlank interrupt
		jr.		z,.end


		ld		hl,vblank_flag
		;inc		(hl)
		ld		(hl),1
		ld		hl,ticks
		inc		(hl)



		ld		a,(hl)
		cp		NUMBER_OF_TICKS_PER_FRAME
		jr 		c,.end
		ld		a,(framePainted)
		or		a
		jr		z,.end


		ld		a,[map_step_counter+1]
		and		00000111b
		out		(#99),a
		ld		A,18+128
		out		(#99),a			;set adjust

		ld		a,[displaying_page]
		call	setpage		
		
		xor		a
		ld		(framePainted),a

.end:
		pop		hl
		pop		af
		ei		
		ret





enable_rom_page2:
	CALL	RSLREG
[2]	RRCA
	AND	3		; SLOT EN #4000-#7FFF
	LD	C,A
	LD	B,0
	LD	HL,EXPTBL	; EXPANDED SLOT TABLE
	ADD	HL,BC
	LD	C,A
	LD	A,(HL)
	AND	#80		; IS IT EXPANDED?
	OR	C
	LD	C,A
[4]	INC	HL
	LD	A,(HL)		; CURRENT SUBSLOT
	AND 	#0C
	OR	C		; SLOT AND SUBSLOT OF THE ROM
	LD	H,#80		; H - BIT 6 AND 7 CONTAINS THE PAGE NUMBER (00-11) #8000-#BFFF
	CALL	ENASLT		; ENABLE GAME ROM IN #8000-#BFFF
	ret





UpdateAllActors:
		ld		ix,actors
.loop:
		ld		a,(ix)
		inc		a
		ret		z			;#FF? -> end
		dec		a			
		jr		z,.next		;#00 -> not in use

		ld		hl,.backFromLogicUpdate
		push	hl
		
		ld		l,(ix+ACTOR.LogicUpdatePtr+0)
		ld		h,(ix+ACTOR.LogicUpdatePtr+1)
		jp		(hl)

.backFromLogicUpdate:
		call	EngineMoveActor
		call	PaintActorOnScreen

.next:
		ld		de,ACTOR
		add		ix,de
		jr.		.loop






EngineMoveActor:
                    ld      a, (ix+ACTOR.Moving)            ; 0=Does not move
                    and     a
                    ret     z                               ; Can't move
                    ld      b, 2                            ; 2 iterations: Y and X
                    push    ix                              ; Save pointer to actor
.MoveActor2:
                    ld      e, (ix+ACTOR.SpeedYdec)
                    ld      d, (ix+ACTOR.SpeedY)            ; DE = Speed X or Y
                    ld      l, (ix+ACTOR.Ydec)
                    ld      h, (ix+ACTOR.Y)                 ; HL = X or Y
                    add     hl, de
                    ld      (ix+ACTOR.Ydec), l
                    ld      (ix+ACTOR.Y), h                 ; Update X or Y

                    inc     ix
                    inc     ix                              ; Offset to X related variables
                    djnz    .MoveActor2

                    pop     ix                              ; Restore pointer to actor
                    ret





;ix - actor structure ptr
PaintActorOnScreen:

					;;;;
					;invalidate cache sprite related tiles
					;cache is transposed 16x27
					;16*x + y

					ld		a,(ix+ACTOR.X)
[3]					srl		a

					ld		h,0
					ld		l,a
[4]					add		hl,hl	;16*x

					
					ld		a,(ix+ACTOR.Y)
					sub		16				;screen offset
[3]					srl		a
					ld		c,a
					ld		b,0

					add		hl,bc					
					ex		de,hl
										
					ld		iy,[current_cache_ptr]
					add		iy,de
					ld		a,#ff

					;TODO: optimize
					ld		[iy+0],a
					ld		[iy-1],a
					ld		[iy+1],a
					ld		[iy+0-16],a
					ld		[iy+1-16],a
					ld		[iy-1-16],a				
					ld		[iy+0-32],a
					ld		[iy+1-32],a
					ld		[iy-1-32],a
/*
					ld		[iy+0+32],a
					ld		[iy+1+32],a
					ld		[iy-1+32],a
					ld		[iy+0-32],a
					ld		[iy+1-32],a
					ld		[iy-1-32],a
*/					
					
					
					;;;;




					ld		a,(ix+ACTOR.SpriteId)
					;src y is always set

					;src x
					;a=0 to 15, a * 16 <256
[4]					rlca			;x16
					ld		h,0
					ld		l,a
					ld		(lmmm_str+0),hl
					;dst x
					ld		a,(ix+ACTOR.X)
					sub		8
					ld		l,a		;h already 0						
					ld		(lmmm_str+4),hl				
					
					;dst y			;DoCopy will select the right VRAM page
					ld		a,(ix+ACTOR.Y)
					sub		8
					ld		l,a		;h already 0
					ld		(lmmm_str+6),hl				

					ld		hl,lmmm_str
					jp		DoCopyCurrentDrawingPage











;ix - actor structure ptr
LogicGuy0:					
					ld		a,(ix+ACTOR.Status)
					call	JumpIndex
					dw		.moveright
					dw		.moveleft
					
.moveright:
					ld		a,(ix+ACTOR.X)
					cp		255-24
					jr.		c,.carryon
					ld		de,-#0100;-#0280
					call	SetActorSpeedX
					ld		(ix+ACTOR.SpriteId),4
					ld		(ix+ACTOR.Status),1					
					jr.		.carryon
							
.moveleft:				
					ld		a,(ix+ACTOR.X)
					cp		16+16
					jr.		nc,.carryon
					ld		de,#0100;#0280
					call	SetActorSpeedX										
					ld		(ix+ACTOR.SpriteId),0
					ld		(ix+ACTOR.Status),0
					;jr.		.carryon
					
.carryon:
					jp		UpdateGeneralGuySprite




;ix - actor structure ptr
LogicGuy1:
					ld		a,(ix+ACTOR.Status)
					call	JumpIndex
					dw		.moveright
					dw		.moveleft
					
.moveright:
					ld		a,(ix+ACTOR.X)
					cp		255-24
					jr.		c,.carryon
					ld		de,-#0480
					call	SetActorSpeedX
					ld		(ix+ACTOR.SpriteId),12
					ld		(ix+ACTOR.Status),1
					jr.		.carryon
							
.moveleft:				
					ld		a,(ix+ACTOR.X)
					cp		16+16
					jr.		nc,.carryon
					ld		de,#0480
					call	SetActorSpeedX
					ld		(ix+ACTOR.SpriteId),8
					ld		(ix+ACTOR.Status),0
					;jr.		.carryon
					
.carryon:
					jp		UpdateGeneralGuySprite





UpdateGeneralGuySprite:
					dec		(ix+ACTOR.Counter)
					ret		nz
					ld		(ix+ACTOR.Counter),SCENE_CHANGE_COUNTER
					ld		a,(ix+ACTOR.SpriteId)
					ld		c,a
					
					and		11111100b
					ld		b,a
					inc		c
					ld		a,c
					and		00000011b
					or		b
					ld		(ix+ACTOR.SpriteId),a
					ret



;----------------------------------------------------------------------------
;
; Set actor speed X
;
; In:
;    E = Speed X dec
;    D = Speed X
;
;----------------------------------------------------------------------------

SetActorSpeedX:
                    ld      (ix+ACTOR.SpeedXdec), e
                    ld      (ix+ACTOR.SpeedX), d
                    ret


;---------------------------------------------------------------------------
; Suma HL + A
;---------------------------------------------------------------------------

ADD_A_HL:
ADD_HL_A:
                        add     a, l
                        ld      l, a
                        ret     nc
                        inc     h
                        ret


;---------------------------------------------------------------------------
; Jump index
;---------------------------------------------------------------------------
JumpIndex:
jumpIndex:
                        add     a, a
jumpIndex2:
                        pop     hl
                        call    getIndexHL_A
                        jp      (hl)



;---------------------------------------------------------------------------
; In:   HL = Lista de punteros
;        A = Indice 
; Out:  HL = Puntero indicado por A     
;---------------------------------------------------------------------------
getPointerHL2A:
                        add     a,a
getIndexHL_A:
                        call    ADD_A_HL
                        ld      a, (hl)
                        inc     hl
                        ld      h, (hl)
                        ld      l, a
                        ret     
GetIndexDE:
GetPointerDE2A:
                        ld      l, a
                        ld      h, 0
                        add     hl, hl
                        add     hl, de
                        ld      e, (hl)
                        inc     hl
                        ld      d, (hl)
                        ret
                        












setIM2tableAndHook:

; disable interrupts while we're install ours
	di
; set up the interrupt jump table to jump to $f0f0
	
	ld a,#f0
	ld (#f000),a
	ld hl,#f000
	ld de,#f001	
	ld bc,256				;OJO... la tabla son 257 bytes!!! Tocatelaspelotas!!! from #f000 to #f101
	ldir	
	
	ld		a,#c3
	ld		[#f0f0],a
	ld		hl,isr
	ld		[#f0f1],hl
	
; set $99 into I
	ld a,$f0
	ld I,a
; set interrupt mode 2
	im 2
	
	ret











;=================================================================
;= VDP-Routines ==================================================
;=================================================================
;
;
;Set VDP port #98 to start writing from address AHL (17-bit)
;
SetVdp_Write: rlc     h
              rla
              rlc     h
              rla
              srl     h
              srl     h
              di
              out     (#99),a       ;set bits 15-17
              ld      a,14+128
              out     (#99),a
              ld      a,l           ;set bits 0-7
              nop
              out     (#99),a
              ld      a,h           ;set bits 8-14
              or      64            ; + write access
              ei
              out     (#99),a       
              ret

;VDP must previously be set up
;hl		source
;de		bytes block size		
myldirvm:

                ld      c,VDP_DATA
myldirvm_lp:
				ld		a,[hl]
				out		[c],a
                inc		hl
                dec		de
                ld		a,d
                or		e
                jp		nz,myldirvm_lp	

                ret




;
;Set the VDP's palette to the palette HL points to
;Changes: AF, BC, HL (=updated)
;
SetPalet:     xor     a             ;Set p#pointer to zero.
              di
              out     (#99),a
              ld      a,16+128
              ei
              out     (#99),a
              ld      c,#9A
              DW      #A3ED,#A3ED,#A3ED,#A3ED   ;32x OUTI instruction
              DW      #A3ED,#A3ED,#A3ED,#A3ED   ; (faster than OTIR)
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              DW      #A3ED,#A3ED,#A3ED,#A3ED
              ret





WaitCopyToFinish:
			ld	a,2
			;di
			out	(#99),a		;select s#2
			ld	a,15+128
			out	(#99),a
			in	a,(#99)
			rra
			ld 	a,0		;back to s#0, enable ints
			out	(#99),a
			ld	a,15+128
			;ei
			out	(#99),a		;loop if vdp not ready (CE)
			jp	c,WaitCopyToFinish
			ret

;hl - copy str
DoCopyCurrentDrawingPage:
DoCopy:
		ld		a,[drawing_page]			;#00 or #01
		push	de
		push	hl

		ld		de,7
		add		hl,de						;dst Y high byte
	
		ld		[hl],a

		pop		hl
		pop		de

;
;Fast DoCopy, by Grauw
;In:  HL = pointer to 15-byte VDP command data
;Out: HL = updated
;
DoCopy_plain:		ld	a,32
			di
			out	(#99),a
			ld	a,17+128
			out	(#99),a
			ld	c,#9B

VDPready:
			ld	a,2
			di
			out	(#99),a		;select s#2
			ld	a,15+128
			out	(#99),a
			in	a,(#99)
			rra
			ld 	a,0		;back to s#0, enable ints
			out	(#99),a
			ld	a,15+128
			ei
			out	(#99),a		;loop if vdp not ready (CE)
			jp	c,VDPready
			
			;di
			;call	VDPready_wait
			DW	#A3ED,#A3ED,#A3ED,#A3ED	  ;15x OUTI
			DW	#A3ED,#A3ED,#A3ED,#A3ED	  ; (faster than OTIR)
			DW	#A3ED,#A3ED,#A3ED,#A3ED
			DW	#A3ED,#A3ED,#A3ED
			;ei
			ret



DoCopy_plain_short:
			ld	a,36
			di
			out	(#99),a
			ld	a,17+128
			out	(#99),a
			ld	c,#9B

VDPready_short:
			ld	a,2
			di
			out	(#99),a		;select s#2
			ld	a,15+128
			out	(#99),a
			in	a,(#99)
			rra
			ld 	a,0		;back to s#0, enable ints
			out	(#99),a
			ld	a,15+128
			ei
			out	(#99),a		;loop if vdp not ready (CE)
			jp	c,VDPready_short
			
			;di
			;call	VDPready_wait
			DW	#A3ED,#A3ED,#A3ED,#A3ED	  ;13x OUTI
			DW	#A3ED,#A3ED,#A3ED,#A3ED	  ; (faster than OTIR)
			DW	#A3ED,#A3ED,#A3ED,#A3ED
			DW	#A3ED
			;ei
			ret



;Display page A in screen 5
setpage:
;            ld a,e
            add a,a ;x32
            add a,a
            add a,a
            add a,a
            add a,a
            add a,31
            di
            out (0x99),a
            ld a,2+128
            ei
            out (0x99),a
            ret







hmmv_clean_all:				
			DW  0	,255                					;dx,dy
			DW  256	,256*4 									;nx,ny
			DB  #11	,0	,#C0		


hmmm_str_init:	
			DW	8,8							;nx,ny
			DB	0,0,#D0
hmmm_small_str_init:	
			DW	4,8						;nx,ny
			DB	0,0,#D0

lmmm_str_init:	
			DW  16,16+8           								;nx,ny
			DB  0,0,#98





character0:
			;	  St   Y     X	M				Sp
			db 	1,0, 0,88+16, 0,64+8, 1, 0,0, 0,2, 	0, SCENE_CHANGE_COUNTER
			dw	LogicGuy0
;characters_init_end:	
character1:       
			db 	2,1, 0,88+16, 0,196+8, 1, 0,0, 10,-2, 12, SCENE_CHANGE_COUNTER
			dw	LogicGuy1

character2:
			;	  St   Y     X	M				Sp
			db 	2,0, 0,56+16, 0,8+8, 1, 0,0, 0,2, 	8, SCENE_CHANGE_COUNTER
			dw	LogicGuy1
character3:       
			db 	1,1, 0,56+16, 0,196+8, 1, 0,0, 0,-2, 4, SCENE_CHANGE_COUNTER
			dw	LogicGuy0


character4:
			;	  St   Y     X	M				Sp
			db 	2,0, 0,24+16, 0,32+8, 1, 0,0, 0,2, 	8, SCENE_CHANGE_COUNTER
			dw	LogicGuy1
character5:       
			db 	1,1, 0,24+16, 0,164+8, 1, 0,0, 0,-2, 4, SCENE_CHANGE_COUNTER
			dw	LogicGuy0



character6:
			;	  St   Y     X	M				Sp
			db 	2,0, 0,88+16, 0,100+8, 1, 0,0, 30,2, 	8, SCENE_CHANGE_COUNTER
			dw	LogicGuy1

character7:       
			db 	1,1, 0,56+16, 0,180+8, 1, 0,0, 20,-2, 4, SCENE_CHANGE_COUNTER
			dw	LogicGuy0


character8:       
			db 	2,0, 0,24+16, 0,128+8, 1, 0,0, 0,3, 8, SCENE_CHANGE_COUNTER
			dw	LogicGuy1

characters_init_end:			









			

				














bitmap_tileset:
		incbin	"tileset_greenberet_256x64.raw"
bitmap_tileset_pal:
		incbin	"dashboard.pal"
sprites:
		incbin	"test_sprites_256x32.raw"
map:		
		incbin	"untitled.dat_256X14_transposed.dat"
tiles2copycoordsTable:
		incbin	"maplookuptable8x8.dat"
		

		ds		$c000-$,#ff
		
		
;page 2
		org		#8000
		incbin	"dashboard_256x192.raw_0"
		ds		#c000-$
;end page 2		
;page 3
		org		#8000
		incbin	"dashboard_256x192.raw_1"
		ds		#c000-$
;end page 3
		
		
		
		
		map	#c000
vblank_flag				#1
ticks					#1		
topleft_map_pivote		#2
map_step_counter		#3			;[map_step_counter+0] is fixed point fractional bit
									;[map_step_counter+1] lower byte integer bit
									;[map_step_counter+2] higher byte integer bit
current_offset			#1			;0-7
drawing_page			#1
displaying_page			#1
last_offset_buffer_0	#1			;0 or 1
last_offset_buffer_1	#1			;0 or 1
framePainted			#1			;0 no , 1 yes

current_cache_ptr		#2
						## 16
cache0					#CACHE_ROWS*CACHE_COLUMNS		;it's transposed
						## 16
cache1					#CACHE_ROWS*CACHE_COLUMNS		;it's transposed
hmmm_str				#15			;sx,sy	;dx,dy ;nx,ny	0,0,#D0
hmmm_small_str			#15			;sx,sy	;dx,dy ;nx,ny	0,0,#D0
lmmm_str				#15			;sx,sy	;dx,dy ;nx,ny	0,0,#98


actors					#ACTOR*10+1	;actors list + end token
		
