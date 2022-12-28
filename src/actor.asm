;banners by figlet
;figlet -w 160 -f banner text


;#######                                #                     #                                      
;#       #####    ##    ####  ######   # #   #      #        # #    ####  #####  ####  #####   ####  
;#       #    #  #  #  #      #       #   #  #      #       #   #  #    #   #   #    # #    # #      
;#####   #    # #    #  ####  #####  #     # #      #      #     # #        #   #    # #    #  ####  
;#       #####  ######      # #      ####### #      #      ####### #        #   #    # #####       # 
;#       #   #  #    # #    # #      #     # #      #      #     # #    #   #   #    # #   #  #    # 
;####### #    # #    #  ####  ###### #     # ###### ###### #     #  ####    #    ####  #    #  ####  
EraseAllActors:
			ld      hl, prota	
			ld	    de, prota + 1
			ld	    bc, (((MAX_NUMBER_ACTORS+1)*ACTOR)+1) - 1
			ld	    (hl), #00                        
			ldir
			ret





;   #                  #######                            
;  # #   #####  #####  #       #    # ###### #    # #   # 
; #   #  #    # #    # #       ##   # #      ##  ##  # #  
;#     # #    # #    # #####   # #  # #####  # ## #   #   
;####### #    # #    # #       #  # # #      #    #   #   
;#     # #    # #    # #       #   ## #      #    #   #   
;#     # #####  #####  ####### #    # ###### #    #   #   


;C -  Actor ID
;B -  Parameter
;DE - WorldX
;H  - Y
; return
;   [new_actor_ptr] - ptr actor str
AddEnemy:	
		;search iy on actors for space
		;free slot is that one which:
		; ACTOR.id==0 && ACTOR.ControlFlags bit7 is 0

		push		hl
		push		de


		ld		iy,actors
		ld		de,ACTOR
.loop:
		ld		a,(iy)
        inc     a           ;#FF?
		or      a
        ret     z
        dec     a           ;0? free?
		jp		z,.check_bit7_ControlFlags   
.next_slot:
        add		iy,de
        jp      .loop

.check_bit7_ControlFlags:
		;check if ControlFlagsb bit7 is 0		
		bit		7,(iy+ACTOR.ControlFlags)
		jr		nz,.next_slot		;got back, search another slot
		;free slot found!


		pop		de
		pop		hl

; *************************************
; Adds Actor in a fixed struc position
; *************************************
;C -  Actor ID
;B -  Parameter
;DE - WorldX
;H  - Y
;iy - ptr struct
; return
;   [new_actor_ptr] - ptr actor str
AddFixedActor:

.add_enemy1:		;leave this label, it's a way to create a new actor give already a free slot
		push    ix      ;(****)

		ld		[iy + ACTOR.Id],c
		ld		[iy + ACTOR.Parameter],b
		ld		[iy + ACTOR.XWorld+0],e
		ld		[iy + ACTOR.XWorld+1],d
		ld		[iy + ACTOR.Y],h
		ld		[new_actor_ptr],iy			;save return value

		ld		hl,current_number_of_actors
		inc		(hl)

		;calculate actual X
		ex		de,hl
        ld      de,(map_step_counter+1)
		ld		a,e						
		and		11111000b
		ld		e,a						
        xor     a
        sbc     hl,de
        ld      (iy+ACTOR.X),l               ;assing prota onscreen X


		xor		a
		ld		[iy+ACTOR.SpeedYdec],a
		ld		[iy+ACTOR.SpeedXdec],a			;clean speed
		ld		[iy+ACTOR.SpeedY],a
		ld		[iy+ACTOR.SpeedX],a				;clean speed

		;xor		a
		;ld		[iy + ACTOR.Moving],a								;default is not moving

		ld		a,c
		dec		a							;table start on index 1
/*
		;OLD ;12*Val = 8*Val + 4*Val
		ld		h,0
		ld		l,a
[2]		add		hl,hl		;4*Val
		ld		d,h
		ld		e,l			;de=4*Val
		add		hl,hl		;hl=8*Val		
		add		hl,de

		;OLD ;;;;;17xN = 16xN + N   INITIALSATION_ACTOR_BLOCK_SIZE			
		ld		h,0
		ld		l,a			;N=a
[4]		add		hl,hl		;x16
		ld		d,0
		ld		e,a
		add		hl,de		;+N = 17xN
		ld		de,ActorSetupInfoTable
		add		hl,de		;hl source
*/		
		;18xN = 16xN + 2xN
		ld		h,0
		ld		l,a			;N=a
		add		hl,hl		;x2
		ld		d,h
		ld		e,l			;save on de
[3]		add		hl,hl		;x2 already , x8 now = x16
		add		hl,de		;18xN !!!
		ld		de,ActorSetupInfoTable
		add		hl,de		;hl source

		ld		de,ACTOR.Moving				;offset
		push	iy							;((*))

		add		iy,de
		push	iy
		pop		de			;de ready

		pop		iy							;((*))

		ld		bc,INITIALSATION_ACTOR_BLOCK_SIZE ;17;15;14;12
		ldir				;copies al initial values from ACTOR.Moving to ACTOR.shape_info_ptr

        ;init actor
        ld      hl,InitEnemyByIdTable
        ;ld      a,c
		;A had ActorId - 1
		inc		a
		call	getPointerHL2A        


		ld		de,.return
		push	de
		push	iy
		pop		ix					;init actor can safely manipulate ix
        jp      (hl)

.return:

        pop     ix						
		ret



EnemyParachuteGuyKill:



EnemyGuy0Killed:
		;release bazooka
		call	ThrowGranade
		;carry on with regular kill

EnemyRegularKill:
		;spawn skeleton
		;C -  Actor ID
		;B -  Parameter
		;DE - WorldX
		;H  - Y
		; return
		;   [new_actor_ptr] - ptr actor str
		ld		c,ACTOR_DYING_ID
		ld		b,(ix+ACTOR.Direction)
		ld		e,(ix+ACTOR.XWorld+0)
		ld		d,(ix+ACTOR.XWorld+1)
		ld		h,(ix+ACTOR.Y)
		call	AddEnemy

		jp		DismissActor


DogRegularKill:
		ld		c,ACTOR_DOG_DYING_ID
		ld		b,(ix+ACTOR.Direction)
		ld		e,(ix+ACTOR.XWorld+0)
		ld		d,(ix+ACTOR.XWorld+1)
		ld		h,(ix+ACTOR.Y)
		call	AddEnemy
		jp		DismissActor



GetItemBazookaActorKilled:
		ld		a,[ProtaStabCounter]
		or		a
		ret		nz
		
		ld		a,(bazooka_load)
		ld		b,a
		xor		a
		sub		b
		ld		a,0
		adc		3
		ld		(bazooka_load),a
		

		ld              a,SFX_PICK
		call	        play_sfx_number

		ld		a,ITEM_BAZOOKA_ID
		call	add_score_automatic_enemy
		call	paint_score

		call	paint_special_weapons

		ld		a,[bazooka_type]
		cp		2					;granade?
		jr.		z,DismissActor


		ld		a,[bazooka_sprite_offset]
		or		a	;0?
		jr.		nz,DismissActor		;offset already set

		ld		a,PLAYER_SCENES_BAZOOKA_OFFSET
		ld		[bazooka_sprite_offset],a
		ld		hl,prota+ACTOR.SpriteId
		add		a,(hl)
		ld		(hl),a
		jp		DismissActor





GyrocopterKill:
		ld		c,HARMLESS_EXPLOSION
		;ld		b,(ix+ACTOR.Direction) ; we don't care
		ld		e,(ix+ACTOR.XWorld+0)
		ld		d,(ix+ACTOR.XWorld+1)
		
		ex		de,hl
		ld		de,20
		xor		a
		sbc		hl,de
		ex		de,hl

		ld		a,(ix+ACTOR.Y)
		sub		10
		ld		h,a
		call	AddEnemy

LandmineKill:
		;shows harmless explosion
		;C -  Actor ID
		;B -  Parameter
		;DE - WorldX
		;H  - Y
		; return
		;   [new_actor_ptr] - ptr actor str		
		ld		c,HARMLESS_EXPLOSION
		;ld		b,(ix+ACTOR.Direction) ; we don't care
		ld		e,(ix+ACTOR.XWorld+0)
		ld		d,(ix+ACTOR.XWorld+1)
		ld		a,(ix+ACTOR.Y)
		sub		4;16
		ld		h,a
		call	AddEnemy
		jp		DismissActor




;any kill boss (Controlflags bit0) routines
;decreases BossHelperGenericVar
DecreaseBossHelperGenericVar:
		ld		hl,BossHelperGenericVar
		dec		[hl]
		ret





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
ChkIXCenterHitByIYShape:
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
                    cp      (hl)                            ; Shape radious X
                    ret										; C means collision, NC no collision







