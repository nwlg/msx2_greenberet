


InitArtilleryShell:

                ;SFX
		ld              a,SFX_GRANADE
		call	        play_sfx_number

			call	SetActorLevel

            ld      (ix+ACTOR.Status), STATE_ITEM_BAZOOKA_JUMPING
            ld		(ix+ACTOR.Counter), PROTAGRANADELAUNCHED_JUMP_MAX_STEP_COUNTER

            ld		de,-PROTAGRANADELAUNCHED_JUMP_INITAL_IMPULSE
            call	SetActorSpeedY

            ;always same direction, left

            ld		de,-SCROLL_SPEED-EXTRA_SPEED_ENEMY_ACTOR - #0600
            jp  	SetActorSpeedX	




LogicArtilleryShell:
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

            ld      c,ENEMY_ARTILLERY_SHELL_EXPLOSION
        	ld		e,(ix+ACTOR.XWorld+0)
            ld		d,(ix+ACTOR.XWorld+1)            
            ld		a,(ix+ACTOR.Y)
            add     8
            ld      h,a
            call   	AddEnemy

            jr.     DismissActor

.falling:
            call    CheckActorStepOnFloor
            ret     nc
        ;stop falling
            ld      (ix+ACTOR.Status), STATE_ITEM_BAZOOKA_WAITING
            ld		de,#00
            call	SetActorSpeedY
            jp     	SetActorLevel
