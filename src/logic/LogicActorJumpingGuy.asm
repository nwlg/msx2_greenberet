STATE_JUMPINGGUY_WALKING			equ		0
STATE_JUMPINGGUY_JUMPING			equ		1
STATE_JUMPINGGUY_FALLINGDOWN		equ		2


JUMPINGGUY_RADIO_TO_JUMP			equ		32
JUMPINGGUY_JUMP_MAX_STEP_COUNTER			equ		16

JUMPINGGUY_JUMP_INITAL_IMPULSE		equ		#0400
JUMPINGGUY_JUMP_STEP				equ		(JUMPINGGUY_JUMP_INITAL_IMPULSE/JUMPINGGUY_JUMP_MAX_STEP_COUNTER)*2

InitJumpingGuy:
			
			ld		a,[ix+ACTOR.Parameter]
			ld		[ix+ACTOR.Direction],a
.common:
			push	af
			call	SetActorLevel
			ld		(ix+ACTOR.Status),STATE_JUMPINGGUY_WALKING
			pop		af
			call	jumpIndex
			dw		.init_right
			dw		.init_left

.init_right:					
					ld		de,SCROLL_SPEED+EXTRA_SPEED_ENEMY_ACTOR
					call	SetActorSpeedX										
					ld		(ix+ACTOR.SpriteId),SCENE_JUMPINGGUY_RIGHT_0
					ret	


.init_left:
					ld		de,-SCROLL_SPEED-EXTRA_SPEED_ENEMY_ACTOR
					call	SetActorSpeedX
					ld		(ix+ACTOR.SpriteId),SCENE_JUMPINGGUY_LEFT_0
					ret



LogicJumpingGuy:
        ld              a,(ix+ACTOR.Status)
        ;cp              STATE_JUMPINGGUY_WALKING
        or				a
		jr              nz,1f
        call            CheckActorStepOnFloor
        jr.             nc,.setfallingstate

1:
					ld		a,(ix+ACTOR.Status)
					call	jumpIndex
					dw		.walk
					dw		.jumping
					dw 		.falling

.walk:	
;actually we check if they are in the same level
					ld		a,(prota+ACTOR.YLevel)
					cp		(ix+ACTOR.YLevel)
					jr.		nz,.carryon
					/*
					;//now check Y radious if it's close enough
					ld		a,(prota+ACTOR.Y)
					sub		(ix+ACTOR.Y)
					jr		nc,1f
					neg		;if negative, let's make it positive
1:
					cp		JUMPINGGUY_RADIO_TO_JUMP
					jr.		nc,.carryon
					*/


			;first check if facing prota & if really close to start jumping
					ld		hl,(prota+ACTOR.XWorld)
					ld		c,(ix+ACTOR.XWorld+0)
					ld		b,(ix+ACTOR.XWorld+1)
					or		a		;remove carry
					sbc 	hl,bc					 
					jr      nc,1f
					;hl is negative... to positive!
					//https://www.smspower.org/Development/Z80ProgrammingTechniques#x16bitNeg
					xor a
					sub l
					ld l,a
					sbc a,a
					sub h
					ld h,a		;it's now positive
1:					
					or		a
					ld		bc,JUMPINGGUY_RADIO_TO_JUMP
					sbc		hl,bc		;so C if inside radio 
					jr.		nc,.carryon
					;now let's see if it's facing prota
					;ix set
					ld		iy,prota
					call	ActorOppositeActor
					bit		0,a
					jr		z,.carryon
					;about to start their jumping
					;JUMP!!!!
					ld		(ix+ACTOR.Status), STATE_JUMPINGGUY_JUMPING
					ld		(ix+ACTOR.Counter), JUMPINGGUY_JUMP_MAX_STEP_COUNTER
					;save Y
;					ld		a,(ix+ACTOR.Y)
;					ld		(ix+ACTOR.foo),a
					ld		de,-JUMPINGGUY_JUMP_INITAL_IMPULSE
					jp		SetActorSpeedY


.carryon:
					ld		a,[ix+ACTOR.Direction]
					or		a
					jr		z,.right
;.left:						
					ld		de,-9
					call	CheckActorStepOnTokenEnd
					ret		nz
					ld		[ix+ACTOR.Direction],RIGHT_DIRECTION
					jr. 	InitJumpingGuy.init_right
.right:
					ld		de,8
					call	CheckActorStepOnTokenEnd
					ret		nz
					ld		[ix+ACTOR.Direction],LEFT_DIRECTION
					jr. 	InitJumpingGuy.init_left  

.jumping:
					ld		de,JUMPINGGUY_JUMP_STEP
					call	AddActorSpeedY
					dec		(ix+ACTOR.Counter)
					ret		nz
					;stop jumping
					ld		a,(ix+ACTOR.YLevel)
					ld		(ix+ACTOR.Y),a					
					ld		de,#00
					call	SetActorSpeedY
					ld		a,[ix+ACTOR.Direction]
					jp		InitJumpingGuy.common


.setfallingstate:
        ld              (ix+ACTOR.Status),STATE_JUMPINGGUY_FALLINGDOWN
.setfallingstate.common:
		;speedX is increased as prota (once on floor, speed it's restored)
		ld		a,[ix+ACTOR.Direction]
		or		a
		jr.		nz,1f
		ld		de,#0100
		jr		2f
1:
		ld		de,-#0100
2:
		call	SetActorSpeedX

        ld              de,ACTOR_FALLING_SPEED
        jp              SetActorSpeedY					

.falling:
        call            CheckActorStepOnFloor
        ret             nc
        ;stop falling
                ld		de,#00
                call	SetActorSpeedY
                ld		a,[ix+ACTOR.Direction]
                jp		InitJumpingGuy.common                
