


InitBazookaFireBoss4:
            ld      a,(ix+ACTOR.Parameter)
            jr.     InitBazookaFire.common



InitBazookaFire:
			call	SetActorLevel

            ld      a,(prota+ACTOR.Direction)
.common:            
            ld      (ix+ACTOR.Direction), a
            ex      af,af'            
		ld              a,SFX_FLAME
		call	        play_sfx_number	
            ex      af,af'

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