;ix - ACTOR ptr
;de - offset en pixels
;	ret
;		NC token found yes, C no found
CheckActorStepOnTokenEnd:
					ld		l,[ix+ACTOR.XWorld+0]
					ld		h,[ix+ACTOR.XWorld+1]
					add		hl,de
					ld		a,[ix+ACTOR.Y]
					add		8+4
					ld		c,a
					call	getMapIdAtWorldXY
					cp		TOKEN_END-1
					ret


;ix - ACTOR ptr
;[TempData] byte offset for [ix+ACTOR.Y]
;	ret
;		Z token found yes, NZ no found
;checks from actor xworld-2 to xworld+1,y+8 if ladder left and right are present
CheckActorStepOnAnyLadder:
					ld		l,[ix+ACTOR.XWorld+0]
					ld		h,[ix+ACTOR.XWorld+1]
					ld		de,-4;-2
					add		hl,de
					ld		a,[TempData]	;offset for Y
					add		a,[ix+ACTOR.Y]
					;add		8
					ld		c,a
					call	getMapIdAtWorldXY
					ld		hl,CurrentMaxWalkingTileIdLadderLeft
					cp		(hl);TOKEN_LADDER_LEFT
					ret		nz					;bye!
					ld		l,[ix+ACTOR.XWorld+0]
					ld		h,[ix+ACTOR.XWorld+1]
					ld		de,3;1
					add		hl,de
					ld		a,[TempData]	;offset for Y
					add		a,[ix+ACTOR.Y]
					;add		8
					ld		c,a
					call	getMapIdAtWorldXY
					ld		hl,CurrentMaxWalkingTileIdLadderRight
					cp		(hl)
					;cp		TOKEN_LADDER_RIGHT
					ret


;ix - ACTOR ptr
;	ret
;		C there is floor below, NC there is not floor below
CheckActorStepOnFloor:
					ld		l,[ix+ACTOR.XWorld+0]
					ld		h,[ix+ACTOR.XWorld+1]
					ld		a,16
					add		a,[ix+ACTOR.Y]
					ld		c,a
				;hl-WorldX
				;c-Y
					call	getMapIdAtWorldXY
					ld		hl,CurrentMaxWalkingTileId
					cp		(hl)				
					;cp		MAX_FLOOR_ID+1
					ret




;ix, iy - ptr ACTOR str
;ix.direction must be updated
;	return
;		a==1 if ix direction is facing iy
ActorOppositeActor:
;             IX     IY
;--------------+-----+--------
;IX-IY  C   direction 0   OK   C+0  = 1 NC
;	   NC   direction 1   OK   NC+1 = 1 NC				
;											C+1  =0  C
;											NC+0 =0  NC
					ld		a,(ix+ACTOR.X)
					cp		(iy+ACTOR.X)
					ld		a,(ix+ACTOR.Direction)
					adc		0				;C+Direction
					and		#01
					ret

;ix - actor ptr
SetActorLevel:
			ld		a,(ix+ACTOR.Y)
			ld		(ix+ACTOR.YLevel),a
			ret
					









PaintProta:
		ld		ix,prota
 		ld		a,[ProtaStabCounter]
 		or		a
 		ld		a,-8
 		jr		z,1f
 		;stabbing
 		sub		8		;a=a-8
 		jr		1f
1:
 		ld		[prota+ACTOR.XCenterOffset],a
		jp		PaintActorOnScreen











;#     #                                      #                                #####                                     
;#     # #####  #####    ##   ##### ######   # #    ####  #####  ####  #####  #     #  ####  ###### #    # ######  ####  
;#     # #    # #    #  #  #    #   #       #   #  #    #   #   #    # #    # #       #    # #      ##   # #      #      
;#     # #    # #    # #    #   #   #####  #     # #        #   #    # #    #  #####  #      #####  # #  # #####   ####  
;#     # #####  #    # ######   #   #      ####### #        #   #    # #####        # #      #      #  # # #           # 
;#     # #      #    # #    #   #   #      #     # #    #   #   #    # #   #  #     # #    # #      #   ## #      #    # 
; #####  #      #####  #    #   #   ###### #     #  ####    #    ####  #    #  #####   ####  ###### #    # ######  ####  
NoSceneChange:
					ret


;just for prota
;don't roll 4 scenes for certain statuses
UpdateProtaScene:
				ld				a,(ix+ACTOR.Status)			
				cp				PROTA_STATUS_DUCKING
				ret				z
				cp				PROTA_STATUS_STABBING_DUCKING
				ret				z
				cp				PROTA_STATUS_JUMPING
				ret				z
				cp				PROTA_STATUS_FALLING
				ret				z
				cp				PROTA_STATUS_STAIRS
				jr.				z, UpdateProtaSceneStairs
				cp				PROTA_STATUS_WALKING
				jr.				z,UpdateGeneralActorScene.fourframesonthemove
UpdateGeneralActorScene:
				ld				a,[ProtaJustFinishUpStair]
				or				a
				ret				nz
.fourframesonthemove
                ld              a,(ix+ACTOR.Moving)
                or              a
                ret             z

                ld              b,1
                jp              Anim4FramesActor
UpdateProtaSceneStairs:
				ld				b,1
				jp				Anim2FramesActor



;;;; Restoring Background Strategies
;######                      ######                                             #####                                            
;#     # ######  ####  ##### #     #  ####  #    #  ####  #####  #    # #####  #     # ##### #####  #####  ####  # ######  ####  
;#     # #      #        #   #     # #    # #   #  #    # #    # ##   # #    # #         #   #    #   #   #    # # #      #      
;######  #####   ####    #   ######  #      ####   #      #    # # #  # #    #  #####    #   #    #   #   #      # #####   ####  
;#   #   #           #   #   #     # #      #  #   #  ### #####  #  # # #    #       #   #   #####    #   #  ### # #           # 
;#    #  #      #    #   #   #     # #    # #   #  #    # #   #  #   ## #    # #     #   #   #   #    #   #    # # #      #    # 
;#     # ######  ####    #   ######   ####  #    #  ####  #    # #    # #####   #####    #   #    #   #    ####  # ######  ####


RestoringBackgrounStrategy2x3Prota:
					ld		a,(ix+ACTOR.Status)
					cp		PROTA_STATUS_JUMPING
					jr.		z,RestoringBackgrounStrategy2x3JumpingGuy.common
					cp		PROTA_STATUS_STAIRS
					jr.		z,RestoringBackgrounStrategy2x3JumpingGuy.common
					cp		PROTA_STATUS_FALLING
					jr.		z,RestoringBackgrounStrategy2x3JumpingGuy.common

RestoringBackgrounStrategy2x3:
					ld		a,(ix+ACTOR.X)
					;cp		#10
					;;;push	af						;(*)(if X is too left, careful with cache)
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

					;TODO: optimize
					ld		[iy+0],#ff
					ld		[iy-1],#ff
					ld		[iy+1],#ff
					ld		[iy+0-16],#ff
					ld		[iy+1-16],#ff
					ld		[iy-1-16],#ff	

					ld		[iy+0+16],#ff
					ld		[iy+1+16],#ff
					ld		[iy-1+16],#ff	

					;;;pop		af						;(*) if x too left					
					;;;ret		c
					ld		[iy+0-32],#ff
					ld		[iy+1-32],#ff
					ld		[iy-1-32],#ff
					ld		[iy+0-48],#ff
					ld		[iy+1-48],#ff
					ld		[iy-1-48],#ff


					ret



RestoringBackgrounStrategy1x1:
					ld		a,(ix+ACTOR.X)
					sub		8
;					cp		#10
;					push	af						;(*)(if X is too left, careful with cache)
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
					ld		[iy+0],#ff
					ld		[iy-1],#ff
					ld		[iy+16],#ff
					ld		[iy+16-1],#ff
					ld		[iy-16],#ff
					ld		[iy-16-1],#ff


					;TODO: optimize
					;ld		[iy+0],#ff	;no hace falta
					;ld		[iy-1],#ff	;no
					;ld		[iy+1],#ff	;no
					/*
					ld		[iy-16],#ff		;si
					ld		[iy+16],#ff		;si		
					ld		[iy-1-16],#ff	;si
					ld		[iy+1+16],#ff	;si						

					ld		a,(ix+ACTOR.X)
					cp		255-22
					ret		nc
					ld		[iy+32],#ff					
					ld		[iy-32],#ff										
					ld		[iy+1+32],#ff							
					ld		[iy-1-32],#ff
					*/
					ret


;					pop		af						;(*) if x too left					
;					ret		c

					;ld		[iy+0-32],#ff
					;ld		[iy+1-32],#ff
;;					ld		[iy-1-32],#ff				
;;					ret


RestoringBackgrounStrategy2x3JumpingGuy:
					ld		a,(ix+ACTOR.Status)
					;cp		STATE_JUMPINGGUY_JUMPING
					;dec		a		;0?->jumping!
					or		a
					jr.     z,RestoringBackgrounStrategy2x3
