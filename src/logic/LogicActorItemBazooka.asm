
STATE_ITEM_BAZOOKA_JUMPING      equ     0
STATE_ITEM_BAZOOKA_WAITING      equ     1
STATE_ITEM_BAZOOKA_FALLING      equ     2




InitItemBazooka:
			call	SetActorLevel


            ld      a,[bazooka_type]
            cp      2                   ;granade
            jr      nz,1f
            ld      (ix+ACTOR.SpriteId), SCENE_GRANADE_0

1:
            ld      (ix+ACTOR.Status), STATE_ITEM_BAZOOKA_JUMPING
            ld		(ix+ACTOR.Counter), JUMPINGGUY_JUMP_MAX_STEP_COUNTER

            ld		de,-JUMPINGGUY_JUMP_INITAL_IMPULSE
            call	SetActorSpeedY

            ld      a,(prota+ACTOR.Direction)
            ld      (ix+ACTOR.Direction), a
            ;TODO: optimazo speeds below
			call	jumpIndex
			dw		.init_right
			dw		.init_left
.init_right:					
;            ld      a,[bazooka_type]
;            cp      2  
;            jr      nz,1f
;            ld		de,SCROLL_SPEED+EXTRA_SPEED_ENEMY_ACTOR+#0100
;            jr      2f
;1:
            ld		de,SCROLL_SPEED+EXTRA_SPEED_ENEMY_ACTOR
;2:            
            jp  	SetActorSpeedX										
.init_left:
;            ld      a,[bazooka_type]
;            cp      2  
;            jr      nz,1f
;            ld		de,-SCROLL_SPEED-EXTRA_SPEED_ENEMY_ACTOR-#0100
;            jr      2f
;1:
            ld		de,-SCROLL_SPEED-EXTRA_SPEED_ENEMY_ACTOR
;2:            
            jp  	SetActorSpeedX										



LogicItemBazooka:
            ld      a,(ix+ACTOR.Status)
			call	jumpIndex
			dw		.jumping
			dw		.waiting
            dw      .falling


.jumping:
            ld		de,JUMPINGGUY_JUMP_STEP
            call	AddActorSpeedY
            dec		(ix+ACTOR.Counter)
            ret		nz
            ;stop jumping
            set     6,(ix+ACTOR.ControlFlags)           ;making item collidable 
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
            ld      de,ACTOR_FALLING_SPEED
            jp      SetActorSpeedY	        

.waiting:
            ret

.falling:
            call    CheckActorStepOnFloor
            ret     nc
        ;stop falling
            ld      (ix+ACTOR.Status), STATE_ITEM_BAZOOKA_WAITING
            ld		de,#00
            call	SetActorSpeedY
            jp     	SetActorLevel
