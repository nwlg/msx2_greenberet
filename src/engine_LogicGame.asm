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
        ld		a,2
        ld		[#7700],a

        ;load tileset patterns and colors        
        ld		a,1
        ld		hl,#0000
        call	SetVdp_Write
        ld		hl,bitmap_tileset
        ld		de,#2000
        call	myldirvm
        
        ld		hl,bitmap_tileset_pal
        call	SetPalet

		ld		a,3
		ld		[#7700],a

        ld		a,1
        ld		hl,#8000
        call	SetVdp_Write
        ld		hl,sprites
        ld		de,48*128
        call	myldirvm


        
        ld		a,1
        ld		[#7700],a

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
		ld	[requests],a
        
        inc	a
        ld	[displaying_page],a
 
        
        xor	a
        ;a already set
        call	setpage


        ld      a,1
        ld      [GameEngineStarted],a

		ld		iy,prota
		ld		c,PROTA_ID
		ld		b,0		;parameter
		ld		de,#0020
		ld		h,88+16
		call	AddFixedActor


;
		ld		c,ENEMY_GUY0_ID
		ld		b,0		;parameter
		ld		de,#0020
		ld		h,88;+16
		call	AddEnemy

		ld		c,ENEMY_GUY0_ID
		ld		b,0		;parameter
		ld		de,#0030
		ld		h,88+16
		call	AddEnemy

		ld		c,ENEMY_GUY0_ID
		ld		b,0		;parameter
		ld		de,#0040
		ld		h,88;+16
		call	AddEnemy
;
		ld		c,ENEMY_GUY0_ID
		ld		b,0		;parameter
		ld		de,#0050
		ld		h,88+16
		call	AddEnemy

		ld		c,ENEMY_GUY0_ID
		ld		b,0		;parameter
		ld		de,#0060
		ld		h,88;+16
		call	AddEnemy

		ld		c,ENEMY_GUY0_ID
		ld		b,0		;parameter
		ld		de,#0070
		ld		h,88+16
		call	AddEnemy
;
		ld		c,ENEMY_GUY0_ID
		ld		b,0		;parameter
		ld		de,#0080
		ld		h,88;+16
		call	AddEnemy

		ld		c,ENEMY_GUY0_ID
		ld		b,0		;parameter
		ld		de,#0090
		ld		h,88+16
		call	AddEnemy

		ld		c,ENEMY_GUY0_ID
		ld		b,0		;parameter
		ld		de,#00a0
		ld		h,88;+16
		call	AddEnemy
;










        ei

		;enable hardware sprites
		ld	a,8					;value
		di
		out	(#99),a
		ld	A,8+128				;port
		ei
		out	(#99),a
		;sprites 16x16
		ld	a,#62					;value
		di
		out	(#99),a
		ld	A,1+128				;port
		ei
		out	(#99),a

/*

 1f800 - 20000	patterns  (R#6 0011 1111)
 1f600 - 1f728  attribs   (R#5 1110 1111   R#11 0000 0011)
 1f400 - 1f600	colors	
*/
		;setup default attrib table
		call	setup_vdp_sprites_bit

		ld		a,1
		ld		hl,#f600
		call	SetVdp_Write
		ld		b,#d9
		ld		de,#1f728-#1f600
		call	VramFill

		;setup sprite pattern
		ld		a,1
		ld		hl,#f800
		call	SetVdp_Write
		ld		b,#ff
		ld		de,32
		call	VramFill

		;setup colors per plane
		ld		a,1
		ld		hl,#f400
		call	SetVdp_Write		
		ld		b,#81			;change to #8X to change left edges to X color
		ld		de,16*7
		call	VramFill
		ld		b,#01			;change to #0X to change right edges to X color
		ld		de,16*7
		call	VramFill


		ld		hl,sprites_initial_attribs		;rom
		ld		de,sprites_attribs_buffer		;ram
		ld		bc,14*4
		ldir


		call	dump_sprites_attribs_on_vram	;ram->vram

        jp      nextSubStatus


sprites_initial_attribs:
		incbin	"../resources/sprites_attribs_init.dat"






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
	

;;;update just prota
		call	UpdateJustProtaBeforePaintingBackground		;pushes scroll too 
		call	EngineMoveProta

		call	DecideIfWeNeedScrollRequest

		ld		hl,requests
		bit		0,(hl)
		call	nz,UpdateScrollIfRequest	
		call	update_sprites_offsets

		ld		ix,prota
		call	fromXWorldToXScreen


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
		;paint background
		call	PaintBackground
		;paint prota
		ld		ix,prota
		call	PaintActorOnScreen
		;update and paint the remaining actors
		call	UpdateAllActors

		call	WaitCopyToFinish
		call	flip_drawing_displaying_pages
		ld	a,1
		ld	(framePainted),a
                ret







GameNextStage:

                ret


EngineMoveProta:
                    ld      a, (ix+ACTOR.Moving)            ; 0=Does not move
                    and     a
                    ret		z
                    ld      e, (ix+ACTOR.SpeedYdec)
                    ld      d, (ix+ACTOR.SpeedY)            ; DE = Speed X or Y
                    ld      l, (ix+ACTOR.Ydec)
                    ld      h, (ix+ACTOR.Y)                 ; HL = X or Y
                    add     hl, de
                    ld      (ix+ACTOR.Ydec), l
                    ld      (ix+ACTOR.Y), h                 ; Update X or Y
					jp		addSpeedXonWorldX


	







UpdateJustProtaBeforePaintingBackground:
		ld		ix,prota
		inc     (ix+ACTOR.ANIM_CNT)
		call	LogicProta
		jp		UpdateProtaScene


DecideIfWeNeedScrollRequest:
		;prota.XWorld - (map_step_counter+128)
		;		si C, no scroll
		;		si NC scroll
		ld		hl,[map_step_counter+1]
		ld		de,128
		add		hl,de
		ex		de,hl
		ld		hl,[prota+ACTOR.XWorld]
		xor		a		;C flag unset
		sbc		hl,de
		rla		;carry's value put into bit 0
		cpl		;other way round
		and		#01
		ld		[requests],a
		ret	





UpdateScrollIfRequest:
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
	

/*x*14 = x*8 + x*4 + x*2 
	    8      4     2
	    16     8     4 = 28
	    24    12     6 = 42  
*/	    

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

                ret









;de - cache0 or cache1 ptr
PaintBackground: ;so CACHE_COLUMNS-1 x CACHE_ROWS-2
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






;#     #                                      #                     #                                      
;#     # #####  #####    ##   ##### ######   # #   #      #        # #    ####  #####  ####  #####   ####  
;#     # #    # #    #  #  #    #   #       #   #  #      #       #   #  #    #   #   #    # #    # #      
;#     # #    # #    # #    #   #   #####  #     # #      #      #     # #        #   #    # #    #  ####  
;#     # #####  #    # ######   #   #      ####### #      #      ####### #        #   #    # #####       # 
;#     # #      #    # #    #   #   #      #     # #      #      #     # #    #   #   #    # #   #  #    # 
; #####  #      #####  #    #   #   ###### #     # ###### ###### #     #  ####    #    ####  #    #  #### 
UpdateAllActors:
		ld		ix,actors
.loop:
		ld		a,(ix)
		inc		a
		ret		z			;#FF? -> end
		dec		a			
		jr		z,.next		;#00 -> not in use

		;;;;;common tasks
		inc     (ix+ACTOR.ANIM_CNT)


		ld		hl,.backFromLogicUpdate
		push	hl
		
		ld		l,(ix+ACTOR.LogicUpdatePtr+0)
		ld		h,(ix+ACTOR.LogicUpdatePtr+1)
		jp		(hl)

.backFromLogicUpdate:
		call	EngineMoveActor

		ld		hl,.backFromUpdateScene
		push	hl
		
		ld		l,(ix+ACTOR.UpdateScenesPtr+0)
		ld		h,(ix+ACTOR.UpdateScenesPtr+1)
		jp		(hl)

.backFromUpdateScene:


		call	PaintActorOnScreen

.next:
		ld		de,ACTOR
		add		ix,de
		jr.		.loop





;#######                               #     #                         #                               
;#       #    #  ####  # #    # ###### ##   ##  ####  #    # ######   # #    ####  #####  ####  #####  
;#       ##   # #    # # ##   # #      # # # # #    # #    # #       #   #  #    #   #   #    # #    # 
;#####   # #  # #      # # #  # #####  #  #  # #    # #    # #####  #     # #        #   #    # #    # 
;#       #  # # #  ### # #  # # #      #     # #    # #    # #      ####### #        #   #    # #####  
;#       #   ## #    # # #   ## #      #     # #    #  #  #  #      #     # #    #   #   #    # #   #  
;####### #    #  ####  # #    # ###### #     #  ####    ##   ###### #     #  ####    #    ####  #    #
EngineMoveActor:
					ld      a, (ix+ACTOR.Id)
					or		a
					ret		z
                    ld      a, (ix+ACTOR.Moving)            ; 0=Does not move
                    and     a
                    jp      z,MoveActor2.update_flag_and_X  ; Can't move
.common:
MoveActor2:
                    ld      e, (ix+ACTOR.SpeedYdec)
                    ld      d, (ix+ACTOR.SpeedY)            ; DE = Speed X or Y
                    ld      l, (ix+ACTOR.Ydec)
                    ld      h, (ix+ACTOR.Y)                 ; HL = X or Y
                    add     hl, de
                    ld      (ix+ACTOR.Ydec), l
                    ld      (ix+ACTOR.Y), h                 ; Update X or Y
					
					;bit		6,(ix+ACTOR.VisualStatus)		; Scroll involved or not
					;jr		nz,1f
					call	addSpeedXonWorldX
.update_flag_and_X:					
;					bit		6,(ix+ACTOR.VisualStatus)		; Scroll involved or not
;					jr		nz,1f
					call	fromXWorldToXScreen
					;if C -> out of viewport
					;if h >0 -> out of viewport
;					jr		c,.outofviewport
;					ld		a,h
;					or		a
;					jr		nz,.outofviewport
;1:
;					set		7,(ix+ACTOR.VisualStatus)		;visible
					;calling clipping strategy
;					ld		c,(ix+ACTOR.ClippingStrateyPtr+0)
;					ld		b,(ix+ACTOR.ClippingStrateyPtr+1)
;					push	bc
;					pop		iy
;					jp		(iy)

;.outofviewport:
;					res		7,(ix+ACTOR.VisualStatus)		;not visible
                    ret		






addSpeedXonWorldX:
				ld		l,(ix+ACTOR.XWorlddec)
				ld		h,(ix+ACTOR.XWorld+0)
				ld		c,(ix+ACTOR.SpeedXdec)
				ld		b,(ix+ACTOR.SpeedX)
				ld		e,b
	;extend sign
	;https://wikiti.brandonw.net/index.php?title=Z80_Routines:Math:Signed_Math
	ld 		a, e
	rlca		; move sign bit into carry flag
	sbc 	a, a	; a is now 0 or 11111111, depending on the carry
	ld 		d, a
				add		hl,bc
				ld		a,(ix+ACTOR.XWorld+1)
				adc		d
				;result AHL
				ld		(ix+ACTOR.XWorld+1),a
				ld		(ix+ACTOR.XWorld+0),h
				ld		(ix+ACTOR.XWorlddec),l
				ret




;populates  (ix+ACTOR.X) or (ix+ACTOR.X)
;based on scroll_current_X & ix+ACTOR/ACTOR.XWorld
; ix - ACTOR or ACTOR str
;return
;       l - prota on screen x
fromXWorldToXScreen:
        ld      l,(ix+ACTOR.XWorld+0)
        ld      h,(ix+ACTOR.XWorld+1)
        ld      bc,(map_step_counter+1)
		ld		a,c
		and		11111000b
		ld		c,a
        xor     a
        sbc     hl,bc
        ld      (ix+ACTOR.X),l               ;assing prota onscreen X
        ret






;---------------------------------------------------------------------------
;
; Check room boundaries
; If an actor exits the room, it is dismissed
;
; In:
;    IX = Pointer to actor
;---------------------------------------------------------------------------
ChkActorExitRoom:
					ld      a, (ix+ACTOR.Id)
					or		a
					ret		z

					bit		7,(ix+ACTOR.CollisionCfg)
					ret		nz

					bit		7,(ix+ACTOR.VisualStatus)
					ret		nz
					;so it's not visible
					ld		hl,(prota+ACTOR.XWorld)
					ld		d, (ix+ACTOR.XWorld+1)
					ld		e, (ix+ACTOR.XWorld+0)
					xor		a
					sbc		hl,de
					jr		nc,1f

					;16 bits neg
					;xor 	a
					sub 	l
					ld 		l,a
					sbc 	a,a
					sub		h
					ld 		h,a

1:
					xor		a
					ld		de, 128+32			;range			
					sbc		hl, de
					jp		nc,DismissActor

					ret					




DismissActor:
					ret







;######                           #                               #######         #####                                     
;#     #   ##   # #    # #####   # #    ####  #####  ####  #####  #     # #    # #     #  ####  #####  ###### ###### #    # 
;#     #  #  #  # ##   #   #    #   #  #    #   #   #    # #    # #     # ##   # #       #    # #    # #      #      ##   # 
;######  #    # # # #  #   #   #     # #        #   #    # #    # #     # # #  #  #####  #      #    # #####  #####  # #  # 
;#       ###### # #  # #   #   ####### #        #   #    # #####  #     # #  # #       # #      #####  #      #      #  # # 
;#       #    # # #   ##   #   #     # #    #   #   #    # #   #  #     # #   ## #     # #    # #   #  #      #      #   ## 
;#       #    # # #    #   #   #     #  ####    #    ####  #    # ####### #    #  #####   ####  #    # ###### ###### #    #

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
					
					;;;;




					ld		a,(ix+ACTOR.SpriteId)
					;src x
					;src y 
					ld		iyh,0
					ld		iyl,a
					add		iy,iy				;x2
					ld		de,scenes_table
					add		iy,de				;hl ptr to srcx/srcy,w/h table
					
					ld		l,(iy+0)			;
					ld		h,(iy+1)
					ld		de,lmmm_str+0
					ld		bc,4
					ldir						;79t/14s
					;hl ready to read w/h
					
					;width /  height
					ld		de,lmmm_str+8		;width start
					ld		bc,4
					ldir

					ld		h,0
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




EmptyClippingStrategy:
					ret



update_sprites_offsets:
		ld		a,[map_step_counter+1]
		and		#07
		ld		c,a
		ld		hl,sprites_attribs_buffer+1	;x attrib
		ld		iy,sprites_initial_attribs+1;x attrib org
		ld		de,4
		ld		b,14
.loop:
		ld		a,(iy)
		add		a,c
		ld		(hl),a
		add		hl,de
		add		iy,de
		djnz	.loop
		ret


dump_sprites_attribs_on_vram:	;ram->vram
		ld		a,1
		ld		hl,#f600
		call	SetVdp_Write
		ld		hl,sprites_attribs_buffer
		ld		de,14*4
		jp		myldirvm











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




/*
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
*/