GUNGUY_WALKING_CYCLE_0_MAX_COUNTER		equ	10
GUNGUY_WALKING_CYCLE_1_MAX_COUNTER		equ	20

GUNGUY_WAIT_TIME						equ	5

GUNGUY_STATUS_WALKING					equ	0
GUNGUY_STATUS_WAITING_0					equ	1
GUNGUY_STATUS_WAITING_1					equ	2
GUNGUY_STATUS_FALLINGDOWN				equ	3




InitGunGuy:						
			ld		a,[ix+ACTOR.Parameter]
			ld		[ix+ACTOR.Direction],a
.common:
			push	af
			call	GunGuyAssignWalkingCycle
			call	SetActorLevel
			ld		(ix+ACTOR.Status),GUNGUY_STATUS_WALKING
			pop		af				
			call	jumpIndex
			dw		.init_right
			dw		.init_left
.init_right:					
            ld		de,SCROLL_SPEED+EXTRA_SPEED_ENEMY_ACTOR
            call	SetActorSpeedX										
            ld		(ix+ACTOR.SpriteId),SCENE_GUNGUY_RIGHT_0
            ret	


.init_left:
            ld		de,-SCROLL_SPEED-EXTRA_SPEED_ENEMY_ACTOR
            call	SetActorSpeedX
            ld		(ix+ACTOR.SpriteId),SCENE_GUNGUY_LEFT_0
            ret


;TODO: common code with guy0
LogicGunGuy:
        ld              a,(ix+ACTOR.Status)
        cp              GUNGUY_STATUS_FALLINGDOWN
		jr.             z,1f
        call            CheckActorStepOnFloor
        jr.             nc,.setfallingstate
1:
					ld		a,(ix+ACTOR.Status)
					call	jumpIndex
					dw		.walk
					dw		.wait0
					dw		.wait1
					dw		.falling
.walk:
					call    .commonwalking
					
					dec		(ix+ACTOR.Counter)
					ret     nz
					
;shall I shoot?
;first, we check if they are in the same level
					ld		a,(prota+ACTOR.YLevel)
					cp		(ix+ACTOR.YLevel)
					jr.		nz,GunGuyAssignWalkingCycle
					;if we are here ... prota and gunguy are in the same level
					;continue checking if gungy is facing prota
					;ix already set					
					ld		iy,prota
					call	ActorOppositeActor
					bit		0,a		;0 keep walking, !0 get ready to shoot 
					jp  	z,GunGuyAssignWalkingCycle				

					ld		(ix+ACTOR.Status),GUNGUY_STATUS_WAITING_0
					ld		(ix+ACTOR.Counter),GUNGUY_WAIT_TIME
					ld		(ix+ACTOR.Moving),0
					ret

.wait0:
					dec		(ix+ACTOR.Counter)
					ret     nz

					ld		(ix+ACTOR.Status),GUNGUY_STATUS_WAITING_1
					ld		(ix+ACTOR.Counter),GUNGUY_WAIT_TIME
					;shoot
;C -  Actor ID
;B -  Parameter
;DE - WorldX
;H  - Y
					ld		c,ENEMY_BULLET_ID
					ld		b,[ix+ACTOR.Direction]
					ld		e,[ix+ACTOR.XWorld+0]
					ld		d,[ix+ACTOR.XWorld+1]
					ld		a,[ix+ACTOR.Y]
					;add		4								;Bullet position!!
					ld		h,a
					jp		AddEnemy
							
	
.wait1:		
					dec		(ix+ACTOR.Counter)
					ret     nz
					
					call	GunGuyAssignWalkingCycle
					ld		(ix+ACTOR.Status),GUNGUY_STATUS_WALKING
					ld		(ix+ACTOR.Moving),1					
.commonwalking:
					ld		a,[ix+ACTOR.Direction]
					or		a
					jr		z,.right
;.left:						
					ld		de,-9
					call	CheckActorStepOnTokenEnd
					ret		nz
					ld		[ix+ACTOR.Direction],RIGHT_DIRECTION
					jr. 	InitGunGuy.init_right
.right:
					ld		de,8
					call	CheckActorStepOnTokenEnd
					ret		nz
					ld		[ix+ACTOR.Direction],LEFT_DIRECTION
					jr. 	InitGunGuy.init_left

.setfallingstate:
        ld              (ix+ACTOR.Status),GUNGUY_STATUS_FALLINGDOWN
		jp				LogicJumpingGuy.setfallingstate.common			

.falling:
        call            CheckActorStepOnFloor
        ret             nc
        ;stop falling
                ld		de,#00
                call	SetActorSpeedY
                ld		a,[ix+ACTOR.Direction]
                jp		InitGunGuy.common 



GunGuyAssignWalkingCycle:
				ld		hl,ticks
				bit		0,(hl)
				jr		z,1f
				ld		(ix+ACTOR.Counter),GUNGUY_WALKING_CYCLE_1_MAX_COUNTER
				ret
1:
				ld		(ix+ACTOR.Counter),GUNGUY_WALKING_CYCLE_0_MAX_COUNTER				
				ret