.common:
					;TODO: optimize
					ld		a,(ix+ACTOR.X)
					;cp		#10
					;push	af						;(*)(if X is too left, careful with cache)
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

					;TODO: optimize
					ld		[iy+0],#ff
					ld		[iy+1],#ff
					ld		[iy-1],#ff
					ld		[iy+2],#ff

					ld		[iy+0-16],#ff
					ld		[iy+1-16],#ff
					ld		[iy-1-16],#ff	
					ld		[iy+2-16],#ff	

					ld		[iy+0+16],#ff
					ld		[iy+1+16],#ff
					ld		[iy-1+16],#ff	
					ld		[iy+2+16],#ff	

					;pop		af						;(*) if x too left					
					;ret		c

					ld		[iy+0-32],#ff
					ld		[iy+1-32],#ff
					ld		[iy-1-32],#ff				
					ld		[iy+2-32],#ff


					ld		[iy+0+32],#ff
					ld		[iy+1+32],#ff
					ld		[iy-1+32],#ff				
					ld		[iy+2+32],#ff

					ld		[iy+0-48],#ff
					ld		[iy+1-48],#ff
					ld		[iy-1-48],#ff				
					ld		[iy+2-48],#ff



					ret


RestoringBackgrounStrategy2x3GunGuy:
					ld		a,(ix+ACTOR.Status)
					cp		GUNGUY_STATUS_FALLINGDOWN
					jr.     z,RestoringBackgrounStrategy2x3JumpingGuy.common
					jr.		RestoringBackgrounStrategy2x3


RestoringBackgroun4x1:
					ld		iy,[current_cache_ptr]

					ld		a,(ix+ACTOR.Y)
					sub		16				;screen offset
[3]					srl		a
					ld		c,a
					ld		b,0				;bc , cache Y offset 


					ld		a,(ix+ACTOR.X)
					cp		16+8+4
					jr.		c,.carefulwithleft
					;calculate X coord
[3]					srl		a					;/8
					ld		h,0
					ld		l,a
[4]					add		hl,hl				;16*x

					add		hl,bc					
					ex		de,hl
										
					add		iy,de
					ld		[iy+0],#ff
					ld		[iy-16],#ff
					ld		[iy-16-16],#ff	
					ld		[iy-16-16-16],#ff	
					ld		[iy+16],#ff
					ld		[iy+16+16],#ff	
					;ld		[iy+16+16+16],#ff
					ret




.carefulwithleft:
					;invalidate from (0,Y) to (4,Y)
					add		iy,bc

					ld		[iy+0],#ff
					ld		[iy+16],#ff
					ld		[iy+16+16],#ff	
					ld		[iy+16+16+16],#ff	
					ld		[iy+16+16+16+16],#ff
					ret	

RestoringBackgroun2x1:
					ld		a,(ix+ACTOR.X)
[3]					srl		a		;x coord / 8 -> grid x

;					sub		5


					ld		h,0
					ld		l,a
[4]					add		hl,hl	;16*x		;every cache column

					ld		a,(ix+ACTOR.Y)
					sub		16+8				;screen offset
[3]					srl		a
					ld		e,a
					ld		d,0
					add		hl,de
					ex		de,hl

					ld		iy,[current_cache_ptr]
					add		iy,de
					
					ld		[iy+0],#ff


/*
					ld		iy,[current_cache_ptr]
					ld		a,(ix+ACTOR.Y)
					sub		16				;screen offset
[3]					srl		a
					ld		c,a
					ld		b,0				;bc , cache Y offset 


					ld		a,(ix+ACTOR.X)
					cp		16+8+4
					jr.		c,.carefulwithleft
					;calculate X coord
[3]					srl		a					;/8
					ld		h,0
					ld		l,a
[4]					add		hl,hl				;16*x

					add		hl,bc					
					ex		de,hl
										
					add		iy,de
					;ld		[iy-1],#ff
					ld		[iy+0],#ff
					;ld		[iy-16],#ff
					;ld		[iy-16-16],#ff	
					;ld		[iy+16],#ff
					ret

.carefulwithleft:
					;invalidate from (0,Y) to (4,Y)
					add		iy,bc
					;ld		[iy-1],#ff
					;ld		[iy+0],#ff
					;ld		[iy+16],#ff
					;ld		[iy+16+16],#ff	
					;ld		[iy+16+16+16],#ff						
					ret	
*/

;TODO: remove!!! not used anymore!!!
ParachutePreBackgroundStrategy:	//this guys is a fixed 4x2 behemoth
					ld		a,(ix+ACTOR.X)
					push	af
[3]					srl		a

					ld		h,0
					ld		l,a
[4]					add		hl,hl	;16*x

					
					ld		a,(ix+ACTOR.Y)
					sub		16+8				;screen offset
[3]					srl		a
					ld		c,a
					ld		b,0

					add		hl,bc					
					ex		de,hl
										
					ld		iy,[current_cache_ptr]
					add		iy,de
					ld		[iy+0-32],#ff
					ld		[iy+1-32],#ff
					ld		[iy+0-16],#ff
					ld		[iy+1-16],#ff
					ld		[iy+0],#ff
					ld		[iy+1],#ff
					ld		[iy+0+16],#ff
					ld		[iy+1+16],#ff
					pop		af
					cp		#e2
					ret		nc
					ld		[iy+0+32],#ff
					ld		[iy+1+32],#ff
					ret


Boss1TruckBackgroundStrategy:

					ld		iy,[current_cache_ptr]
					ld		bc,8
					add		iy,bc

					ld		de,16
					ld		b,30
.loop:
					;ld		[iy+0],#ff
					ld		[iy+1],#ff
					ld		[iy+2],#ff
					ld		[iy+3],#ff
					ld		[iy+4],#ff
					add		iy,de
					djnz	.loop

					ret

/*
Boss3GyrocopterBackgroundStrategy:
					ld		a,(ix+ACTOR.Y)
					sub		16+8				;screen offset
[3]					srl		a
					ld		e,a
					ld		d,0

					ld		iy,[current_cache_ptr]
					add		iy,de

					ld		de,16
					ld		b,30
.loop:

					ld		[iy-1],#ff
					ld		[iy+0],#ff
					ld		[iy+1],#ff
					ld		[iy+2],#ff
					ld		[iy+3],#ff

					add		iy,de
					djnz	.loop

					ret
*/
Boss3GyrocopterBackgroundStrategy:
					ld		a,(ix+ACTOR.X)
[3]					srl		a		;x coord / 8 -> grid x

					sub		5


					ld		h,0
					ld		l,a
[4]					add		hl,hl	;16*x		;every cache column

					ld		a,(ix+ACTOR.Y)
					sub		16+8				;screen offset
[3]					srl		a
					ld		e,a
					ld		d,0
					add		hl,de
					ex		de,hl

					ld		iy,[current_cache_ptr]
					add		iy,de

					ld		de,16
					ld		b,9
.loop:

					ld		[iy-1],#ff
					ld		[iy+0],#ff
					ld		[iy+1],#ff
					ld		[iy+2],#ff
					ld		[iy+3],#ff

					add		iy,de
					djnz	.loop

					ret


ParachuteBackgroundStrategy:	//this guys is a fixed 4x2 behemoth
					ld		a,(ix+ACTOR.X)
[3]					srl		a

					ld		h,0
					ld		l,a
[4]					add		hl,hl	;16*x

					
					ld		a,(ix+ACTOR.Y)
					sub		16+8				;screen offset
[3]					srl		a
					ld		c,a
					ld		b,0

					add		hl,bc					
					ex		de,hl
										
					ld		iy,[current_cache_ptr]
					add		iy,de

					ld		[iy-1-48],#ff
					ld		[iy+0-48],#ff
					ld		[iy+1-48],#ff
					ld		[iy+2-48],#ff

					ld		[iy-1-32],#ff
					ld		[iy+0-32],#ff
					ld		[iy+1-32],#ff
					ld		[iy+2-32],#ff

					ld		[iy-1-16],#ff
					ld		[iy+0-16],#ff
					ld		[iy+1-16],#ff
					ld		[iy+2-16],#ff

					ld		[iy-1],#ff
					ld		[iy+0],#ff
					ld		[iy+1],#ff
					ld		[iy+2],#ff

					ld		[iy-1+16],#ff
					ld		[iy+0+16],#ff
					ld		[iy+1+16],#ff
					ld		[iy+2+16],#ff

					ld		[iy-1+32],#ff
					ld		[iy+0+32],#ff
					ld		[iy+1+32],#ff
					ld		[iy+2+32],#ff
					ret








;   #     #####  ####### ####### ######     ### ######   #####  
;  # #   #     #    #    #     # #     #     #  #     # #     # 
; #   #  #          #    #     # #     #     #  #     # #       
;#     # #          #    #     # ######      #  #     #  #####  
;####### #          #    #     # #   #       #  #     #       # 
;#     # #     #    #    #     # #    #      #  #     # #     # 
;#     #  #####     #    ####### #     #    ### ######   ##### 

