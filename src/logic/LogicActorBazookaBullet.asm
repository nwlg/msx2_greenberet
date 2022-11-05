
InitBazookaBullet:

                ;SFX
		ld              a,SFX_ROCKET
		call	        play_sfx_number

			ld		a,[prota+ACTOR.Direction]
			call	jumpIndex
			dw		.init_right
			dw		.init_left

.init_right:					
            ;ld      (ix+ACTOR.SpriteId), SCENE_BAZOOKA_BULLET_RIGHT_0    ;by default already
            ld		de,SCROLL_SPEED+EXTRA_SPEED_ENEMY_ACTOR + #0400            
            jp  	SetActorSpeedX										
.init_left:
            ld      (ix+ACTOR.SpriteId), SCENE_BAZOOKA_BULLET_LEFT_0
            ld		de,-SCROLL_SPEED-EXTRA_SPEED_ENEMY_ACTOR - #0400
            jp  	SetActorSpeedX



;LogicBazookaBullet:
;use LogicBullet:
