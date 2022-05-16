InitGuy0:
			ld		a,[ix+ACTOR.Parameter]
			ld		[ix+ACTOR.Direction],a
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
					

;ix - ACTOR ptr
;de - offset en pixels
;	ret
;		Z token found yes, NZ no found
CheckActorStepOnTokenEnd:
					ld		l,[ix+ACTOR.XWorld+0]
					ld		h,[ix+ACTOR.XWorld+1]
					add		hl,de
					ld		a,[ix+ACTOR.Y]
					add		8
					ld		c,a
					call	getMapIdAtWorldXY
					cp		TOKEN_END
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