PROTA_ID	                equ     1
ENEMY_GUY0_ID               equ     2
ACTOR_DYING_ID				equ		3
ENEMY_GUNGUY_ID				equ		4
ENEMY_BULLET_ID				equ		5
ENEMY_REGULARGUY_ID			equ		6
ENEMY_JUMPINGGUY_ID			equ		7
ITEM_BAZOOKA_ID				equ		8
BAZOOKA_FIRE_ID				equ		9
BAZOOKA_BULLET_ID			equ		10
PROTA_GRANADE_LAUNCHED		equ		11
PROTA_GRANADE_EXPLOSION		equ		12
ENEMY_LANDMINE				equ		13
HARMLESS_EXPLOSION			equ		14
ENEMY_ARTILLERY_GUY			equ		15
ENEMY_ARTILLERY_SHELL		equ		16
ENEMY_ARTILLERY_SHELL_EXPLOSION			equ		17
ENEMY_PARACHUTE_PRE_ID		equ		18
ENEMY_PARACHUTE_ID			equ		19
ENEMY_PARACHUTE_GUY_ID		equ		20
ENEMY_BOSS_1_MASTER_ID		equ		21
ENEMY_BOSS_1_TRUCK_ID		equ		22
ENEMY_BOSS_2_MASTER_ID		equ		23
ENEMY_BOSS_2_DOG_ID			equ		24
ACTOR_DOG_DYING_ID			equ		25
ENEMY_BOSS_3_MASTER_ID		equ		26
ENEMY_BOSS_3_GYROCOPTER_ID	equ		27
ENEMY_BOSS_4_MASTER_ID		equ		28
ENEMY_BOSS_4_BURNER_ID		equ		29
ENEMY_BOSS_3_FALLING_SHELL	equ		30
ENEMY_BOSS_4_BAZOOKA_FIRE_ID	equ		31


;Moving									byte	; 0 not moving
;Life									byte
;ControlFlags							byte	;b7:	killing this actor, b6 player shoot sensitive
;SpriteId								byte	;from 0 to N
;update_logic_ptr						word
;kill_logic_ptr							word	;how to kill actor if collision (not exiting from screen)
;shot_collision_ptr						word
;shape_info_ptr							word
;update_scenes_ptr						word
;RestoringBackgrounStrategyPtr			word
;XCenterOffset							byte	;I am not linking this to evey single frame to save space. This is a simple game and actor has always same size frames
;YCenterOffset							byte

ActorSetupInfoTable:
;PROTA_ID	;1
	db	0, 10, 00001000b, SCENE_PLAYER_RIGHT_0	;player controlled
	dw	LogicProta				;THIS PTR NOT IN USE
	dw	EnemyRegularKill
	dw	EmptyClippingStrategy
	dw	#ffff							;main loop controls that
	dw	UpdateGeneralActorScene		;THIS PTR NOT IN USE
	dw	RestoringBackgrounStrategy2x3Prota;RestoringBackgrounStrategy2x3	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	


;GUYENEMY_GUY0_ID	;2
	db	1, 10, 01000010b, SCENE_GUY0_RIGHT_0
	dw	LogicGuy0
	dw	EnemyGuy0Killed
	dw	EmptyClippingStrategy
	dw	RegularEnemyShape
	dw	UpdateGeneralActorScene.fourframesonthemove
	dw	RestoringBackgrounStrategy2x3JumpingGuy	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	
	

;ACTOR_DYING_ID	;3
	db	0, 10, 00000000b, SCENE_ACTOR_DYING_RIGHT_0
	dw	LogicActorDying
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	#ffff
	dw	UpdateDyingScene
	dw	RestoringBackgrounStrategy2x3JumpingGuy.common	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	



;ENEMY_GUNGUY_ID	;4
	db	1, 10, 01000010b, SCENE_GUNGUY_RIGHT_0
	dw	LogicGunGuy
	dw	EnemyRegularKill
	dw	EmptyClippingStrategy
	dw	RegularEnemyShape
	dw	UpdateGeneralActorScene.fourframesonthemove
	dw	RestoringBackgrounStrategy2x3GunGuy	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	


;ENEMY_BULLET_ID
	db	1, 10, 01100000b, SCENE_BULLET
	dw	LogicBullet
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	BulletEnemyShape
	dw	NoSceneChange
	dw	RestoringBackgrounStrategy1x1	;RestoringBackgrounStrategyPtr
	db  -4								;XCenterOffset
	db  -1								;YCenterOffset	
	

;ENEMY_REGULARGUY_ID
	db	1, 10, 01000010b, SCENE_REGULARGUY_RIGHT_0
	dw	LogicRegularGuy
	dw	EnemyRegularKill
	dw	DecreaseBossHelperGenericVar
	dw	RegularEnemyShape
	dw	UpdateGeneralActorScene.fourframesonthemove
	dw	RestoringBackgrounStrategy2x3JumpingGuy	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	
	

;ENEMY_JUMPINGGUY_ID
	db	1, 10, 01000010b, SCENE_JUMPINGGUY_RIGHT_0
	dw	LogicJumpingGuy
	dw	EnemyRegularKill
	dw	DecreaseBossHelperGenericVar
	dw	JumpingGuyEnemyShape
	dw	UpdateGeneralActorScene.fourframesonthemove
	dw	RestoringBackgrounStrategy2x3JumpingGuy	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	
	

;ITEM_BAZOOKA_ID
	db	1, 10, 00000000b, SCENE_ITEM_BAZOOKA
	dw	LogicItemBazooka
	dw	GetItemBazookaActorKilled
	dw	EmptyClippingStrategy
	dw	RegularEnemyShape
	dw	NoSceneChange
	dw	RestoringBackgrounStrategy2x3;RestoringBackgrounStrategy2x1	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	


;BAZOOKA_FIRE_ID
	db	1, 10, 00001000b, SCENE_BAZOOKA_FIRE_RIGHT_0
	dw	LogicBazookaFire
	dw	#ffff
	dw	EmptyClippingStrategy
	dw	BazookaFireShape
	dw	UpdateProtaSceneStairs	;2 frames
	dw	RestoringBackgroun4x1	;RestoringBackgrounStrategyPtr
	db  -16								;XCenterOffset
	db  -4								;YCenterOffset	
	

;BAZOOKA_BULLET_ID			
	db	1, 10, 00001000b, SCENE_BAZOOKA_BULLET_RIGHT_0
	dw	LogicBullet
	dw	#ffff
	dw	EmptyClippingStrategy
	dw	BazookaBulletShape
	dw	NoSceneChange			;1 frame
	dw	RestoringBackgroun2x1	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -4								;YCenterOffset	


;PROTA_GRANADE_LAUNCHED
	db	1, 10, 00001000b, SCENE_GRANADE_0		;b3 set to be counted right if lost out of screen
	dw	LogicProtaGranadeLaunched
	dw	#ffff
	dw	EmptyClippingStrategy
	dw	#ffff
	dw	NoSceneChange					;1 frame; actually 2 but engine is not managing those
	dw	RestoringBackgrounStrategy2x3JumpingGuy;RestoringBackgroun2x1	;RestoringBackgrounStrategyPtr
	db  -4								;XCenterOffset
	db  -4								;YCenterOffset	


;PROTA_GRANADE_EXPLOSION		
	db	1, 10, 00001000b, SCENE_EXPLOSION_0
	dw	LogicGranadeExplosion
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	GranadeExplosionShape
	dw	NoSceneChange					;1 frame; actually 2 but engine is not managing those
	dw	RestoringBackgrounStrategy2x3	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	


;ENEMY_LANDMINE
	db	1, 10, 01100000b, SCENE_MINE_0
	dw	LogicLandmine
	dw	LandmineKill
	dw	EmptyClippingStrategy
	dw	LandmineShape
	dw	UpdateLandmineScene
	dw	RestoringBackgrounStrategy1x1
	db  -4								;XCenterOffset
	db  -2								;YCenterOffset	

;HARMLESS_EXPLOSION
	db	1, 10, 00000000b, SCENE_EXPLOSION_0
	dw	LogicGranadeExplosion
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	#ffff
	dw	NoSceneChange					;1 frame; actually 2 but engine is not managing those
	dw	RestoringBackgrounStrategy2x3	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	

;ENEMY_ARTILLERY_GUY
	db	1, 10, 01000010b, SCENE_ARTILLERY_GUY_0
	dw	LogicArtilleryGuy
	dw	EnemyRegularKill
	dw	EmptyClippingStrategy
	dw	RegularEnemyShape
	dw	NoSceneChange
	dw	RestoringBackgrounStrategy2x3JumpingGuy
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	

;ENEMY_ARTILLERY_SHELL
	db	1, 10, 01100000b, SCENE_ARTILLERY_BULLET_0
	dw	LogicArtilleryShell
	dw	#ffff
	dw	EmptyClippingStrategy
	dw	ArtilleryShellShape
	dw	NoSceneChange					;1 frame; actually 2 but engine is not managing those
	dw	RestoringBackgrounStrategy2x3JumpingGuy;RestoringBackgroun2x1	;RestoringBackgrounStrategyPtr
	db  -4								;XCenterOffset
	db  -4								;YCenterOffset	


;ENEMY_ARTILLERY_SHELL_EXPLOSION
	db	1, 10, 01100000b, SCENE_EXPLOSION_0
	dw	LogicGranadeExplosion
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	GranadeExplosionShape
	dw	NoSceneChange					;1 frame; actually 2 but engine is not managing those
	dw	RestoringBackgrounStrategy2x3	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	


