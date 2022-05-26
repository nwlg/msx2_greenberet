InitRegularGuy:
			ld		a,[ix+ACTOR.Parameter]
			ld		[ix+ACTOR.Direction],a
			call	jumpIndex
			dw		.init_right
			dw		.init_left

.init_right:					
					ld		de,SCROLL_SPEED+EXTRA_SPEED_ENEMY_ACTOR
					call	SetActorSpeedX										
					ld		(ix+ACTOR.SpriteId),SCENE_REGULARGUY_RIGHT_0
					ret	


.init_left:
					ld		de,-SCROLL_SPEED-EXTRA_SPEED_ENEMY_ACTOR
					call	SetActorSpeedX
					ld		(ix+ACTOR.SpriteId),SCENE_REGULARGUY_LEFT_0
					ret

LogicRegularGuy:
					ld		a,[ix+ACTOR.Direction]
					or		a
					jr		z,.right
;.left:						
					ld		de,-9
					call	CheckActorStepOnTokenEnd
					ret		nz
					ld		[ix+ACTOR.Direction],RIGHT_DIRECTION
					jr. 	InitRegularGuy.init_right
.right:
					ld		de,8
					call	CheckActorStepOnTokenEnd
					ret		nz
					ld		[ix+ACTOR.Direction],LEFT_DIRECTION
					jr. 	InitRegularGuy.init_left  