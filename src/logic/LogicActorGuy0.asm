InitGuy0:
			ld		a,[ix+ACTOR.Parameter]
			call	jumpIndex
			dw		.init_right
			dw		.init_left

.init_right:					
					ld		de,SCROLL_SPEED+#0040;#0280;#0100;
					call	SetActorSpeedX										
					ld		(ix+ACTOR.SpriteId),SCENE_GUY0_RIGHT_0
					ret


.init_left:
					ld		de,-SCROLL_SPEED-#0040;-#0280;-#0100;
					call	SetActorSpeedX
					ld		(ix+ACTOR.SpriteId),SCENE_GUY0_LEFT_0
					ret


LogicGuy0:
					ret

			/*
			ld		[ix+ACTOR.Status],a
			or		a
			jr.		z,LogicGuy0.init_right
			jr.		LogicGuy0.init_left
			*/


/*
;ix - actor structure ptr
LogicGuy0:					
					ld		a,(ix+ACTOR.Status)
					call	jumpIndex
					dw		.moveright
					dw		.moveleft
					
.moveright:
					ld		a,(ix+ACTOR.X)
					cp		255-24
					jr.		c,.carryon
.init_left:
					ld		de,-#0280;-#0100;
					call	SetActorSpeedX
					ld		(ix+ACTOR.SpriteId),SCENE_GUY0_LEFT_0
					ld		(ix+ACTOR.Status),1					
					jr.		.carryon
							
.moveleft:				
					ld		a,(ix+ACTOR.X)
					cp		16+16
					jr.		nc,.carryon
.init_right:					
					ld		de,#0280;#0100;
					call	SetActorSpeedX										
					ld		(ix+ACTOR.SpriteId),SCENE_GUY0_RIGHT_0
					ld		(ix+ACTOR.Status),0
					;jr.		.carryon
					
.carryon:
					ret
*/