;ENEMY_PARACHUTE_PRE_ID
	db	0, 10, 00000000b, SCENE_PARACHUTE_0
	dw	LogicParachutePre
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	JumpingGuyEnemyShape
	dw	NoSceneChange
	dw	ParachutePreBackgroundStrategy	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	

;ENEMY_PARACHUTE_ID
	db	1, 10, 00000000b, SCENE_PARACHUTE_1
	dw	LogicParachute
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	JumpingGuyEnemyShape
	dw	NoSceneChange
	dw	ParachuteBackgroundStrategy	;RestoringBackgrounStrategyPtr
	db  -16								;XCenterOffset
	db  -16								;YCenterOffset	

;ENEMY_PARACHUTE_GUY_ID
	db	0, 10, 01000010b, SCENE_JUMPINGGUY_LEFT_0
	dw	LogicParachuteGuy
	dw	EnemyRegularKill
	dw	EmptyClippingStrategy
	dw	JumpingGuyEnemyShape
	dw	NoSceneChange
	dw	RestoringBackgrounStrategy2x3JumpingGuy.common	;RestoringBackgrounStrategyPtr
	db  -8								;XCenterOffset
	db  -8								;YCenterOffset	


;ENEMY_BOSS_1_MASTER_ID
	db	0, 10, 00010000b, 0	;no scene , no drawable
	dw	LogicBoss1Master
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	#ffff
	dw	NoSceneChange
	dw	#ffff							;RestoringBackgrounStrategyPtr
	db  0								;XCenterOffset
	db  0								;YCenterOffset



;ENEMY_BOSS_1_TRUCK_ID
	db	1, 10, 00000000b, SCENE_BOSS1_TUCK
	dw	LogicBoss1Truck
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	#ffff
	dw	NoSceneChange
	dw	Boss1TruckBackgroundStrategy	;RestoringBackgrounStrategyPtr
	db  -28+16							;XCenterOffset
	db  -16								;YCenterOffset	


;ENEMY_BOSS_2_MASTER_ID
	db	0, 10, 00010000b, 0	;no scene , no drawable
	dw	LogicBoss2Master
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	#ffff
	dw	NoSceneChange
	dw	#ffff							;RestoringBackgrounStrategyPtr
	db  0								;XCenterOffset
	db  0								;YCenterOffset	


;ENEMY_BOSS_2_DOG_ID
	db	1, 10, 01000011b, SCENE_DOG_LEFT_0
	dw	LogicBoss2Dog
	dw	DogRegularKill
	dw	DecreaseBossHelperGenericVar
	dw	DogEnemyShape
	dw	UpdateBoss2DogScene
	dw	Boss1TruckBackgroundStrategy	;RestoringBackgrounStrategyPtr
	db  -12								;XCenterOffset
	db  -8								;YCenterOffset	


;ACTOR_DOG_DYING_ID
	db	0, 10, 00000000b, SCENE_ACTOR_DOG_DYING_RIGHT_0
	dw	LogicActorDying
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	#ffff
	dw	UpdateDyingScene
	dw	Boss1TruckBackgroundStrategy	;RestoringBackgrounStrategyPtr
	db  -12								;XCenterOffset
	db  -8								;YCenterOffset	


;ENEMY_BOSS_3_MASTER_ID		
	db	0, 10, 00010000b, 0	;no scene , no drawable
	dw	LogicBoss3Master
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	#ffff
	dw	NoSceneChange
	dw	#ffff							;RestoringBackgrounStrategyPtr
	db  0								;XCenterOffset
	db  0								;YCenterOffset	

;ENEMY_BOSS_3_GYROCOPTER_ID	
	db	1, 10, 01000011b, SCENE_HELI_RIGHT_0  ;.... todo: bit6 helis me matan pero les puedo dar con bazoka
	dw	LogicBoss3Gyrocopter
	dw	GyrocopterKill
	dw	DecreaseBossHelperGenericVar
	dw	RegularEnemyShape
	dw	UpdateBoss2DogScene
	dw	Boss3GyrocopterBackgroundStrategy					;RestoringBackgrounStrategyPtr
	db  -32								;XCenterOffset
	db  -12								;YCenterOffset	

;ENEMY_BOSS_4_MASTER_ID		
	db	0, 10, 00010000b, 0	;no scene , no drawable
	dw	LogicBoss4Master
	dw	DismissActor
	dw	EmptyClippingStrategy
	dw	#ffff
	dw	NoSceneChange
	dw	#ffff							;RestoringBackgrounStrategyPtr
	db  0								;XCenterOffset
	db  0								;YCenterOffset	

;ENEMY_BOSS_4_BURNER_ID		
	db	1, 10, 01000011b, SCENE_BOSS4_WALKING_RIGHT_0
	dw	LogicBoss4Burner
	dw	EnemyRegularKill
	dw	DecreaseBossHelperGenericVar
	dw	RegularEnemyShape
	dw	UpdateGeneralActorScene.fourframesonthemove
	dw	NoSceneChange	;RestoringBackgrounStrategyPtr
	db  -12								;XCenterOffset
	db  -8								;YCenterOffset	

;ENEMY_BOSS_3_FALLING_SHELL
	db	1, 10, 01100000b, SCENE_ARTILLERY_BULLET_0
	dw	LogicBoss3FallingShell
	dw	#ffff
	dw	EmptyClippingStrategy
	dw	ArtilleryShellShape
	dw	NoSceneChange					;4 frames
	dw	RestoringBackgrounStrategy2x3JumpingGuy;RestoringBackgroun2x1	;RestoringBackgrounStrategyPtr
	db  -4								;XCenterOffset
	db  -4								;YCenterOffset	



;ENEMY_BOSS_4_BAZOOKA_FIRE_ID
	db	1, 10, 01100000b, SCENE_BAZOOKA_FIRE_RIGHT_0
	dw	LogicBazookaFire
	dw	#ffff
	dw	EmptyClippingStrategy
	dw	BazookaFireShape
	dw	UpdateProtaSceneStairs	;2 frames
	dw	EmptyClippingStrategy	;RestoringBackgrounStrategyPtr
	db  -16								;XCenterOffset
	db  -4								;YCenterOffset	



InitEnemyByIdTable:
        dw      #ffff           	 		;empty  0
		dw		InitProta	            	;PROTA_ID
        dw      InitGuy0           	 		;ENEMY_GUY0_ID
		dw		InitActorDying				;ACTOR_DYING_ID
		dw		InitGunGuy					;ENEMY_GUNGUY_ID
		dw		InitBullet					;ENEMY_BULLET_ID
		dw		InitRegularGuy				;ENEMY_REGULARGUY_ID
		dw		InitJumpingGuy				;ENEMY_JUMPINGGUY_ID
		dw		InitItemBazooka				;ITEM_BAZOOKA_ID
		dw		InitBazookaFire				;BAZOOKA_FIRE_ID
		dw		InitBazookaBullet			;BAZOOKA_BULLET_ID
		dw		InitProtaGranadeLaunched	;PROTA_GRANADE_LAUNCHED
		dw		InitGranadeExplosion		;PROTA_GRANADE_EXPLOSION
		dw		InitLandmine				;ENEMY_LANDMINE
		dw		InitGranadeExplosion		;HARMLESS_EXPLOSION
		dw		InitArtilleryGuy			;ENEMY_ARTILLERY_GUY
		dw		InitArtilleryShell			;ENEMY_ARTILLERY_SHELL
		dw		InitGranadeExplosion		;ENEMY_ARTILLERY_SHELL_EXPLOSION
		dw		InitParachutePre			;ENEMY_PARACHUTE_PRE_ID
		dw		InitParachute				;ENEMY_PARACHUTE_ID
		dw		InitParachuteGuy			;ENEMY_PARACHUTE_GUY_ID
		dw		InitBoss1Master				;ENEMY_BOSS_1_MASTER_ID
		dw		InitBoss1Truck				;ENEMY_BOSS_1_TRUCK_ID
		dw		InitBoss2Master				;ENEMY_BOSS_2_MASTER_ID
		dw		InitBoss2Dog				;ENEMY_BOSS_2_DOG_ID
		dw		InitActorDogDying			;ACTOR_DOG_DYING_ID
		dw		InitBoss3Master				;ENEMY_BOSS_3_MASTER_ID
		dw		InitBoss3Gyrocopter			;ENEMY_BOSS_3_GYROCOPTER_ID
		dw		InitBoss4Master				;ENEMY_BOSS_4_MASTER_ID
		dw		InitBoss4Burner				;ENEMY_BOSS_4_BURNER_ID
		dw		InitBoss3FallingShell		;ENEMY_BOSS_3_FALLING_SHELL
		dw		InitBazookaFireBoss4		;ENEMY_BOSS_4_BAZOOKA_FIRE_ID



;Collision shapes
RegularEnemyShape:	;byte offsetY, Y radius, offsetX, X radius
		;db		0,8,0,12
		db		0,14,0,9
