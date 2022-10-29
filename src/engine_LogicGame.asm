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
        dw      GameNewRoom				;Load resources
        dw      GameResetRoom			;Setup variables
        dw      GameMain
		dw		GamePreBoss
		dw		GameBoss
        dw      GameNextStage
		dw		GameDeathSubStatus
		dw		GameOver


GamePreBoss:		
		call	BossEngine
		ld		hl,TempData2
		dec		(hl)
		ret		nz
		ld		a,2
		call	play_song
		call	UnMuteSound

		;spawn boss manager by stage
		;TODO: we can create a small table instead lot of code!
		ld		a,(CurrentStage)
		call	jumpIndex
		dw		.stage0
		dw		.stage1
		dw		.stage2
		dw		.stage3

.stage0:
		ld      c,ENEMY_BOSS_1_MASTER_ID
		jr		1f
.stage1:
		ld		c,ENEMY_BOSS_2_MASTER_ID
		jr		1f
.stage2:
		ld		c,ENEMY_BOSS_3_MASTER_ID
		jr		1f
.stage3:
		ld		c,ENEMY_BOSS_4_MASTER_ID

1:
        ld		de,(map_step_counter+1)
        ld      hl,128
        add     hl,de                       ;X middle screen (it doesn't matter... it's invisible)
        ex      de,hl
		;de ready
;		ld      c,ENEMY_BOSS_2_MASTER_ID;ENEMY_BOSS_1_MASTER_ID
        ld		h,ON_SCREEN_Y_FLOOR
        call   	AddEnemy


		jp		nextSubStatus

	

GameBoss:
		call	BossEngine
		ret





GameDeathSubStatus:
		ld		hl,MainLogicCounter
		dec		(hl)
		ret		nz
		ld		a,(Lives)
		or		a
		jr.		z,nextSubStatus
		ld		a,2						;reset room
		ld		(SubStatus),a
		ret




GameOver:
		;xor		a
		;ld		(GameEngineStarted),a
		ld		hl,#0002		;SubStatus=0 and Status=LogicMenu
		ld		(GameStatus),hl
		ret




GameInit:



        ;Clean VRAM
        ld		hl,hmmv_clean_all		
        call	DoCopy_plain_short
        call	WaitCopyToFinish



        jp      nextSubStatus




GameNewRoom:	;load new stage resources

		;set bazooka/special weapon type per stage
		ld		a,(CurrentStage)
		ld		hl,BazookaSpecialWeaponTypePerStageList
		call	GET_BYTE_TABLE	
		ld		[bazooka_type],a


		ld		a,(CurrentStage)
		ld		hl,StageMaxXWorld
[2]     rlca	;x4
		ADD_HL_A        
		ld		de,CurrentStageMaxXWorld
		ldi
		ldi
		ld		de,TempData
		ldi
		ldi						;used below at "Rectangles around game action area"


		ld		a,(CurrentStage)
		ld		l,a
		ld		h,0
		add		hl,hl
		add		hl,hl
		ld		de,StageResources
		add		hl,de
		ld		a,(hl)
		ld		(CurrentStageMapMegaromPage),a
		push	af
		inc		hl

		;CurrentMaxWalkingTileId
		ld		a,(hl)
		ld		(CurrentMaxWalkingTileIdLadderLeft),a
		inc		a
		ld		(CurrentMaxWalkingTileIdLadderRight),a
		inc		a
		ld		(CurrentMaxWalkingTileId),a

		inc		hl
		ld		e,(hl)
		inc		hl
		ld		d,(hl)	;de pointer at stage tilemap

		pop		af
        di
