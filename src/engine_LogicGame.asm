;#                               #####                       
;#        ####   ####  #  ####  #     #   ##   #    # ###### 
;#       #    # #    # # #    # #        #  #  ##  ## #      
;#       #    # #      # #      #  #### #    # # ## # #####  
;#       #    # #  ### # #      #     # ###### #    # #      
;#       #    # #    # # #    # #     # #    # #    # #      
;#######  ####   ####  #  ####   #####  #    # #    # ######

LogicGame:

        ld	a,b	; Substatus
        call	jumpIndex

        dw      GameInit
        dw      GameNewRoom
        dw      GameMain
        dw      GameNextStage





GameInit:
        ;default set adjust
        ;a already 0
        out	(#99),a
        ld	A,18+128
        out	(#99),a			;set offset 


        ;Clean VRAM
        ld	hl,hmmv_clean_all		
        call	DoCopy_plain_short
        call	WaitCopyToFinish



        jp      nextSubStatus

GameNewRoom:
        di
        ld	a,2
        ld	[#7700],a

        ;load tileset patterns and colors        
        ld	a,1
        ld	hl,#0000
        call	SetVdp_Write
        ld	hl,bitmap_tileset
        ld	de,#2000
        call	myldirvm
        
        ld	a,1
        ld	hl,#8000
        call	SetVdp_Write
        ld	hl,sprites
        ld	de,32*128
        call	myldirvm

        ld	hl,bitmap_tileset_pal
        call	SetPalet
        
        ld	a,1
        ld	[#7700],a

	;RAM init stuff

        ;screen 26x14, caches CACHE_COLUMNS x CACHE_ROWS
        ; init caches to #ff (cache failure)
        call	reset_cache_0
        call	reset_cache_1
        
        ;init copy structures
        ld	hl,hmmm_str_init
        ld	de,hmmm_str+8
        ld	bc,7		
        ldir
        ld	hl,hmmm_small_str_init
        ld	de,hmmm_small_str+8
        ld	bc,7		
        ldir

        ld	hl,lmmm_str_init
        ld	de,lmmm_str+8
        ld	bc,7		
        ldir		
        ;srcy for lmmm_str is always 8+512+256
        ld	hl,8+512+256
        ld	(lmmm_str+2),hl
        
        
        ;init vars
        ld	hl,map
        ld	[topleft_map_pivote],hl
        ld	hl,0
        ld	[map_step_counter],hl
        xor	a
        ld	[map_step_counter+2],a
        ld	[last_offset_buffer_0],a
        ld	[last_offset_buffer_1],a
        ld	[current_offset],a
        ld	[drawing_page],a
        ld	[vblank_flag],a
        ld	[ticks],a
        ld	(framePainted),a
        
        inc	a
        ld	[displaying_page],a
        ld	a,#FF
        ld	(actors+(ACTOR*10)+1),a
        
        ld	hl,character0
        ld	de,actors
        ld	bc,characters_init_end-character0
        ldir		
        
        xor	a
        ;a already set
        call	setpage

        ld      a,1
        ld      [GameEngineStarted],a
        ei
        jp      nextSubStatus









GameMain:
		di
		xor 	a
		ei
		ld 		(vblank_flag),a

.loop:
		ld 		a,(vblank_flag)
		or		a
		jr 		z, .loop

		xor 	a
		ld 		(vblank_flag),a

		ld		a,[ticks]
		cp		NUMBER_OF_TICKS_PER_FRAME
		jr 		c, .loop

		xor 	a
		ld 		(vblank_flag),a
		ld 		(ticks),a
	
	
		ld              a,[ControlStatus]       ;1s2TRLDU
		ld		bc,14
		bit             3,a                     ;R?
		jr		nz,.right
		jr.		1f

.right
	
		ld		hl,[map_step_counter+0] ;takes [map_step_counter+0] and [map_step_counter+1] (fractional and lower integer byte)
		ld		de,SCROLL_SPEED
		add		hl,de
		ld		[map_step_counter+0],hl
		ld		a,[map_step_counter+2]	;higher integer byte
		adc		0						;add carry from previous add hl,de
		ld		[map_step_counter+2],a
		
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
	
1:

		;select cache
		ld	a,[drawing_page]
		or	a
		jr	nz,.page1
;page0
		ld	de,cache0	
		jr.	.cont0
.page1:
		ld	de,cache1
		
.cont0:
		ld	[current_cache_ptr],de
		
		call	paint_offset_0
		call	UpdateAllActors

		call	WaitCopyToFinish
		call	flip_drawing_displaying_pages
		ld	a,1
		ld	(framePainted),a
                ret







GameNextStage:

                ret

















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
                        db      0,0,0
;characters_init_end:	
character1:       
			db 	2,1, 0,88+16, 0,196+8, 1, 0,0, 10,-2, 12, SCENE_CHANGE_COUNTER
			dw	LogicGuy1
                        db      0,0,0

character2:
			;	  St   Y     X	M				Sp
			db 	2,0, 0,56+16, 0,8+8, 1, 0,0, 0,2, 	8, SCENE_CHANGE_COUNTER
			dw	LogicGuy1
                        db      0,0,0
character3:       
			db 	1,1, 0,56+16, 0,196+8, 1, 0,0, 0,-2, 4, SCENE_CHANGE_COUNTER
			dw	LogicGuy0
                        db      0,0,0


character4:
			;	  St   Y     X	M				Sp
			db 	2,0, 0,24+16, 0,32+8, 1, 0,0, 0,2, 	8, SCENE_CHANGE_COUNTER
			dw	LogicGuy1
                        db      0,0,0
character5:       
			db 	1,1, 0,24+16, 0,164+8, 1, 0,0, 0,-2, 4, SCENE_CHANGE_COUNTER
			dw	LogicGuy0
                        db      0,0,0



character6:
			;	  St   Y     X	M				Sp
			db 	2,0, 0,88+16, 0,100+8, 1, 0,0, 30,2, 	8, SCENE_CHANGE_COUNTER
			dw	LogicGuy1
                        db      0,0,0

character7:       
			db 	1,1, 0,56+16, 0,180+8, 1, 0,0, 20,-2, 4, SCENE_CHANGE_COUNTER
			dw	LogicGuy0
                        db      0,0,0


character8:       
			db 	2,0, 0,24+16, 0,128+8, 1, 0,0, 0,3, 8, SCENE_CHANGE_COUNTER
			dw	LogicGuy1
                        db      0,0,0

characters_init_end:			
