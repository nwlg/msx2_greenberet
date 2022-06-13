STATE_GUY0_WALKING			equ		0
STATE_GUY0_FALLINGDOWN		equ		1


InitGuy0:
			ld		a,[ix+ACTOR.Parameter]
			ld		[ix+ACTOR.Direction],a
.common:			
			push	af
			call	SetActorLevel
			ld		(ix+ACTOR.Status),STATE_GUY0_WALKING
			pop		af
			call	jumpIndex
			dw		.init_right
			dw		.init_left

.init_right:					
					ld		de,SCROLL_SPEED+EXTRA_SPEED_ENEMY_ACTOR
					call	SetActorSpeedX										
					ld		(ix+ACTOR.SpriteId),SCENE_GUY0_RIGHT_0
					ret	


.init_left:
					ld		de,-SCROLL_SPEED-EXTRA_SPEED_ENEMY_ACTOR
					call	SetActorSpeedX
					ld		(ix+ACTOR.SpriteId),SCENE_GUY0_LEFT_0
					ret


LogicGuy0:
        ld              a,(ix+ACTOR.Status)
        ;cp              STATE_GUY0_WALKING
        or				a
		jr              nz,1f
        call            CheckActorStepOnFloor
        jr.             nc,.setfallingstate

1:
					ld		a,(ix+ACTOR.Status)
					call	jumpIndex
					dw		.walk
					dw 		.falling


.walk:
					ld		a,[ix+ACTOR.Direction]
					or		a
					jr		z,.right
;.left:						
					ld		de,-9
					call	CheckActorStepOnTokenEnd
					ret		nz
					ld		[ix+ACTOR.Direction],RIGHT_DIRECTION
					jr. 	InitGuy0.init_right
.right:
					ld		de,8
					call	CheckActorStepOnTokenEnd
					ret		nz
					ld		[ix+ACTOR.Direction],LEFT_DIRECTION
					jr. 	InitGuy0.init_left
					




.setfallingstate:
        ld              (ix+ACTOR.Status),STATE_GUY0_FALLINGDOWN
		jp				LogicJumpingGuy.setfallingstate.common			

.falling:
        call            CheckActorStepOnFloor
        ret             nc
        ;stop falling
                ld		de,#00
                call	SetActorSpeedY
                ld		a,[ix+ACTOR.Direction]
                jp		InitGuy0.common 