;        ld		a,4
        ld		[#9000],a
        inc		a
        ld		[#B000],a




        ;
		;load tileset patterns and colors        
		;
		
        ld		a,1
        ld		hl,#0000
        call	SetVdp_Write
		ex		de,hl
        ;ld		hl,bitmap_tileset
        ld		de,#2000	
		di	
        call	myldirvm
        
		
		SetK5Bank34 4
        ld		hl,bitmap_tileset_pal
        call	SetPalet

		;
		;dashboard
		;
		ld		hl,dashboard_hmmc_str
		ld		de,hmmm_small_str
		ld		bc,15
		ldir

		ld		hl,hmmm_small_str
		ld		de,dashboard
		di
		SetK5Bank34 4
		call	render_hmmc
		ei

		;
		;Sprites
        ;
		ld		a,1
        ld		hl,#8000
        call	SetVdp_Write
        ld		hl,sprites
        ld		de,128*128
        di
		SetK5Bank34 6
		call	myldirvm

        ld		a,1
        ld		hl,#8000+(128*128)
        call	SetVdp_Write
        ld		hl,sprites2
        ld		de,sprites2_end-sprites2
        di
		SetK5Bank34 8
		call	myldirvm
        
		;
		;Rectangles around game action area
		;

		;top page 0
        ld		hl,hmmv_top_rectangle
		ld		de,short_copy_str
		ld		bc,11
		ldir
		ld		a,[TempData+0]				;stored color
		ld		[short_copy_str+8],a
		ld		hl,short_copy_str		
        call	DoCopy_plain_short
		;top page 1
		ld		a,1
		ld		[short_copy_str+3],a	;y+256
		ld		hl,short_copy_str		
        call	DoCopy_plain_short

		;bottom page 0
        ld		hl,hmmv_bottom_rectangle
		ld		de,short_copy_str
		ld		bc,11
		ldir
		ld		a,[TempData+1]				;stored color
		ld		[short_copy_str+8],a
		ld		hl,short_copy_str		
        call	DoCopy_plain_short
		;bottom page 1
		ld		a,1
		ld		[short_copy_str+3],a	;y+256
		ld		hl,short_copy_str		
        call	DoCopy_plain_short

        ei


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
		ld		de,16*9
		call	VramFill
		ld		b,#01			;change to #0X to change right edges to X color
		ld		de,16*9
		call	VramFill


        jp      nextSubStatus


sprites_initial_attribs:
		incbin	"../resources/sprites_attribs_init.dat"




GameResetRoom:

		;Set init map
		ld		a,(CurrentStage)
		ld		hl,MapActorsPerStageList
		call	getPointerHL2A		
		ld		[actor_spawner_ptr],hl

        ;default set adjust
        ;a already 0
		xor		a
		ld              [hline_map_step_counter],a
        out	(#99),a
        ld	A,18+128
        out	(#99),a			;set offset 

		ld		hl,sprites_initial_attribs		;rom
		ld		de,sprites_attribs_buffer		;ram
		ld		bc,18*4
		ldir

		call	dump_sprites_attribs_on_vram	;ram->vram



	;RAM init stuff
	
        ;screen 26x14, caches CACHE_COLUMNS x CACHE_ROWS
        ; init caches to #ff (cache failure)
        call	reset_cache_0
        call	reset_cache_1
        
        
        ;init vars
        ld	hl,#8000;map				;always fixed
        ld	[topleft_map_pivote],hl

        ld	hl,0
        ld	[map_step_counter],hl
        ld	[actor_spawner_next],hl		; 0 read first command
		xor	a		
		ld	[ProtaStabCounter],a
		ld	[requests],a
		ld	[hline],a
		ld	[actor_spawner_stop],a
        ld	[map_step_counter+2],a
        ld	[last_offset_buffer_0],a
        ld	[last_offset_buffer_1],a
        ld	[current_offset],a
        ld	[drawing_page],a
        ld	[vblank_flag],a
        ld	[ticks],a
        ld	(framePainted),a
		ld	[bazooka_load],a
		ld	[bazooka_sprite_offset],a
		ld	[bazooka_bullet_in_action],a
		ld	[current_number_of_actors],a
		ld	[bazooka_load],a
		ld	[displaying_page],a

		ld	a,MAX_BEFORE_AUTOSPAWN_TIME
		ld	[CurrentNotMovingBeforeAutoSpawningTime],a



		ld		de,hmmm_bazooka_str
		ld		a,[bazooka_type]
		ld		hl,weapon_icon_vram_src_table
		call	getPointerHL2A
		;hl contains src
[4]		ldi			;copy src to dst str
[4]		inc		de	;skip dest
[4]		ldi			;copy width,height to dst
		


        ld      ix,hmmm_bazooka_str+12
        ld      (ix+0),0
        ld      (ix+1),0
        ld      (ix+2),#D0


		ld		hl,dashboard_lives_dst_size_command_hmmm_init
		ld		de,hmmm_lives_str+1
		ld		bc,14
		ldir

		ld		hl,dashboard_stage_dst_size_command_hmmm_init
		ld		de,hmmm_stage_str+1
		ld		bc,14
		ldir

		;last bit score str
		ld		hl,dashboard_stage_dst_size_command_hmmm_init+7
		ld		de,hmmm_score_str+8
		ld		bc,7
		ldir
		;src Y is fixed
		ld		hl,NUMBERS_FIRST_DIGIT_SRC_Y
		ld		(hmmm_score_str+2),hl
		xor		a
		ld		(hmmm_score_str+1),a	;hi srcX always 0
		ld		(hmmm_score_str+5),a	;hi dstX always 0
		;dst Y is fixed
		ld		hl,SCORE_LAST_DIGIT_DST_Y
		ld		(hmmm_score_str+6),hl



		call	initCopyStr


		;clean actors table
		ld		hl,actors
		ld		de,actors+1
		ld		(hl),0
		ld		bc,ACTOR*10-1
		ldir
 
        call	EraseAllActors
        
        xor	a
        ;a already set
        call	setpage
        
        
		ld		iy,prota
		ld		c,PROTA_ID
		ld		b,0		;parameter
		ld		de,#0014
		ld		h,ON_SCREEN_Y_FLOOR
		call	AddFixedActor
		
		
		di
		call	enable_line_interrupt
		ld		a,160-4
		call	line_interrupt_Set_Line



;TODO: Reduce this code ******************************************
		ld			a,(CurrentStageMapMegaromPage)
		SetK5Bank34 a 	;TODO: is this really needed?!
		;select cache
		ld	a,[drawing_page]
		or	a
		jr	nz,1f

		ld	de,cache0	
		jr.	2f
1:
		ld	de,cache1
		
2:		
		call	PaintBackground
		call	flip_drawing_displaying_pages
		ld	a,[drawing_page]
		or	a
		jr	nz,1f

		ld	de,cache0	
		jr.	2f
1:
		ld	de,cache1
		
2:		
		call	PaintBackground

		;set lives and stage number on screen
		ld		hl,hmmm_lives_str
		ld		a,(Lives)
		call	paint_one_number

		ld		hl,hmmm_stage_str
		ld		a,(CurrentStage)
		inc		a
		call	paint_one_number

;invalidate old score
		;first have same copy old and new
		ld		de,#0000
		call	add_score
		ld		b,4		
		ld		hl,prev_score_0000
.miniloop:
		inc		(hl)
		inc		hl
		djnz	.miniloop

		call	paint_score

		call    EnableScreen

;TODO: Reduce this code ****************************************** END


;;;
        ld      a,1
        ld      [GameEngineStarted],a	

        ld      a,(CurrentStage)
		and		#01
		call	play_song
		ld		hl,replayer_flags			;replayer ON
		set		7,(hl)
	
		ei

        jp      nextSubStatus






; #####                       #     #                 
;#     #   ##   #    # ###### ##   ##   ##   # #    # 
;#        #  #  ##  ## #      # # # #  #  #  # ##   # 
;#  #### #    # # ## # #####  #  #  # #    # # # #  # 
;#     # ###### #    # #      #     # ###### # #  # # 
;#     # #    # #    # #      #     # #    # # #   ## 
; #####  #    # #    # ###### #     # #    # # #    #

GameMain:
;		di
;		xor 	a
;		ei
;		ld 		(vblank_flag),a

;.loop:
		;ld 		a,(vblank_flag)
		;or		a
		;jr 		z, .loop

		;xor 	a
		;ld 		(vblank_flag),a

		;ld		a,[ticks]
		;cp		NUMBER_OF_TICKS_PER_FRAME
		;jr 		c, .loop

		xor 	a
		;;;ld 		(vblank_flag),a
		;ld 		(ticks),a
        ;xor		a
        ld		(framePainted),a	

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

		call	PaintProta

		call	ActorSpawner

		;update and paint the remaining actors
		call	UpdateAllActors
		call	CheckProtaStabbing		
		IF CHEAT_NO_HARM==0
		call	CheckActorCollision
		ENDIF
		call	CheckBazookaBulletCollision

		call	WaitCopyToFinish
		call	flip_drawing_displaying_pages
		ld	a,1
		ld	(framePainted),a
                ret






GameNextStage:

				ld		a,[new_actor_ptr]		;first time MASTER set it to 0
				call	jumpIndex
				dw		.start
				dw		.bau
				dw		.nextStage

.start:
		;end of game?
				xor		a
        		ld      [GameEngineStarted],a
				ld		[drawing_page],a

				ld		a,[CurrentStage]
				cp		3
				jp		z,display_credits

				call	intermission_init
				
				ld		hl,new_actor_ptr		;subsubstatus
				inc		[hl]
				ld		a,1	
				ld		[TempData],a			;minimun counter
				
				ld		hl,INTERMISSION_SCENES_BY_INTERSTAGE
				ld		a,[CurrentStage]
				call	getPointerHL2A
				;ld		hl,INTERMISSION_SCENES_TABLE.3_4	;TODO: depends on stage
				ld		[TempData2],hl
				ret
.bau:
				jp		intermission_bau

.nextStage:
				call	DisableScreen

				ld		hl,CurrentStage		;advance to new stage!
				inc		[hl]

				ld      hl, SubStatus
				ld		[hl],0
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

					ld		a,h
					cp		Y_ACTOR_LIMIT
					;jp		c,addSpeedXonWorldX				; skip if too high
					jp		c,protaAddSpeedXonWorldX

                    ld      (ix+ACTOR.Ydec), l
                    ld      (ix+ACTOR.Y), h                 ; Update X or Y
					;jp		addSpeedXonWorldX
					jp		protaAddSpeedXonWorldX

	







UpdateJustProtaBeforePaintingBackground:
		ld		ix,prota
		inc     (ix+ACTOR.ANIM_CNT)
		call	LogicProta
		jp		UpdateProtaScene


DecideIfWeNeedScrollRequest:
		ld		hl,(CurrentStageMaxXWorld)
		ld		de,(map_step_counter+1)
		xor		a
		sbc		hl,de
		jr.		c,.norequest
		ex		de,hl		;hl has got [map_step_counter+1][map_step_counter+2]

		;prota.XWorld - (map_step_counter+128)
		;		si C, no scroll
		;		si NC scroll
		;;;;ld		hl,[map_step_counter+1]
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
.norequest:
		xor		a
		ld		[requests],a
		ld		a,COUNTER_PREBOSS_TIME
		ld		[TempData2],a
		call	MuteSound
		;leaves megarom page wrong

		ld		a,(CurrentStageMapMegaromPage)
		ld	(#9000), A
		inc	a
		ld	(#B000), A		
		
		jr.		nextSubStatus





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
	
		ld		de,#8000;map
		add		hl,de
		ld		[topleft_map_pivote],hl

                ret








;######                        ######                                                                 
;#     #   ##   # #    # ##### #     #   ##    ####  #    #  ####  #####   ####  #    # #    # #####  
;#     #  #  #  # ##   #   #   #     #  #  #  #    # #   #  #    # #    # #    # #    # ##   # #    # 
;######  #    # # # #  #   #   ######  #    # #      ####   #      #    # #    # #    # # #  # #    # 
;#       ###### # #  # #   #   #     # ###### #      #  #   #  ### #####  #    # #    # #  # # #    # 
;#       #    # # #   ##   #   #     # #    # #    # #   #  #    # #   #  #    # #    # #   ## #    # 
;#       #    # # #    #   #   ######  #    #  ####  #    #  ####  #    #  ####   ####  #    # #####

;de - cache0 or cache1 ptr
PaintBackground: ;so CACHE_COLUMNS-1 x CACHE_ROWS-2
		;ld		a,(CurrentStageMapMegaromPage)		
		;ld	(#9000), A
		;inc	a
		;ld	(#B000), A	
		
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
		
		;TODO: speed improvement if get a from hl and then you use it if it's needed (other way round)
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






;hl-WorldX
;c-Y
getMapIdAtWorldXY:
		;return A=[(WorldX/8)*14+(Y/8)+map]

		;HL/8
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

[1]		dec		hl

		;C/8
[3]		srl		c

[2]		dec		c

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
		ld		b,0
		;c has the right value
		add		hl,bc
		ld		bc,#8000;map
		add		hl,bc

		ld		a,(CurrentStageMapMegaromPage)
		ld	(#9000), A
		inc	a
		ld	(#B000), A

		ld		a,[hl]
		ret

	













;#     #                                      #                     #                                      
;#     # #####  #####    ##   ##### ######   # #   #      #        # #    ####  #####  ####  #####   ####  
;#     # #    # #    #  #  #    #   #       #   #  #      #       #   #  #    #   #   #    # #    # #      
;#     # #    # #    # #    #   #   #####  #     # #      #      #     # #        #   #    # #    #  ####  
;#     # #####  #    # ######   #   #      ####### #      #      ####### #        #   #    # #####       # 
;#     # #      #    # #    #   #   #      #     # #      #      #     # #    #   #   #    # #   #  #    # 
; #####  #      #####  #    #   #   ###### #     # ###### ###### #     #  ####    #    ####  #    #  #### 
UpdateAllActors:
		ld		ix,bazookaBullet
.loop:
		ld		a,(ix)
		inc		a
		ret		z			;#FF? -> end
		dec		a			
		jr		z,.next		;#00 -> not in use

		;;;;;common tasks
		inc     (ix+ACTOR.ANIM_CNT)

		ld		a,(ix+ACTOR.Life)
		or		a
		jr		nz,.stillAlive
		ld		hl,.next
		push	hl			;skip logic because is going to be killed
		ld		l,(ix+ACTOR.KillLogicPtr+0)
		ld		h,(ix+ACTOR.KillLogicPtr+1)
		jp		(hl)

.stillAlive:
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

		call	ChkActorExitRoom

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
					ld      a, (ix+ACTOR.Id)				;TODO: really needed?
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
					
					ld		a,h
                    cp		Y_ACTOR_LIMIT					;don't add Y if <Y_ACTOR_LIMIT
					jp		c,1f

					ld      (ix+ACTOR.Ydec), l
                    ld      (ix+ACTOR.Y), h                 ; Update X or Y
1:					

					call	addSpeedXonWorldX
.update_flag_and_X:					
					jp		fromXWorldToXScreen




CheckActorCollision:
/* Strategy:
	this is for single actor neither prota nor protashot
	if actor collision with prota and actor is collidable(no skeleton)
		if hit check if actor is actorshot (bit flag)
			true: prota killed
		else
			if ProtaStubCounter>0 and actor direcction front of prota
				actor killed
			else
				prota killed
	if 	protashot is active and actor is not actorshot and actor is collidable(no skeleton)
		check actor collision with protashot
			if hit actor killed		 

*/
;					ld		a,(playerDying)
;					or		a
;					ret		nz

					ld		iy,actors					
					ld		ix,prota
					
.loop:
					ld		a,(iy+ACTOR.Id)
					inc		a							;#ff?
					ret		z
					dec		a							;0?
					jr		z,.next
					bit     2, (iy+ACTOR.ControlFlags) 	;bit2, pickable by prota?
					jr		nz,1f	;skip if collidable	for killing another actor			
					bit     6, (iy+ACTOR.ControlFlags) 	;bit6, check player collision with this actor
					jr		z,.next
1:
					; In:
					;   IX = Pointer to prota structure
					;   IY = Pointer to enemy structure
					call	ChkIXCenterHitByIYShape
					; Out:
					;	NC = no collision , C = collision
					;;;;;;ahora si se mata al prota y al enemigo o no etc
					jr		nc,.next
					;so there is contact between actors

					;bazooka?
					ld		a,(iy+ACTOR.Id)
					cp		ITEM_BAZOOKA_ID
					jr		nz,1f
					ld		(iy+ACTOR.Life),0
					jr.		.next
1:
					;special case jumping guy jumping and prota not jumping ..prota die regardless stabbing
					;ld		a,(iy+ACTOR.Id)
					cp		ENEMY_JUMPINGGUY_ID
					jr		nz,1f
			;?????
					ld		a,(iy+ACTOR.YLevel)
					cp		(ix+ACTOR.YLevel)		;same level?
					jr.		nz,.next
			;?????
					ld		a,(iy+ACTOR.Status)
					cp		STATE_JUMPINGGUY_JUMPING
					jr		nz,1f
					ld		a,(ix+ACTOR.Status)	;prota
					cp		PROTA_STATUS_JUMPING
					jr.		nz,.killActorIX
1:
					;bullet
					ld		a,(iy+ACTOR.Id)
					cp		ENEMY_BULLET_ID
					jr		nz,1f
					ld		a,(ix+ACTOR.Status)	;prota
					cp		PROTA_STATUS_DUCKING
					jr		z,.next
					cp		PROTA_STATUS_STABBING_DUCKING
					jr		z,.next					
1:
					bit     5, (iy+ACTOR.ControlFlags) ;if shot
					jr		nz,.killActorIX
					/*
					ld		a,(ProtaStabCounter)			;stabbing?
					or		a
					jr		z,.killActorIX
					;so it's stabbing...right direction?
					call    ActorOppositeActor
					dec		a	;1?
					jr.		z,.killActorIY
					;stabbing staring at wrong side ... prota dead
					*/

.killActorIX:
					;kill prota
					call	KillProta
					;;;jr		$
					ld		(ix+ACTOR.Life),0
					ret
.killActorIY:
					ld		(iy+ACTOR.Life),0
					ret
.next:
					ld		de,ACTOR
					add		iy,de
					jr		.loop


KillProta:
;advance 1 frame more
		call	WaitCopyToFinish
		call	flip_drawing_displaying_pages
		ld		a,1
		ld		(framePainted),a
		call	MuteSound



;;regular operation
					xor		a
					ld		b,40
.loop:
					push	bc
					ld		b,7
					inc		a
					and		#0f
					push	af
					call	VDPWriteReg
[2]					halt
					pop		af
					pop		bc
					djnz	.loop
					ld		a,1
					ld		b,7
					call	VDPWriteReg

					xor		a
					ld		[GameEngineStarted],a
					call	DisableScreen
					ld		hl,Lives
					dec		(hl)
					ld		a,7 				;Death substatus	;TODO: create constants for those statuses 	
					ld		(SubStatus),a
					ld		a,10
					ld		(MainLogicCounter),a
					ld		hl,replayer_flags
					res		7,(hl)
					ret



CheckProtaStabbing:
					ld		a,(ProtaStabCounter)			;stabbing?
					or		a
					ret		z			;end if not stabbing

					ld		iy,actors					
					ld		ix,prota
.loop:
					ld		a,(iy+ACTOR.Id)
					inc		a							;#ff?
					ret		z
					dec		a							;0?
					jr		z,.next
					bit     1, (iy+ACTOR.ControlFlags) 	;bit1, stabbable by prota?
					jr		z,.next

					;facing same direction?
					call    ActorOppositeActor
					dec		a	;1?
					jr.		nz,.next	;facing wrong direction

					;how close are they?


					call	ChkIXCenterHitByIYShapeForStabbing ;first we check if stabbing far
					jr		c,1f		
					call	ChkIXCenterHitByIYShape	;close stabbing
					jr		nc,.next					
1:
					;ok, stabbing but ... is it JumpingGuy and prota is jumping?
					ld		a,(iy+ACTOR.Id)
					cp		ENEMY_JUMPINGGUY_ID
					jr		nz,.killActorIY
					ld		a,(ix+ACTOR.Status)
					cp		PROTA_STATUS_JUMPING
					jr		z,.killActorIY

.next:
					ld		de,ACTOR
					add		iy,de
					jr		.loop

.killActorIY:
					ld		(iy+ACTOR.Life),0
					ld		bc,#0103
					call	add_score
					call	paint_score
					jr.		.next
					




;----------------------------------------------------------------------------
;
; Check if a actor on IX center is hit by actor on IY structe shape
;
; In:
;   IX = Pointer to actor structure
;   IY = Pointer to actor structure
; Out:
;	NC = no collision , C = collision
;----------------------------------------------------------------------------
ChkIXCenterHitByIYShapeForStabbing:
					ld		l,(iy+ACTOR.ShapeInfoPtr+0)
					ld		h,(iy+ACTOR.ShapeInfoPtr+1)
					;out if #ffff, actually if just h==#ff
					inc		h
					ret		z			;out if h==#ff	and NC no collision
					dec		h

                    ld      a, (iy+ACTOR.Y)                 ; Actor iy Y
                    add     a, (hl)                         ; Actor shape offsetY
                    inc     hl
                    sub     (ix+ACTOR.Y)              		; Actor ix Y
                    jr      nc, .ChkIXCenterHitByIYShape2
                    neg
.ChkIXCenterHitByIYShape2: 
                    cp      (hl)                            ; Detection area radious Y (NY / 2)
                    ret     nc                              ; Different Y range
															; C means collision, NC no collision

                    inc     hl
					
                    ld      a, (iy+ACTOR.X)                 ; Actor iy X
                    add     a, (hl)                         ; Add shape/size offset X
					inc     hl
                    sub     (ix+ACTOR.X)					; Actor ix X
                    jr      nc, .ChkIXCenterHitByIYShape3

                    neg

.ChkIXCenterHitByIYShape3: 
					push	af
					ld		a,(hl)
					add		PROTA_STABBING_EXTRA_RADIO
					ld		b,a
					pop		af
                    cp      b                            ; Shape radious X + constante
                    ret										; C means collision, NC no collision








/*
	Check the only bubazookaBullet collisionStructInfo (radius)
	with all alive actors center xy
		if collision, kill them
*/
CheckBazookaBulletCollision:
					ld		iy,bazookaBullet
					ld		a,(iy)
					or		a
					ret		z
					ld		ix,actors
.loop:
					ld		a,(ix)
					inc		a
					ret		z			;#FF? -> end
					dec		a			
					jr		z,.next		;#00 -> not in use
					;exception for land mines. They have bit5 on to not been stabbed but they are killed
					;by bazooka
					;if enemy landmine and it's low, check if explode (collision)
					cp		ENEMY_LANDMINE
					jr		nz,1f
					ld		a,[bazooka_type]
					cp		2					;granade?
					jr		z,2f
					ld		a,(iy+ACTOR.Y)
					cp		#74	
					jr		z,2f			
1:
					bit		5,(ix+ACTOR.ControlFlags)
					jr		nz,.next		;is it shot or similar?
					bit		6,(ix+ACTOR.ControlFlags)
					jr		z,.next			;skeleton, item bazooka etc are not collidable 
2:					
					call	ChkIXCenterHitByIYShape
					jr.		nc,.next
					ld		(ix+ACTOR.Life),0	;xxxxxxxxxxxxxxxxxxxxxxxxxxx
					;call	EnemyRegularKill 

.next:
					ld		de,ACTOR
					add		ix,de
					jr		.loop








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



protaAddSpeedXonWorldX:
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

				push	af
				push	hl

				;minX	<	ah	<	maxX
				;[map_step_counter+1][map_step_counter+2]
				ld		de,(map_step_counter+1)	;->d=[map_step_counter+2], e=[map_step_counter+1]
				ld		l,h
				ld		h,a	;hl=integer number
				push	hl	;save for right X checking (*)

				;hl>de always
				xor		a
				sbc		hl,de
				;now we've got hl, how close prota is to the left screen edge 
				ld		de,PROTA_X_CLOSE_SCREEN_EDGE_RADIO+4
				xor		a
				sbc		hl,de	;let's see if it's close. C-> too close, NC-> it's ok!
				jr.		c,.dontmove
				;ok, X left is ok, let's check on X right


				ld		de,(map_step_counter+1)
				ld		hl,255-16
				add		hl,de				;hl-world screen right limit
				pop		de					;(*);prota xworld
				xor		a
				sbc		hl,de				;how close is prota from right screen edge
				ld		de,PROTA_X_CLOSE_SCREEN_EDGE_RADIO-6
				xor		a
				sbc		hl,de
				jr.		c,.dontmove2

				pop		hl
				pop		af

				ld		(ix+ACTOR.XWorld+1),a
				ld		(ix+ACTOR.XWorld+0),h
				ld		(ix+ACTOR.XWorlddec),l
				ret
.dontmove:
				pop		hl
.dontmove2:				
				pop		hl
				pop		af
				ret				;doesn't update X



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









; #####                   #                               #######                ######                       
;#     # #    # #    #   # #    ####  #####  ####  #####  #       #    # # ##### #     #  ####   ####  #    # 
;#       #    # #   #   #   #  #    #   #   #    # #    # #        #  #  #   #   #     # #    # #    # ##  ## 
;#       ###### ####   #     # #        #   #    # #    # #####     ##   #   #   ######  #    # #    # # ## # 
;#       #    # #  #   ####### #        #   #    # #####  #         ##   #   #   #   #   #    # #    # #    # 
;#     # #    # #   #  #     # #    #   #   #    # #   #  #        #  #  #   #   #    #  #    # #    # #    # 
; #####  #    # #    # #     #  ####    #    ####  #    # ####### #    # #   #   #     #  ####   ####  #    # 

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
					
					ld		d, (ix+ACTOR.XWorld+1)
					ld		e, (ix+ACTOR.XWorld+0)			;de actor XWorld

					ld		bc, 16-2			
					ld		a,(ix+ACTOR.Id)
					cp		BAZOOKA_FIRE_ID
					jr		nz,1f
					ld		bc, 10+6+8+4-5+2
1:
					ld		hl,(map_step_counter+1)
					;ld		bc,8
					add		hl,bc			;hl left screen limit
					
					xor		a
					sbc		hl,de
					jr. 	nc,DismissActor		;actor too left

					or		a					;clear carry
					ld		hl,252+2;250		;carry will be substracted too ... it's included!
					sbc		hl,bc
					ld		c,l					
					ld		b,h

					ld		hl,(map_step_counter+1)
;					ld		bc,256-8-8					
					add		hl,bc			;hl right screen limit

					xor		a
					sbc		hl,de
					ret		nc		
					;actor too right


;######                                     #                               
;#     # #  ####  #    # #  ####   ####    # #    ####  #####  ####  #####  
;#     # # #      ##  ## # #      #       #   #  #    #   #   #    # #    # 
;#     # #  ####  # ## # #  ####   ####  #     # #        #   #    # #    # 
;#     # #      # #    # #      #      # ####### #        #   #    # #####  
;#     # # #    # #    # # #    # #    # #     # #    #   #   #    # #   #  
;######  #  ####  #    # #  ####   ####  #     #  ####    #    ####  #    #
DismissActor:

		ld		hl,current_number_of_actors
		dec		(hl)					


					;ld		a, BAZOOKA_FIRE_ID
					;cp		(ix+ACTOR.Id)
					bit		3,(ix+ACTOR.ControlFlags)
					jr		z,1f

		xor		a
		ld		[bazooka_bullet_in_action],a

1:

					bit		0,(ix+ACTOR.ControlFlags)
					jr		z,.setlifeto0
					ld		hl,.setlifeto0
					push	hl					;come back after next call
					ld		l,(ix+ACTOR.CallbackIfKillOutScreenOrByProtaPtr+0)
					ld		h,(ix+ACTOR.CallbackIfKillOutScreenOrByProtaPtr+1)					
					jp		(hl)

.setlifeto0:
					ld		(ix+ACTOR.Id),0
					ret





;return 
;	A - prota level 1,2 or 3
ActorCurrentPlatformLevel:
					ld		ix,prota
					ld		a,(ix+ACTOR.Y)
					cp		ON_SCREEN_Y_FLOOR_3+4
					jr.     c,.level3
					cp		ON_SCREEN_Y_FLOOR_2+4
					jr.     c,.level2
;.level1	
					ld		a,1
					ret
.level3:
					ld		a,3
					ret
.level2:
					ld		a,2
					ret





AutoSpawnEnemyIfNotMoving:
					ld		hl,[PreviousMap_step_counter]
					ld		de,[map_step_counter+1]
					xor		a
					sbc		hl,de
					ld		[PreviousMap_step_counter],de
					jr.		nz,.ismoving		;ret 
					ld		hl,CurrentNotMovingBeforeAutoSpawningTime
					dec		[hl]
					ret		nz
.spawn:				
					ld		a,[current_number_of_actors]
					cp		NUM_ACTOR_MAX_AUTOSPAWN
					ret		nc


					ld		l,MAX_BEFORE_AUTOSPAWN_TIME - (MAX_BEFORE_AUTOSPAWN_TIME/2)
/*
4 
6 
7
100
110
111
*/
					ld		a,r
					and		#03		;2 bits
					cp		1			
					jr		nz,1f
					ld		a,ENEMY_JUMPINGGUY_ID
					jr		2f
1:					
					set		2,a			

2:					
					ld		c,a		;C -  Actor ID
					ld		a,l
					ld		[CurrentNotMovingBeforeAutoSpawningTime],a
					call    ActorCurrentPlatformLevel
					;A - prota level 1,2 or 3
		;spawn

		;B -  Parameter
		;DE - WorldX
		;H  - Y
		; return
		;   [new_actor_ptr] - ptr actor str
			

       		ld      hl,(map_step_counter+1)
            ld      de,240
            add     hl,de                       ;X right edge of the screen 
			ex		de,hl						;de XWorld coords

		;Y coord	
		ld		b,a
		ld		a,ON_SCREEN_Y_FLOOR+24+8
.loop:
		sub		24+8
		djnz	.loop

		ld		h,a
		ld		b,LEFT_DIRECTION
					jp		AddEnemy

.ismoving:
					ld		a,MAX_BEFORE_AUTOSPAWN_TIME
					ld		[CurrentNotMovingBeforeAutoSpawningTime],a
					ret


;   #                                #####                                            
;  # #    ####  #####  ####  #####  #     # #####    ##   #    # #    # ###### #####  
; #   #  #    #   #   #    # #    # #       #    #  #  #  #    # ##   # #      #    # 
;#     # #        #   #    # #    #  #####  #    # #    # #    # # #  # #####  #    # 
;####### #        #   #    # #####        # #####  ###### # ## # #  # # #      #####  
;#     # #    #   #   #    # #   #  #     # #      #    # ##  ## #   ## #      #   #  
;#     #  ####    #    ####  #    #  #####  #      #    # #    # #    # ###### #    # 
ActorSpawner:
				
				call	AutoSpawnEnemyIfNotMoving
				
				ld		a,[actor_spawner_stop]
				or		a
				ret		nz

				ld		de,[actor_spawner_next]
				ld		hl,[map_step_counter+1]
				xor		a
				sbc		hl,de						;	[actor_spawner_next] ==[map_step_counter+1]
													;or [actor_spawner_next] < [map_step_counter+1]
				ret		c

				call	.processCommand		
				inc		de		
				ld		[actor_spawner_ptr],de
				jr		ActorSpawner
		

.processCommand:
				ld		de,[actor_spawner_ptr]
				ld		a,[de]
				call	jumpIndex
				;Beware of DE !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
				dw      .delta
				dw      .spawnactor
				dw      .scrolloff
				dw      .scrollon
				dw      .playsong
				dw      .end


.delta:			;be careful with DE, it must finish pointing at last command/parameter
				inc		de
				ld		a,[de]
				ld		hl,[actor_spawner_next]
				call	ADD_HL_A
				ld		[actor_spawner_next],hl
				ret

.spawnactor:	;		(5 bytes) 	#01-spawnactor, #ii actor id, #pp parameter, #xx xoffset from [map_step_counter+1], #yy Y coord
				inc		de
				ld		a,[de]	;id
				ld		c,a
				inc		de
				ld		a,[de]	;parm
				ld		b,a
				inc		de

				ld		hl,[map_step_counter+1]		
				ld		a,[de]	;x offset
				call	ADD_HL_A
				ex		de,hl	;worldx set on DE, now HL is actor_spawner_ptr

				inc		hl
				push	hl
				ld		h,[hl]	;y
;C -  Actor ID
;B -  Parameter
;DE - WorldX
;H  - Y
				call	AddEnemy
				pop		de
				ret


.scrolloff:
.scrollon:
.playsong:
.end:
				ld		a,1
				ld		[actor_spawner_stop],a
				ret



BazookaSpecialWeaponTypePerStageList:
		db	0,1,0,2



MapActorsPerStageList:
			dw	MapActors.stage1
			dw	MapActors.stage2
			dw	MapActors.stage3
			dw	MapActors.stage4

	;1 byte - 
	;	commands parameters
	;		(2 bytes)	#00 delta, #nn number of steps to read next command. 			
	;		(5 bytes) 	#01-spawnactor, #ii actor id, #pp parameter, #xx xoffset from [map_step_counter+1], #yy Y coord
	;		(1 byte)	#02-scroll off
	;		(1 byte)	#03-scroll on	
	;		(2 bytes)	#04-play music, #ii music id
	;		(1 byte)	#05-end, stop reading this

MapActors.stage1:
	IF CHEAT_NO_REGULAR_ENEMIES==1
	db	#00,16,		#01,ENEMY_GUY0_ID, LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#05
	ENDIF

	ENEMY_L0 ENEMY_REGULARGUY_ID,32
	ENEMY_L1 ENEMY_REGULARGUY_ID,32

	ENEMY_L0 ENEMY_REGULARGUY_ID,32
	ENEMY_L1 ENEMY_REGULARGUY_ID,31
	ENEMY_L2 ENEMY_GUY0_ID,1


	ENEMY_R0 ENEMY_REGULARGUY_ID,1
	ENEMY_L0 ENEMY_REGULARGUY_ID,31

	ENEMY_R1 ENEMY_REGULARGUY_ID,1
	ENEMY_L1 ENEMY_REGULARGUY_ID,31

	ENEMY_R0 ENEMY_GUNGUY_ID,1
	ENEMY_L0 ENEMY_REGULARGUY_ID,16
	ENEMY_L0 ENEMY_JUMPINGGUY_ID,61+64

	ENEMY_L0 ENEMY_ARTILLERY_GUY,32

	ENEMY_R0 ENEMY_REGULARGUY_ID,1
	ENEMY_L0 ENEMY_REGULARGUY_ID,32*2;31

	ENEMY_R0 ENEMY_GUNGUY_ID,32
	ENEMY_L0 ENEMY_GUNGUY_ID,32

	ENEMY_L0 ENEMY_REGULARGUY_ID,16
	ENEMY_R0 ENEMY_REGULARGUY_ID,16
	ENEMY_L0 ENEMY_JUMPINGGUY_ID,16

	ENEMY_R0 ENEMY_REGULARGUY_ID,31 ;+ 16	
	ENEMY_L0 ENEMY_JUMPINGGUY_ID,32+32-8-8

	ENEMY_L1 ENEMY_GUY0_ID,64+16+8

	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	;db	#00,0,  		#01,ENEMY_GUY0_ID, LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16




	ENEMY_L0 ENEMY_REGULARGUY_ID,16
	ENEMY_R0 ENEMY_GUNGUY_ID,32

	ENEMY_L0 ENEMY_JUMPINGGUY_ID,8

	

	ENEMY_R0 ENEMY_REGULARGUY_ID,16
	ENEMY_L0 ENEMY_REGULARGUY_ID,16
	ENEMY_R0 ENEMY_REGULARGUY_ID,64

	ENEMY_L1 ENEMY_GUNGUY_ID,1
	ENEMY_L1 ENEMY_GUY0_ID,31

	ENEMY_L0 ENEMY_JUMPINGGUY_ID,64

	ENEMY_R0 ENEMY_REGULARGUY_ID,16
	ENEMY_L0 ENEMY_REGULARGUY_ID,32
	ENEMY_R0 ENEMY_GUNGUY_ID,32


	ENEMY_R0 ENEMY_REGULARGUY_ID,16
	ENEMY_L0 ENEMY_REGULARGUY_ID,16
	ENEMY_R0 ENEMY_REGULARGUY_ID,64


	ENEMY_R0 ENEMY_REGULARGUY_ID,16
	ENEMY_L0 ENEMY_GUNGUY_ID,16
	ENEMY_R0 ENEMY_REGULARGUY_ID,64	

	ENEMY_L0 ENEMY_JUMPINGGUY_ID,64

	ENEMY_R0 ENEMY_JUMPINGGUY_ID,64

	ENEMY_L0 ENEMY_REGULARGUY_ID,16

	ENEMY_R0 ENEMY_GUNGUY_ID,16

	ENEMY_L0 ENEMY_REGULARGUY_ID,32
	db	#05



MapActors.stage2:
	ENEMY_L0 ENEMY_REGULARGUY_ID,16
	ENEMY_L0 ENEMY_REGULARGUY_ID,32

	ENEMY_R0 ENEMY_REGULARGUY_ID,64
	ENEMY_L0 ENEMY_REGULARGUY_ID,32

	ENEMY_L2 ENEMY_GUY0_ID,8
	ENEMY_L1 ENEMY_REGULARGUY_ID,16	
	
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	
	ENEMY_L0 ENEMY_JUMPINGGUY_ID,16
	ENEMY_R0 ENEMY_REGULARGUY_ID,16


	ENEMY_R0 ENEMY_GUNGUY_ID,32
	ENEMY_L0 ENEMY_GUNGUY_ID,16


	ENEMY_L0 ENEMY_JUMPINGGUY_ID,64
	ENEMY_R0 ENEMY_GUNGUY_ID,16

	ENEMY_L2 ENEMY_GUY0_ID,16
	
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	ENEMY_L1 ENEMY_GUNGUY_ID,8
	db	#00,32,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	ENEMY_L0 ENEMY_JUMPINGGUY_ID,64
	ENEMY_R0 ENEMY_REGULARGUY_ID,64
	ENEMY_L0 ENEMY_REGULARGUY_ID,32


	ENEMY_L2 ENEMY_REGULARGUY_ID,64*2
	ENEMY_R0 ENEMY_GUNGUY_ID,8	
	ENEMY_L1 ENEMY_REGULARGUY_ID,16
	ENEMY_L0 ENEMY_REGULARGUY_ID,64-16


	ENEMY_R0 ENEMY_JUMPINGGUY_ID,64

	ENEMY_R1 ENEMY_GUNGUY_ID,64	
	ENEMY_L1 ENEMY_REGULARGUY_ID,16
	ENEMY_L0 ENEMY_REGULARGUY_ID,32
	ENEMY_R0 ENEMY_GUNGUY_ID,8		
	ENEMY_L2 ENEMY_GUNGUY_ID,32	
	ENEMY_R2 ENEMY_REGULARGUY_ID,32


	db	#00,64*2,		#01,ENEMY_PARACHUTE_PRE_ID,#00, 224, 24
	db				#01,ENEMY_PARACHUTE_GUY_ID,#00, 224+8, 32+4

	ENEMY_R0 ENEMY_REGULARGUY_ID,64
	ENEMY_L0 ENEMY_REGULARGUY_ID,32
	ENEMY_R0 ENEMY_JUMPINGGUY_ID,64
	ENEMY_L0 ENEMY_GUNGUY_ID,32	

	ENEMY_L1 ENEMY_REGULARGUY_ID,32

	ENEMY_R0 ENEMY_REGULARGUY_ID,32

	ENEMY_R1 ENEMY_GUNGUY_ID,64	
	ENEMY_L1 ENEMY_REGULARGUY_ID,16
	ENEMY_L0 ENEMY_REGULARGUY_ID,32
	ENEMY_R0 ENEMY_GUNGUY_ID,8		
	ENEMY_L2 ENEMY_GUNGUY_ID,32	
	ENEMY_R2 ENEMY_REGULARGUY_ID,32	

	ENEMY_L2 ENEMY_GUY0_ID,32
	ENEMY_L1 ENEMY_REGULARGUY_ID,32
	ENEMY_R0 ENEMY_REGULARGUY_ID,32+8
	ENEMY_L2 ENEMY_GUNGUY_ID,32	
	ENEMY_R1 ENEMY_GUNGUY_ID,32	
	ENEMY_L1 ENEMY_JUMPINGGUY_ID,32		
	ENEMY_L0 ENEMY_GUNGUY_ID,32	

	db	#00,64+8,		#01,ENEMY_PARACHUTE_PRE_ID,#00, 224, 24
	db				#01,ENEMY_PARACHUTE_GUY_ID,#00, 224+8, 32+4	
	ENEMY_R0 ENEMY_GUNGUY_ID,32	

	ENEMY_R0 ENEMY_REGULARGUY_ID,64
	ENEMY_L0 ENEMY_REGULARGUY_ID,64


	ENEMY_L2 ENEMY_GUNGUY_ID,32
	ENEMY_L1 ENEMY_REGULARGUY_ID,32
	ENEMY_R0 ENEMY_REGULARGUY_ID,32+8
	ENEMY_L2 ENEMY_GUNGUY_ID,32	
	ENEMY_L0 ENEMY_JUMPINGGUY_ID,32		
	ENEMY_R0 ENEMY_GUNGUY_ID,32	



	db	#00,64+8,		#01,ENEMY_PARACHUTE_PRE_ID,#00, 224, 24
	db				#01,ENEMY_PARACHUTE_GUY_ID,#00, 224+8, 32+4	
	ENEMY_R0 ENEMY_JUMPINGGUY_ID,32	


	db	#00,32-8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16		

	ENEMY_L0 ENEMY_REGULARGUY_ID,1
	ENEMY_L1 ENEMY_REGULARGUY_ID,16
	
	ENEMY_L0 ENEMY_ARTILLERY_GUY,64

	ENEMY_L0 ENEMY_GUNGUY_ID,64
	ENEMY_R0 ENEMY_JUMPINGGUY_ID,32	

	ENEMY_L0 ENEMY_REGULARGUY_ID,64
	ENEMY_L0 ENEMY_REGULARGUY_ID,64
	


	db	#05


MapActors.stage3:

	ENEMY_L0 ENEMY_REGULARGUY_ID,8
	ENEMY_L1 ENEMY_REGULARGUY_ID,8

	ENEMY_R1 ENEMY_REGULARGUY_ID,4
	ENEMY_R0 ENEMY_REGULARGUY_ID,4

	ENEMY_L0 ENEMY_REGULARGUY_ID,32
	ENEMY_R1 ENEMY_JUMPINGGUY_ID,32
	
	ENEMY_L0 ENEMY_ARTILLERY_GUY,16


	ENEMY_L0 ENEMY_GUNGUY_ID,32
	ENEMY_L1 ENEMY_GUNGUY_ID,32			

	ENEMY_L1 ENEMY_GUY0_ID,16

	db	#00,32,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16

	ENEMY_R1 ENEMY_REGULARGUY_ID,2

	ENEMY_L0 ENEMY_ARTILLERY_GUY,4

	db	#00,32,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16

	ENEMY_L0 ENEMY_ARTILLERY_GUY,16

	ENEMY_L0 ENEMY_JUMPINGGUY_ID,32

	ENEMY_R1 ENEMY_REGULARGUY_ID,2


	db	#00,32,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16

	ENEMY_L0 ENEMY_ARTILLERY_GUY,32
	ENEMY_L0 ENEMY_ARTILLERY_GUY,16+8			


	ENEMY_L0 ENEMY_REGULARGUY_ID,64
	ENEMY_R0 ENEMY_REGULARGUY_ID,32

	ENEMY_L2 ENEMY_REGULARGUY_ID,32
	ENEMY_R2 ENEMY_REGULARGUY_ID,32

	db	#00,1,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16

	ENEMY_L2 ENEMY_REGULARGUY_ID,8
	ENEMY_R2 ENEMY_JUMPINGGUY_ID,8

	ENEMY_L2 ENEMY_GUNGUY_ID,16
	ENEMY_R2 ENEMY_REGULARGUY_ID,32
	
	ENEMY_R0 ENEMY_REGULARGUY_ID,64
	ENEMY_L0 ENEMY_GUNGUY_ID,16

	ENEMY_R2 ENEMY_JUMPINGGUY_ID,64
	ENEMY_L2 ENEMY_GUNGUY_ID,16

	db	#00,64+32,		#01,ENEMY_PARACHUTE_PRE_ID,#00, 224, 24
	db				#01,ENEMY_PARACHUTE_GUY_ID,#00, 224+8, 32+4	

	ENEMY_L0 ENEMY_REGULARGUY_ID,64
	ENEMY_R0 ENEMY_JUMPINGGUY_ID,64
	ENEMY_L0 ENEMY_GUY0_ID,16	
	ENEMY_L0 ENEMY_GUNGUY_ID,64
	ENEMY_R0 ENEMY_JUMPINGGUY_ID,64

	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16


	ENEMY_R0 ENEMY_REGULARGUY_ID,64
	ENEMY_L0 ENEMY_GUNGUY_ID,16

	ENEMY_L0 ENEMY_REGULARGUY_ID,16	
	ENEMY_R0 ENEMY_REGULARGUY_ID,64
	ENEMY_L0 ENEMY_JUMPINGGUY_ID,64
	ENEMY_R0 ENEMY_REGULARGUY_ID,64

	db	#00,64+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16

	ENEMY_L1 ENEMY_JUMPINGGUY_ID,64

	ENEMY_L1 ENEMY_GUNGUY_ID,64
	ENEMY_R1 ENEMY_REGULARGUY_ID,64

	ENEMY_L0 ENEMY_REGULARGUY_ID,16	
	ENEMY_R0 ENEMY_REGULARGUY_ID,64
	ENEMY_L1 ENEMY_JUMPINGGUY_ID,64
	ENEMY_R0 ENEMY_REGULARGUY_ID,16	

	ENEMY_R0 ENEMY_JUMPINGGUY_ID,64
	ENEMY_R1 ENEMY_JUMPINGGUY_ID,64
	ENEMY_L0 ENEMY_JUMPINGGUY_ID,64


MapActors.stage4:
	
	
	
	db	#05


/*
	db	#00,32,		#01,ENEMY_REGULARGUY_ID, LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_REGULARGUY_ID, RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR	
	db	#00,32,		#01,ENEMY_REGULARGUY_ID, RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR_2
	db	#00,250,	#01,ENEMY_REGULARGUY_ID, LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR_2

	db	#00,64,		#01,ENEMY_PARACHUTE_PRE_ID,#00, 224, 24
	db				#01,ENEMY_PARACHUTE_GUY_ID,#00, 224+8, 32+4

	;db	#05
	
	;db	#00,16,		#01,ENEMY_GUNGUY_ID,RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR_2
	
	;db	#00,16,		#01,ENEMY_GUNGUY_ID,RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR
	;db	#05
	;db	#00,16,		#01,ENEMY_GUY0_ID, LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	;db	#05

	db	#00,16,		#01,ENEMY_ARTILLERY_GUY,#00,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	;db	#05
	
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,0,  		#01,ENEMY_GUY0_ID, LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16
	db	#00,32+8,		#01,ENEMY_LANDMINE, #00, ON_SCREEN_START_X_FROM_LEFT, ON_SCREEN_Y_FLOOR+16	

	db	#00,64,		#01,ENEMY_GUNGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	;db	#05
	db	#00,32,		#01,ENEMY_REGULARGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_GUNGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

	db	#00,32,		#01,ENEMY_REGULARGUY_ID,RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_GUNGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

	db	#00,32,		#01,ENEMY_JUMPINGGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_GUNGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR


	db	#00,64,		#01,ENEMY_REGULARGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR


	db	#00,32,		#01,ENEMY_JUMPINGGUY_ID,RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_GUNGUY_ID,RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR


	db	#00,64,		#01,ENEMY_REGULARGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

	db	#00,32,		#01,ENEMY_REGULARGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_GUNGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR


	db	#00,64,		#01,ENEMY_JUMPINGGUY_ID,RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR

	db	#00,32,		#01,ENEMY_REGULARGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_GUY0_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

	db	#00,32,		#01,ENEMY_REGULARGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_GUY0_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

	db	#00,32,		#01,ENEMY_REGULARGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_GUY0_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

	db	#00,64,		#01,ENEMY_REGULARGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

;//
	db	#00,32+64,		#01,ENEMY_GUNGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR_2

	db	#00,64,		#01,ENEMY_REGULARGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

	db	#00,32,		#01,ENEMY_JUMPINGGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_GUNGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

	db	#00,64,		#01,ENEMY_REGULARGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

	db	#00,32,		#01,ENEMY_REGULARGUY_ID,RIGHT_DIRECTION,ON_SCREEN_START_X_FROM_RIGHT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_GUNGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

	db	#00,64,		#01,ENEMY_REGULARGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR

	db	#00,64,		#01,ENEMY_JUMPINGGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
	db	#00,32,		#01,ENEMY_GUNGUY_ID,LEFT_DIRECTION,ON_SCREEN_START_X_FROM_LEFT,ON_SCREEN_Y_FLOOR
*/








;######                           #                               #######         #####                                     
;#     #   ##   # #    # #####   # #    ####  #####  ####  #####  #     # #    # #     #  ####  #####  ###### ###### #    # 
;#     #  #  #  # ##   #   #    #   #  #    #   #   #    # #    # #     # ##   # #       #    # #    # #      #      ##   # 
;######  #    # # # #  #   #   #     # #        #   #    # #    # #     # # #  #  #####  #      #    # #####  #####  # #  # 
;#       ###### # #  # #   #   ####### #        #   #    # #####  #     # #  # #       # #      #####  #      #      #  # # 
;#       #    # # #   ##   #   #     # #    #   #   #    # #   #  #     # #   ## #     # #    # #   #  #      #      #   ## 
;#       #    # # #    #   #   #     #  ####    #    ####  #    # ####### #    #  #####   ####  #    # ###### ###### #    #

;ix - actor structure ptr
PaintActorOnScreen:

					;actor could just be out of screen
					ld      a, (ix+ACTOR.Id)
					or		a
					ret		z

					bit		4,(ix+ACTOR.ControlFlags)		;display sprite?
					ret		nz
					;;;;
					;invalidate cache sprite related tiles
					;cache is transposed 16x27
					;16*x + y

					ld		hl,.comeBackFromRestoringBackgrounStrategy
					push	hl
					ld		l,(ix+ACTOR.RestoringBackgrounStrategyPtr+0)
					ld		h,(ix+ACTOR.RestoringBackgrounStrategyPtr+1)
					jp		(hl)

.comeBackFromRestoringBackgrounStrategy:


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
					;sub		8
					add		(ix+ACTOR.XCenterOffset)
					ld		l,a		;h already 0						
					ld		(lmmm_str+4),hl				
					
					;dst y			;DoCopy will select the right VRAM page
					ld		a,(ix+ACTOR.Y)
					;sub		8
					add		(ix+ACTOR.YCenterOffset)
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
		ld		b,18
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
		ld		de,18*4
		jp		myldirvm


initCopyStr:
       ;init copy structures
        ld	hl,hmmm_str_init
        ld	de,hmmm_str+8
        ld	bc,7		
        ldir
		ret


;depends on [bazooka_type] and [bazooka_load]
paint_special_weapons:
		;hmmm_bazooka_str just need to set dst from weapon_icon_dst_table
		
		
		;bazooka_load can just be 3 or 4
		ld		a,[bazooka_load]
		ld		b,a
.loop:
		push	bc

		ld		hl,weapon_icon_dst_table
		ld		a,b
		dec		a
[2]		rlca		;4
		ld		d,0
		ld		e,a
		add		hl,de
		;hl src set
		ld		de,hmmm_bazooka_str+4	;dst
[4]		ldi
		;done
		ld		hl,hmmm_bazooka_str
		call	DoCopy_plain
		
		pop		bc
		djnz	.loop

		ret

weapon_icon_vram_src_table:
		dw		dashboard_weapons_flamethrower_vram_location
		dw		dashboard_weapons_bazooka_vram_location
		dw		dashboard_weapons_granade_vram_location

weapon_icon_dst_table:
		DW  84	,162	;1	
		DW  108	,162 
		DW  132	,162
		DW  156	,162	;4

weapon_icon_cleaning_table:
											   ;bazooka_load
		dw	dashboard_weapons_clean_4_hmmv_str ;0
		dw	dashboard_weapons_clean_3_hmmv_str ;1
		dw	dashboard_weapons_clean_2_hmmv_str ;2
		dw	dashboard_weapons_clean_1_hmmv_str ;3







hmmv_top_rectangle:				
			DW  0	,8	                					;dx,dy
			DW  254	,8	 									;nx,ny
			DB  #00	,0	,#C0		
hmmv_bottom_rectangle:				
			DW  0	,128                					;dx,dy
			DW  254	,4	 									;nx,ny
			DB  #00	,0	,#C0					

hmmv_clean_all:				
			DW  0	,255                					;dx,dy
			DW  256	,256*4 									;nx,ny
			DB  #11	,0	,#C0		

hmmv_clean_page0:				
			DW  0	,0                					;dx,dy
			DW  256	,192 									;nx,ny
			DB  #11	,0	,#C0		

hmmm_str_init:	
			DW	8,8							;nx,ny
			DB	0,0,#D0

lmmm_str_init:	
			DW  16,16+8           								;nx,ny
			DB  0,0,#98

dashboard_hmmc_str:
			DW	16,138
			DW	224,31											;w,h
			db	0,0,10110000b									;HMMC

dashboard_weapons_clean_1_hmmv_str:
			DW  156	,162                					;dx,dy
			DW  18	,7 										;nx,ny
			DB  #11	,0	,#C0	
dashboard_weapons_clean_2_hmmv_str:
			DW  132	,162                					;dx,dy
			DW  18	,7 										;nx,ny
			DB  #11	,0	,#C0	
dashboard_weapons_clean_3_hmmv_str:
			DW  108	,162                					;dx,dy
			DW  18	,7 										;nx,ny
			DB  #11	,0	,#C0	
dashboard_weapons_clean_4_hmmv_str:
			DW  84	,162                					;dx,dy
			DW  18/*90*/	,7 										;nx,ny
			DB  #11	,0	,#C0	

dashboard_weapons_flamethrower_vram_location:
			dw	192,150+256*3
			dw	18,7

dashboard_weapons_bazooka_vram_location:
			dw	176,152+256*3
			dw	16,5

dashboard_weapons_granade_vram_location:
			dw	176,144+256*3
			dw	8,8

dashboard_lives_dst_size_command_hmmm_init:
			db	0							;upper src X byte always 0
			dw	NUMBERS_FIRST_DIGIT_SRC_Y	;we've got the src Y
			dw	64,162						;fixed dst
			DW	8,8							;nx,ny
			DB	0,0,#D0

dashboard_stage_dst_size_command_hmmm_init:	
			db	0							;upper src X byte always 0	
			dw	NUMBERS_FIRST_DIGIT_SRC_Y	;we've got the src Y
			dw	232,162						;fixed dst
			DW	8,8							;nx,ny
			DB	0,0,#D0



intermission_bitmap_0_hmmc_str
			DW	0,256
			DW	256,128											;w,h
			db	0,0,10110000b									;HMMC
intermission_bitmap_1_hmmc_str_partial
			DW	0,256+128
			DW	256,144-128											;w,h


branding_bitmap_1_hmmc_str_partial
			DW	0,256+128
			DW	256,156-128		





;========================== Intermission routines
intermission_init:
			;clean page 0, load bitmap on page 1
            call    DisableScreen

			;Clean VRAM
			ld		hl,hmmv_clean_page0
			call	DoCopy_plain_short
			call	WaitCopyToFinish


            call    disable_line_interrupt


			;
			;intermission
			;
            di
            ld      a,2            
			;SetK5Bank34 a
            ld      (CurrentStageMapMegaromPage),a          
            SetK5Bank34 2

			ld		hl,intermission_bitmap_0_hmmc_str
			ld		de,hmmm_small_str
			ld		bc,11
			ldir
			ld		hl,hmmm_small_str
			ld		de,intermission_bitmap_0
			di
			call	render_hmmc

            SetK5Bank34 4
            ld      a,4
			;SetK5Bank34 a
            ld      (CurrentStageMapMegaromPage),a          

			ld		hl,intermission_bitmap_1_hmmc_str_partial
			ld		de,hmmm_small_str
			ld		bc,8
			ldir
			ld		hl,hmmm_small_str
			ld		de,intermission_bitmap_1
			di
			call	render_hmmc

            ld		hl,intermission_pal
            call	SetPalet

			call	UnMuteSound
			ld		a,3
			call	play_song


            xor     a
            call    setpage
            jp    EnableScreen



;TempData is counter
;TempData2 is ptr to next scene pair
intermission_bau:
			ld		hl,TempData
			dec		(hl)
			ret		nz				;delay
			;consume next item
			ld		hl,(TempData2)
			ld		b,(hl)			;INTERMISSION_BITMAPS_TABLE index		
			inc		b				
			jr.		z,.end			;#FF?
			dec		b
			inc		hl
			ld		a,(hl)			;next delay counter
			inc		hl
			ld		(TempData2),hl	;save for later ptr
			ld		(TempData),a	;save delay
			;let's got for b index

;example 36 = 12*3 = 8*3 + 4*3 = 24+12=36
			ld		l,b
			ld		h,0
[2]			add		hl,hl		;x*4
			push	hl
			add		hl,hl		;x*8
			pop		bc
			add		hl,bc		;x*4 + x*8 = *12
			ld		bc,INTERMISSION_BITMAPS_TABLE
			add		hl,bc		;ptr to partial vram command
			;hmmm_str+14 has already #D0 because is reloaded every single time a stage is loaded (hmmm_str_init)
			ld		de,hmmm_str
			ld		bc,12
			ldir	;command ready!
			ld		hl,hmmm_str
			jp		DoCopy


.end:
			ld		hl,new_actor_ptr		;subsubstatus
			inc		[hl]
			ret





INTERMISSION_SCENES_BY_INTERSTAGE:
			dw	INTERMISSION_SCENES_TABLE.1_2
			dw	INTERMISSION_SCENES_TABLE.2_3
			dw	INTERMISSION_SCENES_TABLE.3_4	
			dw	INTERMISSION_SCENES_TABLE.branding					

INTERMISSION_SCENES_TABLE:
			;byte scene, delay
			;#FF ends
.1_2:
			db		0,20, 1,20, 2,20 
			db		1,20, 0,20, 1,20
			db		2,20, 1,1,    16,19
			db		0,20, 1,20, 2,20 
			db		1,20, 0,20, 1,20
			db		2,20, 1,1,     17,19
			db		0,20, 1,20, 2,20 
			db		1,20, 0,20, 1,20
			db		2,20, 1,20
			db		#ff

.2_3:
			db		3,10,   6,10, 7,10,   4,10,  8,10, 9,10,  5,10,  10,10, 6,10,  4,20
			db		7,10, 8,10,   3,10,   9,10, 10,10
			db		4,10,  8,10, 9,10,  5,10,  10,10, 6,10,  4,1,        16,19

			db		3,10,   6,10, 7,10,   4,10,  8,10, 9,10,  5,10,  10,10, 6,10,  4,20
			db		7,10, 8,10,   3,10,   9,10, 10,10 ,     18,19
			db		4,10,  8,10, 9,10,  5,10,  10,10, 6,10,  4,1

			db		3,10,   6,10, 7,10,   4,10,  8,10, 9,10,  5,10,  10,10, 6,10,  4,20
			db		7,10, 8,10,   3,10,   9,10, 10,10
			db		4,10,  8,10, 9,10,  5,10,  10,10, 6,10,  4,20

			db		#ff

.3_4:
			db		11,20, 12,20, 13,20, 14,20, 15,20 
			db		14,20, 13,20, 12,1,    16,19
			db		11,20, 12,20, 13,20, 14,20, 15,20 
			db		14,20, 13,20, 12,1,     19,19
			db		11,20, 12,20, 13,20, 14,20, 15,20 
			db		14,20, 13,20, 12,20

			db		#ff

.branding:
			db		26,5, 27,5, 28,5, 29,5, 30,5, 31,5
			db		26,5, 27,5, 28,5, 29,5, 30,5, 31,5
			db		26,5, 27,5, 28,5, 29,5, 30,5, 31,5
			
			db		26,5, 20,5, 27,5, 28,5, 21,5, 29,5, 22,5, 30,5, 23,5, 24,5, 25,5

			db		20,5, 21,5, 22,5, 23,5, 24,5, 25,5
			db		20,5, 21,5, 22,5, 23,5, 24,5, 25,5
			db		32,80, 33,5, 34,5, 35,5

			db		#ff



INTERMISSION_BITMAPS_TABLE:
;soldier sharping main		;0
			dw		0,INTERMISSION_BITMAP_Y_BASE + 0
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 0
			dw		64,64
;soldier sharping 1	;1
			dw		64,INTERMISSION_BITMAP_Y_BASE + 0
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 14, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 21
			dw		40,28
;soldier sharping 2	;2
			dw		64,INTERMISSION_BITMAP_Y_BASE + 28
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 14, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 21
			dw		40,28

;soldier push ups main	;3
			dw		104,INTERMISSION_BITMAP_Y_BASE + 0
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 0
			dw		64,64
;soldier push ups 1	;4
			dw		224,INTERMISSION_BITMAP_Y_BASE + 96
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 16, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 30
			dw		32,24
;soldier push ups 2	;5
			dw		224,INTERMISSION_BITMAP_Y_BASE + 120
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 16, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 30
			dw		32,24

;soldier push ups fire 1	;6
			dw		232,INTERMISSION_BITMAP_Y_BASE + 0
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 48, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 42
			dw		16,16
;soldier push ups fire 2	;7
			dw		232,INTERMISSION_BITMAP_Y_BASE + 16
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 48, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 42
			dw		16,16
;soldier push ups fire 3	;8
			dw		232,INTERMISSION_BITMAP_Y_BASE + 32
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 48, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 42
			dw		16,16
;soldier push ups fire 4	;9
			dw		192,INTERMISSION_BITMAP_Y_BASE + 96
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 48, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 42
			dw		16,16
;soldier push ups fire 5	;10
			dw		208,INTERMISSION_BITMAP_Y_BASE + 96
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 48, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 42
			dw		16,16


;soldier shaving main	;11
			dw		0,INTERMISSION_BITMAP_Y_BASE + 64
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 0
			dw		62,57
;soldier shaving 1	;12
			dw		126,INTERMISSION_BITMAP_Y_BASE + 64
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 9
			dw		62,48			
;soldier shaving 2	;13
			dw		188,INTERMISSION_BITMAP_Y_BASE + 48
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 9
			dw		62,48	
;soldier shaving 3	;14
			dw		168,INTERMISSION_BITMAP_Y_BASE + 0
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 9
			dw		62,48	
;soldier shaving 4	;15
			dw		64,INTERMISSION_BITMAP_Y_BASE + 64
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 9
			dw		62,48										

;text main			;16
			dw		64,INTERMISSION_BITMAP_Y_BASE + 112 
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE -3*8 + 4, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE + 64 + 2*8
			dw		112,15						
;text harbour		;17
			dw		168,INTERMISSION_BITMAP_Y_BASE + 128 
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE +8 - 4, INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  64 + 5*8
			dw		56,7			
;text bridge		;18
			dw		176,INTERMISSION_BITMAP_Y_BASE + 120
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE +8 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  64 + 5*8
			dw		48,7			
;text base			;19
			dw		176,INTERMISSION_BITMAP_Y_BASE + 112
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 16 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  64 + 5*8
			dw		32,7			


;;;;branding stuff
;branding team l0	;20
			dw		(56*1),INTERMISSION_BITMAP_Y_BASE + 0
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team l1	;21
			dw		(56*2),INTERMISSION_BITMAP_Y_BASE + 0
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team l2	;22
			dw		(56*3),INTERMISSION_BITMAP_Y_BASE + 0
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team l3	;23
			dw		(56*0),INTERMISSION_BITMAP_Y_BASE + 39
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team l4	;24
			dw		(56*1),INTERMISSION_BITMAP_Y_BASE + 39
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team l5	;25
			dw		(56*2),INTERMISSION_BITMAP_Y_BASE + 39
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team r0	;26
			dw		(56*3),INTERMISSION_BITMAP_Y_BASE + 39
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team r1	;27
			dw		(56*0),INTERMISSION_BITMAP_Y_BASE + 39*2
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team r2	;28
			dw		(56*1),INTERMISSION_BITMAP_Y_BASE + 39*2
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team r3	;29
			dw		(56*2),INTERMISSION_BITMAP_Y_BASE + 39*2
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team r4	;30
			dw		(56*3),INTERMISSION_BITMAP_Y_BASE + 39*2
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team r5	;31
			dw		(56*0),INTERMISSION_BITMAP_Y_BASE + 39*3
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39			
;branding team normal	;32
			dw		(56*0),INTERMISSION_BITMAP_Y_BASE + 0
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39	
;branding team f0	;33
			dw		(56*1),INTERMISSION_BITMAP_Y_BASE + 39*3
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39	
;branding team f1	;34
			dw		(56*2),INTERMISSION_BITMAP_Y_BASE + 39*3
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39	
;branding team f2	;35
			dw		(56*3),INTERMISSION_BITMAP_Y_BASE + 39*3
			dw		INTERMISSION_BITMAP_ON_SCREEN_X_BASE + 0 , INTERMISSION_BITMAP_ON_SCREEN_Y_BASE +  0
			dw		56,39	