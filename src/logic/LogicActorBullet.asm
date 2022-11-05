BULLET_SPEED            equ              #0800

InitBullet:

                ;SFX
		ld              a,SFX_GUN
		call	        play_sfx_number

			ld		a,[ix+ACTOR.Parameter]
			ld		[ix+ACTOR.Direction],a
			call	jumpIndex
			dw		.init_right
			dw		.init_left

.init_right:					
            ld		de,BULLET_SPEED
            jp  	SetActorSpeedX										


.init_left:
            ld		de,-BULLET_SPEED
            jp	    SetActorSpeedX

LogicBullet:
            ret