BulletEnemyShape:
		;db		0,4,0,2
		db		0,8,0,14 ;0,6,0,6
JumpingGuyEnemyShape:	;byte offsetY, Y radius, offsetX, X radius
		db		0,22,0,4
BazookaFireShape:
		db		0,16,0,16
BazookaBulletShape:
		db		0,16,0,18 ;0,12,0,16 
GranadeExplosionShape:
		db		0,18,0,24	;wide
ArtilleryShellShape:
		db		0,9,0,9	;wide
LandmineShape:
		db		0,20,0,6
DogEnemyShape:
		db		0,14,0,12

;o hacemos dos shapes o a esta le restamos sumamos en funcion de matar ene o ene mata prota

scenes_table:

SPRITE_ID_BASE      equ     0
;	assign SPRITE_ID_BASE	0
SCENE_PLAYER_RIGHT_0		equ		SPRITE_ID_BASE+0
SCENE_PLAYER_RIGHT_1		equ		SPRITE_ID_BASE+1
SCENE_PLAYER_RIGHT_2		equ		SPRITE_ID_BASE+2
SCENE_PLAYER_RIGHT_3		equ		SPRITE_ID_BASE+3
SCENE_PLAYER_LEFT_0			equ		SPRITE_ID_BASE+4
SCENE_PLAYER_LEFT_1			equ		SPRITE_ID_BASE+5
SCENE_PLAYER_LEFT_2			equ		SPRITE_ID_BASE+6
SCENE_PLAYER_LEFT_3			equ		SPRITE_ID_BASE+7
		dw	player_scene_right_0
		dw	player_scene_right_1
        dw  player_scene_right_2
        dw  player_scene_right_3

		dw	player_scene_left_0
		dw	player_scene_left_1
        dw  player_scene_left_2
        dw  player_scene_left_3
SCENE_PLAYER_DUCKING_RIGHT_0				equ		SPRITE_ID_BASE+8 
SCENE_PLAYER_DUCKING_LEFT_0					equ		SPRITE_ID_BASE+9 
		dw	player_ducking_scene_right_0
		dw	player_ducking_scene_left_0
SCENE_PLAYER_SLASH_RIGHT_0			equ		SPRITE_ID_BASE+10
SCENE_PLAYER_SLASH_LEFT_0			equ		SPRITE_ID_BASE+11		
		dw	player_scene_slash_right_0
		dw	player_scene_slash_left_0

SCENE_PLAYER_BAZOOKA_RIGHT_0		equ		SPRITE_ID_BASE+12
SCENE_PLAYER_BAZOOKA_RIGHT_1		equ		SPRITE_ID_BASE+13
SCENE_PLAYER_BAZOOKA_RIGHT_2		equ		SPRITE_ID_BASE+14
SCENE_PLAYER_BAZOOKA_RIGHT_3		equ		SPRITE_ID_BASE+15
SCENE_PLAYER_BAZOOKA_LEFT_0			equ		SPRITE_ID_BASE+16
SCENE_PLAYER_BAZOOKA_LEFT_1			equ		SPRITE_ID_BASE+17
SCENE_PLAYER_BAZOOKA_LEFT_2			equ		SPRITE_ID_BASE+18
SCENE_PLAYER_BAZOOKA_LEFT_3			equ		SPRITE_ID_BASE+19
		dw	player_bazooka_scene_right_0
		dw	player_bazooka_scene_right_1
        dw  player_bazooka_scene_right_2
        dw  player_bazooka_scene_right_3

		dw	player_bazooka_scene_left_0
		dw	player_bazooka_scene_left_1
        dw  player_bazooka_scene_left_2
        dw  player_bazooka_scene_left_3
SCENE_PLAYER_DUCKING_BAZOOKA_RIGHT_0		equ		SPRITE_ID_BASE+20					
SCENE_PLAYER_DUCKING_BAZOOKA_LEFT_0			equ		SPRITE_ID_BASE+21
		dw	player_ducking_bazooka_scene_right_0
		dw	player_ducking_bazooka_scene_left_0
SCENE_ACTOR_DYING_RIGHT_0			equ		SPRITE_ID_BASE+22
SCENE_ACTOR_DYING_LEFT_0			equ		SPRITE_ID_BASE+23
		dw	actor_dying_right_0
		dw	actor_dying_left_0





SCENE_GUY0_RIGHT_0			equ		SPRITE_ID_BASE+24
SCENE_GUY0_RIGHT_1			equ		SPRITE_ID_BASE+25
SCENE_GUY0_RIGHT_2			equ		SPRITE_ID_BASE+26
SCENE_GUY0_RIGHT_3			equ		SPRITE_ID_BASE+27
SCENE_GUY0_LEFT_0			equ		SPRITE_ID_BASE+28
SCENE_GUY0_LEFT_1			equ		SPRITE_ID_BASE+29
SCENE_GUY0_LEFT_2			equ		SPRITE_ID_BASE+30
SCENE_GUY0_LEFT_3			equ		SPRITE_ID_BASE+31
		dw	guy0_scene_right_0
		dw	guy0_scene_right_1
        dw  guy0_scene_right_2
        dw  guy0_scene_right_3

		dw	guy0_scene_left_0
		dw	guy0_scene_left_1
        dw  guy0_scene_left_2
        dw  guy0_scene_left_3



SCENE_GUNGUY_RIGHT_0			equ		SPRITE_ID_BASE+32
SCENE_GUNGUY_RIGHT_1			equ		SPRITE_ID_BASE+33
SCENE_GUNGUY_RIGHT_2			equ		SPRITE_ID_BASE+34
SCENE_GUNGUY_RIGHT_3			equ		SPRITE_ID_BASE+35
SCENE_GUNGUY_LEFT_0				equ		SPRITE_ID_BASE+36
SCENE_GUNGUY_LEFT_1				equ		SPRITE_ID_BASE+37
SCENE_GUNGUY_LEFT_2				equ		SPRITE_ID_BASE+38
SCENE_GUNGUY_LEFT_3				equ		SPRITE_ID_BASE+39
		dw	gunguy_scene_right_0
		dw	gunguy_scene_right_1
        dw  gunguy_scene_right_2
        dw  gunguy_scene_right_3

		dw	gunguy_scene_left_0
		dw	gunguy_scene_left_1
        dw  gunguy_scene_left_2
        dw  gunguy_scene_left_3



SCENE_REGULARGUY_RIGHT_0			equ		SPRITE_ID_BASE+40
SCENE_REGULARGUY_RIGHT_1			equ		SPRITE_ID_BASE+41
SCENE_REGULARGUY_RIGHT_2			equ		SPRITE_ID_BASE+42
SCENE_REGULARGUY_RIGHT_3			equ		SPRITE_ID_BASE+43
SCENE_REGULARGUY_LEFT_0				equ		SPRITE_ID_BASE+44
SCENE_REGULARGUY_LEFT_1				equ		SPRITE_ID_BASE+45
SCENE_REGULARGUY_LEFT_2				equ		SPRITE_ID_BASE+46
SCENE_REGULARGUY_LEFT_3				equ		SPRITE_ID_BASE+47
		dw	regularguy_scene_right_0
		dw	regularguy_scene_right_1
        dw  regularguy_scene_right_2
        dw  regularguy_scene_right_3

		dw	regularguy_scene_left_0
		dw	regularguy_scene_left_1
        dw  regularguy_scene_left_2
        dw  regularguy_scene_left_3





SCENE_JUMPINGGUY_RIGHT_0			equ		SPRITE_ID_BASE+48
SCENE_JUMPINGGUY_RIGHT_1			equ		SPRITE_ID_BASE+49
SCENE_JUMPINGGUY_RIGHT_2			equ		SPRITE_ID_BASE+50
SCENE_JUMPINGGUY_RIGHT_3			equ		SPRITE_ID_BASE+51
SCENE_JUMPINGGUY_LEFT_0				equ		SPRITE_ID_BASE+52
SCENE_JUMPINGGUY_LEFT_1				equ		SPRITE_ID_BASE+53
SCENE_JUMPINGGUY_LEFT_2				equ		SPRITE_ID_BASE+54
SCENE_JUMPINGGUY_LEFT_3				equ		SPRITE_ID_BASE+55
		dw	jumpingguy_scene_right_0
		dw	jumpingguy_scene_right_1
        dw  jumpingguy_scene_right_2
        dw  jumpingguy_scene_right_3

		dw	jumpingguy_scene_left_0
		dw	jumpingguy_scene_left_1
        dw  jumpingguy_scene_left_2
        dw  jumpingguy_scene_left_3



SCENE_BULLET					equ		SPRITE_ID_BASE+56
		dw	bullet_scene_0
SCENE_CANNONBALL				equ		SPRITE_ID_BASE+57
		dw	cannonball_scene_0
SCENE_BAZOOKA_RIGHT				equ		SPRITE_ID_BASE+58
		dw	bazooka_bullet_scene_right_0
SCENE_BAZOOKA_LEFT				equ		SPRITE_ID_BASE+59
		dw	bazooka_bullet_scene_left_0

