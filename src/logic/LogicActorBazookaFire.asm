


InitBazookaFire:
			call	SetActorLevel

            ld      a,1
            ld      [bazooka_bullet_in_action],a

            ld      a,(prota+ACTOR.Direction)
            ld      (ix+ACTOR.Direction), a

			call	jumpIndex
			dw		.init_right
			dw		.init_left
.init_right:					
            ;ld      (ix+ACTOR.SpriteId), SCENE_BAZOOKA_FIRE_RIGHT_0    ;by default already
            ld		de,SCROLL_SPEED+EXTRA_SPEED_ENEMY_ACTOR + #0400            
            jp  	SetActorSpeedX										
.init_left:
            ld      (ix+ACTOR.SpriteId), SCENE_BAZOOKA_FIRE_LEFT_0
            ld		de,-SCROLL_SPEED-EXTRA_SPEED_ENEMY_ACTOR - #0400
            jp  	SetActorSpeedX	

LogicBazookaFire:
            ret