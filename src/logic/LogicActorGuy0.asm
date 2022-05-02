InitGuy0:


			ret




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
					ld		de,-#0100;-#0280
					call	SetActorSpeedX
					ld		(ix+ACTOR.SpriteId),4
					ld		(ix+ACTOR.Status),1					
					jr.		.carryon
							
.moveleft:				
					ld		a,(ix+ACTOR.X)
					cp		16+16
					jr.		nc,.carryon
					ld		de,#0100;#0280
					call	SetActorSpeedX										
					ld		(ix+ACTOR.SpriteId),0
					ld		(ix+ACTOR.Status),0
					;jr.		.carryon
					
.carryon:
					;jp		UpdateGeneralGuySprite
					ret





UpdateGuy0Scene:
					dec		(ix+ACTOR.Counter)
					ret		nz
					ld		(ix+ACTOR.Counter),SCENE_CHANGE_COUNTER
					ld		a,(ix+ACTOR.SpriteId)
					ld		c,a
					
					and		11111100b
					ld		b,a
					inc		c
					ld		a,c
					and		00000011b
					or		b
					ld		(ix+ACTOR.SpriteId),a
					ret