SCENE_LANDMINE_0				equ		SPRITE_ID_BASE+60
		dw	landmine_scene_0
SCENE_LANDMINE_1				equ		SPRITE_ID_BASE+61
		dw	landmine_scene_1


SCENE_EXPLOSION_0				equ		SPRITE_ID_BASE+62
SCENE_EXPLOSION_1				equ		SPRITE_ID_BASE+63
		dw	explosion_0
		dw	explosion_1


SCENE_ARTILLERY_GUY_0			equ		SPRITE_ID_BASE+64
		dw	artillery_guy_0	

SCENE_PARACHUTE_1				equ		SPRITE_ID_BASE+65
		dw	parachute_1


SCENE_DOG_RIGHT_0				equ		SPRITE_ID_BASE+66
SCENE_DOG_RIGHT_1				equ		SPRITE_ID_BASE+67
SCENE_DOG_LEFT_0				equ		SPRITE_ID_BASE+68
SCENE_DOG_LEFT_1				equ		SPRITE_ID_BASE+69
		dw	dog_scene_right_0
		dw	dog_scene_right_1
		dw	dog_scene_left_0
		dw	dog_scene_left_1


SCENE_HELI_RIGHT_0				equ		SPRITE_ID_BASE+70
SCENE_HELI_RIGHT_1				equ		SPRITE_ID_BASE+71
SCENE_HELI_LEFT_0				equ		SPRITE_ID_BASE+72
SCENE_HELI_LEFT_1				equ		SPRITE_ID_BASE+73
		dw	heli_scene_right_0
		dw	heli_scene_right_1
		dw	heli_scene_left_0
		dw	heli_scene_left_1





SCENE_PLAYER_DUCKING_SLASHING_RIGHT_0		equ		SPRITE_ID_BASE+74
SCENE_PLAYER_DUCKING_SLASHING_LEFT_0		equ		SPRITE_ID_BASE+75
		dw	player_ducking_slashing_scene_right_0
		dw	player_ducking_slashing_scene_left_0

SCENE_PLAYER_STAIRS_0		equ		SPRITE_ID_BASE+76
SCENE_PLAYER_STAIRS_1		equ		SPRITE_ID_BASE+77
		dw	player_stairs_scene_0
		dw	player_stairs_scene_1

SCENE_TRUCK_0					equ		SPRITE_ID_BASE+78
		dw	truck_scene_right_0
SCENE_ITEM_BAZOOKA				equ		SPRITE_ID_BASE+79
		dw	item_bazooka


SCENE_BAZOOKA_FIRE_RIGHT_0					equ		SPRITE_ID_BASE+80
SCENE_BAZOOKA_FIRE_RIGHT_1					equ		SPRITE_ID_BASE+81
SCENE_BAZOOKA_FIRE_LEFT_0					equ		SPRITE_ID_BASE+82
SCENE_BAZOOKA_FIRE_LEFT_1					equ		SPRITE_ID_BASE+83
		dw	bazooka_fire_right_0
		dw	bazooka_fire_right_1
		dw	bazooka_fire_left_0
		dw	bazooka_fire_left_1				



SCENE_BAZOOKA_BULLET_RIGHT_0				equ		SPRITE_ID_BASE+84
SCENE_BAZOOKA_BULLET_LEFT_0					equ		SPRITE_ID_BASE+85
		dw	bazooka_bullet_right_0
		dw	bazooka_bullet_left_0

SCENE_MINE_0				equ		SPRITE_ID_BASE+86
SCENE_MINE_1				equ		SPRITE_ID_BASE+87
		dw	mine_0
		dw	mine_1	

SCENE_ARTILLERY_BULLET_0	equ		SPRITE_ID_BASE+88
		dw	artillery_bullet_0

SCENE_GRANADE_0				equ		SPRITE_ID_BASE+89
		dw	granade_0

SCENE_PARACHUTE_0				equ		SPRITE_ID_BASE+90
		dw	parachute_0


SCENE_BOSS1_TUCK			equ		SPRITE_ID_BASE+91
		dw	boss1_truck

SCENE_ACTOR_DOG_DYING_RIGHT_0		equ			SPRITE_ID_BASE+92
SCENE_ACTOR_DOG_DYING_LEFT_0		equ			SPRITE_ID_BASE+93
		dw	dog_dying_right
		dw	dog_dying_left


SCENE_BOSS4_DUCKING_RIGHT			equ			SPRITE_ID_BASE+94
SCENE_BOSS4_DUCKING_LEFT			equ			SPRITE_ID_BASE+95
		dw	boss4_ducking_right
		dw	boss4_ducking_left

SCENE_BOSS4_WALKING_RIGHT_0			equ			SPRITE_ID_BASE+96
SCENE_BOSS4_WALKING_RIGHT_1			equ			SPRITE_ID_BASE+97
SCENE_BOSS4_WALKING_RIGHT_2			equ			SPRITE_ID_BASE+98
SCENE_BOSS4_WALKING_RIGHT_3			equ			SPRITE_ID_BASE+99
		dw	boss4_right_0
		dw	boss4_right_1
		dw	boss4_right_2
		dw	boss4_right_3

SCENE_BOSS4_WALKING_LEFT_0			equ			SPRITE_ID_BASE+100
SCENE_BOSS4_WALKING_LEFT_1			equ			SPRITE_ID_BASE+101
SCENE_BOSS4_WALKING_LEFT_2			equ			SPRITE_ID_BASE+102
SCENE_BOSS4_WALKING_LEFT_3			equ			SPRITE_ID_BASE+103
		dw	boss4_left_0
		dw	boss4_left_1
		dw	boss4_left_2
		dw	boss4_left_3









player_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 0*16,ISO_SPRITES_Y_BASE_0 + 0
	dw 16,24
player_scene_right_1:
	dw ISO_SPRITES_X_BASE_0 + 1*16,ISO_SPRITES_Y_BASE_0 + 0
	dw 16,24
player_scene_right_2:
	dw ISO_SPRITES_X_BASE_0 + 2*16,ISO_SPRITES_Y_BASE_0 + 0
	dw 16,24
player_scene_right_3:
	dw ISO_SPRITES_X_BASE_0 + 3*16,ISO_SPRITES_Y_BASE_0 + 0
	dw 16,24

player_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 4*16,ISO_SPRITES_Y_BASE_0 + 0
	dw 16,24
player_scene_left_1:
	dw ISO_SPRITES_X_BASE_0 + 5*16,ISO_SPRITES_Y_BASE_0 + 0
	dw 16,24
player_scene_left_2:
	dw ISO_SPRITES_X_BASE_0 + 6*16,ISO_SPRITES_Y_BASE_0 + 0
	dw 16,24
player_scene_left_3:
	dw ISO_SPRITES_X_BASE_0 + 7*16,ISO_SPRITES_Y_BASE_0 + 0
	dw 16,24



player_scene_slash_right_0:
	dw ISO_SPRITES_X_BASE_0 + 0*16,ISO_SPRITES_Y_BASE_0 + 168
	dw 32,24
player_scene_slash_left_0:
	dw ISO_SPRITES_X_BASE_0 + 32,ISO_SPRITES_Y_BASE_0 + 168
	dw 32,24


actor_dying_right_0:
	dw ISO_SPRITES_X_BASE_0 + 10*16,ISO_SPRITES_Y_BASE_0 + 0
	dw 16,24
actor_dying_left_0:
	dw ISO_SPRITES_X_BASE_0 + 11*16,ISO_SPRITES_Y_BASE_0 + 0
	dw 16,24

guy0_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 0*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
guy0_scene_right_1:
	dw ISO_SPRITES_X_BASE_0 + 1*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
guy0_scene_right_2:
	dw ISO_SPRITES_X_BASE_0 + 2*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
guy0_scene_right_3:
	dw ISO_SPRITES_X_BASE_0 + 3*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24

guy0_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 4*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
guy0_scene_left_1:
	dw ISO_SPRITES_X_BASE_0 + 5*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
guy0_scene_left_2:
	dw ISO_SPRITES_X_BASE_0 + 6*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
guy0_scene_left_3:
	dw ISO_SPRITES_X_BASE_0 + 7*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24




gunguy_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 0*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
gunguy_scene_right_1:
	dw ISO_SPRITES_X_BASE_0 + 1*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
gunguy_scene_right_2:
	dw ISO_SPRITES_X_BASE_0 + 2*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
gunguy_scene_right_3:
	dw ISO_SPRITES_X_BASE_0 + 3*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24

gunguy_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 4*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
gunguy_scene_left_1:
	dw ISO_SPRITES_X_BASE_0 + 5*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
gunguy_scene_left_2:
	dw ISO_SPRITES_X_BASE_0 + 6*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
gunguy_scene_left_3:
	dw ISO_SPRITES_X_BASE_0 + 7*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24


regularguy_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 8*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
regularguy_scene_right_1:
	dw ISO_SPRITES_X_BASE_0 + 9*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
regularguy_scene_right_2:
	dw ISO_SPRITES_X_BASE_0 + 10*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
regularguy_scene_right_3:
	dw ISO_SPRITES_X_BASE_0 + 11*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24

