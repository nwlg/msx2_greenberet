;reuse STATE_ITEM_BAZOOKA_* statuses


PROTAGRANADELAUNCHED_JUMP_MAX_STEP_COUNTER			equ		8

PROTAGRANADELAUNCHED_JUMP_INITAL_IMPULSE		    equ		#1000
PROTAGRANADELAUNCHED_JUMP_STEP				        equ		(PROTAGRANADELAUNCHED_JUMP_INITAL_IMPULSE/PROTAGRANADELAUNCHED_JUMP_MAX_STEP_COUNTER)*2



InitProtaGranadeLaunched:

                ;SFX
		ld              a,SFX_GRANADE
		call	        play_sfx_number

            ld      a,1
            ld      [bazooka_bullet_in_action],a

			call	SetActorLevel

            ld      (ix+ACTOR.Status), STATE_ITEM_BAZOOKA_JUMPING
            ld		(ix+ACTOR.Counter), PROTAGRANADELAUNCHED_JUMP_MAX_STEP_COUNTER

            ld		de,-PROTAGRANADELAUNCHED_JUMP_INITAL_IMPULSE
            call	SetActorSpeedY

            ld      a,(prota+ACTOR.Direction)
            ld      (ix+ACTOR.Direction), a
            ;TODO: optimazo speeds below
			call	jumpIndex
			dw		.init_right
			dw		.init_left
.init_right:					
            ld		de,SCROLL_SPEED+EXTRA_SPEED_ENEMY_ACTOR + #0600
            jp  	SetActorSpeedX										
.init_left:
            ld		de,-SCROLL_SPEED-EXTRA_SPEED_ENEMY_ACTOR - #0600
            jp  	SetActorSpeedX										



LogicProtaGranadeLaunched:
            ld      a,(ix+ACTOR.Status)
			call	jumpIndex
			dw		.jumping
			dw		.waiting
            dw      .falling


.jumping:
            ld		de,PROTAGRANADELAUNCHED_JUMP_STEP
            call	AddActorSpeedY
            dec		(ix+ACTOR.Counter)
            ret		nz
            ;stop jumping
            ld      (ix+ACTOR.Status), STATE_ITEM_BAZOOKA_WAITING
            ld		a,(ix+ACTOR.YLevel)
            ld		(ix+ACTOR.Y),a					
            ld		de,#00
            ld      hl,#00
            call 	SetActorSpeed       ;don't move!

            call    CheckActorStepOnFloor
            ret     c
            ;start falling
            ld      (ix+ACTOR.Status), STATE_ITEM_BAZOOKA_FALLING
            ld      de,ACTOR_FALLING_SPEED*2
            jp      SetActorSpeedY	        

.waiting:
            ;xor     a
            ;ld      [bazooka_bullet_in_action],a
            ;don't do this, it will be done when explosion is over
            ld      c,PROTA_GRANADE_EXPLOSION
        	ld		e,(ix+ACTOR.XWorld+0)
            ld		d,(ix+ACTOR.XWorld+1)
            ld		a,(ix+ACTOR.Y)
            add     8
            ld      h,a
            ld      iy,bazookaBullet
            call   	AddFixedActor 

            jr.     DismissActor

.falling:
            call    CheckActorStepOnFloor
            ret     nc
        ;stop falling
            ld      (ix+ACTOR.Status), STATE_ITEM_BAZOOKA_WAITING
            ld		de,#00
            call	SetActorSpeedY
            jp     	SetActorLevel