regularguy_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 12*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
regularguy_scene_left_1:
	dw ISO_SPRITES_X_BASE_0 + 13*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
regularguy_scene_left_2:
	dw ISO_SPRITES_X_BASE_0 + 14*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24
regularguy_scene_left_3:
	dw ISO_SPRITES_X_BASE_0 + 15*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 16,24






jumpingguy_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 8*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
jumpingguy_scene_right_1:
	dw ISO_SPRITES_X_BASE_0 + 9*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
jumpingguy_scene_right_2:
	dw ISO_SPRITES_X_BASE_0 + 10*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
jumpingguy_scene_right_3:
	dw ISO_SPRITES_X_BASE_0 + 11*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24

jumpingguy_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 12*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
jumpingguy_scene_left_1:
	dw ISO_SPRITES_X_BASE_0 + 13*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
jumpingguy_scene_left_2:
	dw ISO_SPRITES_X_BASE_0 + 14*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24
jumpingguy_scene_left_3:
	dw ISO_SPRITES_X_BASE_0 + 15*16,ISO_SPRITES_Y_BASE_0 + 2*24
	dw 16,24





bullet_scene_0:
	dw ISO_SPRITES_X_BASE_0 + 12*16,ISO_SPRITES_Y_BASE_0 + 0*24
	dw 8,3	;quite tiny


cannonball_scene_0:
	dw ISO_SPRITES_X_BASE_0 + 12*16+8,ISO_SPRITES_Y_BASE_0 + 0*24
	dw 8,8	

bazooka_bullet_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 15*16,ISO_SPRITES_Y_BASE_0 + 0*24
	dw 16,8	
bazooka_bullet_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 12*16,ISO_SPRITES_Y_BASE_0 + 0*24 + 8
	dw 16,8	

landmine_scene_0:
	dw ISO_SPRITES_X_BASE_0 + 15*16,ISO_SPRITES_Y_BASE_0 + 0*24 + 8
	dw 8,8	
landmine_scene_1:
	dw ISO_SPRITES_X_BASE_0 + 15*16,ISO_SPRITES_Y_BASE_0 + 0*24 + 8
	dw 8,8	

heli_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 160,ISO_SPRITES_Y_BASE_0 + 96
	dw 64,24
heli_scene_right_1:
	dw ISO_SPRITES_X_BASE_0 + 160,ISO_SPRITES_Y_BASE_0 + 120
	dw 64,24
heli_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 96,ISO_SPRITES_Y_BASE_0 + 96
	dw 64,24
heli_scene_left_1:
	dw ISO_SPRITES_X_BASE_0 + 96,ISO_SPRITES_Y_BASE_0 + 120
	dw 64,24

player_bazooka_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 6*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24
player_bazooka_scene_right_1:
	dw ISO_SPRITES_X_BASE_0 + 7*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24
player_bazooka_scene_right_2:
	dw ISO_SPRITES_X_BASE_0 + 8*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24
player_bazooka_scene_right_3:
	dw ISO_SPRITES_X_BASE_0 + 9*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24
player_bazooka_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 10*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24
player_bazooka_scene_left_1:
	dw ISO_SPRITES_X_BASE_0 + 11*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24
player_bazooka_scene_left_2:
	dw ISO_SPRITES_X_BASE_0 + 12*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24
player_bazooka_scene_left_3:
	dw ISO_SPRITES_X_BASE_0 + 13*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24

player_ducking_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 1*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24
player_ducking_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 3*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24

player_ducking_slashing_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 64,ISO_SPRITES_Y_BASE_0 + 168
	dw 32,24
player_ducking_slashing_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 96,ISO_SPRITES_Y_BASE_0 + 168
	dw 32,24

player_ducking_bazooka_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 14*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24
player_ducking_bazooka_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 15*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24


player_stairs_scene_0:
	dw ISO_SPRITES_X_BASE_0 + 4*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24
player_stairs_scene_1:
	dw ISO_SPRITES_X_BASE_0 + 5*16,ISO_SPRITES_Y_BASE_0 + 3*24
	dw 16,24

truck_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 4*16,ISO_SPRITES_Y_BASE_0 + 1*24
	dw 64,64


item_bazooka:
	dw ISO_SPRITES_X_BASE_0 + 72,ISO_SPRITES_Y_BASE_0 + 96
	dw 16,16


bazooka_fire_right_0:
	dw ISO_SPRITES_X_BASE_0 + 208,ISO_SPRITES_Y_BASE_0 + 0
	dw 32,8
bazooka_fire_right_1:
	dw ISO_SPRITES_X_BASE_0 + 208,ISO_SPRITES_Y_BASE_0 + 8
	dw 32,8
bazooka_fire_left_0:
	dw ISO_SPRITES_X_BASE_0 + 192,ISO_SPRITES_Y_BASE_0 + 16
	dw 32,8
bazooka_fire_left_1:
	dw ISO_SPRITES_X_BASE_0 + 224,ISO_SPRITES_Y_BASE_0 + 16
	dw 32,8


bazooka_bullet_right_0:
	dw ISO_SPRITES_X_BASE_0 + 240,ISO_SPRITES_Y_BASE_0 + 0
	dw 16,8
bazooka_bullet_left_0:
	dw ISO_SPRITES_X_BASE_0 + 192,ISO_SPRITES_Y_BASE_0 + 8
	dw 16,8

mine_0:
	dw ISO_SPRITES_X_BASE_0 + 240,ISO_SPRITES_Y_BASE_0 + 13
	dw 8,3
mine_1:	
	dw ISO_SPRITES_X_BASE_0 + 248,ISO_SPRITES_Y_BASE_0 + 13
	dw 8,3

artillery_bullet_0:
	dw ISO_SPRITES_X_BASE_0 + 200,ISO_SPRITES_Y_BASE_0 + 0
	dw 8,8

artillery_guy_0:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 128
	dw 16,24

parachute_0:
	dw ISO_SPRITES_X_BASE_0 + 224,ISO_SPRITES_Y_BASE_0 + 136
	dw 8*4,8*2

parachute_1:
	dw ISO_SPRITES_X_BASE_0 + 224,ISO_SPRITES_Y_BASE_0 + 128
	dw 8*4,8*3

granade_0:
	dw ISO_SPRITES_X_BASE_0 + 224,ISO_SPRITES_Y_BASE_0 + 96
	dw 8,16

explosion_0:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 96
	dw 16,16
explosion_1:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 112
	dw 16,16

boss1_truck:
	dw ISO_SPRITES_X_BASE_0 + 16,ISO_SPRITES_Y_BASE_0 + 96
	dw 56,32
	
dog_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 232,ISO_SPRITES_Y_BASE_0 + 96
	dw 24,16
dog_scene_right_1:
	dw ISO_SPRITES_X_BASE_0 + 232,ISO_SPRITES_Y_BASE_0 + 112
	dw 24,16
dog_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 16,ISO_SPRITES_Y_BASE_0 + 128
	dw 24,16
dog_scene_left_1:
	dw ISO_SPRITES_X_BASE_0 + 40,ISO_SPRITES_Y_BASE_0 + 128
	dw 24,16

dog_dying_right:
	dw ISO_SPRITES_X_BASE_0 + 72,ISO_SPRITES_Y_BASE_0 + 112
	dw 24,16
dog_dying_left:
	dw ISO_SPRITES_X_BASE_0 + 72,ISO_SPRITES_Y_BASE_0 + 128
	dw 24,16

boss4_right_0:
	dw ISO_SPRITES_X_BASE_0 + 16,ISO_SPRITES_Y_BASE_0 + 144
	dw 16,24
boss4_right_1:
	dw ISO_SPRITES_X_BASE_0 + 32,ISO_SPRITES_Y_BASE_0 + 144
	dw 16,24
boss4_right_2:
	dw ISO_SPRITES_X_BASE_0 + 48,ISO_SPRITES_Y_BASE_0 + 144
	dw 16,24
boss4_right_3:
	dw ISO_SPRITES_X_BASE_0 + 64,ISO_SPRITES_Y_BASE_0 + 144
	dw 16,24

boss4_left_0:
	dw ISO_SPRITES_X_BASE_0 + 80,ISO_SPRITES_Y_BASE_0 + 144
	dw 16,24
boss4_left_1:
	dw ISO_SPRITES_X_BASE_0 + 96,ISO_SPRITES_Y_BASE_0 + 144
	dw 16,24
boss4_left_2:
	dw ISO_SPRITES_X_BASE_0 + 112,ISO_SPRITES_Y_BASE_0 + 144
	dw 16,24
boss4_left_3:
	dw ISO_SPRITES_X_BASE_0 + 128,ISO_SPRITES_Y_BASE_0 + 144
	dw 16,24

boss4_ducking_right:
	dw ISO_SPRITES_X_BASE_0 + 144,ISO_SPRITES_Y_BASE_0 + 144
	dw 16,24
boss4_ducking_left:
	dw ISO_SPRITES_X_BASE_0 + 160,ISO_SPRITES_Y_BASE_0 + 144
	dw 16,24
